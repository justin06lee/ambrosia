import Quickshell
import Quickshell.Wayland
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import QtQuick
import Ambrosia
import org.ambrosia.glass

// The menu bar: the Ambrosia menu, the focused app's name and its own menus
// on the left; apps' own status items, then status, search, the control
// center and the clock on the right; the clock opens Notification Center. Menus open on press, and once one is open, moving along the titles
// switches to theirs. Thin glass: the material's tint over the compositor's
// blur, or none. Which status items show, how the clock reads and whether the
// bar hides are Settings'; hiding, it slides off and the top edge brings it
// back. Under a full-screen window KWin covers it, unless it's told never to
// hide, on the layer above.
PanelWindow {
    id: bar

    // The focused app's menus, as it publishes them over DBus. Apps that
    // don't get a Window menu of ours.
    readonly property var appEntries: appMenu.item?.entries ?? []
    readonly property bool hasAppMenu: Apps.activeName !== "" && appEntries.length > 0
    // An app's Help is the last title on a Mac, after Window: where it is the
    // app's last, it is drawn after ours.
    readonly property var appHelp: hasAppMenu && appEntries[appEntries.length - 1]?.text === "Help" ? appEntries[appEntries.length - 1] : null
    readonly property var appTitles: !hasAppMenu ? [] : appEntries.filter(entry => entry !== appHelp && entry !== lifted.own)
    readonly property bool appHasWindowMenu: appTitles.some(entry => entry.text === "Window")

    // Over a full-screen window the bar is away and comes down when the
    // pointer reaches the top of the screen, as a Mac's.
    readonly property bool overFull: Settings.menuBarAutohide !== "never" && Apps.fullScreenOn(bar.screen)
    readonly property bool hides: Settings.menuBarAutohide === "always" || overFull
    readonly property bool awake: !hides || hover.hovered || Popups.kind !== "" || Popups.searchOpen
    property bool asleep: false
    onAwakeChanged: {
        if (awake) {
            sleepSoon.stop();
            asleep = false;
        } else {
            sleepSoon.restart();
        }
    }
    Component.onCompleted: asleep = !awake
    Timer {
        id: sleepSoon
        interval: 350
        onTriggered: bar.asleep = true
    }
    HoverHandler { id: hover }
    // Asleep, only the top edge of the screen takes the pointer.
    Item {
        id: topEdge
        width: parent.width
        height: 2
    }

    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.size.menubar.height
    // (Over a full-screen window it keeps no room of its own: on the layer
    // above, room kept would push that window down by as much.)
    exclusiveZone: hides ? 0 : Theme.size.menubar.height
    color: "transparent"
    WlrLayershell.layer: Settings.menuBarAutohide === "never" || overFull ? WlrLayer.Overlay : WlrLayer.Top
    WlrLayershell.namespace: "ambrosia-menubar"
    mask: Region { item: bar.asleep ? topEdge : sliding }
    BackgroundEffect.blurRegion: Region { item: Settings.menuBarBackground ? glass : null }

    function shows(owner) {
        return !Settings.menuBarHidden.includes(owner);
    }
    // Focus, Sound and Now Playing show while they've something to say, or always.
    function always(owner) {
        return Settings.menuBarAlways.includes(owner);
    }

    Loader {
        id: appMenu
        source: "file://" + Quickshell.shellDir + "/AppMenu.qml"
        onLoaded: {
            item.service = Qt.binding(() => Apps.menuService);
            item.path = Qt.binding(() => Apps.menuPath);
            item.appName = Qt.binding(() => Apps.activeName);
        }
    }
    // The app's About, settings and Quit rows ({ about, settings, quit },
    // found by AppMenu.qml): they are shown in the menu named for the app,
    // and this bar's menus leave them out (Overlay.qml hands MenuView these).
    readonly property var lifted: hasAppMenu ? appMenu.item?.lifted ?? ({}) : ({})
    // While anything of ours is open over this screen (a menu, the control
    // center, a confirmation), an app that publishes a menu of its own name
    // is told that menu is open: our apps draw their own frames, and keep
    // them looking active while a menu of theirs is, as a Mac's front window
    // stays lit under the Apple menu or Control Center.
    QsMenuOpener { menu: Popups.kind !== "" && Popups.screen === bar.screen ? bar.lifted.own ?? null : null }

    // The shortcuts beside our own rows are the Mac-first keyboard's
    // (docs/keyboard.md): only chords that do the row's thing are named.
    function ambrosiaMenu() {
        return [
            { text: "About This Computer", action: () => Session.settings("about") },
            { separator: true },
            { text: "System Settings…", action: () => Session.settings() },
            { separator: true },
            { text: "Force Quit…", shortcut: "⌥⌘⎋", action: () => Popups.toggleForceQuit(bar.screen) },
            { separator: true },
            { text: "Sleep", action: () => Session.sleep() },
            { text: "Restart…", action: () => Session.askRestart(bar.screen) },
            { text: "Shut Down…", action: () => Session.askShutDown(bar.screen) },
            { separator: true },
            { text: "Lock Screen", shortcut: "⌃⌘Q", action: () => Session.lock() },
            { text: `Log Out ${Session.userName}…`, shortcut: "⇧⌘Q", action: () => Session.askLogOut(bar.screen) },
        ];
    }

    // The bold menu named for the app. With nothing focused it's the file
    // manager's, as the Mac shows Finder's.
    function appNameMenu() {
        if (Apps.activeName === "") return [
            { text: "New Window", action: () => Session.launch("org.ambrosia.files") },
            { separator: true },
            { text: "Settings…", action: () => Session.settings() },
        ];
        // The app's own About, settings and Quit are here, as on a Mac, by
        // a Mac's names and with the app's own shortcut; choosing one
        // chooses the app's row. An app with no Quit of its own has its
        // windows asked to close.
        const row = Apps.activeRow;
        const own = bar.lifted;
        const list = [];
        // An app's own menu of its name, row for row, read as it stands
        // now (a submenu in it is not shown).
        for (const item of own.own?.loadedChildren?.values ?? []) {
            if (item.isSeparator) list.push({ separator: true });
            else if (!item.hasChildren) list.push({ text: item.text, shortcut: item.shortcut, enabled: item.enabled,
                checked: item.checkState === Qt.Checked, action: () => item.triggered() });
        }
        if (list.length > 0) list.push({ separator: true });
        if (own.about) list.push(
            { text: `About ${Apps.activeName}`, enabled: own.about.enabled, action: () => own.about.triggered() },
            { separator: true });
        if (own.settings) list.push(
            { text: "Settings…", shortcut: own.settings.shortcut, enabled: own.settings.enabled, action: () => own.settings.triggered() },
            { separator: true });
        return list.concat([
            { text: `Hide ${Apps.activeName}`, shortcut: "⌘H", action: () => Apps.hideFront() },
            { text: "Hide Others", shortcut: "⌥⌘H", action: () => Apps.hideOthers() },
            { text: "Show All", action: () => Apps.showAll() },
            { separator: true },
            { text: `Quit ${Apps.activeName}`, shortcut: "⌘Q", action: () => own.quit ? own.quit.triggered() : Apps.quit(row) },
        ]);
    }

    function windowMenu() {
        const window = Apps.focusedWindow();
        const any = window.row >= 0;
        return [
            { text: "Minimize", shortcut: "⌘M", enabled: any, action: () => Apps.minimizeWindow(window) },
            { text: "Zoom", enabled: any, action: () => Apps.zoomWindow(window) },
            { text: "Center", enabled: any, action: () => Apps.placeWindow(window, "Window Move Center") },
            { separator: true },
            { text: "Move & Resize", enabled: any, submenu: () => Apps.placeEntries(window) },
            { text: Apps.activeFullScreen ? "Exit Full Screen" : "Enter Full Screen", shortcut: "⌃⌘F", enabled: any, action: () => Apps.fullScreenWindow(window) },
            { separator: true },
            { text: "Close Window", enabled: any, action: () => Apps.closeWindow(window) },
        ].concat(bar.windowsEnd());
    }
    // The end of any Window menu: a rule, then Apps.windowEntries.
    function windowsEnd() {
        const rows = Apps.windowEntries();
        return rows.length > 0 ? [{ separator: true }].concat(rows) : [];
    }
    // An app's own Window menu with what a Mac's has around the app's
    // rows: Center after its Zoom and Move & Resize under them, and its
    // windows at the end.
    function appWindowMenu(own) {
        const window = Apps.focusedWindow();
        const any = window.row >= 0;
        const list = [];
        let placed = false;
        for (const item of own) {
            if (!item) continue;
            list.push(item);
            if (!placed && !item.isSeparator && (item.text ?? "").trim() === "Zoom") {
                placed = true;
                list.push(
                    { text: "Center", enabled: any, action: () => Apps.placeWindow(window, "Window Move Center") },
                    { separator: true },
                    { text: "Move & Resize", enabled: any, submenu: () => Apps.placeEntries(window) },
                    { separator: true });
            }
        }
        return list.concat(bar.windowsEnd());
    }

    function goMenu() {
        const home = Quickshell.env("HOME");
        return [
            { text: "Home", action: () => Session.open(home) },
            { text: "Desktop", action: () => Session.open(home + "/Desktop") },
            { text: "Documents", action: () => Session.open(home + "/Documents") },
            { text: "Downloads", action: () => Session.open(home + "/Downloads") },
            { separator: true },
            { text: "Trash", action: () => Session.open("trash:/") },
        ];
    }

    readonly property var wifiDevice: Networking.devices.values.find(device => device.type === DeviceType.Wifi) ?? null

    // Look for networks while the Wi-Fi menu is open; the menu fills in.
    Binding {
        when: bar.wifiDevice !== null
        target: bar.wifiDevice
        property: "scannerEnabled"
        value: Popups.menuOpen && Popups.owner === "wifi" && Popups.screen === bar.screen
    }

    function wifiMenu() {
        const items = [{
            text: "Wi-Fi", checked: Networking.wifiEnabled,
            action: () => Networking.wifiEnabled = !Networking.wifiEnabled,
        }];
        if (Networking.wifiEnabled && wifiDevice) {
            const networks = wifiDevice.networks.values.slice()
                .sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength))
                .slice(0, 10);
            if (networks.length > 0) items.push({ separator: true });
            for (const network of networks) items.push({
                text: network.name, checked: network.connected,
                action: () => bar.join(network),
            });
        }
        items.push({ separator: true });
        items.push({ text: "Network Settings…", action: () => Session.settings("network") });
        return items;
    }

    // Known and open networks connect at once; others ask for the password.
    function join(network) {
        if (network.connected) return;
        if (network.known || network.security === WifiSecurityType.Open) {
            network.connect();
            return;
        }
        Popups.confirm(bar.screen, {
            title: `Enter the password for “${network.name}”`,
            accept: "Join", password: true,
            action: password => network.connectWithPsk(password),
        });
    }

    function batteryMenu() {
        const device = UPower.displayDevice;
        return [
            { text: `Battery: ${Math.round(device.percentage * 100)}%`, enabled: false },
            { separator: true },
            { text: "Battery Settings…", action: () => Session.settings("battery") },
        ];
    }

    function bluetoothMenu() {
        const adapter = Bluetooth.defaultAdapter;
        const items = [{
            text: "Bluetooth", checked: adapter?.enabled ?? false, enabled: !!adapter,
            action: () => adapter.enabled = !adapter.enabled,
        }];
        const connected = Bluetooth.devices.values.filter(device => device.connected);
        if (connected.length > 0) items.push({ separator: true });
        for (const device of connected) items.push({ text: device.name, checked: true, enabled: false });
        items.push({ separator: true });
        items.push({ text: "Bluetooth Settings…", action: () => Session.settings("bluetooth") });
        return items;
    }

    function focusMenu() {
        return [
            { text: "Do Not Disturb", checked: Settings.doNotDisturb, action: () => Settings.doNotDisturb = !Settings.doNotDisturb },
            { separator: true },
            { text: "Focus Settings…", action: () => Session.settings("focus") },
        ];
    }

    function soundMenu() {
        const sinks = Pipewire.nodes.values.filter(node => node.isSink && !node.isStream && node.audio);
        const items = sinks.map(node => ({
            text: node.description || node.nickname || node.name,
            checked: node === Pipewire.defaultAudioSink,
            action: () => Pipewire.preferredDefaultAudioSink = node,
        }));
        if (items.length > 0) items.push({ separator: true });
        items.push({ text: "Sound Settings…", action: () => Session.settings("sound") });
        return items;
    }

    readonly property var player: Mpris.players.values.find(each => each.isPlaying) ?? Mpris.players.values[0] ?? null
    function nowPlayingMenu() {
        const player = bar.player;
        if (!player) return [{ text: "Not Playing", enabled: false }];
        const items = [
            { text: player.trackTitle || player.identity, enabled: false },
            { separator: true },
            { text: player.isPlaying ? "Pause" : "Play", enabled: player.canTogglePlaying, action: () => player.togglePlaying() },
            { text: "Next", enabled: player.canGoNext, action: () => player.next() },
            { text: "Previous", enabled: player.canGoPrevious, action: () => player.previous() },
        ];
        return items;
    }
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

    readonly property string clockFormat: {
        const date = (Settings.clockWeekday ? "ddd " : "") + (Settings.clockDate ? "MMM d" : "");
        const time = (Settings.clock24 ? "HH:mm" : "h:mm") + (Settings.clockSeconds ? ":ss" : "")
            + (!Settings.clock24 && Settings.clockAmPm ? " AP" : "");
        return date.trim() === "" ? time : date.trim() + "  " + time;
    }

    // Opens the menu of a menu bar item, or closes it if it's the one open.
    function openFor(item, toggle) {
        if (toggle && Popups.menuOpen && Popups.owner === item.owner) {
            Popups.close();
            return;
        }
        const source = item.menu;
        if (!source) return;
        const x = item.mapToItem(null, 0, 0).x;
        Popups.openMenu(bar.screen, item.owner, source, x, Theme.space.s0_5);
    }

    // The menus in order, for moving between them with the arrow keys.
    function menuItems() {
        const list = [logo, appName];
        for (let i = 0; i < titles.count; i++) list.push(titles.itemAt(i));
        if (goTitle.visible) list.push(goTitle);
        if (windowTitle.visible) list.push(windowTitle);
        if (helpTitle.visible) list.push(helpTitle);
        return list.filter(item => item);
    }

    Connections {
        target: Popups
        function onStep(direction) {
            if (Popups.screen !== bar.screen) return;
            const items = bar.menuItems();
            const at = items.findIndex(item => item.owner === Popups.owner);
            if (at < 0) return;
            bar.openFor(items[(at + direction + items.length) % items.length], false);
        }
    }

    Item {
    id: sliding
    width: parent.width
    height: parent.height
    y: bar.asleep ? -height : 0
    Behavior on y { NumberAnimation { duration: Theme.fade.base; easing.type: Easing.InOutQuad } }

    Rectangle {
        id: glass
        anchors.fill: parent
        visible: Settings.menuBarBackground
        color: Theme.color.material.thin.tint

        GlassPane { anchors.fill: parent; material: "thin" }

        // The hairline under the bar.
        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 0.5
            color: Theme.color.separator
        }
    }

    // A click on the empty bar closes an open menu.
    MouseArea {
        anchors.fill: parent
        onPressed: Popups.close()
    }

    Row {
        anchors { left: parent.left; leftMargin: Theme.space.s2; verticalCenter: parent.verticalCenter }

        MenuBarItem { id: logo; owner: "ambrosia"; icon: "bowl"; iconSize: 16; menu: bar.ambrosiaMenu }
        MenuBarItem { id: appName; owner: "app"; text: Apps.activeName || "Files"; bold: true; menu: bar.appNameMenu }
        Repeater {
            id: titles
            model: bar.appTitles

            MenuBarItem {
                required property var modelData
                required property int index
                owner: "menu:" + index
                text: modelData.text
                menu: modelData.text === "Window" ? ({ handle: modelData, compose: bar.appWindowMenu }) : modelData
            }
        }
        MenuBarItem { id: goTitle; owner: "go"; visible: Apps.activeName === ""; text: "Go"; menu: bar.goMenu }
        MenuBarItem { id: windowTitle; owner: "window"; visible: !bar.appHasWindowMenu; text: "Window"; menu: bar.windowMenu }
        MenuBarItem { id: helpTitle; owner: "menu:help"; visible: bar.appHelp !== null; text: "Help"; menu: bar.appHelp }
    }

    Row {
        anchors { right: parent.right; rightMargin: Theme.space.s2; verticalCenter: parent.verticalCenter }

        // Apps' own status items, left of ours as on a Mac. One is a menu
        // there: a press opens the app's menu where it has one, and does
        // what the app does on a click where it has none (the middle button
        // always does). An item its app calls passive has nothing to say.
        Repeater {
            model: SystemTray.items
            MenuBarItem {
                required property var modelData
                owner: "extra:" + modelData.id
                image: modelData.icon
                visible: modelData.status !== Status.Passive && bar.shows(owner)
                menu: modelData.hasMenu ? modelData.menu : null
                onPressed: modelData.activate()
                onMiddlePressed: modelData.secondaryActivate()
                // Held open, so the app's menu is read before the first press
                // and not during it.
                QsMenuOpener { menu: modelData.hasMenu ? modelData.menu : null }
                // Settings lists the items seen, to hide one by.
                Component.onCompleted: {
                    const id = modelData.id;
                    if (id && !Settings.menuBarExtras.some(each => each.split("\t")[0] === id))
                        Settings.menuBarExtras = Settings.menuBarExtras.concat([`${id}\t${modelData.tooltipTitle || modelData.title || id}`]);
                }
            }
        }
        MenuBarItem {
            owner: "battery"; icon: "battery"; menu: bar.batteryMenu
            visible: UPower.displayDevice.isLaptopBattery && bar.shows("battery")
        }
        MenuBarItem {
            owner: "wifi"; icon: "wifi"; menu: bar.wifiMenu
            visible: bar.wifiDevice !== null && bar.shows("wifi")
            iconOpacity: Networking.wifiEnabled && bar.wifiDevice?.connected ? 1 : 0.4
        }
        MenuBarItem {
            owner: "bluetooth"; icon: "bluetooth"; menu: bar.bluetoothMenu
            visible: !!Bluetooth.defaultAdapter && bar.shows("bluetooth")
            iconOpacity: Bluetooth.defaultAdapter?.enabled ? 1 : 0.4
        }
        MenuBarItem {
            owner: "nowplaying"; icon: bar.player?.isPlaying ? "pause" : "play"; menu: bar.nowPlayingMenu
            visible: bar.shows("nowplaying") && (bar.always("nowplaying") || bar.player !== null)
        }
        MenuBarItem {
            owner: "sound"; icon: Pipewire.defaultAudioSink?.audio?.muted ? "speakerOff" : "speaker"; menu: bar.soundMenu
            visible: bar.shows("sound") && (bar.always("sound") || Pipewire.nodes.values.some(node => node.isStream && node.audio))
        }
        MenuBarItem {
            owner: "focus"; icon: "moon"; menu: bar.focusMenu
            visible: bar.shows("focus") && (bar.always("focus") || Settings.doNotDisturb)
        }
        MenuBarItem {
            owner: "search"; icon: "search"
            visible: bar.shows("search")
            active: Popups.searchOpen
            onPressed: Popups.toggleSearch(bar.screen)
        }
        MenuBarItem {
            owner: "controlCenter"; icon: "controls"
            active: Popups.kind === "controlCenter" && Popups.screen === bar.screen
            onPressed: Popups.toggleControlCenter(bar.screen)
        }
        // The clock opens Notification Center, as on macOS 26.
        MenuBarItem {
            owner: "clock"
            active: Popups.kind === "notificationCenter" && Popups.screen === bar.screen
            onPressed: Popups.toggleNotificationCenter(bar.screen)
            text: Qt.formatDateTime(clock.date, bar.clockFormat)
            leftPadding: Theme.space.s2
        }
    }
    }

    SystemClock {
        id: clock
        precision: Settings.clockSeconds ? SystemClock.Seconds : SystemClock.Minutes
    }
}
