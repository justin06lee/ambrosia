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
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    // Something of Ambrosia's own is open over the screen (the app menu,
    // the control center): its menu bar says so through the menu named for
    // the app (MenuBar.qml). Yes or no, not a count: a missed word from
    // the bar must not leave the window lit for good.
    property bool shellOpen: false
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || shellOpen || App.active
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
        : page.page === "privacyapps" ? ({
            calendars: qsTr("Calendars"), contacts: qsTr("Contacts"), files: qsTr("Files & Folders"),
            fulldisk: qsTr("Full Disk Access"), home: qsTr("Home"), media: qsTr("Media & Music"),
            passkeys: qsTr("Passkeys Access for Web Browsers"), photos: qsTr("Photos"),
            camera: qsTr("Camera"), microphone: qsTr("Microphone"), screen: qsTr("Screen & System Audio Recording")
        })[anchor] ?? page.name
        : page.page === "accessibilityoptions" ? ({ zoom: qsTr("Zoom"), display: qsTr("Display"), motion: qsTr("Motion"), audio: qsTr("Audio"), keyboard: qsTr("Keyboard"), pointer: qsTr("Pointer Control") })[anchor] ?? page.name
        : page.name) : "System Settings"

    readonly property Appearance appearance: Appearance {}
    MenuBar { settings: win }

    property string saveErrorText: ""
    function reportSaveError(msg) {
        saveErrorText = String(msg || qsTr("Couldn’t save settings."));
        settingsSaveErrorTimer.restart();
    }
    Timer {
        id: settingsSaveErrorTimer
        interval: 8000
        onTriggered: win.saveErrorText = ""
    }
    Connections {
        target: Preferences
        function onSaveError(message) { win.reportSaveError(message); }
    }
    Connections {
        target: Keyboard
        function onSaveError(message) { win.reportSaveError(message); }
    }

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
        const nextAnchor = anchor ?? "";
        if (id === current && nextAnchor === win.anchor)
            return;
        win.anchor = nextAnchor;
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
    function helpFor(topic) {
        const key = topic || (current === "accessibility-options" && anchor ? "accessibility:" + anchor
            : current === "privacy-apps" && anchor ? "privacy:" + anchor
            : current);
        const entries = {
            wifi: { title: qsTr("Wi‑Fi Help"), summary: qsTr("Connect to wireless networks, inspect IP/DNS details, or join hidden networks."), tips: [qsTr("Click Details… beside a connected network to edit DNS, proxy, or manual IP settings."), qsTr("Toggle Wi‑Fi from Control Center or the Menu Bar for quick access.")] },
            bluetooth: { title: qsTr("Bluetooth Help"), summary: qsTr("Pair headphones, keyboards, mice, and other nearby Bluetooth accessories."), tips: [qsTr("Put your accessory in pairing mode to see it under Nearby Devices."), qsTr("Click the info button (ⓘ) beside a paired device to forget or manage it.")] },
            network: { title: qsTr("Network Help"), summary: qsTr("View Ethernet, Wi‑Fi, and VPN connections and manage network locations."), tips: [qsTr("Select any network service to inspect its IP address, router, DNS servers, and proxies."), qsTr("Enable Firewall to block unwanted incoming network connections.")] },
            "network-service": { title: qsTr("Network Service Help"), summary: qsTr("Configure TCP/IP, DNS, and HTTP/SOCKS proxy settings for this interface."), tips: [qsTr("Use DHCP for automatic addresses or switch to Manual to specify a static IP.")] },
            "network-vpn": { title: qsTr("VPN Help"), summary: qsTr("Connect and manage WireGuard and OpenVPN tunnels."), tips: [qsTr("Import an existing VPN configuration file using the Add VPN menu.")] },
            battery: { title: Power.hasBattery ? qsTr("Battery Help") : qsTr("Energy Help"), summary: qsTr("Balance performance and energy use with power profiles and display sleep timers."), tips: [qsTr("Low Power Mode reduces background energy use and dims performance scaling."), qsTr("Use Lock Screen settings to configure when the display turns off while idle.")] },
            general: { title: qsTr("General Help"), summary: qsTr("Access computer info, software updates, storage, date & time, language, login items, and sharing."), tips: [qsTr("Press ⌘F to jump directly to any setting by keyword."), qsTr("Use ⌘[ and ⌘] to move back and forward through visited panes.")] },
            about: { title: qsTr("About Help"), summary: qsTr("Inspect hardware specs, display resolution, storage capacity, and OS version."), tips: [qsTr("Rename your computer here to update how it appears on the local network.")] },
            softwareupdate: { title: qsTr("Software Update Help"), summary: qsTr("Check for and install Ambrosia system and package updates."), tips: [qsTr("Enable automatic updates to keep security patches current.")] },
            storage: { title: qsTr("Storage Help"), summary: qsTr("See how disk space is divided across Applications, Documents, Photos, and System Data."), tips: [qsTr("Open Files from any category to inspect or remove large files.")] },
            datetime: { title: qsTr("Date & Time Help"), summary: qsTr("Synchronize system time automatically over NTP and choose your time zone."), tips: [qsTr("Turn on 24-hour time to update the menu bar clock, lock screen, and Calendar.")] },
            language: { title: qsTr("Language & Region Help"), summary: qsTr("Choose preferred languages, temperature units, measurement system, and first day of week."), tips: [qsTr("Temperature and measurement preferences also apply to Spotlight conversions and Notification Center.")] },
            loginitems: { title: qsTr("Login Items & Extensions Help"), summary: qsTr("Control which apps open automatically when you log in."), tips: [qsTr("Use + and − to add or remove autostart applications.")] },
            sharing: { title: qsTr("Sharing Help"), summary: qsTr("Configure local hostname, AirDrop visibility, SSH remote login, and file or screen sharing."), tips: [qsTr("AirDrop can also be switched quickly from Control Center.")] },
            accessibility: { title: qsTr("Accessibility Help"), summary: qsTr("Customize Vision, Hearing, and Motor features including Zoom, Contrast, Motion, and Pointer Control."), tips: [qsTr("Spotlight Quick Keys ic (Invert Colors), cf (Color Filters), and rm (Reduce Motion) toggle common options instantly.")] },
            "accessibility:zoom": { title: qsTr("Zoom Help"), summary: qsTr("Magnify the whole screen or a lens around the pointer with keyboard shortcuts or scroll gestures."), tips: [qsTr("Use ⌥⌘8 to toggle Zoom, ⌥⌘= to zoom in, and ⌥⌘- to zoom out.")] },
            "accessibility:display": { title: qsTr("Display Accessibility Help"), summary: qsTr("Improve readability with Invert Colors, Increase Contrast, Reduce Transparency, Show Borders, and Color Filters."), tips: [qsTr("Differentiate Without Color shows persistent symbols on switches and window controls.")] },
            "accessibility:motion": { title: qsTr("Motion Help"), summary: qsTr("Reduce animations across windows, Spaces, and transitions."), tips: [qsTr("Turn on Reduce Motion to disable spring and zoom transitions globally.")] },
            "accessibility:audio": { title: qsTr("Audio Accessibility Help"), summary: qsTr("Flash the screen when an alert sound occurs or combine stereo channels into mono."), tips: [qsTr("Mono Audio routes both left and right channels equally to every speaker or earbud.")] },
            "accessibility:keyboard": { title: qsTr("Keyboard Accessibility Help"), summary: qsTr("Enable Sticky Keys, Slow Keys, or Full Keyboard Navigation."), tips: [qsTr("Sticky Keys lets you press modifier keys sequentially instead of holding them together.")] },
            "accessibility:pointer": { title: qsTr("Pointer Control Help"), summary: qsTr("Adjust double-click interval, spring-loading delay, and Mouse Keys."), tips: [qsTr("Double-click speed updates Qt and KDE applications immediately.")] },
            appearance: { title: qsTr("Appearance Help"), summary: qsTr("Switch between Light, Dark, and Auto appearance, accent color, highlight color, and Liquid Glass tint."), tips: [qsTr("Auto follows sunrise and sunset automatically."), qsTr("Highlight color updates text selection across every native Ambrosia app.")] },
            dock: { title: qsTr("Desktop & Dock Help"), summary: qsTr("Customize Dock size, magnification, screen position, auto-hide, minimized window placement, and hot corners."), tips: [qsTr("Right-click the Dock divider for quick toggles including Position, Hiding, and Minimize into App Icon.")] },
            displays: { title: qsTr("Displays Help"), summary: qsTr("Adjust resolution scaling, refresh rate, display arrangement, and Night Shift warmth."), tips: [qsTr("Drag displays in Arrangement to match their physical desk layout.")] },
            menubar: { title: qsTr("Menu Bar Help"), summary: qsTr("Choose which status items appear in the menu bar, clock options, and auto-hide behavior."), tips: [qsTr("Hold ⌘ and drag status icons directly in the menu bar to reorder them.")] },
            spotlight: { title: qsTr("Spotlight Help"), summary: qsTr("Control which categories appear in Spotlight (⌘Space), Quick Keys, and search history."), tips: [qsTr("Type unit conversions, math, colors, ports, or 2-letter Quick Keys (dm, nn, nm, lk, sc) directly in Spotlight.")] },
            wallpaper: { title: qsTr("Wallpaper Help"), summary: qsTr("Pick a built-in wallpaper, solid color, or custom image and choose how it fills the screen."), tips: [qsTr("Show large clock controls whether the giant clock appears on the Lock Screen.")] },
            notifications: { title: qsTr("Notifications Help"), summary: qsTr("Control notification previews, summaries, lock-screen visibility, and per-app alert toggles."), tips: [qsTr("Middle-click or swipe right on any banner to dismiss it; right-click to silence its app.")] },
            sound: { title: qsTr("Sound Help"), summary: qsTr("Pick alert sounds, adjust output and input volume, and select active audio devices."), tips: [qsTr("Hold ⌥ while clicking Sound in the menu bar to switch input and output devices.")] },
            focus: { title: qsTr("Focus Help"), summary: qsTr("Pause notification banners with Do Not Disturb or timed Focus sessions."), tips: [qsTr("Urgent notifications still break through Do Not Disturb so critical alerts are never missed.")] },
            lockscreen: { title: qsTr("Lock Screen Help"), summary: qsTr("Set display idle timeout, password lock delay, custom lock message, and login window controls."), tips: [qsTr("Press ⌃⌘Q at any time to lock the screen immediately.")] },
            privacy: { title: qsTr("Privacy & Security Help"), summary: qsTr("Review which apps may access your camera, microphone, and screen recording."), tips: [qsTr("Select a category to inspect or revoke app permissions.")] },
            "privacy:camera": { title: qsTr("Camera Privacy Help"), summary: qsTr("Manage apps permitted to capture video from your camera."), tips: [qsTr("Revoke access for any app you no longer want using the camera.")] },
            "privacy:microphone": { title: qsTr("Microphone Privacy Help"), summary: qsTr("Manage apps permitted to record audio from your microphone."), tips: [qsTr("Revoke access for any app you no longer want using the microphone.")] },
            "privacy:screen": { title: qsTr("Screen Recording Privacy Help"), summary: qsTr("Manage apps allowed to capture your screen or system audio."), tips: [qsTr("Screen recording permissions are enforced by the compositor portal.")] },
            password: { title: qsTr("Login Password Help"), summary: qsTr("Update the password used to log in, unlock your screen, and authorize admin actions."), tips: [qsTr("Choose a strong password that differs from other accounts.")] },
            users: { title: qsTr("Users & Groups Help"), summary: qsTr("Add or manage user accounts, administrator privileges, and account pictures."), tips: [qsTr("Unlock with your administrator password to add or delete accounts.")] },
            keyboard: { title: qsTr("Keyboard Help"), summary: qsTr("Adjust key repeat rate, input sources, and macOS-style keyboard shortcuts."), tips: [qsTr("Press ⌃Space to switch between configured keyboard layouts.")] },
            mouse: { title: qsTr("Mouse Help"), summary: qsTr("Configure pointer tracking speed, natural scrolling, and secondary click."), tips: [qsTr("Double-click speed can be fine-tuned under Accessibility › Pointer Control.")] },
            trackpad: { title: qsTr("Trackpad Help"), summary: qsTr("Configure tap-to-click, natural scrolling, tracking speed, and multi-finger gestures."), tips: [qsTr("Three-finger swipe up opens Mission Control; left/right switches Spaces.")] },
            printers: { title: qsTr("Printers & Scanners Help"), summary: qsTr("Add network or USB printers via CUPS and choose default printer and paper size."), tips: [qsTr("Press ⌘P in native Ambrosia apps to print or save directly as PDF.")] },
            appleaccount: { title: qsTr("Apple Account Help"), summary: qsTr("Manage account sync preferences for Mail, Calendar, Contacts, Notes, and Reminders."), tips: [qsTr("Sign in with an app-specific password for CalDAV, CardDAV, and IMAP sync.")] },
        };
        return entries[key] ?? {
            title: (win.title || qsTr("System Settings")) + " " + qsTr("Help"),
            summary: qsTr("Configure %1 preferences for your Ambrosia desktop.").arg(win.title || qsTr("System Settings")),
            tips: [qsTr("Use ⌘F to search settings across every pane, or ⌘[ and ⌘] to navigate back and forward.")],
        };
    }
    function showHelp(topic) {
        helpSheet.info = helpFor(topic || "");
        helpSheet.open = true;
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

    Shortcut { sequences: ["Ctrl+[", "Meta+[", "Alt+Left"]; enabled: !win.underSheet; onActivated: win.act("back", win.back); onActivatedAmbiguously: win.act("back", win.back) }
    Shortcut { sequences: ["Ctrl+]", "Meta+]", "Alt+Right"]; enabled: !win.underSheet; onActivated: win.act("forward", win.forward); onActivatedAmbiguously: win.act("forward", win.forward) }
    Shortcut { sequences: ["Ctrl+Up", "Meta+Up", "Ctrl+Home"]; enabled: !win.underSheet; onActivated: win.act("parent", win.goParent); onActivatedAmbiguously: win.act("parent", win.goParent) }
    Shortcut { sequences: ["Ctrl+Alt+Up", "Meta+Alt+Up"]; enabled: !win.underSheet; onActivated: win.act("prevPane", () => win.stepPane(-1)); onActivatedAmbiguously: win.act("prevPane", () => win.stepPane(-1)) }
    Shortcut { sequences: ["Ctrl+Alt+Down", "Meta+Alt+Down"]; enabled: !win.underSheet; onActivated: win.act("nextPane", () => win.stepPane(1)); onActivatedAmbiguously: win.act("nextPane", () => win.stepPane(1)) }
    Shortcut { sequences: ["Ctrl+F", "Meta+F", "Ctrl+L", "Meta+L"]; enabled: !win.underSheet; onActivated: win.act("find", win.findPane); onActivatedAmbiguously: win.act("find", win.findPane) }
    Shortcut { sequences: ["Ctrl+Shift+/", "Meta+Shift+/", "F1"]; enabled: !win.underSheet; onActivated: win.act("help", () => win.showHelp("")); onActivatedAmbiguously: win.act("help", () => win.showHelp("")) }
    Shortcut { sequences: ["Ctrl+W", "Meta+W"]; enabled: !win.underSheet; onActivated: win.act("close", win.close); onActivatedAmbiguously: win.act("close", win.close) }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.act("minimize", win.showMinimized); onActivatedAmbiguously: win.act("minimize", win.showMinimized) }
    Shortcut { sequences: ["Ctrl+Q", "Meta+Q"]; onActivated: win.act("quit", Qt.quit); onActivatedAmbiguously: win.act("quit", Qt.quit) }

    Rectangle {
        id: frame
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        radius: Look.windowRadius
        // Under the sidebar's glass the window is open to the desktop.
        color: sidebar.glassy ? "transparent" : Look.window
        Rectangle {
            z: 999
            visible: Theme.increaseContrast || Theme.showBorders
            anchors.fill: parent
            radius: frame.radius
            color: "transparent"
            border.width: 1
            border.color: Look.dark ? "#9a9a9a" : "#444444"
        }

        Backing {
            visible: sidebar.glassy
            anchors.fill: parent
            color: Look.window
            radius: Look.windowRadius
            hole: Qt.rect(sidebar.x, sidebar.y, sidebar.width, sidebar.height)
            holeRadius: Look.sidebarRadius
            flushLeft: sidebar.flush && !frame.LayoutMirroring.enabled
            flushRight: sidebar.flush && frame.LayoutMirroring.enabled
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
            anchors.left: parent.left
            anchors.leftMargin: Look.contentX
            anchors.right: parent.right
            y: content.item?.underToolbar ? 0 : Look.toolbar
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
            backdropSource: content.item?.underToolbar ? content : null
            scrolled: content.item?.scrolled ?? false
            softScrollEdge: content.item?.softScrollEdge ?? false
        }

        Sidebar {
            id: sidebar
            anchors.left: parent.left
            anchors.leftMargin: Look.sidebarInset
            y: Look.sidebarInset
            width: Look.sidebarWidth
            height: parent.height - 2 * Look.sidebarInset
            settings: win
        }

        Rectangle {
            id: settingsSaveErrorBanner
            objectName: "settingsSaveErrorBanner"
            visible: win.saveErrorText !== ""
            z: 95
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 14
            width: Math.min(parent.width - 32, settingsSaveErrorRow.implicitWidth + 24)
            height: 32
            radius: 10
            clip: true
            color: Theme.dark ? "#542222" : "#fdecec"
            border.width: 0.75
            border.color: Theme.dark ? "#a84444" : "#d98282"
            Row {
                id: settingsSaveErrorRow
                anchors.centerIn: parent
                spacing: 10
                Text {
                    objectName: "settingsSaveErrorLabel"
                    width: Math.min(implicitWidth, Math.max(80, settingsSaveErrorBanner.parent.width - 120))
                    elide: Text.ElideMiddle
                    text: win.saveErrorText
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: Theme.dark ? "#ffdede" : "#8a1c1c"
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                }
                Text {
                    text: qsTr("Dismiss")
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    color: Theme.dark ? "#ffb4b4" : "#a82424"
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

    Sheet {
        id: helpSheet
        settings: win
        sheetWidth: 440
        property var info: ({ title: "", summary: "", tips: [] })
        onAccepted: close()

        Row {
            width: parent.width
            spacing: 12
            PaneIcon {
                anchors.verticalCenter: parent.verticalCenter
                size: 32
                glyph: win.page?.glyph ?? "general"
                tint: win.page?.tint ?? "blue"
            }
            Column {
                width: parent.width - 44
                spacing: 3
                Label {
                    width: parent.width
                    text: helpSheet.info.title ?? ""
                    font.weight: Font.DemiBold
                    wrapMode: Text.WordWrap
                }
                Label {
                    width: parent.width
                    text: helpSheet.info.summary ?? ""
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    wrapMode: Text.WordWrap
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 15
                }
            }
        }

        Box {
            width: parent.width
            visible: (helpSheet.info.tips ?? []).length > 0
            Repeater {
                model: helpSheet.info.tips ?? []
                Item {
                    required property string modelData
                    width: parent.width
                    height: tipText.implicitHeight + 18
                    Label {
                        id: tipText
                        x: Look.boxPadding
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 2 * Look.boxPadding
                        text: "•  " + modelData
                        style: Theme.text.caption
                        color: Theme.color.label.primary
                        wrapMode: Text.WordWrap
                        lineHeightMode: Text.FixedHeight
                        lineHeight: 15
                    }
                }
            }
        }

        trailing: [
            PushButton {
                text: qsTr("Done")
                primary: true
                onClicked: helpSheet.close()
            }
        ]
    }
}
