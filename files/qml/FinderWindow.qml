import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Ambrosia
import Files

// One Finder window: the floating sidebar, the toolbar, the folder in the
// chosen view and the path bar, on a frameless window that draws its own
// corners (KWin draws the shadow; App.decorate asks for it).
Window {
    id: win

    required property url startUrl
    property url url: startUrl
    property string view: "list"
    property string browseView: ""
    property bool applyingFolderView_: false
    property bool first: false
    // The Columns view's first column. Going somewhere (the sidebar, Back,
    // the path bar) starts the columns there; moving through them doesn't.
    property url columnRoot: startUrl
    onViewChanged: {
        if (!applyingFolderView_)
            browseView = view;
        if (view === "column")
            columnRoot = url;
        galleryKeep();
    }
    // View > Show Preview (⇧⌘P): on by default in Gallery & Columns, toggled
    // independently in Icon & List views (matching macOS Finder). The pane
    // hides automatically when the window is too narrow for it.
    property bool showPreview: true
    property bool showPreviewSide: false
    readonly property bool previewEnabledForView: (view === "column" || view === "gallery") ? showPreview : showPreviewSide
    function togglePreview() {
        if (view === "column" || view === "gallery")
            showPreview = !showPreview;
        else
            showPreviewSide = !showPreviewSide;
    }
    // The preview's Information with Show More open, for every item after.
    property bool previewMore: false
    readonly property bool previewShown: ((view === "gallery" && showPreview)
            || ((view === "icon" || view === "list" || (searching && view === "column")) && showPreviewSide))
        && main.width - Finder.previewPane >= Finder.previewPaneMinContent

    // Back and forward, as Finder keeps them per window.
    property var history: [startUrl]
    property int historyIndex: 0
    readonly property bool canGoBack: historyIndex > 0
    readonly property bool canGoForward: historyIndex < history.length - 1

    // Tabs, as Finder's (File ▸ New Tab, ⌘T; TabBar.qml). The window shows
    // one tab, and what it shows is live in the window's own properties;
    // `tabs` holds every tab as it was left ({ key, url, view, history,
    // historyIndex, columnRoot, name, picked }), the one in front put
    // right when another is shown. The bar shows with two tabs or more,
    // or when View ▸ Show Tab Bar says so.
    property var tabs: []
    property int tabAt: 0
    property int tabKeys: 0
    property bool tabBarAlways: false
    property bool tabOverviewOpen: false
    readonly property bool tabBarShown: !isPanel && (tabs.length > 1 || tabBarAlways)
    // View ▸ Hide Sidebar, every window's (a panel keeps its): the lights
    // then stand in the toolbar's place and the toolbar starts after them.
    readonly property bool sidebarShown: (Prefs.sidebar || isPanel) && !panelCollapsed
    // The bars along the bottom, which View shows and hides for every
    // window: the path bar, and under it the status bar (a window only: a
    // panel has its buttons there). A search shows the path bar whatever
    // View says, for where the item found is, as Finder's does.
    readonly property bool pathBarShown: (Prefs.pathBar && !isPanel) || searching
    readonly property bool statusBarShown: Prefs.statusBar && !isPanel
    readonly property int footer: (pathBarShown ? Finder.pathBar : 0) + (statusBarShown ? Finder.statusBar : 0)
    // Icon view size controlled by the Status Bar slider & View Options (24..512 pt, default 64 pt).
    property int iconSize: Finder.iconSize
    property int iconGridSpacing: 54
    property int viewTextSize: 12
    property int listTextSize: 13
    property int colTextSize: 13
    property bool listLargeIcon: false
    property bool iconLabelRight: false
    property bool iconShowItemInfo: false
    property bool showIconPreview: true
    property string iconBackgroundMode: "default"
    property color iconBackgroundColor: "#ffffff"
    property string iconBackgroundPicture: ""
    property bool listShowDate: true
    property bool listShowSize: true
    property bool listShowKind: true
    property bool colShowIcons: true
    property int galleryThumbSize: 1 // 0 small, 1 medium (default), 2 large
    property bool galleryShowFilename: false
    readonly property int iconCell: Math.max(88, iconSize + 48 + Math.round((iconGridSpacing - 54) * 0.6))
    property bool loadingFolderOptions_: false
    property bool settingFolderOption_: false
    function applyViewOptionMap(d) {
        if (!d || typeof d !== "object") return;
        if (typeof d.iconSize === "number" && d.iconSize >= 16 && d.iconSize <= 512) iconSize = d.iconSize;
        if (typeof d.iconGridSpacing === "number" && d.iconGridSpacing >= 1 && d.iconGridSpacing <= 100) iconGridSpacing = d.iconGridSpacing;
        if (typeof d.viewTextSize === "number" && d.viewTextSize >= 10 && d.viewTextSize <= 16) viewTextSize = d.viewTextSize;
        if (typeof d.listTextSize === "number" && d.listTextSize >= 10 && d.listTextSize <= 16) listTextSize = d.listTextSize;
        if (typeof d.colTextSize === "number" && d.colTextSize >= 10 && d.colTextSize <= 16) colTextSize = d.colTextSize;
        if (typeof d.listLargeIcon === "boolean") listLargeIcon = d.listLargeIcon;
        if (typeof d.iconLabelRight === "boolean") iconLabelRight = d.iconLabelRight;
        if (typeof d.iconShowItemInfo === "boolean") iconShowItemInfo = d.iconShowItemInfo;
        if (typeof d.showIconPreview === "boolean") showIconPreview = d.showIconPreview;
        if (d.iconBackgroundMode === "default" || d.iconBackgroundMode === "color" || d.iconBackgroundMode === "picture") iconBackgroundMode = d.iconBackgroundMode;
        if (typeof d.iconBackgroundColor === "string" && d.iconBackgroundColor !== "") iconBackgroundColor = d.iconBackgroundColor;
        if (typeof d.iconBackgroundPicture === "string") iconBackgroundPicture = d.iconBackgroundPicture;
        if (typeof d.listShowDate === "boolean") listShowDate = d.listShowDate;
        if (typeof d.listShowSize === "boolean") listShowSize = d.listShowSize;
        if (typeof d.listShowKind === "boolean") listShowKind = d.listShowKind;
        if (typeof d.colShowIcons === "boolean") colShowIcons = d.colShowIcons;
        if (typeof d.galleryThumbSize === "number" && d.galleryThumbSize >= 0 && d.galleryThumbSize <= 2) galleryThumbSize = d.galleryThumbSize;
        if (typeof d.galleryShowFilename === "boolean") galleryShowFilename = d.galleryShowFilename;
        if (typeof d.groupBy === "string" && d.groupBy !== "") applyGroupBy(d.groupBy, false);
        if (typeof d.sortColumn === "string" && d.sortColumn !== "") {
            applySortBy(d.sortColumn, false, typeof d.sortAscending === "boolean" ? d.sortAscending : undefined);
        } else if (typeof d.sortAscending === "boolean") {
            model.ascending = d.sortAscending;
        }
    }
    function loadViewDefaults() {
        iconSize = Finder.iconSize;
        iconGridSpacing = 54;
        viewTextSize = 12;
        iconLabelRight = false;
        iconShowItemInfo = false;
        showIconPreview = true;
        iconBackgroundMode = "default";
        iconBackgroundColor = "#ffffff";
        iconBackgroundPicture = "";
        listTextSize = 13;
        listLargeIcon = false;
        listShowDate = true;
        listShowSize = true;
        listShowKind = true;
        colTextSize = 13;
        colShowIcons = true;
        galleryThumbSize = 1;
        galleryShowFilename = false;
        applyGroupBy("none", false);
        applySortBy("name", false, true);
        applyViewOptionMap(Prefs.viewDefaults());
    }
    function loadFolderOptions(target) {
        if (isPanel || searching) return;
        loadingFolderOptions_ = true;
        loadViewDefaults();
        if (typeof Prefs.folderOptions === "function")
            applyViewOptionMap(Prefs.folderOptions(target));
        loadingFolderOptions_ = false;
    }
    function setFolderOption(key, value) {
        if (key === "iconSize") iconSize = value;
        else if (key === "iconGridSpacing") iconGridSpacing = value;
        else if (key === "viewTextSize") viewTextSize = value;
        else if (key === "iconLabelRight") iconLabelRight = value;
        else if (key === "iconShowItemInfo") iconShowItemInfo = value;
        else if (key === "showIconPreview") showIconPreview = value;
        else if (key === "iconBackgroundMode") iconBackgroundMode = value;
        else if (key === "iconBackgroundColor") iconBackgroundColor = value;
        else if (key === "iconBackgroundPicture") iconBackgroundPicture = value;
        else if (key === "listTextSize") listTextSize = value;
        else if (key === "listLargeIcon") listLargeIcon = value;
        else if (key === "listShowDate") listShowDate = value;
        else if (key === "listShowSize") listShowSize = value;
        else if (key === "listShowKind") listShowKind = value;
        else if (key === "colTextSize") colTextSize = value;
        else if (key === "colShowIcons") colShowIcons = value;
        else if (key === "galleryThumbSize") galleryThumbSize = value;
        else if (key === "galleryShowFilename") galleryShowFilename = value;
        else if (key === "groupBy") applyGroupBy(value, false);
        else if (key === "sortColumn") applySortBy(value, false);
        else if (key === "sortAscending") model.ascending = Boolean(value);
        if (!isPanel && !searching && !loadingFolderOptions_ && typeof Prefs.setFolderOption === "function") {
            settingFolderOption_ = true;
            try { Prefs.setFolderOption(url, key, value); } finally { settingFolderOption_ = false; }
        }
    }
    Connections {
        target: Prefs
        function onFolderViewsChanged() {
            if (!win.loadingFolderOptions_ && !win.settingFolderOption_ && !win.isPanel && !win.searching)
                win.loadFolderOptions(win.url);
        }
    }
    readonly property int tabStrip: tabBarShown ? Finder.tabStrip : 0
    readonly property var tabNames: tabs.map((each, at) => at === tabAt ? placeName : each.name)
    function tabState() {
        return { key: tabs[tabAt]?.key ?? ++tabKeys, url: url, view: view, browseView: browseView || view,
                 history: history, historyIndex: historyIndex,
                 columnRoot: columnRoot, name: placeName, picked: selectedUrls() };
    }
    function tabUrl(at) {
        return at === tabAt ? url : tabs[at].url;
    }
    // Every tab as it is now.
    function tabsNow() {
        const all = tabs.slice();
        all[tabAt] = tabState();
        return all;
    }
    function takeTab(tab) {
        if (lookOpen)
            closeLook();
        searchShown(tab.url);
        clearSelection();
        editing = "";
        pending = null;
        history = tab.history;
        historyIndex = tab.historyIndex;
        galleryAt = 0;
        url = tab.url;
        browseView = tab.browseView || tab.view;
        applyingFolderView_ = true;
        view = tab.view;
        applyingFolderView_ = false;
        columnRoot = tab.columnRoot;
        loadFolderOptions(tab.url);
        if (tab.picked.length > 0)
            selectWhenShown(tab.picked, false);
        focusResults();
    }
    function showTab(at) {
        if (at < 0 || at >= tabs.length || at === tabAt)
            return;
        if (renaming)
            editor?.commit();
        springEnd();
        const all = tabsNow();
        tabs = all;
        tabAt = at;
        takeTab(all[at]);
    }
    function stepTab(by) {
        if (tabs.length > 1)
            showTab((tabAt + by + tabs.length) % tabs.length);
    }
    function stepItem(by) {
        if (folder.count <= 0)
            return;
        const base = current < 0 ? 0 : current;
        select(Math.max(0, Math.min(folder.count - 1, base + by)), false, false);
    }
    // A new tab after the one in front, on a folder (none: where new
    // windows start), shown as this one is.
    function newTab(target) {
        if (isPanel)
            return;
        if (renaming)
            editor?.commit();
        springEnd();
        const to = target ? Qt.url(target.toString()) : Prefs.newWindowUrl;
        const all = tabsNow();
        all.splice(tabAt + 1, 0, { key: ++tabKeys, url: to, view: view, browseView: browseView || view, history: [to], historyIndex: 0, columnRoot: to, name: "", picked: [] });
        tabs = all;
        tabAt += 1;
        takeTab(all[tabAt]);
        applyFolderView(to);
    }
    // The last tab's end is the window's.
    function closeTab(at) {
        if (at < 0 || at >= tabs.length)
            return;
        if (tabs.length <= 1) {
            shut();
            return;
        }
        const all = tabsNow();
        all.splice(at, 1);
        if (at === tabAt) {
            tabs = all;
            tabAt = Math.min(at, all.length - 1);
            takeTab(all[tabAt]);
        } else {
            if (at < tabAt)
                tabAt -= 1;
            tabs = all;
        }
    }
    function closeOtherTabs(at) {
        if (at !== tabAt)
            showTab(at);
        tabs = [tabState()];
        tabAt = 0;
    }
    function moveTab(from, to) {
        if (from === to || from < 0 || to < 0 || from >= tabs.length || to >= tabs.length)
            return;
        const all = tabsNow();
        const key = all[tabAt].key;
        all.splice(to, 0, all.splice(from, 1)[0]);
        tabs = all;
        tabAt = all.findIndex(each => each.key === key);
    }
    function tabToWindow(at) {
        if (tabs.length < 2)
            return;
        App.openWindowWithTab(tabAsText(at));
        closeTab(at);
    }
    // A tab as text, for another window to take (a tab dragged off the
    // bar onto another window's, Move Tab to New Window, Merge All Windows):
    // preserves folder, view, columnRoot, and full Back/Forward history.
    function tabAsText(at) {
        const tab = tabsNow()[at];
        const to = keptUrl(tab);
        const hist = Array.isArray(tab.history) && tab.history.length > 0
            ? tab.history.map(u => u.toString())
            : [to.toString()];
        const hIdx = Math.max(0, Math.min(hist.length - 1, tab.historyIndex ?? (hist.length - 1)));
        return JSON.stringify({
            url: to.toString(),
            view: tab.view,
            browseView: tab.browseView || tab.view,
            columnRoot: (to.toString() === tab.url.toString() ? tab.columnRoot : to).toString(),
            history: hist,
            historyIndex: hIdx,
        });
    }
    // Takes such a tab in at a place (the end when none is given), and
    // shows it unless told not to.
    function addTab(text, at, behind) {
        let tab;
        try { tab = JSON.parse(text); } catch (e) { return false; }
        if (!tab || !tab.url)
            return false;
        const to = Qt.url(tab.url);
        const hist = Array.isArray(tab.history) && tab.history.length > 0
            ? tab.history.map(u => Qt.url(u))
            : [to];
        const hIdx = Math.max(0, Math.min(hist.length - 1, tab.historyIndex ?? (hist.length - 1)));
        const all = tabsNow();
        const where = at === undefined || at < 0 ? all.length : Math.min(at, all.length);
        all.splice(where, 0, { key: ++tabKeys, url: to, view: tab.view || view, browseView: tab.browseView || tab.view || view, history: hist, historyIndex: hIdx,
                               columnRoot: Qt.url(tab.columnRoot || tab.url), name: nameFor(to), picked: [] });
        tabs = all;
        if (where <= tabAt)
            tabAt += 1;
        if (!behind)
            showTab(where);
        return true;
    }
    // Window ▸ Merge All Windows: every other window's tabs after this
    // one's, in the order the windows were opened, and those windows gone.
    function mergeAllWindows() {
        for (const other of App.otherWindows(win)) {
            const count = other.tabs.length;
            for (let i = 0; i < count; ++i)
                addTab(other.tabAsText(i), -1, true);
            other.shut();
        }
    }
    function toggleTabOverview() {
        if (isPanel)
            return;
        if (tabOverviewOpen) {
            tabOverview.closeOverview();
        } else {
            tabOverviewOpen = true;
            tabOverview.showTabs(tabsNow(), tabAt);
        }
    }
    function tabMenu(at, x, y) {
        shortcuts.urls = [];
        shortcuts.colorOf = "";
        shortcuts.items = [
            { text: qsTr("New Tab"), run: () => newTab() },
            { text: qsTr("Show All Tabs"), run: () => toggleTabOverview() },
            { separator: true },
            { text: qsTr("Close Tab"), run: () => closeTab(at) },
            { text: qsTr("Close Other Tabs"), enabled: tabs.length > 1, run: () => closeOtherTabs(at) },
            { text: qsTr("Move Tab to New Window"), enabled: tabs.length > 1, run: () => tabToWindow(at) },
        ];
        shortcuts.openAt(x, y);
    }
    // What is kept of the window for next time (App.remember, App.restore):
    // its tabs, each a folder and how it is shown, and which is in front.
    // A search is kept as the folder it was begun from; a tag's items are
    // kept as they are. Where the window stands and how large is KWin's
    // to keep, under `frameName` (../kit/placing.h; App names it, and
    // `framedAs` is the name it got).
    property string frameName: ""
    // Closed here (its light, ⌘W, the menu) and not by the session's end:
    // such a window is forgotten, the others come back at the next login.
    property bool closedHere: false
    function shut() {
        closedHere = true;
        close();
    }
    readonly property var keepWatch: [url, view, columnRoot, tabAt, tabs]
    onKeepWatchChanged: if (!isPanel) App.remember()
    function keptUrl(tab) {
        const found = each => {
            const s = each.toString();
            return !s.startsWith("search:") || s.startsWith("search:?tag=") || s.includes("title=");
        };
        if (found(tab.url))
            return tab.url;
        for (let i = Math.min(tab.historyIndex, tab.history.length - 1); i >= 0; --i) {
            if (found(tab.history[i]))
                return tab.history[i];
        }
        return Prefs.newWindowUrl;
    }
    function kept() {
        return JSON.stringify({ tabAt: tabAt, tabs: tabsNow().map(tab => {
            const to = keptUrl(tab);
            return { url: to.toString(), view: tab.view, browseView: tab.browseView || tab.view, columnRoot: (to.toString() === tab.url.toString() ? tab.columnRoot : to).toString() };
        }) });
    }
    function safeDecode(s) {
        try { return decodeURIComponent(s); } catch (e) { return s; }
    }
    // A tab's name before its folder has been read.
    function nameFor(to) {
        const s = to.toString();
        if (s.startsWith("search:")) {
            const qi = s.indexOf("?");
            if (qi >= 0) {
                const params = {};
                for (const part of s.slice(qi + 1).split("&")) {
                    const eq = part.indexOf("=");
                    if (eq > 0)
                        params[part.slice(0, eq)] = safeDecode(part.slice(eq + 1));
                }
                if (params.title) return params.title;
                if (params.tag) return params.tag;
                if (params.q) return qsTr("Searching “%1”").arg(params.q);
            }
            return qsTr("Searching");
        }
        if (s.startsWith("trash:"))
            return qsTr("Trash");
        if (s.startsWith("recentlyused:"))
            return qsTr("Recents");
        if (s.startsWith("applications:"))
            return qsTr("Applications");
        if (s.startsWith("remote:"))
            return qsTr("Network");
        const volume = Places.volumeOf(to);
        if (volume.url !== undefined && volume.url.toString().replace(/\/+$/, "") === s.replace(/\/+$/, ""))
            return volume.name;
        const path = safeDecode(s.replace(/^file:\/\//, "")).replace(/\/+$/, "");
        return path === "" ? Places.computer : path.slice(path.lastIndexOf("/") + 1);
    }
    // The window opened on the tab in front; the others are put behind it.
    function takeKept(json) {
        let state = null;
        try {
            state = JSON.parse(json);
        } catch (e) {
            return;
        }
        if (!state || !Array.isArray(state.tabs))
            return;
        const all = state.tabs.map(tab => {
            const to = Qt.url(tab.url);
            const hist = Array.isArray(tab.history) && tab.history.length > 0
                ? tab.history.map(u => Qt.url(u))
                : [to];
            const hIdx = Math.max(0, Math.min(hist.length - 1, tab.historyIndex ?? (hist.length - 1)));
            return { key: ++tabKeys, url: to, view: tab.view, browseView: tab.browseView || tab.view, history: hist, historyIndex: hIdx,
                     columnRoot: Qt.url(tab.columnRoot || tab.url), name: nameFor(to), picked: [] };
        });
        if (all.length === 0)
            return;
        tabAt = Math.max(0, Math.min(state.tabAt, all.length - 1));
        tabs = all;
        history = all[tabAt].history.slice();
        historyIndex = all[tabAt].historyIndex;
        browseView = all[tabAt].browseView || all[tabAt].view || view;
        if (all[tabAt].view && all[tabAt].view !== view) {
            applyingFolderView_ = true;
            view = all[tabAt].view;
            applyingFolderView_ = false;
        }
        url = all[tabAt].url;
        if (view === "column")
            columnRoot = all[tabAt].columnRoot;
        loadFolderOptions(all[tabAt].url);
    }
    // The selection: rows → true, the row keys act on, and where a Shift
    // range starts.
    property var selected: ({})
    property int current: -1
    property int anchor: -1
    readonly property int selectedCount: Object.keys(selected).length
    // The selection's items by URL, for views showing other models' rows.
    readonly property var selectedSet: {
        const set = {};
        for (const row of Object.keys(selected))
            set[folder.urlAt(Number(row)).toString()] = true;
        return set;
    }
    readonly property bool hasSelection: selectedCount > 0
    // The item shown large (the gallery, the preview pane): the one the keys
    // act on, or else the first selected; and its roles (name, kind,
    // sizeText, …), read again whenever the selection is set again.
    readonly property int shownRow: selected[current] ? current : hasSelection ? Number(Object.keys(selected)[0]) : -1
    // Read again when the folder says the item changed (written to: a
    // picture turned by the preview's button).
    property int shownRevision: 0
    readonly property var shownInfo: (shownRevision, shownRow >= 0 && selected ? folder.infoAt(shownRow) : ({}))
    // Where New Folder, Paste and renaming work: folders on this computer.
    readonly property bool local: url.toString().startsWith("file:")
    readonly property bool inTrash: url.toString().startsWith("trash:")
    // Applications lists what is installed: nothing there goes to the Trash.
    readonly property bool inApplications: url.toString().startsWith("applications:")
    // Items on this computer, in a folder or found by a search.
    readonly property bool localItems: local || searching

    // Search (⌘F, the toolbar's field): what's typed, the token a
    // suggestion made of it, where it looks and the Kind criterion. While
    // there's something to look for the window shows a search: URL, in one
    // place in the history, just after the folder it started in; with
    // nothing typed it shows that folder again.
    property bool searchOpen: false
    property string searchText: ""
    property var searchToken: null // {mode: "name" or "content", text}
    property string searchScope: "computer"
    property string searchKind: "any"
    property string searchTag: ""
    property bool sidebarTagView: false
    property url searchFolder: startUrl
    readonly property bool searching: url.toString().startsWith("search:")
    readonly property bool tagShown: searching && sidebarTagView
    readonly property bool scopeBarShown: searching && !tagShown
    property bool keepSearch: false
    function goSidebarTag(targetUrl) {
        sidebarTagView = true;
        go(targetUrl);
    }
    function openSearch() {
        sidebarTagView = false;
        if (!searchOpen) {
            if (!scopeBarShown) {
                searchFolder = local ? url : Places.place("home");
                // Files' Settings: where a search looks first.
                searchScope = local ? Prefs.startScope() : "computer";
            }
            searchOpen = true;
        }
        toolbar.focusSearch();
    }
    function searchTarget() {
        const words = ((searchToken ? searchToken.text + " " : "") + searchText).trim();
        const tag = searchTag.trim();
        if (words === "" && searchKind === "any" && tag === "")
            return "";
        const params = [];
        if (words !== "")
            params.push("q=" + encodeURIComponent(words));
        if (searchScope === "folder" && searchFolder.toString().startsWith("file:"))
            params.push("in=" + encodeURIComponent(searchFolder.toString()));
        if (searchToken && words !== "")
            params.push("mode=" + searchToken.mode);
        if (searchKind !== "any")
            params.push("kind=" + searchKind);
        if (tag !== "") {
            params.push("tag=" + encodeURIComponent(tag));
            // Distinguish search-mode Tag criterion from sidebar tag views across history navigation.
            params.push("src=search");
        }
        return "search:?" + params.join("&");
    }
    function newSmartFolder() {
        if (isPanel)
            return;
        searchFolder = local ? url : Places.place("home");
        searchScope = "computer";
        searchToken = null;
        searchText = "";
        searchKind = "document";
        searchTag = "";
        searchOpen = true;
        keepSearch = true;
        go(Qt.url("search:?kind=document&title=" + encodeURIComponent("New Smart Folder")));
        keepSearch = false;
        toolbar.focusSearch();
    }
    property bool saveSearchOpen: false
    property string editingSmartUrl: ""
    property string editingSmartBaseUrl: ""
    function openSaveSearch() {
        if (isPanel || !searching)
            return;
        const curStr = url.toString();
        const existing = (Prefs.smartFolders ?? []).find(sf => sf.url === curStr);
        editingSmartUrl = existing ? existing.url : "";
        editingSmartBaseUrl = "";
        const words = ((searchToken ? searchToken.text + " " : "") + searchText).trim();
        const kindLabel = searchKind !== "any" ? (searchKind.charAt(0).toUpperCase() + searchKind.slice(1) + "s") : "";
        saveSearchName.text = existing
            ? existing.name
            : (words !== "" ? words : (kindLabel !== "" ? ("All " + kindLabel) : "New Smart Folder"));
        saveSearchAcc.addToSidebar = true;
        saveSearchOpen = true;
        saveSearchName.forceActiveFocus();
        saveSearchName.selectAll();
    }
    function openRenameSmartFolder(placeItem) {
        if (isPanel || !placeItem || placeItem.url === undefined)
            return;
        editingSmartUrl = placeItem.url.toString();
        editingSmartBaseUrl = editingSmartUrl;
        saveSearchName.text = placeItem.name || "Smart Folder";
        saveSearchAcc.addToSidebar = true;
        saveSearchOpen = true;
        saveSearchName.forceActiveFocus();
        saveSearchName.selectAll();
    }
    function commitSaveSearch() {
        const clean = saveSearchName.text.trim();
        if (clean === "")
            return;
        let base = editingSmartBaseUrl !== "" ? editingSmartBaseUrl : searchTarget();
        if (base === "")
            base = url.toString();
        // Replace or append title= so the Smart Folder displays its saved name.
        const cleaned = base.replace(/([?&])title=[^&]*/g, "$1").replace(/[?&]+$/, "");
        const sep = cleaned.includes("?") ? "&" : "?";
        const savedUrl = Qt.url(cleaned + sep + "title=" + encodeURIComponent(clean));
        const prevUrl = editingSmartUrl;
        const wasRenameOnly = editingSmartBaseUrl !== "";
        if (prevUrl !== "" && prevUrl !== savedUrl.toString()) {
            if (Prefs.renameSmartFolder(Qt.url(prevUrl), clean, savedUrl) === false)
                return;
        } else if (saveSearchAcc.addToSidebar || prevUrl !== "") {
            if (Prefs.addSmartFolder(clean, savedUrl) === false)
                return;
        }
        editingSmartUrl = "";
        editingSmartBaseUrl = "";
        saveSearchOpen = false;
        if (!wasRenameOnly || url.toString() === prevUrl) {
            keepSearch = true;
            replaceWith(savedUrl);
            keepSearch = false;
        }
        focusResults();
    }
    function backToFolder() {
        keepSearch = true;
        if (canGoBack && history[historyIndex - 1].toString() === searchFolder.toString())
            back();
        else
            replaceWith(searchFolder);
        keepSearch = false;
    }
    function updateSearch() {
        sidebarTagView = false;
        const target = searchTarget();
        if (target === "") {
            if (scopeBarShown)
                backToFolder();
        } else if (scopeBarShown) {
            replaceWith(Qt.url(target));
        } else {
            keepSearch = true;
            go(target);
            keepSearch = false;
        }
    }
    // Shows target in this place in the history.
    function replaceWith(target) {
        if (target.toString() === url.toString())
            return;
        clearSelection();
        editing = "";
        pending = null;
        const h = history.slice();
        h[historyIndex] = target;
        history = h;
        columnRoot = target;
        galleryAt = 0;
        url = target;
    }
    function typeSearch(text) {
        searchText = text;
        updateSearch();
    }
    function chooseSearchToken(mode) {
        searchToken = { mode: mode, text: searchText.trim() };
        searchText = "";
        updateSearch();
    }
    function removeSearchToken() {
        searchToken = null;
        updateSearch();
    }
    function setSearchScope(scope) {
        searchScope = scope;
        Prefs.usedScope(scope);
        updateSearch();
    }
    function setSearchKind(kind) {
        searchKind = kind;
        updateSearch();
    }
    function setSearchTag(tag) {
        searchTag = String(tag || "").trim();
        updateSearch();
    }
    function closeSearch() {
        const shown = scopeBarShown;
        searchOpen = false;
        scopeBar.extraSliceOpen = false;
        searchText = "";
        searchToken = null;
        searchKind = "any";
        searchTag = "";
        if (shown)
            backToFolder();
        focusResults();
    }
    function focusResults() {
        pane.forceActiveFocus();
    }
    // Going back or forward to a search puts it back in the field; going
    // anywhere else ends the search.
    function searchShown(target) {
        if (keepSearch)
            return;
        const s = target.toString();
        const isSidebarTag = s.startsWith("search:?tag=") && s.indexOf("&") < 0;
        if (s.startsWith("search:") && !isSidebarTag) {
            sidebarTagView = false;
            const params = {};
            for (const part of s.slice(s.indexOf("?") + 1).split("&")) {
                const eq = part.indexOf("=");
                if (eq > 0)
                    params[part.slice(0, eq)] = safeDecode(part.slice(eq + 1));
            }
            searchOpen = true;
            searchToken = params.mode ? { mode: params.mode, text: params.q ?? "" } : null;
            searchText = params.mode ? "" : (params.q ?? "");
            searchScope = params["in"] ? "folder" : "computer";
            if (params["in"])
                searchFolder = Qt.url(params["in"]);
            searchKind = params.kind ?? "any";
            searchTag = params.tag ?? "";
            if (searchTag !== "")
                scopeBar.extraSliceOpen = true;
        } else {
            sidebarTagView = isSidebarTag;
            searchOpen = false;
            searchText = "";
            searchToken = null;
            searchKind = "any";
            searchTag = "";
        }
    }

    readonly property alias model: folder

    // Another app's Open or Save panel (the desktop portal's file chooser,
    // files/src/portal.h): the same window with Cancel and a button that
    // chooses under the folder, a name field over it when saving, and no
    // traffic lights or menus of Files' own. null in a Finder window.
    // {kind: "open" | "folder" | "save" | "saveFiles", title, accept,
    // multiple, name, filters: [{text, value, globs, mimes}], filter}.
    property var panel: null
    readonly property bool isPanel: panel !== null
    readonly property string panelKind: panel?.kind ?? ""
    property int panelFilter: panel?.filter ?? -1
    property string panelName: panel?.name ?? ""
    property string panelTags: ""
    property bool panelCollapsed: false
    property int expandedPanelHeight: 0
    function togglePanelCollapsed() {
        if (panelKind !== "save") return;
        if (!panelCollapsed) {
            expandedPanelHeight = height;
            panelCollapsed = true;
            minimumHeight = Finder.panelName + 64 + Finder.panelBar;
            height = minimumHeight;
        } else {
            panelCollapsed = false;
            minimumHeight = Finder.minHeight;
            height = Math.max(Finder.minHeight, expandedPanelHeight || 540);
        }
    }
    // The choice: the items' URLs, and the filter that was showing.
    signal panelAccepted(var urls, int filter)
    // What can't be chosen is dimmed, as on a Mac: when opening, a file
    // the app's filter leaves out; when saving or choosing a folder, every
    // file.
    function dimmed(name, isDir) {
        if (!isPanel || isDir)
            return false;
        if (panelKind !== "open")
            return true;
        const filter = panel.filters[panelFilter];
        return filter !== undefined && !App.accepts(name, filter.globs, filter.mimes);
    }
    // One folder selected: the button goes into it when opening files.
    readonly property bool panelOnFolder: selectedCount === 1 && shownRow >= 0 && folder.isDirAt(shownRow)
    readonly property string panelVerb: !isPanel ? "" : panelKind === "open" && panelOnFolder ? qsTr("Open") : panel.accept
    readonly property bool panelCanChoose: {
        if (!isPanel)
            return false;
        if (panelKind === "save")
            return local && panelName.trim() !== "" && panelName.indexOf("/") < 0;
        if (panelKind !== "open")
            return local && (!hasSelection || panelOnFolder);
        if (!hasSelection || (selectedCount > 1 && !panel.multiple))
            return false;
        if (panelOnFolder)
            return true;
        for (const row of Object.keys(selected))
            if (folder.isDirAt(Number(row)) || dimmed(folder.nameAt(Number(row)), false))
                return false;
        return true;
    }
    function panelChoose() {
        if (!panelCanChoose || panelAlert.visible)
            return;
        if (panelKind === "save") {
            const name = panelName.trim();
            const target = Qt.url(url.toString().replace(/\/+$/, "") + "/" + encodeURIComponent(name));
            if (App.exists(target))
                panelAlert.ask(name, folder.name);
            else
                panelAccepted([target], panelFilter);
        } else if (panelKind === "open" && panelOnFolder) {
            open(shownRow);
        } else if (panelKind === "open") {
            panelAccepted(selectedUrls(), panelFilter);
        } else {
            panelAccepted([panelOnFolder ? folder.urlAt(shownRow) : url], panelFilter);
        }
    }
    // The keyboard goes back to a save's name, or to the folder.
    function panelFocus() {
        if (nameRow.item)
            nameRow.item.focusField();
        else
            focusResults();
    }
    // A file clicked while saving lends its name, as on a Mac.
    onSelectedChanged: {
        if (panelKind === "save" && selectedCount === 1 && shownRow >= 0 && !folder.isDirAt(shownRow))
            panelName = folder.nameAt(shownRow);
    }

    // A window keeps its active look while one of its menus is open, as on
    // a Mac: the menu bar's menu takes the keyboard, so Qt calls the window
    // inactive. The count clears whenever the window has the keyboard again.
    // (--active draws the first window active, for grabs.)
    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    // Something of Ambrosia's own is open over the screen (the app menu,
    // the control center): its menu bar says so through the menu named for
    // the app (MenuBar.qml). Yes or no, not a count: a missed word from
    // the bar must not leave the window lit for good.
    property bool shellOpen: false
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || shellOpen || (quickLook.item?.active ?? false) || (first && App.active)
    onActiveChanged: if (active) menusOpen = 0
    readonly property var window: win

    width: 920
    height: 580
    minimumWidth: Finder.minWidth
    minimumHeight: Finder.minHeight
    visible: true
    color: "transparent"
    flags: (isPanel ? Qt.Dialog : Qt.Window) | Qt.FramelessWindowHint
    // Another disk's own folder goes by the disk's name (its folder's is
    // the label, or a string of digits when it has none).
    readonly property var volume: Places.sections.length > 0 && local ? Places.volumeOf(url) : ({})
    // The folder's name, which the toolbar shows; a panel's window goes by
    // what the app called it ("Open", "Save As").
    readonly property string placeName: volume.url !== undefined && volume.url.toString().replace(/\/+$/, "") === url.toString().replace(/\/+$/, "") ? volume.name : folder.name
    title: isPanel && panel.title !== "" ? panel.title : placeName

    readonly property Appearance appearance: Appearance {}

    function go(target) {
        const next = typeof target === "string" ? Qt.url(target) : target;
        if (next.toString() === url.toString())
            return;
        history = history.slice(0, historyIndex + 1).concat([next]);
        historyIndex = history.length - 1;
        show_(next, "");
    }
    function back() {
        if (!canGoBack)
            return;
        const from = url;
        historyIndex -= 1;
        show_(history[historyIndex], from);
    }
    function forward() {
        if (!canGoForward)
            return;
        historyIndex += 1;
        show_(history[historyIndex], "");
    }
    function up() {
        const s = url.toString().replace(/\/+$/, "");
        const cut = s.lastIndexOf("/");
        if (cut < 0 || s.endsWith(":") || s === "file://")
            return;
        // Coming up out of a folder selects it, as Finder does.
        reselect = safeDecode(s.slice(cut + 1));
        go(cut <= 7 && s.startsWith("file://") ? "file:///" : s.slice(0, cut));
    }
    function parentOf(target) {
        const s = target.toString().replace(/\/+$/, "");
        const cut = s.lastIndexOf("/");
        return cut <= 7 && s.startsWith("file://") ? "file:///" : s.slice(0, cut);
    }
    property string reselect: ""
    function applyFolderView(target) {
        if (isPanel || searching) return;
        let res = null;
        if (typeof Prefs.resolveFolderView === "function")
            res = Prefs.resolveFolderView(target);
        else if (typeof Prefs.effectiveViewFor === "function")
            res = { view: Prefs.effectiveViewFor(target), browseIn: false };
        if (!res) return;
        let want = browseView !== "" ? browseView : view;
        if (res.view === "icon" || res.view === "list" || res.view === "column" || res.view === "gallery") {
            want = res.view;
            if (res.browseIn)
                browseView = res.view;
        }
        if (want !== view) {
            applyingFolderView_ = true;
            view = want;
            applyingFolderView_ = false;
        }
    }
    function show_(target, from) {
        searchShown(target);
        clearSelection();
        editing = "";
        pending = null;
        if (from !== "" && from.toString().startsWith(target.toString()))
            reselect = safeDecode(from.toString().slice(target.toString().replace(/\/+$/, "").length + 1)).split("/")[0];
        applyFolderView(target);
        loadFolderOptions(target);
        columnRoot = target;
        galleryAt = 0;
        url = target;
        if (!isPanel)
            Prefs.recordRecentFolder(target);
        if (!folder.loading && reselect === "")
            galleryKeep(); // a folder already read shows at once
    }
    // The Columns view: the window moves to a folder one of its columns
    // shows, and selects item there (or, with first, its first item; or
    // nothing). The columns stay, and so does the place in the history.
    property bool selectFirst: false
    function browse(target, item, first) {
        const next = typeof target === "string" ? Qt.url(target) : target;
        // The folder can show (and select its first item) inside the move.
        const wantFirst = first === true;
        selectFirst = wantFirst;
        if (next.toString() !== url.toString()) {
            clearSelection();
            editing = "";
            pending = null;
            const h = history.slice();
            h[historyIndex] = next;
            history = h;
            loadFolderOptions(next);
            url = next;
        }
        if (item)
            selectWhenShown([item], false);
        else if (!wantFirst)
            clearSelection();
        else if (selectFirst && !folder.loading && folder.count > 0)
            firstShown();
    }
    // The gallery always shows an item: when the one it showed goes, the
    // one now in its place; in a folder just shown, the first.
    property int galleryAt: 0
    onCurrentChanged: if (current >= 0) galleryAt = current
    function galleryKeep() {
        if (view === "gallery" && !hasSelection && !pending && folder.count > 0)
            select(Math.min(galleryAt, folder.count - 1), false, false);
    }
    function firstShown() {
        selectFirst = false;
        if (folder.count > 0)
            select(0, false, false);
    }
    // Into the folder selected, or out to the one around this one.
    function columnInto() {
        if (selectedCount === 1 && current >= 0 && folder.isDirAt(current))
            browse(folder.urlAt(current), null, true);
    }
    function columnOut() {
        if (url.toString().replace(/\/+$/, "") !== columnRoot.toString().replace(/\/+$/, ""))
            browse(parentOf(url), url);
    }

    // The Go menu's places, by name.
    function goPlace(name) {
        go(Places.place(name));
    }
    function openGoTo(initialText) {
        goToCard.open(initialText);
    }
    readonly property bool viewOptionsOpen: viewOptionsCard.visible
    function toggleViewOptions() {
        if (viewOptionsCard.visible) viewOptionsCard.dismiss();
        else viewOptionsCard.open();
    }
    function openConnect(initialText) {
        connectToCard.open(initialText);
    }
    // A disk was ejected: a window showing it goes home.
    Connections {
        target: Places
        function onEjected(volume) {
            const root = volume.toString().replace(/\/+$/, "");
            const at = (win.searching ? win.searchFolder : win.url).toString();
            if (at === root || at.startsWith(root + "/")) {
                if (win.searchOpen)
                    win.closeSearch();
                win.goPlace("home");
            }
        }
    }

    function clearSelection() {
        selected = {};
        current = -1;
        anchor = -1;
    }
    function select(row, extend, toggle) {
        if (row < 0 || row >= folder.count)
            return;
        let next = {};
        if (toggle) {
            next = Object.assign({}, selected);
            if (next[row])
                delete next[row];
            else
                next[row] = true;
            anchor = row;
        } else if (extend && anchor >= 0) {
            for (let i = Math.min(anchor, row); i <= Math.max(anchor, row); ++i)
                next[i] = true;
        } else {
            next[row] = true;
            anchor = row;
        }
        selected = next;
        current = row;
        pane.item.positionAt(row);
    }
    function click(row, modifiers) {
        // A panel that takes one item selects one; a dimmed file, none.
        const many = !isPanel || panel.multiple;
        if (isPanel && panelKind === "open" && row >= 0 && row < folder.count && dimmed(folder.nameAt(row), folder.isDirAt(row)))
            return;
        select(row, many && (modifiers & Qt.ShiftModifier), many && (modifiers & (Qt.ControlModifier | Qt.MetaModifier)));
    }
    // A folder that is one document (Format::isPackage), listed as a file.
    function isPackage(row) {
        return row >= 0 && /.\.rtfd$/i.test(folder.nameAt(row));
    }
    function openFolderBeside(target) {
        if (isPanel)
            return;
        if (Prefs.openFoldersInTabs)
            newTab(target);
        else
            App.openWindow(target);
    }
    // With Command held a folder opens in a new tab (or new window when
    // Prefs.openFoldersInTabs is off), matching Finder Settings ▸ General.
    function open(row, modifiers) {
        const target = folder.urlAt(row);
        if (folder.isDirAt(row) && !isPanel && ((modifiers ?? 0) & (Qt.ControlModifier | Qt.MetaModifier)))
            openFolderBeside(target);
        else if (folder.isDirAt(row) && view === "column")
            browse(target, null, true);
        else if (folder.isDirAt(row))
            go(target);
        else if (isPanel)
            panelChoose(); // a double click chooses, if it can be chosen
        else if (App.expands(target))
            run(FileOps.expand([target]), { select: true }); // an archive: what it holds appears beside it, selected
        else
            App.openFile(target);
    }
    readonly property bool selectedIsFolder: selectedCount === 1 && shownRow >= 0 && folder.isDirAt(shownRow)
    readonly property bool selectedIsPicture: selectedCount === 1 && localItems && !inTrash && FileOps.pictures(selectedUrls())
    function openSelection() {
        for (const row of Object.keys(selected))
            open(Number(row));
    }
    function openSelectionInNewTab() {
        if (selectedIsFolder && !isPanel)
            newTab(folder.urlAt(shownRow));
    }
    function setDesktopPictureSelection() {
        if (selectedIsPicture)
            App.setDesktopPicture(selectedUrls()[0]);
    }
    function shareSelection(target) {
        if (hasSelection && localItems && !inTrash)
            App.shareUrls(target, selectedUrls());
    }
    // The selection's items, in row order.
    function selectedUrls() {
        return Object.keys(selected).map(Number).sort((a, b) => a - b).map(row => folder.urlAt(row));
    }

    // File operations (FileOps, through KIO, undoable). What one of them
    // makes in this folder is selected once the folder shows it: its reread
    // can come before the operation ends, or after.
    property var started: ({}) // FileOps id → {select, edit}
    function run(id, then) {
        if (id >= 0)
            started[id] = then ?? {};
    }
    Connections {
        target: FileOps
        function onFinished(id, urls, ok) {
            const then = win.started[id];
            if (then === undefined)
                return;
            delete win.started[id];
            if (ok && then.select && urls.length > 0)
                win.selectWhenShown(Array.from(urls), then.edit === true);
        }
    }
    property var pending: null
    function selectWhenShown(urls, edit) {
        pending = { urls: urls, edit: edit, until: Date.now() + 3000 };
        selectPending();
    }
    function selectPending() {
        if (!pending)
            return;
        const rows = folder.rowsOf(pending.urls).filter(row => row >= 0);
        if (rows.length < pending.urls.length && Date.now() < pending.until)
            return;
        const p = pending;
        pending = null;
        if (rows.length === 0)
            return;
        const next = {};
        for (const row of rows)
            next[row] = true;
        selected = next;
        current = rows[0];
        anchor = rows[0];
        pane.item.positionAt(rows[0]);
        if (p.edit)
            beginRename(rows[0]);
    }

    function newFolder() {
        if (!local)
            return;
        if (isPanel) {
            newFolderSheet.folderName = "";
            newFolderSheet.errorText = "";
            newFolderSheet.parentFolderName = title || "Folder";
            newFolderOverlay.visible = true;
            newFolderSheet.focusInput();
            return;
        }
        run(FileOps.newFolder(url), { select: true, edit: true });
    }
    function newFolderWithSelection() {
        if (hasSelection && local && localItems && !inTrash)
            run(FileOps.newFolderWithSelection(url, selectedUrls()), { select: true, edit: true });
    }
    function duplicate() {
        if (hasSelection && local)
            run(FileOps.duplicate(selectedUrls()), { select: true });
    }
    function makeAlias() {
        if (hasSelection && local)
            run(FileOps.makeAlias(selectedUrls()), { select: true });
    }
    function compress() {
        if (hasSelection && local)
            run(FileOps.compress(selectedUrls()), { select: true });
    }
    function compressWithOptions() {
        if (hasSelection && local) {
            compressOptionsSheet.open(selectedUrls(), (urls, fmt, encrypt) => {
                if (encrypt && fmt === "Zip archive") {
                    compressPasswordSheet.open((pw) => {
                        if (pw && pw.length > 0)
                            run(FileOps.compressWithOptions(urls, fmt, pw), { select: true });
                    });
                } else {
                    run(FileOps.compressWithOptions(urls, fmt, ""), { select: true });
                }
            });
        }
    }
    function askEncryptDisk(name, cb) {
        encryptDiskSheet.open(name, cb);
    }
    function askDecryptDisk(name, cb) {
        decryptDiskSheet.open(name, cb);
    }
    function openBurnDisc(name, cb, onEject) {
        burnDiscSheet.open(name, cb, onEject);
    }
    function openApplyPrivileges(name) {
        applyPrivilegesSheet.open(name);
    }
    function openUserGroupSheet(prompt, cb) {
        userGroupSheet.open(prompt, cb);
    }
    // Finder's Quick Actions, for pictures: the shortcut menu's, and the
    // buttons under a preview (QuickActions.qml), which say which item.
    function rotateLeft(urls) {
        run(FileOps.rotateLeft(urls ?? selectedUrls()), {});
    }
    function createPdf(urls) {
        run(FileOps.createPdf(urls ?? selectedUrls()), { select: true });
    }
    // Share: the ways the chosen items can be sent on, as a menu (the
    // toolbar's button, under it) or as the shortcut menu's rows.
    function shareItems(urls) {
        const ways = App.shareWays(urls);
        return ways.length > 0 ? ways.map(way => ({ text: way.name, run: () => App.share(way.id) }))
            : [{ text: qsTr("Nothing to Share With"), enabled: false }];
    }
    function shareMenu(x, y) {
        if (!hasSelection || !local)
            return;
        shortcuts.urls = [];
        shortcuts.colorOf = "";
        shortcuts.items = shareItems(selectedUrls());
        shortcuts.openAt(x, y);
    }
    function convertImage(urls) {
        convertCard.ask(urls ?? selectedUrls());
    }
    function removeBackground(urls) {
        run(FileOps.removeBackground(urls ?? selectedUrls()), { select: true });
    }
    function quickActionsItems(urls) {
        if (!urls || urls.length === 0)
            return [];
        const isPics = FileOps.pictures(urls);
        const onePdf = urls.length === 1 && urls[0].toString().toLowerCase().endsWith(".pdf");
        const rows = [];
        if (isPics) {
            if (Prefs.quickActionEnabled("rotateLeft"))
                rows.push({ text: qsTr("Rotate Left"), run: () => rotateLeft(urls) });
            if (urls.length === 1 && Prefs.quickActionEnabled("markup"))
                rows.push({ text: qsTr("Markup"), run: () => App.markup(urls[0]) });
            if (Prefs.quickActionEnabled("removeBackground"))
                rows.push({ text: qsTr("Remove Background"), run: () => removeBackground(urls) });
            if (urls.length === 1) {
                rows.push({ text: qsTr("Copy Subject"), run: () => FileOps.copySubject(urls[0]) });
                rows.push({ text: qsTr("Copy Live Text"), run: () => FileOps.copyLiveText(urls[0]) });
            }
            if (Prefs.quickActionEnabled("createPdf"))
                rows.push({ text: qsTr("Create PDF"), run: () => createPdf(urls) });
            if (Prefs.quickActionEnabled("convertImage"))
                rows.push({ text: qsTr("Convert Image"), run: () => convertImage(urls) });
        } else if (onePdf) {
            if (Prefs.quickActionEnabled("compress"))
                rows.push({ text: qsTr("Compress"), run: () => run(FileOps.compress(urls), { select: true }) });
            if (Prefs.quickActionEnabled("duplicate"))
                rows.push({ text: qsTr("Duplicate"), run: () => run(FileOps.duplicate(urls), { select: true }) });
        } else {
            if (Prefs.quickActionEnabled("compress"))
                rows.push({ text: qsTr("Compress"), run: () => run(FileOps.compress(urls), { select: true }) });
            if (Prefs.quickActionEnabled("duplicate"))
                rows.push({ text: qsTr("Duplicate"), run: () => run(FileOps.duplicate(urls), { select: true }) });
        }
        if (rows.length > 0)
            rows.push({ separator: true });
        rows.push({ text: qsTr("Customize…"), run: () => App.openQuickActionsSettings() });
        return rows;
    }
    function quickActionsMenu(item, x, y) {
        shortcuts.urls = [];
        shortcuts.colorOf = "";
        shortcuts.items = quickActionsItems([item]);
        shortcuts.openAt(x, y);
    }
    // Finder's Sort By & Group By: names and kinds from A, dates and sizes from the
    // newest and the largest.
    readonly property var sortings: [["name", qsTr("Name")], ["kind", qsTr("Kind")], ["date", qsTr("Date Modified")], ["size", qsTr("Size")]]
    readonly property var groupings: [["none", qsTr("None")], ["name", qsTr("Name")], ["kind", qsTr("Kind")], ["date", qsTr("Date Modified")], ["size", qsTr("Size")]]
    property string lastGroupBy: "kind"
    function applySortBy(column, save, ascendingOverride) {
        const asc = (ascendingOverride !== undefined && ascendingOverride !== null)
            ? Boolean(ascendingOverride)
            : (column === "name" || column === "kind");
        model.ascending = asc;
        model.sortColumn = column;
        if (save && !isPanel && !searching && !loadingFolderOptions_ && typeof Prefs.setFolderOption === "function") {
            settingFolderOption_ = true;
            try {
                Prefs.setFolderOption(url, "sortColumn", column);
                Prefs.setFolderOption(url, "sortAscending", asc);
            } finally {
                settingFolderOption_ = false;
            }
        }
    }
    function applyGroupBy(mode, save) {
        const next = mode || "none";
        if (next !== "none")
            lastGroupBy = next;
        model.groupBy = next;
        if (save && !isPanel && !searching && !loadingFolderOptions_ && typeof Prefs.setFolderOption === "function") {
            settingFolderOption_ = true;
            try { Prefs.setFolderOption(url, "groupBy", next); } finally { settingFolderOption_ = false; }
        }
    }
    function sortBy(column, ascending) {
        applySortBy(column, true, ascending);
    }
    function setGroupBy(mode) {
        applyGroupBy(mode, true);
    }
    function toggleGroups() {
        setGroupBy(model.groupBy === "none" ? lastGroupBy : "none");
    }
    // Open With's rows: the app that opens it anyway first, then the
    // others, then KDE's window for any app at all.
    function openWithEntries() {
        const urls = selectedUrls();
        const apps = App.appsFor(urls[0]);
        const row = (app, first) => ({ text: first ? qsTr("%1 (default)").arg(app.name) : app.name, icon: app.icon, run: () => App.openWith(urls, app.id) });
        const rows = apps.length > 0 ? [row(apps[0], true)] : [];
        if (apps.length > 1)
            rows.push({ separator: true }, ...apps.slice(1).map(app => row(app, false)));
        if (rows.length > 0)
            rows.push({ separator: true });
        rows.push({ text: qsTr("Other…"), icon: "", run: () => App.openWith(urls, "") });
        return rows;
    }
    readonly property url selectedOriginal: selectedCount === 1 ? FileOps.aliasTarget(folder.urlAt(shownRow)) : ""
    function showOriginal() {
        const target = selectedOriginal;
        const s = target.toString().replace(/\/+$/, "");
        if (!s)
            return;
        const cut = s.lastIndexOf("/");
        if (cut < 0)
            return;
        const parent = parentOf(target);
        const name = safeDecode(s.slice(cut + 1));
        if (parent.toString() === url.toString()) {
            for (let i = 0; i < model.count; ++i) {
                if (model.nameAt(i) === name) {
                    select(i, false, false);
                    return;
                }
            }
            return;
        }
        reselect = name;
        go(parent);
    }
    function isInICloud(u) {
        const home = safeDecode(Places.place("home").toString()).replace(/\/+$/, "");
        const s = safeDecode(String(u || "")).replace(/\/+$/, "");
        return home !== "" && (s === home + "/iCloud Drive" || s.startsWith(home + "/iCloud Drive/"));
    }
    function confirmICloudRemoval(urls, actionLabel, thenRun) {
        const list = Array.from(urls ?? []);
        if (!Prefs.warnRemoveICloud || list.length === 0 || !list.some(u => isInICloud(u))) {
            thenRun();
            return;
        }
        const icloudItems = list.filter(u => isInICloud(u));
        const one = icloudItems.length === 1
            ? safeDecode(String(icloudItems[0]).replace(/\/+$/, "").split("/").pop())
            : "";
        const title = icloudItems.length === 1
            ? ("Are you sure you want to remove “" + one + "” from ~/iCloud Drive?")
            : ("Are you sure you want to remove " + icloudItems.length + " items from ~/iCloud Drive?");
        const detail = icloudItems.length === 1
            ? "This removes the local copy on this computer. Ambrosia does not delete files from iCloud on your other devices, and will not re-download it here."
            : "This removes the local copies on this computer. Ambrosia does not delete files from iCloud on your other devices, and will not re-download them here.";
        panelAlert.question(title, detail, actionLabel, thenRun, "Cancel", null);
    }
    function trashSelection() {
        if (!hasSelection || inApplications)
            return;
        const urls = selectedUrls();
        if (inTrash) {
            run(FileOps.putBack(urls));
            return;
        }
        confirmICloudRemoval(urls, "Move to Trash", () => run(FileOps.trash(urls)));
    }
    function deleteImmediatelySelection() {
        if (!hasSelection || inApplications)
            return;
        FileOps.deleteImmediately(selectedUrls());
    }
    function copySelection() {
        if (hasSelection)
            FileOps.copyToClipboard(selectedUrls());
    }
    function copyPathnames() {
        if (hasSelection)
            FileOps.copyPathnames(selectedUrls());
    }
    function paste(move) {
        if (local)
            run(FileOps.paste(url, move), { select: true });
    }

    // Renaming in place: the item whose name is being edited, and its field.
    property url editing: ""
    property var editor: null
    property bool editingFolder: false
    readonly property bool renaming: editing.toString() !== ""
    function beginRename(row) {
        if (row < 0 || !folder.urlAt(row).toString().startsWith("file:"))
            return;
        select(row, false, false);
        editingFolder = folder.isDirAt(row);
        editing = folder.urlAt(row);
    }
    function renameSelection() {
        if (selectedCount === 1) {
            beginRename(Number(Object.keys(selected)[0]));
        } else if (selectedCount > 1 && localItems) {
            const rows = Object.keys(selected).map(Number).sort((a, b) => a - b);
            const items = rows.map(r => ({ url: folder.urlAt(r), name: folder.nameAt(r), isDir: folder.isDirAt(r) }));
            bulkRenameCard.open(items);
        }
    }
    // The field is done: text is the new name, or undefined to keep the old.
    function endRename(text) {
        const target = editing;
        editing = "";
        pane.forceActiveFocus();
        if (text === undefined)
            return;
        const rename = (name) => run(FileOps.rename(target, name), { select: true });
        // A document's extension says what opens it: Finder asks before one
        // changes, comes or goes (Files' Settings can turn the asking off),
        // and its default keeps the old one under the new name.
        const extension = (name) => {
            const dot = name.lastIndexOf(".");
            return dot > 0 && dot < name.length - 1 && !/\s/.test(name.slice(dot)) ? name.slice(dot) : "";
        };
        const old = safeDecode(target.toString().replace(/\/$/, "").split("/").pop());
        const from = extension(old), to = extension(text);
        if (editingFolder || !Prefs.warnExtension || from.toLowerCase() === to.toLowerCase()) {
            rename(text);
            return;
        }
        const kept = text.slice(0, text.length - to.length) + from;
        const keep = () => { if (kept !== old) rename(kept); };
        const detail = "If you make this change, your document may open in a different application.";
        if (from === "")
            panelAlert.question("Are you sure you want to add the extension “" + to + "” to the end of the name?", detail,
                                "Add", () => rename(text), "Don’t Add", keep);
        else if (to === "")
            panelAlert.question("Are you sure you want to remove the extension “" + from + "”?", detail,
                                "Remove", () => rename(text), "Keep " + from, keep);
        else
            panelAlert.question("Are you sure you want to change the extension from “" + from + "” to “" + to + "”?", detail,
                                "Use " + to, () => rename(text), "Keep " + from, keep);
    }

    // Dragging items out: a real drag (text/uri-list) that this and other
    // windows, other apps and the Dock's Trash take; whoever takes it does
    // the work.
    property bool dragging: false
    property var dragUrls: []
    Item {
        id: dragItem
        Drag.dragType: Drag.Automatic
        Drag.supportedActions: Qt.CopyAction | Qt.MoveAction
        Drag.proposedAction: Qt.MoveAction
        Drag.mimeData: ({
            "text/uri-list": win.dragUrls.map(u => u.toString()).join("\r\n"),
            "application/x-ambrosia-uri-list": win.dragUrls.map(u => u.toString()).join("\r\n")
        })
        Drag.imageSourceSize: Qt.size(48, 48)
        Drag.onDragFinished: win.dragging = false
    }
    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: win.springOrigin !== null || win.springTarget !== "" || win.dragging
        onActivated: {
            win.dragging = false;
            dragItem.Drag.active = false;
            win.springEnd();
        }
    }
    function startDrag(row) {
        if (!selected[row])
            select(row, false, false);
        dragUrls = selectedUrls();
        dragItem.Drag.imageSource = "qrc:/qt/qml/Files/art/" + (folder.isDirAt(row) ? "folder" : "document") + ".svg";
        dragging = true;
        dragItem.Drag.active = true;
    }
    // Items dropped on a folder (dir): moved within a disk, copied across
    // disks or with Option held, as Finder does; on the Trash, trashed.
    // A drag that offers only copies (`offered`: what its source allows;
    // Photos' pictures, a browser's) is copied wherever it lands, and the
    // Trash takes none of it. Returns the action taken, for the drag's
    // source.
    function dropOn(urls, dir, offered) {
        Qt.callLater(springEnd);
        urls = Array.from(urls ?? []).filter(u => u && u.toString().trim() !== "");
        if (urls.length === 0 || !dir)
            return Qt.IgnoreAction;
        const dirStr = dir.toString();
        if (dirStr.startsWith("search:") || dirStr.startsWith("recents:") || dirStr.startsWith("tags:") || dirStr.startsWith("tag:"))
            return Qt.IgnoreAction;
        const mayMove = offered === undefined || (offered & Qt.MoveAction) !== 0;
        if (dirStr.startsWith("trash:")) {
            if (!mayMove)
                return Qt.IgnoreAction;
            confirmICloudRemoval(urls, "Move to Trash", () => run(FileOps.trash(urls)));
            return Qt.MoveAction;
        }
        const copy = !mayMove || (App.modifiers() & Qt.AltModifier) || !FileOps.dropMoves(urls, dir);
        // Items dropped in the folder they're in stay where they are.
        if (!copy) {
            const into = dir.toString().replace(/\/+$/, "");
            urls = urls.filter(u => parentOf(u).replace(/\/+$/, "") !== into);
            if (urls.length === 0)
                return Qt.IgnoreAction;
        }
        const here = dir.toString() === url.toString();
        if (!copy && !isInICloud(dir) && urls.some(u => isInICloud(u))) {
            confirmICloudRemoval(urls, "Move", () => run(FileOps.move(urls, dir), { select: here && !springOrigin }));
            return Qt.MoveAction;
        }
        run(copy ? FileOps.copy(urls, dir) : FileOps.move(urls, dir), { select: here && !springOrigin });
        return copy ? Qt.CopyAction : Qt.MoveAction;
    }

    // Spring-loaded folders, as Finder's: a drag held over a folder (a row,
    // an icon, a place in the sidebar, a folder in the path bar) for a
    // moment makes it blink twice and open in this window, and so on down;
    // once the drag is dropped, leaves the window or is given up, the
    // window is back where the drag found it, its history too.
    property var springOrigin: null
    property string springTarget: ""
    // The blink: the folder under the drag is unlit while this is set.
    property bool springDim: false
    // What takes drops tells where the drag rests: a folder's URL, or "".
    function springOver(target) {
        const to = target ? target.toString() : "";
        springLeave.stop();
        if (!App.springLoading) {
            springTarget = "";
            springWait.stop();
            springBlink.stop();
            springDim = false;
            return;
        }
        if (to === springTarget)
            return;
        springTarget = to;
        springBlink.stop();
        springDim = false;
        if (to !== "" && to.replace(/\/+$/, "") !== url.toString().replace(/\/+$/, ""))
            springWait.restart();
        else
            springWait.stop();
    }
    // The drag left something that takes drops: unless it comes to rest on
    // another in a moment, it has left the window.
    function springLeft() {
        springOver("");
        if (springOrigin)
            springLeave.restart();
    }
    function springOpen() {
        const to = springTarget;
        springDim = false;
        if (to === "")
            return;
        if (!springOrigin)
            springOrigin = { history: history.slice(), index: historyIndex, root: columnRoot };
        // In columns a folder under the first column opens as the next
        // column, as a click on it would; anything else goes there.
        const root = columnRoot.toString().replace(/\/+$/, "");
        if (view === "column" && !searching && to.startsWith(root + "/"))
            browse(to, null, false);
        else
            go(to);
    }
    function springEnd() {
        springWait.stop();
        springBlink.stop();
        springLeave.stop();
        springDim = false;
        springTarget = "";
        if (!springOrigin)
            return;
        const origin = springOrigin;
        springOrigin = null;
        const from = url;
        history = origin.history;
        historyIndex = origin.index;
        if (history[historyIndex].toString() !== from.toString())
            show_(history[historyIndex], "");
        columnRoot = origin.root;
    }
    onDraggingChanged: if (!dragging) Qt.callLater(springEnd)
    Timer {
        id: springWait
        interval: App.springLoadingDelayMs > 0 ? App.springLoadingDelayMs : Finder.springDelay
        onTriggered: springBlink.restart()
    }
    Timer {
        id: springLeave
        interval: 250
        onTriggered: win.springEnd()
    }
    SequentialAnimation {
        id: springBlink
        PropertyAction { target: win; property: "springDim"; value: true }
        PauseAnimation { duration: Finder.springBlink }
        PropertyAction { target: win; property: "springDim"; value: false }
        PauseAnimation { duration: Finder.springBlink }
        PropertyAction { target: win; property: "springDim"; value: true }
        PauseAnimation { duration: Finder.springBlink }
        ScriptAction { script: win.springOpen() }
    }

    // Files' own menus, in a Finder window: a panel belongs to another app.
    Loader {
        active: !win.isPanel
        sourceComponent: Component { MenuBar { finder: win } }
    }

    // Quick Look (Space, ⌘Y): its panel shows the item selected while it's
    // open, and closes when nothing is.
    property bool lookOpen: false
    function toggleLook() {
        if (lookOpen)
            closeLook();
        else if (hasSelection)
            lookOpen = true;
    }
    function closeLook() {
        if (!lookOpen)
            return;
        lookOpen = false;
        win.requestActivate();
    }
    onHasSelectionChanged: if (!hasSelection) Qt.callLater(() => { if (!win.hasSelection) win.lookOpen = false; })
    Loader {
        id: quickLook
        active: win.lookOpen
        sourceComponent: Component {
            QuickLook {
                finder: win
                transientParent: win
                onClosing: win.lookOpen = false
            }
        }
    }
    // The shortcut menu (a right-click): on an item, for the selection (the
    // item selected first if it wasn't); elsewhere, for the folder. x and y
    // are in the window.
    function contextMenu(row, x, y) {
        if (row >= 0 && !selected[row])
            select(row, false, false);
        else if (row < 0)
            clearSelection();
        const one = selectedCount === 1 ? folder.nameAt(shownRow) : "";
        const items = row < 0 ? [
            { text: qsTr("New Folder"), enabled: local, run: () => newFolder() },
            { separator: true },
            { text: qsTr("Get Info"), run: () => getInfo() },
            { separator: true },
            { text: FileOps.clipboardCount > 1 ? qsTr("Paste %1 Items").arg(FileOps.clipboardCount) : qsTr("Paste Item"),
              enabled: FileOps.clipboardCount > 0 && local, run: () => paste(false) },
            { separator: true },
            { text: qsTr("Use Groups"), enabled: !searching, checked: model.groupBy !== "none", run: () => toggleGroups() },
            { text: qsTr("Group By"), enabled: !searching, submenu: () => groupings.map(([mode, title]) =>
                ({ text: title, checked: model.groupBy === mode, run: () => setGroupBy(mode) })) },
            { text: qsTr("Sort By"), enabled: !searching, submenu: () => sortings.map(([column, title]) =>
                ({ text: title, checked: model.sortColumn === column, run: () => sortBy(column) })) },
            { text: qsTr("View"), submenu: () => [
                { text: qsTr("as Icons"), checked: view === "icon", run: () => view = "icon" },
                { text: qsTr("as List"), checked: view === "list", run: () => view = "list" },
                { text: qsTr("as Columns"), checked: view === "column", run: () => view = "column" },
                { text: qsTr("as Gallery"), checked: view === "gallery", run: () => view = "gallery" },
            ] },
            { separator: true },
            { text: viewOptionsOpen ? qsTr("Hide View Options") : qsTr("Show View Options"), run: () => toggleViewOptions() },
        ].concat(local ? [
            { separator: true },
            { text: qsTr("New Terminal at Folder"), run: () => App.openTerminal(url) },
        ] : []) : [
            { text: qsTr("Open"), run: () => openSelection() },
        ].concat(selectedCount === 1 && !isPanel && folder.isDirAt(shownRow) ? [
            { text: qsTr("Open in New Tab"), run: () => newTab(folder.urlAt(shownRow)) },
            { text: qsTr("Open in New Window"), run: () => App.openWindow(folder.urlAt(shownRow)) },
            { text: qsTr("New Terminal at Folder"), run: () => App.openTerminal(folder.urlAt(shownRow)) },
            { text: Prefs.hasCustomFavorite(folder.urlAt(shownRow)) ? qsTr("Remove from Sidebar") : qsTr("Add to Sidebar"),
              run: () => {
                  const u = folder.urlAt(shownRow);
                  if (Prefs.hasCustomFavorite(u)) Prefs.removeCustomFavorite(u);
                  else Prefs.addCustomFavorite(u);
              } },
            { text: App.isInDock(folder.urlAt(shownRow)) ? qsTr("Remove from Dock") : qsTr("Add to Dock"),
              run: () => App.toggleDockFolder(folder.urlAt(shownRow)) },
        ] : [], [
            { text: qsTr("Open With"), enabled: !inTrash, submenu: () => openWithEntries() },
        ], selectedCount === 1 && !isPanel && isPackage(shownRow) ? [
            // A package (an .rtfd) is a folder underneath: this goes in.
            { text: qsTr("Show Package Contents"), run: () => go(folder.urlAt(shownRow)) },
        ] : [], [
            { separator: true },
            { text: inTrash ? qsTr("Put Back") : qsTr("Move to Trash"), enabled: !inApplications, run: () => trashSelection() },
        ], inTrash ? [
            { text: qsTr("Delete Immediately…"), enabled: !inApplications, run: () => deleteImmediatelySelection() },
        ] : [], [
            { separator: true },
            { text: qsTr("Get Info"), run: () => getInfo() },
            { text: selectedCount > 1 ? qsTr("Rename %1 Items…").arg(selectedCount) : qsTr("Rename"), enabled: hasSelection && localItems, run: () => renameSelection() },
            { text: one !== "" ? qsTr("Compress “%1”").arg(one) : qsTr("Compress %1 Items").arg(selectedCount), enabled: local && localItems && !inTrash, run: () => compress() },
            { text: qsTr("Duplicate"), enabled: local, run: () => duplicate() },
            { text: qsTr("Make Alias"), enabled: local && localItems && !inTrash, run: () => makeAlias() },
        ], selectedOriginal.toString() !== "" ? [
            { text: qsTr("Show Original"), run: () => showOriginal() },
        ] : [], [
            { text: one !== "" ? qsTr("Quick Look “%1”").arg(one) : qsTr("Quick Look %1 Items").arg(selectedCount), run: () => { if (!lookOpen) toggleLook(); } },
            { separator: true },
            { text: one !== "" ? qsTr("Copy “%1”").arg(one) : qsTr("Copy %1 Items").arg(selectedCount), run: () => copySelection() },
            { text: one !== "" ? qsTr("Copy “%1” as Pathname").arg(one) : qsTr("Copy %1 Items as Pathnames").arg(selectedCount), run: () => copyPathnames() },
        ].concat(local && localItems && !inTrash ? [
            { text: selectedCount === 1 ? qsTr("New Folder with Selection (1 Item)") : qsTr("New Folder with Selection (%1 Items)").arg(selectedCount), run: () => newFolderWithSelection() },
        ] : [], selectedCount === 1 && localItems && !inTrash && FileOps.pictures(selectedUrls()) ? [
            { text: qsTr("Set Desktop Picture"), run: () => App.setDesktopPicture(selectedUrls()[0]) },
        ] : [], localItems && !inTrash ? [
            { text: qsTr("Share"), submenu: () => shareItems(selectedUrls()) },
        ] : [], localItems ? [
            { separator: true },
            { tags: true },
            { text: qsTr("Tags…"), run: () => { tagEditor.urls = selectedUrls(); tagEditor.openAt(x, y); } },
        ] : [], localItems && !inTrash ? [
            { separator: true },
            { text: qsTr("Quick Actions"), submenu: () => quickActionsItems(selectedUrls()) },
        ] : []));
        shortcuts.urls = row >= 0 ? selectedUrls() : [];
        shortcuts.colorOf = "";
        shortcuts.items = items;
        shortcuts.openAt(x, y);
    }
    function openTagEditor(x, y) {
        if (!hasSelection || !localItems)
            return;
        tagEditor.urls = selectedUrls();
        tagEditor.openAt(x, y);
    }
    // File ▸ Add to Sidebar (⌃⌘T): pins the selected folder (or current local folder).
    function addToSidebar() {
        const target = (selectedCount === 1 && folder.isDirAt(shownRow)) ? folder.urlAt(shownRow) : (local ? url : Qt.url(""));
        if (target.toString().startsWith("file://"))
            Prefs.addCustomFavorite(target);
    }
    function addToDock() {
        const target = (selectedCount === 1 && folder.isDirAt(shownRow)) ? folder.urlAt(shownRow) : (local ? url : Qt.url(""));
        if (target.toString().startsWith("file://"))
            App.toggleDockFolder(target);
    }
    function sidebarPlaceMenu(placeItem, x, y) {
        if (!placeItem || placeItem.url === undefined)
            return;
        const u = placeItem.url;
        const rows = [];
        if (!isPanel) {
            rows.push({ text: qsTr("Open in New Tab"), run: () => newTab(u) });
            rows.push({ text: qsTr("Open in New Window"), run: () => App.openWindow(u) });
        }
        if (u.toString().startsWith("file://")) {
            rows.push({ text: qsTr("New Terminal at Folder"), run: () => App.openTerminal(u) });
            rows.push({ text: qsTr("Get Info"), run: () => App.openInfo(u) });
            rows.push({
                text: App.isInDock(u) ? qsTr("Remove from Dock") : qsTr("Add to Dock"),
                run: () => App.toggleDockFolder(u)
            });
        }
        if (placeItem.smart === true) {
            if (rows.length > 0) rows.push({ separator: true });
            rows.push({
                text: qsTr("Show Search Criteria"),
                run: () => {
                    go(u);
                    searchOpen = true;
                    toolbar.focusSearch();
                }
            });
            rows.push({
                text: qsTr("Rename Smart Folder…"),
                run: () => openRenameSmartFolder(placeItem)
            });
        }
        if (placeItem.custom === true || placeItem.smart === true) {
            if (rows.length > 0) rows.push({ separator: true });
            rows.push({
                text: qsTr("Remove from Sidebar"),
                run: () => placeItem.smart === true ? Prefs.removeSmartFolder(u) : Prefs.removeCustomFavorite(u)
            });
        }
        if (rows.length === 0)
            return;
        shortcuts.urls = [];
        shortcuts.colorOf = "";
        shortcuts.items = rows;
        shortcuts.openAt(x, y);
    }
    function pathCrumbMenu(crumb, x, y) {
        if (!crumb || crumb.url === undefined)
            return;
        const u = Qt.url(crumb.url);
        const s = u.toString();
        const isLocal = s.startsWith("file://");
        const rows = [];
        if (!crumb.item) {
            if (!isPanel) {
                rows.push({ text: qsTr("Open in New Tab"), run: () => newTab(u) });
                rows.push({ text: qsTr("Open in New Window"), run: () => App.openWindow(u) });
            }
        } else {
            rows.push({ text: qsTr("Open"), run: () => openSelection() });
        }
        if (isLocal) {
            if (rows.length > 0) rows.push({ separator: true });
            if (!crumb.item) {
                rows.push({ text: qsTr("New Terminal at Folder"), run: () => App.openTerminal(u) });
                rows.push({
                    text: Prefs.hasCustomFavorite(u) ? qsTr("Remove from Sidebar") : qsTr("Add to Sidebar"),
                    run: () => Prefs.hasCustomFavorite(u) ? Prefs.removeCustomFavorite(u) : Prefs.addCustomFavorite(u)
                });
                rows.push({
                    text: App.isInDock(u) ? qsTr("Remove from Dock") : qsTr("Add to Dock"),
                    run: () => App.toggleDockFolder(u)
                });
                rows.push({ separator: true });
            }
            rows.push({ text: qsTr("Get Info"), run: () => App.openInfo(u) });
            rows.push({ text: qsTr("Copy “%1” as Pathname").arg(crumb.name), run: () => FileOps.copyPathnames([u]) });
        }
        if (rows.length === 0)
            return;
        shortcuts.urls = [];
        shortcuts.colorOf = "";
        shortcuts.items = rows;
        shortcuts.openAt(x, y);
    }
    // A sidebar tag's menu: its color (Finder's tag color editor).
    // and, as Finder's, its name and its end.
    property string tagRenaming: ""
    function tagMenu(name, x, y) {
        shortcuts.urls = [];
        shortcuts.colorOf = name;
        shortcuts.items = [
            { text: qsTr("Rename “%1”").arg(name), run: () => tagRenaming = name },
            { text: qsTr("Delete Tag “%1”…").arg(name), run: () => panelAlert.question(
                qsTr("Are you sure you want to delete the tag “%1”?").arg(name),
                qsTr("Deleting a tag removes it from every item it is attached to."), qsTr("Delete Tag"),
                () => { if (tagShown && url.toString().indexOf(encodeURIComponent(name)) >= 0) goPlace("home"); Tags.removeTag(name); }) },
            { separator: true },
            { tags: true },
        ];
        shortcuts.openAt(x, y);
    }
    ContextMenu {
        id: shortcuts
        property bool wasActive: false
        onAboutToShow: wasActive = win.active
        onColorChosen: (color) => Tags.setColor(colorOf, color)
        onClosed: if (wasActive) win.requestActivate()
    }
    TagEditor {
        id: tagEditor
    }

    // Get Info (⌘I): a window for each item selected, or for this folder.
    function getInfo() {
        for (const target of hasSelection ? selectedUrls() : [url])
            App.openInfo(target);
    }

    // Runs a command once per key press: the menu bar's shortcut and the
    // window's key handler can both see the same press.
    property var lastAct: ({ name: "", at: 0 })
    function act(name, run) {
        const now = Date.now();
        if (lastAct.name === name && now - lastAct.at < 150)
            return;
        lastAct = { name: name, at: now };
        if (renaming) {
            // ⌘⌫ deletes a word in the name field; it never trashes then.
            if (name === "trash")
                return;
            editor?.commit();
        }
        run();
    }
    function selectAll() {
        const all = {};
        for (let i = 0; i < folder.count; ++i)
            all[i] = true;
        selected = all;
        if (folder.count === 0) {
            current = -1;
            anchor = -1;
        }
    }

    FolderModel {
        id: folder
        url: win.url
        onDataChanged: (from, to, roles) => {
            if (roles.length === 0 && win.shownRow >= from.row && win.shownRow <= to.row)
                win.shownRevision += 1;
        }
        onLoaded: {
            if (win.reselect !== "") {
                const row = indexOf(win.reselect);
                win.reselect = "";
                if (row >= 0)
                    win.select(row, false, false);
            }
            win.selectPending();
            if (win.selectFirst && !win.hasSelection)
                win.firstShown();
            win.galleryKeep();
            if (!win.shownOnce) {
                win.shownOnce = true;
                if (win.first) {
                    win.pendingExpand = App.expand;
                    win.expandPending();
                    if (App.select !== "")
                        win.select(indexOf(App.select), false, false);
                }
                App.shown(win, loadMs, firstMs);
            }
        }
    }
    property bool shownOnce: false

    // --expand: opens the given folders in place as their rows appear.
    property var pendingExpand: []
    function expandPending() {
        const base = folder.url.toString().replace(/\/+$/, "");
        const left = [];
        for (const path of pendingExpand) {
            let row = -1;
            for (let i = 0; i < folder.count && row < 0; ++i)
                if (safeDecode(folder.urlAt(i).toString()) === safeDecode(base + "/" + path))
                    row = i;
            if (row >= 0)
                folder.setExpanded(row, true, false);
            else
                left.push(path);
        }
        pendingExpand = left;
    }

    // Rows coming and going above the selection (a folder opening in place)
    // move it with its items.
    function shiftRows(first, count) {
        const move = (row) => row >= first ? (count < 0 && row < first - count ? -1 : row + count) : row;
        const next = {};
        for (const key of Object.keys(selected)) {
            const row = move(Number(key));
            if (row >= 0)
                next[row] = true;
        }
        selected = next;
        current = current < 0 ? -1 : move(current);
        anchor = anchor < 0 ? -1 : move(anchor);
    }
    // A reset (a reread changed too much to line up) keeps the selection
    // by its items.
    property var keepSelected: []
    Connections {
        target: folder
        function onRowsInserted(parent, first, last) {
            win.shiftRows(first, last - first + 1);
            if (win.pendingExpand.length > 0)
                Qt.callLater(win.expandPending);
            if (win.pending)
                Qt.callLater(win.selectPending);
        }
        function onRowsRemoved(parent, first, last) {
            win.shiftRows(first, -(last - first + 1));
            Qt.callLater(win.galleryKeep);
        }
        function onModelAboutToBeReset() { win.keepSelected = win.selectedUrls(); }
        function onModelReset() {
            const urls = win.keepSelected;
            win.keepSelected = [];
            win.clearSelection();
            Qt.callLater(win.galleryKeep);
            if (urls.length === 0)
                return;
            const next = {};
            let firstRow = -1;
            for (const row of folder.rowsOf(urls)) {
                if (row >= 0) {
                    next[row] = true;
                    if (firstRow < 0 || row < firstRow)
                        firstRow = row;
                }
            }
            win.selected = next;
            if (firstRow >= 0)
                win.current = win.anchor = firstRow;
        }
    }

    // Full screen (the green light, ⌃⌘F): the whole screen, square at its
    // corners.
    readonly property bool full: visibility === Window.FullScreen
    onVisibleChanged: if (visible) App.decorate(win, Finder.windowRadius)
    Component.onCompleted: {
        browseView = view;
        loadFolderOptions(url);
        if (App.view === "")
            applyFolderView(url);
        tabs = [tabState()];
        if (visible)
            App.decorate(win, Finder.windowRadius);
    }

    Rectangle {
        id: frame
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        radius: win.full ? 0 : Finder.windowRadius
        // Under the sidebar's glass the window is open to the desktop,
        // unless columns have scrolled in under it.
        readonly property bool glassy: sidebar.item?.glassy ?? false
        color: glassy ? "transparent" : Finder.content
        Rectangle {
            z: 999
            visible: !win.full
            anchors.fill: parent
            radius: frame.radius
            color: "transparent"
            border.width: Theme.increaseContrast ? 1.5 : (Theme.showBorders ? 1 : 0.5)
            border.color: Theme.increaseContrast
                ? (Theme.dark ? "#9a9a9a" : "#444444")
                : Theme.showBorders
                    ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.32) : Qt.rgba(0, 0, 0, 0.28))
                    : (Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.12))
        }

        Backing {
            visible: frame.glassy
            anchors.fill: parent
            color: Finder.content
            radius: win.full ? 0 : Finder.windowRadius
            hole: Qt.rect(sidebar.x, sidebar.y, sidebar.width, sidebar.height)
            holeRadius: Finder.sidebarRadius
            flushLeft: sidebar.flush && !frame.LayoutMirroring.enabled
            flushRight: sidebar.flush && frame.LayoutMirroring.enabled
            open: !(pane.item?.underSidebar ?? false)
        }

        Keys.onPressed: (event) => win.keyPressed(event)

        TapHandler { acceptedButtons: Qt.BackButton; onTapped: win.back() }
        TapHandler { acceptedButtons: Qt.ForwardButton; onTapped: win.forward() }

        // Under everything that takes drops: a drag anywhere else in the
        // window (the toolbar, beside the columns) is still in the window,
        // which is how a sprung folder knows the drag hasn't left. Nothing
        // can be dropped on it.
        DropArea {
            anchors.fill: parent
            z: -1
            keys: ["text/uri-list"]
            onEntered: (drag) => {
                drag.accept(Qt.IgnoreAction);
                win.springOver("");
            }
            onPositionChanged: (drag) => drag.accept(Qt.IgnoreAction)
            onExited: win.springLeft()
            onDropped: (drop) => {
                drop.accepted = false;
                Qt.callLater(win.springEnd);
            }
        }

        // What Finder's status bar says, for screen readers, and for
        // files/bench/probe.py, which times every app by when it says it.
        Accessible.role: Accessible.Pane
        Accessible.name: folder.loading ? "" : qsTr("%1 items").arg(folder.count.toLocaleString(Qt.locale("en_US"), "f", 0))

        // The window moves by its toolbar's empty space.
        DragHandler {
            target: null
            onActiveChanged: if (active) win.startSystemMove()
        }

        // The sidebar: flush Liquid Glass panel along the window's leading edge
        // (macOS 27.2.1 Finder), or floating inset with --sidebar floating.
        Loader {
            id: sidebar
            readonly property bool flush: App.sidebar !== "floating"
            active: win.sidebarShown
            visible: win.sidebarShown
            z: 1
            anchors.left: parent.left
            anchors.leftMargin: flush ? 0 : Finder.sidebarInset
            y: flush ? 0 : Finder.sidebarInset
            width: win.isPanel ? Finder.panelSidebarWidth : (flush ? Finder.sidebarInset + Finder.sidebarWidth : Finder.sidebarWidth)
            height: parent.height - 2 * y
            sourceComponent: flush ? flushSidebar : floatingSidebar
        }
        Component {
            id: floatingSidebar
            Sidebar { finder: win }
        }
        Component {
            id: flushSidebar
            SidebarFlush { finder: win }
        }

        TrafficLights {
            id: bareLights
            visible: !win.sidebarShown
            z: 1
            anchors.left: parent.left
            anchors.leftMargin: Finder.lightsX
            y: Finder.lightsY
            window: win.window
        }

        Item {
            id: mainShape
            visible: false
            layer.enabled: true
            width: main.width
            height: main.height
            Rectangle {
                anchors.fill: parent
                readonly property bool rtl: frame.LayoutMirroring.enabled
                topLeftRadius: rtl ? (win.panelKind === "save" ? 0 : frame.radius) : (win.sidebarShown ? 0 : frame.radius)
                bottomLeftRadius: rtl ? (win.isPanel ? 0 : frame.radius) : (win.sidebarShown ? 0 : frame.radius)
                topRightRadius: rtl ? (win.sidebarShown ? 0 : frame.radius) : (win.panelKind === "save" ? 0 : frame.radius)
                bottomRightRadius: rtl ? (win.sidebarShown ? 0 : frame.radius) : (win.isPanel ? 0 : frame.radius)
                color: "#ffffff"
            }
        }

        Item {
            id: main
            anchors.left: win.sidebarShown ? sidebar.right : parent.left
            anchors.right: parent.right
            // A panel keeps a row over the folder for a save's name, and a
            // bar of buttons under it.
            y: win.panelKind === "save" ? Finder.panelName : 0
            height: parent.height - y - (win.isPanel ? Finder.panelBar : 0)
            layer.enabled: !win.full && !App.offscreen && width > 0 && height > 0
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: mainShape
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }

            Loader {
                id: pane
                visible: !win.panelCollapsed
                anchors.fill: parent
                anchors.bottomMargin: win.footer
                anchors.rightMargin: win.previewShown ? Finder.previewPane : 0
                // The scope bar's rows push the view down (its top stays
                // under the toolbar's glass otherwise).
                anchors.topMargin: (win.scopeBarShown ? scopeBar.height : 0) + win.tabStrip
                focus: true
                // Search results have no columns: the list instead, as in Finder.
                sourceComponent: win.searching && win.view === "column" ? listPane
                    : ({ icon: iconPane, column: columnPane, gallery: galleryPane })[win.view] ?? listPane
            }
            Component {
                id: galleryPane
                GalleryPane { finder: win; focus: true }
            }
            Component {
                id: columnPane
                ColumnPane { finder: win; focus: true; sidebarEdge: win.sidebarShown ? sidebar.width : 0 }
            }
            Component {
                id: listPane
                ListPane { finder: win; focus: true }
            }
            Component {
                id: iconPane
                IconPane { finder: win; focus: true }
            }

            PreviewPane {
                visible: win.previewShown
                anchors.right: parent.right
                y: win.tabStrip
                width: Finder.previewPane
                height: parent.height - y
                finder: win
            }

            TabBar {
                visible: win.tabBarShown
                y: Finder.tabTop
                width: parent.width
                finder: win
            }

            ScopeBar {
                id: scopeBar
                objectName: "finderScopeBar"
                visible: win.scopeBarShown
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.rightMargin: win.previewShown ? Finder.previewPane : 0
                y: Finder.scopeTop + win.tabStrip
                finder: win
            }

            Toolbar {
                id: toolbar
                anchors.left: parent.left
                anchors.leftMargin: win.isPanel ? 0 : (win.sidebarShown ? Finder.toolbarGap : Finder.lightsX + bareLights.width + 14)
                anchors.right: parent.right
                finder: win
            }

            // A tab dragged off another window's bar (TabBar.qml's carrier)
            // and let go over this one's toolbar or tab bar: a tab here,
            // after the others. One of this window's own stays where it was.
            DropArea {
                width: parent.width
                height: Finder.tabTop + win.tabStrip
                enabled: !win.isPanel
                keys: ["application/x-ambrosia-files-tab"]
                onEntered: (drag) => drag.accept(drag.source?.finder === win ? Qt.CopyAction : Qt.MoveAction)
                onDropped: (drop) => {
                    if (drop.source?.finder === win) {
                        drop.accept(Qt.CopyAction);
                        return;
                    }
                    const taken = win.addTab(drop.getDataAsString("application/x-ambrosia-files-tab"));
                    drop.accept(taken ? Qt.MoveAction : Qt.IgnoreAction);
                    if (taken)
                        win.requestActivate();
                }
            }

            Label {
                visible: folder.error !== ""
                anchors.centerIn: pane
                width: Math.max(0, pane.width - 48)
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: folder.error
                color: Theme.color.label.secondary
            }

            PathBar {
                visible: win.pathBarShown
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.rightMargin: win.previewShown ? Finder.previewPane : 0
                anchors.bottom: parent.bottom
                anchors.bottomMargin: win.statusBarShown ? Finder.statusBar : 0
                finder: win
            }
            StatusBar {
                visible: win.statusBarShown
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.rightMargin: win.previewShown ? Finder.previewPane : 0
                anchors.bottom: parent.bottom
                finder: win
            }
        }

        Loader {
            id: nameRow
            active: win.panelKind === "save"
            anchors.left: main.left
            anchors.right: main.right
            sourceComponent: Component {
                PanelName {
                    finder: win
                    Component.onCompleted: focusField()
                }
            }
        }
        Loader {
            active: win.isPanel
            anchors.left: main.left
            anchors.right: main.right
            y: parent.height - Finder.panelBar
            sourceComponent: Component { PanelBar { finder: win } }
        }
        ConvertCard {
            id: convertCard
            anchors.fill: parent
            z: 2
            finder: win
            onAccepted: (urls, format, longest, preserveMetadata) => win.run(FileOps.convertImages(urls, format, longest, preserveMetadata), { select: true })
        }
        GoToCard {
            id: goToCard
            anchors.fill: parent
            z: 2
            finder: win
        }
        ConnectToCard {
            id: connectToCard
            anchors.fill: parent
            z: 2
            finder: win
        }
        BulkRenameCard {
            id: bulkRenameCard
            anchors.fill: parent
            z: 2
            finder: win
        }
        TabOverview {
            id: tabOverview
            anchors.fill: parent
            z: 3
            finder: win
            onTabChosen: (idx) => {
                win.tabOverviewOpen = false;
                win.showTab(idx);
            }
            onTabClosed: (idx) => {
                win.closeTab(idx);
                if (win.tabOverviewOpen)
                    tabOverview.showTabs(win.tabsNow(), win.tabAt);
            }
            onNewTabRequested: {
                win.tabOverviewOpen = false;
                win.newTab();
            }
            onDismissed: {
                win.tabOverviewOpen = false;
                win.focusResults();
            }
        }
        ViewOptionsCard {
            id: viewOptionsCard
            anchors.fill: parent
            z: 2
            finder: win
        }
        CompressOptionsSheet {
            id: compressOptionsSheet
            anchors.fill: parent
            z: 2
            finder: win
        }
        CompressPasswordSheet {
            id: compressPasswordSheet
            anchors.fill: parent
            z: 2
        }
        Item {
            id: newFolderOverlay
            objectName: "newFolderOverlay"
            visible: false
            anchors.fill: parent
            z: 3
            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, Theme.dark ? 0.35 : 0.16)
                MouseArea { anchors.fill: parent }
            }
            Rectangle {
                anchors.centerIn: parent
                width: newFolderSheet.implicitWidth
                height: newFolderSheet.implicitHeight
                radius: 12
                clip: true
                border.width: 1
                border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
                NewFolderSheet {
                    id: newFolderSheet
                    objectName: "newFolderSheet"
                    anchors.fill: parent
                    dark: Theme.dark
                    onCancelled: newFolderOverlay.visible = false
                    onAccepted: (name) => {
                        const op = FileOps.newFolderNamed(win.url, name);
                        if (op < 0) {
                            newFolderSheet.errorText = qsTr("A folder named “%1” couldn’t be created.").arg(name);
                            return;
                        }
                        newFolderOverlay.visible = false;
                        win.run(op, { select: true, edit: false });
                    }
                }
            }
        }
        EncryptDiskSheet {
            id: encryptDiskSheet
            anchors.fill: parent
            z: 2
            finder: win
        }
        DecryptDiskSheet {
            id: decryptDiskSheet
            anchors.fill: parent
            z: 2
            finder: win
        }
        BurnDiscSheet {
            id: burnDiscSheet
            anchors.fill: parent
            window: win
        }
        ApplyPrivilegesSheet {
            id: applyPrivilegesSheet
            anchors.fill: parent
            window: win
        }
        UserGroupSheet {
            id: userGroupSheet
            anchors.fill: parent
            window: win
        }
        PanelAlert {
            id: panelAlert
            anchors.fill: parent
            z: 2
            finder: win
            onReplaced: win.panelAccepted([Qt.url(win.url.toString().replace(/\/+$/, "") + "/" + encodeURIComponent(name))], win.panelFilter)
        }
        // macOS Finder Save Smart Folder sheet (0 px when closed).
        Item {
            id: saveSearchSheet
            visible: win.saveSearchOpen
            anchors.fill: parent
            z: 4
            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.25)
                MouseArea {
                    anchors.fill: parent
                    onClicked: win.saveSearchOpen = false
                }
            }
            Rectangle {
                anchors.centerIn: parent
                width: 380
                height: 176
                radius: 14
                color: Finder.dark ? "#242222" : "#ffffff"
                border.width: 1
                border.color: Finder.dark ? "#464341" : "#d4d4d4"
                MouseArea { anchors.fill: parent }
                Column {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 12
                    Label {
                        text: win.editingSmartBaseUrl !== "" ? qsTr("Rename Smart Folder") : qsTr("Save Smart Folder")
                        font.pixelSize: 13
                        font.weight: 700
                        color: Theme.color.label.primary
                    }
                    Row {
                        width: parent.width
                        spacing: 10
                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("Save As:")
                            font.pixelSize: 12
                            color: Theme.color.label.secondary
                        }
                        Rectangle {
                            width: parent.width - 62
                            height: 26
                            radius: 6
                            color: Finder.dark ? "#1b1a19" : "#f5f5f5"
                            border.width: 1
                            border.color: saveSearchName.activeFocus ? Theme.accent.bg : (Finder.dark ? "#454342" : "#cccccc")
                                TextInput {
                                id: saveSearchName
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 8
                                verticalAlignment: TextInput.AlignVCenter
                                clip: true
                                Accessible.role: Accessible.EditableText
                                Accessible.name: qsTr("Save Smart Folder Name")
                                font.family: Theme.uiFont
                                font.pixelSize: 12
                                color: Theme.color.label.primary
                                selectionColor: Theme.textHighlight
                                selectedTextColor: Theme.color.label.primary
                                selectByMouse: true
                                renderType: Text.NativeRendering
                                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } win.commitSaveSearch(); }
                                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } win.commitSaveSearch(); }
                                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } win.saveSearchOpen = false; }
                                Keys.onPressed: (event) => {
                                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                                        win.saveSearchOpen = false;
                                        event.accepted = true;
                                    }
                                }
                            }
                        }
                    }
                    SaveSearchAccessory {
                        id: saveSearchAcc
                        dark: Finder.dark
                    }
                    Row {
                        anchors.right: parent.right
                        spacing: 8
                        PushButton {
                            text: qsTr("Cancel")
                            onClicked: win.saveSearchOpen = false
                        }
                        PushButton {
                            text: qsTr("Save")
                            primary: true
                            enabled: saveSearchName.text.trim() !== ""
                            onClicked: win.commitSaveSearch()
                        }
                    }
                }
            }
        }

        // Resizing by the edges and corners.
        Repeater {
            model: [
                { edges: Qt.LeftEdge, x: 0, y: 8, w: 5, h: -16, shape: Qt.SizeHorCursor },
                { edges: Qt.RightEdge, x: -5, y: 8, w: 5, h: -16, shape: Qt.SizeHorCursor },
                { edges: Qt.TopEdge, x: 8, y: 0, w: -16, h: 5, shape: Qt.SizeVerCursor },
                { edges: Qt.BottomEdge, x: 8, y: -5, w: -16, h: 5, shape: Qt.SizeVerCursor },
                { edges: Qt.TopEdge | Qt.LeftEdge, x: 0, y: 0, w: 10, h: 10, shape: Qt.SizeFDiagCursor },
                { edges: Qt.TopEdge | Qt.RightEdge, x: -10, y: 0, w: 10, h: 10, shape: Qt.SizeBDiagCursor },
                { edges: Qt.BottomEdge | Qt.LeftEdge, x: 0, y: -10, w: 10, h: 10, shape: Qt.SizeBDiagCursor },
                { edges: Qt.BottomEdge | Qt.RightEdge, x: -10, y: -10, w: 10, h: 10, shape: Qt.SizeFDiagCursor },
            ]
            Item {
                required property var modelData
                x: modelData.x < 0 ? frame.width + modelData.x : modelData.x
                y: modelData.y < 0 ? frame.height + modelData.y : modelData.y
                width: modelData.w < 0 ? frame.width + modelData.w : modelData.w
                height: modelData.h < 0 ? frame.height + modelData.h : modelData.h
                HoverHandler { cursorShape: parent.modelData.shape }
                DragHandler {
                    target: null
                    onActiveChanged: if (active) win.startSystemResize(parent.modelData.edges)
                }
            }
        }
    }

    // Keyboard, Finder's keys (Ctrl stands for Command, as everywhere in
    // Ambrosia).
    property string typed: ""
    Timer { id: typeReset; interval: 1000; onTriggered: win.typed = "" }

    // On the frame, the focused pane's keys come here unless it took them.
    function keyPressed(event) {
        if (renaming)
            return; // the name field's keys
        // Command is Ctrl (what the Mac-first keyboard gives apps), or
        // Super itself.
        const ctrl = event.modifiers & (Qt.ControlModifier | Qt.MetaModifier);
        const shift = event.modifiers & Qt.ShiftModifier;
        const alt = event.modifiers & Qt.AltModifier;
        // Type-select: typing a name's start selects it, letters that are
        // shortcuts with Command included (Space stays Quick Look's).
        if (!ctrl && event.text.length === 1 && event.text > " " && event.text !== "\x7f") {
            win.typed += event.text;
            typeReset.restart();
            const row = folder.match(win.typed, 0);
            if (row >= 0)
                win.select(row, false, false);
            event.accepted = true;
            return;
        }
        const columns = win.view === "icon" ? Math.max(1, Math.floor((main.width - Finder.iconLeft) / win.iconCell)) : 1;
        switch (event.key) {
        case Qt.Key_Down:
            if (ctrl) win.openSelection();
            else if (folder.count > 0) win.select(alt ? folder.count - 1 : (win.current < 0 ? 0 : Math.min(folder.count - 1, win.current + columns)), shift, false);
            break;
        case Qt.Key_Up:
            if (ctrl) win.act("up", win.up);
            else if (folder.count > 0) win.select(alt ? 0 : (win.current < 0 ? folder.count - 1 : Math.max(0, win.current - columns)), shift, false);
            break;
        case Qt.Key_Home:
            if (folder.count > 0) win.select(0, shift, false);
            break;
        case Qt.Key_End:
            if (folder.count > 0) win.select(folder.count - 1, shift, false);
            break;
        case Qt.Key_Right:
            if (win.view === "column") win.columnInto();
            else if ((win.view === "icon" || win.view === "gallery") && folder.count > 0) win.select(win.current < 0 ? 0 : Math.min(folder.count - 1, win.current + 1), shift, false);
            else if (win.current >= 0) folder.setExpanded(win.current, true, event.modifiers & Qt.AltModifier);
            break;
        case Qt.Key_Left:
            if (win.view === "column") win.columnOut();
            else if ((win.view === "icon" || win.view === "gallery") && folder.count > 0) win.select(win.current < 0 ? folder.count - 1 : Math.max(0, win.current - 1), shift, false);
            else if (win.current >= 0 && folder.isExpanded(win.current)) folder.setExpanded(win.current, false, event.modifiers & Qt.AltModifier);
            else if (folder.parentRow(win.current) >= 0) win.select(folder.parentRow(win.current), false, false);
            break;
        case Qt.Key_BracketLeft:
            if (ctrl) win.act("back", win.back);
            break;
        case Qt.Key_BracketRight:
            if (ctrl) win.act("forward", win.forward);
            break;
        case Qt.Key_0:
            if ((event.modifiers & Qt.ControlModifier) && (event.modifiers & Qt.MetaModifier) && !win.searching)
                win.act("useGroups", win.toggleGroups);
            break;
        case Qt.Key_1:
            if (ctrl) win.act("icons", () => win.view = "icon");
            break;
        case Qt.Key_2:
            if (ctrl) win.act("list", () => win.view = "list");
            break;
        case Qt.Key_3:
            if (ctrl) win.act("columns", () => win.view = "column");
            break;
        case Qt.Key_4:
            if (ctrl) win.act("gallery", () => win.view = "gallery");
            break;
        case Qt.Key_P:
            if (ctrl && shift) win.act("preview", win.togglePreview);
            else if (ctrl && alt) win.act("pathBar", () => Prefs.pathBar = !Prefs.pathBar);
            break;
        case Qt.Key_S:
            // ⌃⌘S on a Mac's keys: Control and Command are both held.
            if ((event.modifiers & Qt.ControlModifier) && (event.modifiers & Qt.MetaModifier) && !win.isPanel)
                win.act("sidebar", () => Prefs.sidebar = !Prefs.sidebar);
            break;
        case Qt.Key_Slash:
            if (ctrl && !shift && !alt && !win.isPanel) win.act("statusBar", () => Prefs.statusBar = !Prefs.statusBar);
            break;
        case Qt.Key_O:
            if (ctrl && shift) win.act("documents", () => win.goPlace("documents"));
            else if (ctrl) win.act("open", win.openSelection);
            break;
        case Qt.Key_F:
            if (ctrl && shift) win.act("recents", () => win.goPlace("recents"));
            else if (ctrl) win.act("find", win.openSearch);
            break;
        case Qt.Key_D:
            if (ctrl && shift) win.act("desktop", () => win.goPlace("desktop"));
            else if (ctrl) win.act("duplicate", win.duplicate);
            break;
        case Qt.Key_L:
            if (ctrl && alt) win.act("downloads", () => win.goPlace("downloads"));
            else if (ctrl && !shift && !alt && win.hasSelection && win.local && win.localItems) win.act("alias", win.makeAlias);
            break;
        case Qt.Key_H:
            if (ctrl && shift) win.act("home", () => win.goPlace("home"));
            break;
        case Qt.Key_G:
            if (ctrl && shift) win.act("goToFolder", () => win.openGoTo());
            break;
        case Qt.Key_K:
            if (ctrl && shift && !alt) win.act("network", () => win.goPlace("network"));
            else if (ctrl && !shift && !alt) win.act("connectToServer", () => win.openConnect());
            break;
        case Qt.Key_J:
            if (ctrl && !shift && !alt && !win.isPanel) win.act("viewOptions", win.toggleViewOptions);
            break;
        case Qt.Key_C:
            if (ctrl && shift) win.act("computer", () => win.goPlace("computer"));
            else if (ctrl && alt) win.act("copyPathnames", win.copyPathnames);
            else if (ctrl) win.act("copy", win.copySelection);
            break;
        case Qt.Key_V:
            if (ctrl && alt) win.act("moveHere", () => win.paste(true));
            else if (ctrl) win.act("paste", () => win.paste(false));
            break;
        case Qt.Key_Z:
            if (ctrl && shift) win.act("redo", FileOps.redo);
            else if (ctrl) win.act("undo", FileOps.undo);
            break;
        case Qt.Key_N:
            if ((event.modifiers & Qt.ControlModifier) && (event.modifiers & Qt.MetaModifier))
                win.act("newFolderWithSelection", win.newFolderWithSelection);
            else if (ctrl && alt && !win.isPanel) win.act("newSmartFolder", win.newSmartFolder);
            else if (ctrl && shift) win.act("newFolder", win.newFolder);
            else if (ctrl && !win.isPanel) win.act("new", () => App.openWindow(Prefs.newWindowUrl));
            break;
        case Qt.Key_Comma:
            if (ctrl && !win.isPanel) win.act("settings", () => Preferences.show("Files", "SettingsWindow"));
            else return;
            break;
        case Qt.Key_R:
            if (ctrl && !shift && !alt && win.selectedOriginal.toString() !== "")
                win.act("showOriginal", win.showOriginal);
            else return;
            break;
        case Qt.Key_Backspace:
            if (ctrl && shift) win.act("emptyTrash", FileOps.emptyTrash);
            else if (ctrl && alt) win.act("deleteImmediately", win.deleteImmediatelySelection);
            else if (ctrl) win.act("trash", win.trashSelection);
            else return;
            break;
        case Qt.Key_Return:
        case Qt.Key_Enter:
            if (ctrl) win.act("open", win.openSelection);
            else if (win.isPanel) win.act("choose", win.panelChoose);
            else win.act("rename", win.renameSelection);
            break;
        case Qt.Key_W:
            if (ctrl && shift) win.act("closeWindow", win.close);
            else if (ctrl) win.act("close", () => win.closeTab(win.tabAt));
            break;
        case Qt.Key_T:
            if ((event.modifiers & Qt.ControlModifier) && (event.modifiers & Qt.MetaModifier) && !win.isPanel)
                win.act("addToSidebar", win.addToSidebar);
            else if (ctrl && shift && !win.isPanel) win.act("tabBar", () => win.tabBarAlways = !win.tabBarAlways);
            else if (ctrl) win.act("newTab", () => win.newTab());
            break;
        case Qt.Key_Backslash:
        case Qt.Key_Bar:
            if (ctrl && shift && !win.isPanel) win.act("tabOverview", win.toggleTabOverview);
            else return;
            break;
        // ⌃Tab and ⇧⌃Tab, and ⇧⌘] and ⇧⌘[ (which arrive as Ctrl+Page Down
        // and Up): the tab after, the tab before.
        case Qt.Key_Tab:
            if (ctrl) win.act("nextTab", () => win.stepTab(1));
            else return;
            break;
        case Qt.Key_Backtab:
            if (ctrl) win.act("previousTab", () => win.stepTab(-1));
            else return;
            break;
        case Qt.Key_PageDown:
            if (ctrl) win.act("nextTab", () => win.stepTab(1));
            else return;
            break;
        case Qt.Key_PageUp:
            if (ctrl) win.act("previousTab", () => win.stepTab(-1));
            else return;
            break;
        case Qt.Key_Space:
            if (ctrl) return;
            win.act("look", win.toggleLook);
            break;
        case Qt.Key_Y:
            if (ctrl) win.act("look", win.toggleLook);
            else return;
            break;
        case Qt.Key_I:
            if (ctrl && shift && !alt) win.act("icloud", () => win.goPlace("icloud"));
            else if (ctrl && !shift && !alt) win.act("info", win.getInfo);
            else return;
            break;
        case Qt.Key_M:
            if (ctrl && !shift && !alt) win.act("minimize", win.showMinimized);
            else return;
            break;
        case Qt.Key_A:
            if (ctrl && shift) win.act("applications", () => win.goPlace("applications"));
            else if (ctrl && alt) win.act("deselectAll", win.clearSelection);
            else if (ctrl) win.act("all", win.selectAll);
            break;
        case Qt.Key_Period:
        case Qt.Key_Greater:
            if (ctrl && shift) win.act("hidden", () => folder.showHidden = !folder.showHidden);
            else if (ctrl && !shift && !alt && event.key === Qt.Key_Period) {
                if (win.lookOpen) win.closeLook();
                else if (win.searchOpen && (!win.hasSelection || win.view === "gallery")) win.closeSearch();
                else if (win.isPanel) win.close();
                else if (win.view !== "gallery") win.clearSelection();
            } else return;
            break;
        case Qt.Key_Escape:
            if (win.springOrigin || win.springTarget !== "" || win.dragging) {
                win.dragging = false;
                dragItem.Drag.active = false;
                win.springEnd();
            } else if (newFolderOverlay.visible) newFolderOverlay.visible = false;
            else if (win.lookOpen) win.closeLook();
            else if (win.searchOpen && (!win.hasSelection || win.view === "gallery")) win.closeSearch();
            else if (win.isPanel) win.close(); // Cancel
            else if (win.view !== "gallery") win.clearSelection();
            break;
        default:
            return;
        }
        event.accepted = true;
    }
}
