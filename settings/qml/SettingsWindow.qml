import QtQuick
import QtQuick.Window
import Ambrosia
import Settings

// System Settings' window: the floating sidebar, the toolbar and the pane
// shown, on a frameless window that draws its own corners (KWin draws the
// shadow; App.decorate asks for it). As wide as System Settings, it only
// grows taller.
Window {
    id: win

    // The page shown (a pane, or a page inside one, as General › About),
    // and the sidebar's pane it belongs to.
    property string current: ""
    readonly property var page: Panes.find(current)
    readonly property string sidebarPane: Panes.parentOf[current] ?? current
    // A place in the page asked for after a "?", as System Settings' URLs
    // have (sound?input opens Sound on its Input side).
    property string anchor: ""

    // Back and forward, through the pages shown.
    property var history: []
    property int historyIndex: -1
    readonly property bool canGoBack: historyIndex > 0
    readonly property bool canGoForward: historyIndex < history.length - 1

    // A window keeps its active look while one of its menus is open, as on
    // a Mac (Files' FinderWindow does the same); --active draws it active
    // for grabs.
    property int menusOpen: 0
    // Something of Ambrosia's own is open over the screen (the app menu,
    // the control center): its menu bar says so through the menu named for
    // the app (MenuBar.qml). Yes or no, not a count: a missed word from
    // the bar must not leave the window lit for good.
    property bool shellOpen: false
    readonly property bool looksActive: active || menusOpen > 0 || shellOpen || App.active
    // Under a sheet, as on a Mac, the page and toolbar are dimmed and the
    // sidebar faded, none of them taking clicks (tap handlers under a sheet's
    // dim would still fire); close is grayed, minimize and zoom still work.
    // The sheets open, the last on top: only it takes keys and clicks.
    property var sheets: []
    readonly property bool underSheet: sheets.length > 0
    readonly property var topSheet: underSheet ? sheets[sheets.length - 1] : null
    onActiveChanged: if (active) menusOpen = 0

    width: Look.windowWidth
    height: Look.windowHeight
    minimumWidth: Look.windowWidth
    maximumWidth: Look.windowWidth
    minimumHeight: Look.minHeight
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    // It opens where it was last, as large (../kit/placing.h).
    property string frameName: "main"
    title: page ? (page.page === "service" ? Network.connected.concat(Network.others).find(s => s.id === anchor)?.name ?? page.name
        : page.page === "privacyapps" ? ({ camera: qsTr("Camera"), microphone: qsTr("Microphone"), screen: qsTr("Screen & System Audio Recording") })[anchor] ?? page.name
        : page.page === "accessibilityoptions" ? ({ zoom: qsTr("Zoom"), display: qsTr("Display"), motion: qsTr("Motion"), audio: qsTr("Audio"), keyboard: qsTr("Keyboard"), pointer: qsTr("Pointer Control") })[anchor] ?? page.name
        : page.name) : "System Settings"

    readonly property Appearance appearance: Appearance {}
    MenuBar { settings: win }

    // Shows a page: ours in the window, or the KDE module standing in for a
    // pane we haven't built, in its own window (the window stays as it is).
    function paneOf(id) {
        return Panes.find(id.split("?")[0]);
    }
    function choose(asked) {
        const [id, anchor] = asked.split("?");
        const pane = Panes.find(id);
        if (!pane || !Panes.available(pane))
            return;
        if (pane.page === undefined) {
            App.openModule(pane.module);
            return;
        }
        win.anchor = "";
        win.anchor = anchor ?? "";
        if (id === current)
            return;
        history = history.slice(0, historyIndex + 1).concat([asked]);
        historyIndex = history.length - 1;
        current = id;
    }
    // History keeps the anchor: a service's page is the service's.
    function visit(asked) {
        const [id, anchor] = asked.split("?");
        win.anchor = anchor ?? "";
        current = id;
    }
    function back() {
        if (canGoBack)
            visit(history[--historyIndex]);
    }
    function forward() {
        if (canGoForward)
            visit(history[++historyIndex]);
    }
    function goParent() {
        const parentId = Panes.parentOf[current];
        if (parentId)
            choose(parentId);
    }
    function stepPane(delta) {
        const list = [];
        for (const group of Panes.groups) {
            for (const p of group) {
                if (p.page !== undefined && Panes.available(p))
                    list.push(p.id);
            }
        }
        if (list.length === 0) return;
        const cur = list.indexOf(sidebarPane);
        const next = cur < 0 ? 0 : (cur + delta + list.length) % list.length;
        choose(list[next]);
    }
    function findPane() {
        sidebar.search.focusField();
    }
    // The last action's name and time: a key that is also a menu item's
    // shortcut is handed to one of the two in turn, the window's own marked
    // ambiguous; either way it runs, once.
    property var lastAct: ({ name: "", at: 0 })
    function act(name, run) {
        const now = Date.now();
        if (lastAct.name === name && now - lastAct.at < 150)
            return;
        lastAct = { name: name, at: now };
        run();
    }

    // Asked for a pane we haven't built (the shell's Network Settings…),
    // Settings opens only its KDE module; otherwise the window, on that
    // pane or on General.
    Component.onCompleted: {
        const first = paneOf(App.pane);
        if (first && first.page === undefined && Panes.available(first)) {
            choose(App.pane);
            Qt.callLater(Qt.quit);
            return;
        }
        choose(first ? App.pane : "general");
        visible = true;
    }
    onVisibleChanged: if (visible) App.decorate(win, Look.windowRadius)

    Connections {
        target: App
        function onShowRequested(pane) {
            const asked = paneOf(pane);
            if (asked)
                win.choose(pane);
            if (!asked || asked.page !== undefined)
                App.activate(win);
        }
    }

    Shortcut { sequences: ["Ctrl+[", "Meta+["]; enabled: !win.underSheet; onActivated: win.act("back", win.back); onActivatedAmbiguously: win.act("back", win.back) }
    Shortcut { sequences: ["Ctrl+]", "Meta+]"]; enabled: !win.underSheet; onActivated: win.act("forward", win.forward); onActivatedAmbiguously: win.act("forward", win.forward) }
    Shortcut { sequences: ["Ctrl+Up", "Meta+Up"]; enabled: !win.underSheet; onActivated: win.act("parent", win.goParent); onActivatedAmbiguously: win.act("parent", win.goParent) }
    Shortcut { sequences: ["Ctrl+Alt+Up", "Meta+Alt+Up"]; enabled: !win.underSheet; onActivated: win.act("prevPane", () => win.stepPane(-1)); onActivatedAmbiguously: win.act("prevPane", () => win.stepPane(-1)) }
    Shortcut { sequences: ["Ctrl+Alt+Down", "Meta+Alt+Down"]; enabled: !win.underSheet; onActivated: win.act("nextPane", () => win.stepPane(1)); onActivatedAmbiguously: win.act("nextPane", () => win.stepPane(1)) }
    Shortcut { sequences: ["Ctrl+F", "Meta+F", "Ctrl+L", "Meta+L"]; enabled: !win.underSheet; onActivated: win.act("find", win.findPane); onActivatedAmbiguously: win.act("find", win.findPane) }
    Shortcut { sequences: ["Ctrl+W", "Meta+W"]; enabled: !win.underSheet; onActivated: win.act("close", win.close); onActivatedAmbiguously: win.act("close", win.close) }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.act("minimize", win.showMinimized); onActivatedAmbiguously: win.act("minimize", win.showMinimized) }
    Shortcut { sequences: ["Ctrl+Q", "Meta+Q"]; onActivated: win.act("quit", Qt.quit); onActivatedAmbiguously: win.act("quit", Qt.quit) }

    Rectangle {
        id: frame
        anchors.fill: parent
        radius: Look.windowRadius
        // Under the sidebar's glass the window is open to the desktop.
        color: sidebar.glassy ? "transparent" : Look.window

        Backing {
            visible: sidebar.glassy
            anchors.fill: parent
            color: Look.window
            radius: Look.windowRadius
            hole: Qt.rect(sidebar.x, sidebar.y, sidebar.width, sidebar.height)
            holeRadius: Look.sidebarRadius
            flushLeft: sidebar.flush
        }

        // The window moves by its toolbar's empty space and the sidebar's.
        // Off under a sheet: they'd take its clicks too (and its focus).
        DragHandler {
            target: null
            enabled: !win.underSheet
            onActiveChanged: if (active) win.startSystemMove()
        }
        TapHandler {
            // A click on empty space leaves the search field.
            enabled: !win.underSheet
            onTapped: frame.forceActiveFocus()
        }
        TapHandler {
            enabled: !win.underSheet
            acceptedButtons: Qt.BackButton
            onTapped: win.back()
        }
        TapHandler {
            enabled: !win.underSheet
            acceptedButtons: Qt.ForwardButton
            onTapped: win.forward()
        }

        Loader {
            id: content
            x: Look.contentX
            y: Look.toolbar
            width: parent.width - x
            height: parent.height - y
            focus: true
            enabled: !win.underSheet
            sourceComponent: ({ appleaccount: appleAccountPage, general: generalPage, about: aboutPage, wifi: wifiPage, bluetooth: bluetoothPage, appearance: appearancePage, wallpaper: wallpaperPage, dock: dockPage, menubar: menuBarPage, notifications: notificationsPage, focus: focusPage, softwareupdate: softwareUpdatePage, storage: storagePage, datetime: dateTimePage, language: languagePage, loginitems: loginItemsPage, sharing: sharingPage, network: networkPage, service: servicePage, vpn: vpnPage, displays: displaysPage, sound: soundPage, battery: batteryPage, lockscreen: lockScreenPage, password: passwordPage, users: usersPage, privacy: privacyPage, privacyapps: privacyAppsPage, keyboard: keyboardPage, mouse: mousePage, trackpad: trackpadPage, printers: printersPage, accessibility: accessibilityPage, accessibilityoptions: accessibilityOptionsPage, spotlight: spotlightPage, controls: controlsPage })[win.page?.page ?? ""] ?? null
            onLoaded: Qt.callLater(App.shown, win)
        }
        Component { id: appleAccountPage; AppleAccountPage { settings: win } }
        Component { id: generalPage; GeneralPage { settings: win } }
        Component { id: aboutPage; AboutPage { settings: win } }
        Component { id: soundPage; SoundPage { settings: win } }
        Component { id: wifiPage; WiFiPage { settings: win } }
        Component { id: bluetoothPage; BluetoothPage { settings: win } }
        Component { id: appearancePage; AppearancePage { settings: win } }
        Component { id: wallpaperPage; WallpaperPage { settings: win } }
        Component { id: dockPage; DockPage { settings: win } }
        Component { id: menuBarPage; MenuBarPage { settings: win } }
        Component { id: notificationsPage; NotificationsPage { settings: win } }
        Component { id: focusPage; FocusPage { settings: win } }
        Component { id: softwareUpdatePage; SoftwareUpdatePage { settings: win } }
        Component { id: storagePage; StoragePage { settings: win } }
        Component { id: dateTimePage; DateTimePage { settings: win } }
        Component { id: languagePage; LanguagePage { settings: win } }
        Component { id: loginItemsPage; LoginItemsPage { settings: win } }
        Component { id: sharingPage; SharingPage { settings: win } }
        Component { id: networkPage; NetworkPage { settings: win } }
        Component { id: servicePage; ServicePage { settings: win } }
        Component { id: vpnPage; VpnPage { settings: win } }
        Component { id: displaysPage; DisplaysPage { settings: win } }
        Component { id: batteryPage; BatteryPage { settings: win } }
        Component { id: lockScreenPage; LockScreenPage { settings: win } }
        Component { id: passwordPage; PasswordPage { settings: win } }
        Component { id: usersPage; UsersPage { settings: win } }
        Component { id: privacyPage; PrivacyPage { settings: win } }
        Component { id: privacyAppsPage; PrivacyAppsPage { settings: win } }
        Component { id: keyboardPage; KeyboardPage { settings: win } }
        Component { id: mousePage; MousePage { settings: win } }
        Component { id: trackpadPage; TrackpadPage { settings: win } }
        Component { id: printersPage; PrintersPage { settings: win } }
        Component { id: accessibilityPage; AccessibilityPage { settings: win } }
        Component { id: accessibilityOptionsPage; AccessibilityOptionsPage { settings: win } }
        Component { id: spotlightPage; SpotlightPage { settings: win } }
        Component { id: controlsPage; ControlsPage { settings: win } }

        Toolbar {
            width: parent.width
            enabled: !win.underSheet
            settings: win
            showsTitle: content.item?.showsTitle ?? true
        }

        Sidebar {
            id: sidebar
            x: Look.sidebarInset
            y: Look.sidebarInset
            width: Look.sidebarWidth
            height: parent.height - 2 * Look.sidebarInset
            settings: win
        }

        // Resizing by the top and bottom edges: the window keeps its width.
        Repeater {
            model: [
                { edges: Qt.TopEdge, y: 0 },
                { edges: Qt.BottomEdge, y: -5 },
            ]
            Item {
                required property var modelData
                x: 24
                y: modelData.y < 0 ? frame.height + modelData.y : modelData.y
                width: frame.width - 48
                height: 5
                HoverHandler { cursorShape: Qt.SizeVerCursor }
                DragHandler {
                    target: null
                    onActiveChanged: if (active) win.startSystemResize(parent.modelData.edges)
                }
            }
        }
    }
}
