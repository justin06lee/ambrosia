import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import Ambrosia

// The desktop picture, on the background layer under every window: what's
// chosen in Settings, each change fading in over the one before. A
// right-click on it opens the desktop's menu, as on a Mac, and on the first
// screen what is in ~/Desktop lies on it as icons (DesktopIcons.qml).
PanelWindow {
    id: window

    // Installed beside the shell; AMBROSIA_WALLPAPERS points a dev checkout elsewhere.
    readonly property string folder: Quickshell.env("AMBROSIA_WALLPAPERS") || Quickshell.shellDir + "/../wallpapers"
    readonly property string nectar: FileKinds.url(folder + (Theme.dark ? "/nectar-night.png" : "/nectar-day.png"))
    // A picture that wouldn't load: Nectar stands in for it.
    property string failed: ""
    // Emitted once this screen's initial wallpaper frame is decoded/ready so
    // the shell can reveal chrome & release session restore after the wallpaper.
    property bool firstReady: false
    signal firstPainted()
    readonly property color fallbackBg: Theme.dark ? "#1b1419" : "#ecd0b5"
    function markFirstReady() {
        if (firstReady) return;
        firstReady = true;
        Qt.callLater(() => window.firstPainted());
    }
    // A color as "#rrggbb", or a picture's URL.
    readonly property string wanted: {
        const choice = String(Settings.wallpaper || "");
        if (/^#[0-9a-fA-F]{6}$/.test(choice))
            return choice;
        if (!choice.startsWith("/") || choice === failed)
            return nectar;
        return "file://" + choice.split("/").map(encodeURIComponent).join("/");
    }
    readonly property int fill: {
        switch (Settings.wallpaperFit) {
        case "fit": return Image.PreserveAspectFit;
        case "stretch": return Image.Stretch;
        case "center": return Image.Pad;
        case "tile": return Image.Tile;
        default: return Image.PreserveAspectCrop;
        }
    }

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: fallbackBg
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "ambrosia-wallpaper"
    WlrLayershell.keyboardFocus: icons.item && (icons.item.chosen.length > 0 || icons.item.renaming !== "")
        ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    onWantedChanged: {
        if (!Settings.loaded) return;
        if (layers.current.what === "") {
            layers.startInitial();
            tellLocker();
            return;
        }
        if (fade.running) {
            fade.stop();
            layers.settle();
        }
        layers.coming.what = wanted;
        layers.tryFade();
        tellLocker();
    }

    // The lock screen has the same picture when Settings.wallpaperAsScreenSaver
    // is true; otherwise solid black. KDE's locker draws from kscreenlockerrc.
    function tellLocker() {
        if (!first) return;
        const useBlack = !Settings.wallpaperAsScreenSaver;
        const color = useBlack || wanted.startsWith("#");
        const validHex = /^#[0-9a-fA-F]{6}$/.test(wanted);
        const value = useBlack ? "0,0,0"
            : color ? (validHex ? [1, 3, 5].map(at => parseInt(wanted.slice(at, at + 2), 16)).join(",") : "0,0,0")
            : wanted;
        // Qt's numbers for how a picture fills, as KDE's image wallpaper stores them.
        Quickshell.execDetached(["sh", "-c",
            'kwriteconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin "$1"'
            + ' && kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group "$1" --group General --key "$2" "$3"'
            + ' && { [ "$1" != org.kde.image ] || kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group "$1" --group General --key FillMode "$4"; }',
            "sh", color ? "org.kde.color" : "org.kde.image", color ? "Color" : "Image", value, String(fill)]);
    }
    Connections {
        target: Settings
        function onWallpaperAsScreenSaverChanged() { window.tellLocker(); }
    }
    onFirstChanged: tellLocker()
    onFillChanged: tellLocker()
    Component.onCompleted: tellLocker()

    // The first screen has the desktop's icons, as a Mac's main display does,
    // subject to Settings ▸ Desktop & Dock ▸ Show items (On Desktop / In Stage Manager).
    readonly property bool first: Boolean(screen && Quickshell.screens && Quickshell.screens.length > 0 && screen.name === Quickshell.screens[0]?.name)
    readonly property bool showDesktopIcons: first && (Settings.stageManager ? Settings.stageManagerShowItems : Settings.desktopShowItems)
    function maybeRevealDesktop() {
        if (Settings.clickWallpaperToShowDesktop === "always"
                || (Settings.clickWallpaperToShowDesktop === "stage" && Settings.stageManager))
            Session.showDesktop();
    }
    // The room the Dock keeps, on its side of the screen.
    readonly property int dockRoom: Settings.dockAutohide ? 0
        : Settings.dockSize + 2 * Math.round(Theme.size.dock.padding * Settings.dockSize / Theme.size.dock.icon) + Theme.size.dock.margin

    // The desktop's own menu. A new folder (in ~/Desktop, named as a Mac
    // names one) appears among the icons, chosen; on a screen without them
    // it is shown in Files.
    function desktopMenu() {
        const desktopPath = Quickshell.env("HOME") + "/Desktop";
        const sort = (text, by) => ({ text: Tr.t(text), checked: Settings.desktopSort === by, action: () => Settings.desktopSort = by });
        const cleanBy = (text, by) => ({ text: Tr.t(text), action: () => icons.item?.cleanUpBy(by) });
        const alt = Popups.optionHeld;
        return [
            { text: Tr.t("New Folder"), shortcut: "⇧⌘N", action: () => newFolder.running = true },
            { separator: true },
            { text: Tr.t("Get Info"), shortcut: "⌘I", action: () => Session.info([desktopPath]) },
            alt
                ? { text: Tr.t("Move Item Here"), shortcut: "⌥⌘V", action: () => Session.pasteFiles(desktopPath, true) }
                : { text: Tr.t("Paste Item"), shortcut: "⌘V", action: () => Session.pasteFiles(desktopPath, false) },
            { separator: true },
            { text: Tr.t("Change Wallpaper…"), action: () => Session.settings("wallpaper") },
            { text: Tr.t("Edit Widgets…"), action: () => Popups.openEditWidgets(window.screen) },
            { separator: true },
            { text: Tr.t("Use Stacks"), checked: Settings.desktopStacks, action: () => Settings.desktopStacks = !Settings.desktopStacks },
            { text: Tr.t("Group Stacks By"), enabled: Settings.desktopStacks, submenu: () => [
                { text: Tr.t("Kind"), checked: (Settings.desktopStackGroup || "kind") === "kind", action: () => Settings.desktopStackGroup = "kind" },
                { text: Tr.t("Date Modified"), checked: Settings.desktopStackGroup === "date", action: () => Settings.desktopStackGroup = "date" },
                { text: Tr.t("Tags"), checked: Settings.desktopStackGroup === "tags", action: () => Settings.desktopStackGroup = "tags" },
            ] },
            { text: Tr.t("Clean Up"), enabled: Settings.desktopSort === "none" && !Settings.desktopStacks, action: () => icons.item?.cleanUp() },
            { text: Tr.t("Clean Up By"), enabled: !Settings.desktopStacks, submenu: () => [
                cleanBy("Name", "name"),
                cleanBy("Kind", "kind"),
                cleanBy("Date Modified", "date"),
                cleanBy("Tags", "tags"),
            ] },
            { text: Tr.t("Sort By"), submenu: () => [
                sort("None", "none"),
                { separator: true },
                sort("Name", "name"),
                sort("Kind", "kind"),
                sort("Date Modified", "date"),
                sort("Tags", "tags"),
            ] },
            { text: Tr.t("Icon Size"), submenu: () => [
                { text: Tr.t("Small"), checked: Settings.desktopIconSize === 48, action: () => Settings.desktopIconSize = 48 },
                { text: Tr.t("Default"), checked: Settings.desktopIconSize === 0 || Settings.desktopIconSize === 64, action: () => Settings.desktopIconSize = 0 },
                { text: Tr.t("Large"), checked: Settings.desktopIconSize === 80, action: () => Settings.desktopIconSize = 80 },
                { separator: true },
                { text: Tr.t("Compact Spacing"), checked: Settings.desktopGridSpacing < 0, action: () => Settings.desktopGridSpacing = -8 },
                { text: Tr.t("Default Spacing"), checked: Settings.desktopGridSpacing === 0, action: () => Settings.desktopGridSpacing = 0 },
                { text: Tr.t("Wide Spacing"), checked: Settings.desktopGridSpacing > 0, action: () => Settings.desktopGridSpacing = 14 },
            ] },
            { separator: true },
            { text: Tr.t("Show View Options"), shortcut: "⌘J", action: () => Popups.openDesktopViewOptions(window.screen) },
            { text: Tr.t("New Terminal at Folder"), action: () => Session.openTerminal(icons.item ? icons.item.folder : ((Quickshell.env("HOME") || "") + "/Desktop")) },
        ];
    }
    Process {
        id: newFolder
        command: ["sh", "-c",
            'dir=$(xdg-user-dir DESKTOP 2>/dev/null); [ -d "$dir" ] || dir="$HOME/Desktop"; mkdir -p "$dir" || exit 1; name="untitled folder"; n=2;'
            + ' while { [ -e "$dir/$name" ] || [ -L "$dir/$name" ]; } && [ "$n" -lt 10000 ]; do name="untitled folder $n"; n=$((n + 1)); done;'
            + ' mkdir -p "$dir/$name" && printf %s "$dir/$name"']
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text) return;
                if (icons.item) icons.item.awaited = text;
                else Session.reveal(text);
            }
        }
    }

    component Layer: Item {
        id: layer
        property string what
        readonly property bool isColor: what.startsWith("#")
        readonly property bool loading: image.status === Image.Loading
        anchors.fill: parent
        onLoadingChanged: {
            if (!loading)
                layers.tryFade();
        }

        Rectangle {
            anchors.fill: parent
            color: layer.isColor ? layer.what : window.fallbackBg
        }
        Image {
            id: image
            anchors.fill: parent
            // Wait for Settings.loaded & window sizing so we never decode the wrong
            // day/night image or decode twice before first paint.
            source: !Settings.loaded || layer.isColor || window.width <= 0 || layer.what === "" ? "" : layer.what
            fillMode: window.fill
            // Decode exact viewport dimensions (not square max×max) for faster first frame & lower RAM.
            sourceSize: window.fill === Image.Pad || window.fill === Image.Tile ? undefined
                : Qt.size(Math.max(1, Math.min(8192, Math.round(window.width * Math.max(1, window.devicePixelRatio || 1)))),
                          Math.max(1, Math.min(8192, Math.round(window.height * Math.max(1, window.devicePixelRatio || 1)))))
            autoTransform: true
            // Decode the initial login wallpaper synchronously so frame 1 already shows it;
            // switch asynchronously on later user wallpaper changes.
            asynchronous: window.firstReady
            smooth: true
            mipmap: true
            onStatusChanged: {
                if (status === Image.Ready && !window.firstReady && layer === layers.current) {
                    window.markFirstReady();
                } else if (status === Image.Error) {
                    if (source.toString() !== window.nectar) {
                        const raw = source.toString().replace("file://", "");
                        try {
                            window.failed = decodeURIComponent(raw);
                        } catch (e) {
                            window.failed = raw;
                        }
                    } else if (!window.firstReady && layer === layers.current) {
                        window.markFirstReady();
                    }
                }
            }
        }
        onWhatChanged: {
            if (isColor && !window.firstReady && layer === layers.current && Settings.loaded)
                window.markFirstReady();
        }
    }

    Item {
        id: layers
        anchors.fill: parent

        property Item current: one
        readonly property Item coming: current === one ? two : one

        // Once what's coming is ready, over what's there.
        function tryFade() {
            if (coming.what === "" || coming.what !== window.wanted || coming.loading || fade.running)
                return;
            coming.opacity = 0;
            coming.z = 1;
            current.z = 0;
            fade.start();
        }
        // What came is what's there now.
        function settle() {
            const old = current;
            coming.opacity = 1;
            current = coming;
            old.what = "";
            old.opacity = 0;
        }

        function startInitial() {
            if (!Settings.loaded || one.what !== "") return;
            one.what = window.wanted;
            if (one.isColor) window.markFirstReady();
        }
        Component.onCompleted: startInitial()
        Connections {
            target: Settings
            function onLoadedChanged() {
                if (Settings.loaded) layers.startInitial();
            }
        }

        Layer {
            id: one
        }
        Layer {
            id: two
            opacity: 0
        }

        // Menus open in the Overlay's frame, which starts below the menu bar;
        // this window starts at the screen's top.
        MouseArea {
            anchors.fill: parent
            z: 2
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onPressed: mouse => {
                if (mouse.button === Qt.RightButton)
                    Popups.openMenu(window.screen, "desktop", () => window.desktopMenu(),
                        mouse.x, mouse.y - Settings.menuBarHeight);
                else if (mouse.button === Qt.LeftButton)
                    window.maybeRevealDesktop();
            }
        }

        Loader {
            id: icons
            anchors.fill: parent
            z: 3
            active: window.showDesktopIcons
            sourceComponent: DesktopIcons {
                screen: window.screen
                insetTop: Settings.menuBarHeight
                insetBottom: Settings.dockPosition === "bottom" ? window.dockRoom : 0
                insetLeft: Settings.dockPosition === "left" ? window.dockRoom : 0
                insetRight: Settings.dockPosition === "right" ? window.dockRoom : 0
                onMenuRequested: (x, y) => Popups.openMenu(window.screen, "desktop", () => window.desktopMenu(),
                    x, y - Settings.menuBarHeight)
                onWallpaperClicked: window.maybeRevealDesktop()
                onNewFolderRequested: newFolder.running = true
            }
        }

        NumberAnimation {
            id: fade
            target: layers.coming
            property: "opacity"
            to: 1
            duration: Settings.reduceMotion ? 0 : 400
            easing.type: Easing.InOutQuad
            onFinished: layers.settle()
        }
    }
}
