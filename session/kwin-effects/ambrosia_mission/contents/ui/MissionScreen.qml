import QtCore
import QtQuick
import QtQuick.Effects
import org.kde.kwin as KWin
import org.kde.kwin.private.effects
import org.kde.kirigami as Kirigami
import Ambrosia

// One screen of Mission Control: the wallpaper, the windows spread out by
// KWin's own layout (the one its Overview uses), the desktops' strip under
// the menu bar, and the menu bar and Dock where they were.
Item {
    id: view

    // The effect (main.qml): its mode, whether it is shown, how long a move takes.
    required property QtObject mission
    readonly property QtObject screen: KWin.SceneView.screen
    readonly property bool all: mission.mode === "all"
    // The room between the menu bar and the Dock, from this screen's corner.
    readonly property rect room: {
        const area = KWin.Workspace.clientArea(KWin.Workspace.MaximizeArea ?? 2, screen, KWin.Workspace.currentDesktop);
        return Qt.rect(area.x - screen.geometry.x, area.y - screen.geometry.y, area.width, area.height);
    }
    // 0 the windows where they are, 1 spread out.
    property real spread: mission.shown && expo.ready ? 1 : 0
    Behavior on spread {
        enabled: !view.mission.reduceMotion
        NumberAnimation { duration: view.mission.duration; easing.type: Easing.OutQuart }
    }
    // The window the arrows are on, as a row of the layout, or -1.
    property int chosen: -1
    property int hoveredIndex: -1
    // Spacebar Quick Look enlarged window index in Mission Control, or -1.
    property int peekedIndex: -1
    // A window is being carried, perhaps to another desktop or onto another window for Split View.
    property bool carrying: false
    property int splitTargetIndex: -1
    onChosenChanged: if (peekedIndex >= 0 && peekedIndex !== chosen) peekedIndex = -1

    function cellIndexAtScene(sx, sy, excludeIndex) {
        for (let i = 0; i < cells.count; i++) {
            if (i === excludeIndex) continue;
            const c = cells.itemAt(i);
            if (!c || !c.wanted || !c.contentItem) continue;
            const p = c.contentItem.mapFromItem(view, sx, sy);
            if (p.x >= 0 && p.x <= c.contentItem.width && p.y >= 0 && p.y <= c.contentItem.height)
                return i;
        }
        return -1;
    }

    function enterSplitView(leftWin, rightWin) {
        if (!leftWin || !rightWin || leftWin === rightWin || leftWin.deleted || rightWin.deleted) return;
        KWin.Workspace.createDesktop(KWin.Workspace.desktops.length, "");
        const created = KWin.Workspace.desktops[KWin.Workspace.desktops.length - 1];
        if (!created) return;
        leftWin.desktops = [created];
        rightWin.desktops = [created];
        KWin.Workspace.currentDesktop = created;
        const m = 8;
        const area = KWin.Workspace.clientArea(KWin.Workspace.MaximizeArea ?? 2, view.screen, created);
        const x0 = area.x + m;
        const y0 = area.y + m;
        const W = Math.max(200, area.width - 2 * m);
        const H = Math.max(200, area.height - 2 * m);
        const halfW = Math.floor((W - m) / 2);
        if (leftWin.fullScreen) leftWin.fullScreen = false;
        if (rightWin.fullScreen) rightWin.fullScreen = false;
        if (leftWin.setMaximize) leftWin.setMaximize(false, false);
        if (rightWin.setMaximize) rightWin.setMaximize(false, false);
        leftWin.frameGeometry = Qt.rect(Math.round(x0), Math.round(y0), halfW, Math.round(H));
        rightWin.frameGeometry = Qt.rect(Math.round(x0 + halfW + m), Math.round(y0), Math.round(W - halfW - m), Math.round(H));
        KWin.Workspace.activeWindow = rightWin;
        mission.markPicked();
        leave();
    }

    function leave() {
        peekedIndex = -1;
        hoveredIndex = -1;
        mission.hide();
    }

    function pick(window) {
        if (window && !window.deleted) {
            KWin.Workspace.activeWindow = window;
            mission.markPicked();
        }
        leave();
    }

    // The window nearest the chosen one in a direction, or the first.
    function step(dx, dy) {
        let from = chosen >= 0 ? cells.itemAt(chosen) : null;
        if (from && !from.wanted) from = null;
        let best = -1, bestCost = Infinity;
        for (let i = 0; i < cells.count; i++) {
            const cell = cells.itemAt(i);
            if (!cell || !cell.wanted || cell === from) continue;
            if (!from) {
                const cost = cell.y * 10000 + cell.x;
                if (cost < bestCost) { best = i; bestCost = cost; }
                continue;
            }
            const along = (cell.x + cell.width / 2 - from.x - from.width / 2) * dx
                + (cell.y + cell.height / 2 - from.y - from.height / 2) * dy;
            const across = Math.abs((cell.x + cell.width / 2 - from.x - from.width / 2) * dy)
                + Math.abs((cell.y + cell.height / 2 - from.y - from.height / 2) * dx);
            if (along <= 0) continue;
            const cost = along + 2 * across;
            if (cost < bestCost) { best = i; bestCost = cost; }
        }
        if (best >= 0) chosen = best;
    }

    function stepCycle(delta) {
        const list = [];
        for (let i = 0; i < cells.count; i++) {
            const cell = cells.itemAt(i);
            if (cell && cell.wanted) list.push(i);
        }
        if (list.length === 0) return;
        const at = list.indexOf(chosen);
        if (at < 0) chosen = delta > 0 ? list[0] : list[list.length - 1];
        else chosen = list[(at + delta + list.length) % list.length];
    }

    function jumpEdge(last) {
        const list = [];
        for (let i = 0; i < cells.count; i++) {
            const cell = cells.itemAt(i);
            if (cell && cell.wanted) list.push(i);
        }
        if (list.length === 0) return;
        chosen = last ? list[list.length - 1] : list[0];
    }

    function stepDesktop(delta) {
        if (!view.all) return;
        const ds = KWin.Workspace.desktops;
        if (!ds || ds.length < 2) return;
        const cur = ds.indexOf(KWin.Workspace.currentDesktop);
        const next = Math.max(0, Math.min(ds.length - 1, (cur < 0 ? 0 : cur) + delta));
        if (next !== cur) KWin.Workspace.currentDesktop = ds[next];
    }

    focus: true
    Keys.onPressed: event => {
        event.accepted = true;
        const targetIdx = chosen >= 0 ? chosen : hoveredIndex;
        if (event.key === Qt.Key_Escape || ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period)) {
            if (peekedIndex >= 0) peekedIndex = -1;
            else leave();
        }
        else if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_Left) stepDesktop(bar.isArabic ? 1 : -1);
        else if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_Right) stepDesktop(bar.isArabic ? -1 : 1);
        else if (event.key === Qt.Key_BracketLeft) stepDesktop(bar.isArabic ? 1 : -1);
        else if (event.key === Qt.Key_BracketRight) stepDesktop(bar.isArabic ? -1 : 1);
        else if (event.key === Qt.Key_Left) step(-1, 0);
        else if (event.key === Qt.Key_Right) step(1, 0);
        else if (event.key === Qt.Key_Up) step(0, -1);
        else if (event.key === Qt.Key_Down) step(0, 1);
        else if (event.key === Qt.Key_Tab) stepCycle(1);
        else if (event.key === Qt.Key_Backtab) stepCycle(-1);
        else if (event.key === Qt.Key_Home) jumpEdge(false);
        else if (event.key === Qt.Key_End) jumpEdge(true);
        else if ((event.key === Qt.Key_Plus || event.key === Qt.Key_Equal) && view.all) {
            KWin.Workspace.createDesktop(KWin.Workspace.desktops.length, "");
            bar.visited = true;
        }
        else if (event.key === Qt.Key_Space && targetIdx >= 0 && cells.itemAt(targetIdx)?.wanted) {
            peekedIndex = (peekedIndex === targetIdx) ? -1 : targetIdx;
        }
        else if (event.key === Qt.Key_F && targetIdx >= 0 && cells.itemAt(targetIdx)?.wanted) {
            const w = cells.itemAt(targetIdx).window;
            if (w && !w.deleted)
                w.fullScreen = !w.fullScreen;
            leave();
        }
        else if (event.key === Qt.Key_M && targetIdx >= 0 && cells.itemAt(targetIdx)?.wanted) {
            const w = cells.itemAt(targetIdx).window;
            if (w && !w.deleted)
                w.minimized = !w.minimized;
            chosen = -1;
            peekedIndex = -1;
        }
        else if ((event.key === Qt.Key_W || event.key === Qt.Key_Delete || event.key === Qt.Key_Backspace)
                 && targetIdx >= 0 && cells.itemAt(targetIdx)?.wanted) {
            const w = cells.itemAt(targetIdx).window;
            if (w && !w.deleted)
                w.closeWindow();
            chosen = -1;
            peekedIndex = -1;
        }
        else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                 && targetIdx >= 0 && cells.itemAt(targetIdx)?.wanted) {
            const w = cells.itemAt(targetIdx).window;
            if (w && !w.deleted)
                pick(w);
        }
        else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9 && view.all) {
            const idx = event.key - Qt.Key_1;
            if (idx < KWin.Workspace.desktops.length) {
                KWin.Workspace.currentDesktop = KWin.Workspace.desktops[idx];
                leave();
            }
        }
        else event.accepted = false;
    }

    // KWin's colors are the color scheme's: dark when its window color is, accent from highlight.
    SystemPalette { id: system }
    Binding { target: Theme; property: "dark"; value: system.window.hslLightness < 0.5 }
    function loadA11yPrefs() {
        try {
            const base = StandardPaths.writableLocation(StandardPaths.GenericConfigLocation);
            if (!base) return;
            const url = base + "/ambrosia/settings.json";
            const xhr = new XMLHttpRequest();
            xhr.open("GET", url);
            xhr.onreadystatechange = function() {
                if (xhr.readyState !== XMLHttpRequest.DONE || !xhr.responseText || xhr.responseText.length > (8 << 20)) return;
                try {
                    const data = JSON.parse(xhr.responseText);
                    if (!data || typeof data !== "object") return;
                    if (typeof data.reduceTransparency === "boolean") Theme.reduceTransparency = data.reduceTransparency;
                    if (typeof data.increaseContrast === "boolean") Theme.increaseContrast = data.increaseContrast;
                    if (typeof data.showBorders === "boolean") Theme.showBorders = data.showBorders;
                    if (typeof data.differentiateWithoutColor === "boolean") Theme.differentiateWithoutColor = data.differentiateWithoutColor;
                    if (typeof data.glassTint === "number" && Number.isFinite(data.glassTint))
                        Theme.glassTint = Math.max(0, Math.min(1, data.glassTint));
                } catch (e) {}
            };
            xhr.send();
        } catch (e) {}
    }
    Component.onCompleted: loadA11yPrefs()
    Connections {
        target: view.mission
        function onShownChanged() { if (view.mission.shown) view.loadA11yPrefs(); }
    }
    Binding {
        target: Theme
        property: "accentName"
        value: {
            const want = system.highlight;
            let best = "blue", distance = 1e9;
            for (const name of ["blue", "purple", "pink", "red", "orange", "honey", "green", "graphite"]) {
                const c = Theme.lightColors.accents[name].bg;
                const d = (c.r - want.r) ** 2 + (c.g - want.g) ** 2 + (c.b - want.b) ** 2;
                if (d < distance) { distance = d; best = name; }
            }
            return best;
        }
    }

    KWin.WindowModel { id: everyWindow }

    // What is on this screen and not minimized, wallpaper and bars included.
    KWin.WindowFilterModel {
        id: onScreen
        windowModel: everyWindow
        screenName: view.screen.name
        minimizedWindows: false
    }

    // Whether a window is the wallpaper (the shell's lowest layer), and
    // whether it is something that stays put above the windows: the menu
    // bar, the Dock, a banner.
    function isBackdrop(window) {
        return window.desktopWindow || window.layer === 0;
    }
    function isFixture(window) {
        return !isBackdrop(window) && window.skipSwitcher && (window.dock || window.layer >= 3);
    }

    Repeater {
        model: onScreen

        delegate: KWin.WindowThumbnail {
            required property QtObject window
            // Read once: a window's layer says nothing when it changes,
            // and a binding that read it would be warned about each time.
            property bool backdrop: false
            property bool fixture: false
            Component.onCompleted: {
                backdrop = view.isBackdrop(window);
                fixture = view.isFixture(window);
            }

            wId: window.internalId
            x: window.x - view.screen.geometry.x
            y: window.y - view.screen.geometry.y
            width: window.width
            height: window.height
            z: backdrop ? 0 : 4
            visible: backdrop || fixture
        }
    }

    // Glass behind those pictures of the bar and the Dock: the wallpaper
    // again, blurred, in each of their panes (FixtureGlass.qml, which needs
    // Ambrosia's glass effect; without it nothing loads and nothing shows).
    Repeater {
        model: onScreen

        delegate: Loader {
            required property QtObject window

            x: window.x - view.screen.geometry.x
            y: window.y - view.screen.geometry.y
            z: 3
            Component.onCompleted: {
                if (view.isFixture(window))
                    setSource("FixtureGlass.qml", { window: window, windows: onScreen, view: view });
            }
        }
    }

    // A click beside the windows leaves, on the Dock or the menu bar too
    // (their pictures take no clicks).
    MouseArea {
        anchors.fill: parent
        z: 1
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: view.leave()
    }

    // One app's windows stand out from a darkened desktop.
    Rectangle {
        anchors.fill: parent
        z: 1
        color: "black"
        opacity: view.all ? 0 : 0.4 * view.spread
        visible: opacity > 0
    }

    // The windows. Drawn a little smaller, toward the Dock, while the
    // desktops' strip shows pictures and so takes more room.
    Item {
        id: stage

        readonly property real squeeze: 1 - (bar.height - bar.closedHeight) / Math.max(1, view.room.height)

        anchors.fill: parent
        z: 2
        transform: Scale {
            origin.x: view.room.x + view.room.width / 2
            origin.y: view.room.y + view.room.height
            xScale: stage.squeeze
            yScale: stage.squeeze
        }

        ExpoLayout {
            id: expo

            // Room for the desktops' strip.
            readonly property int under: view.all ? bar.closedHeight : 0

            x: view.room.x
            y: view.room.y + under
            width: view.room.width
            height: view.room.height - under
            placementMode: ExpoLayout.Rows

            Repeater {
                id: cells

                model: KWin.WindowFilterModel {
                    windowModel: everyWindow
                    screenName: view.screen.name
                    desktop: view.all ? KWin.Workspace.currentDesktop : undefined
                    minimizedWindows: !view.all
                    windowType: KWin.WindowFilterModel.Normal | KWin.WindowFilterModel.Dialog
                }

                delegate: ExpoCell {
                    id: cell

                    required property QtObject window
                    required property int index
                    // The shell's own surfaces are windows to KWin too.
                    readonly property bool wanted: !window.skipSwitcher
                        && (view.all || window.resourceClass === view.mission.appClass)
                    readonly property bool chosen: view.chosen === index
                    readonly property bool settled: view.spread === 1

                    layout: expo
                    shouldLayout: wanted
                    partialActivationFactor: view.spread
                    naturalX: window.x - view.screen.geometry.x
                    naturalY: window.y - view.screen.geometry.y
                    naturalWidth: window.width
                    naturalHeight: window.height
                    persistentKey: window.internalId
                    bottomMargin: Theme.size.mission.gap + Theme.size.mission.label

                    // A window that closes or opens meanwhile: the others
                    // glide to their new places.
                    Behavior on x { enabled: cell.settled && !view.mission.reduceMotion; NumberAnimation { duration: view.mission.duration; easing.type: Easing.OutQuart } }
                    Behavior on y { enabled: cell.settled && !view.mission.reduceMotion; NumberAnimation { duration: view.mission.duration; easing.type: Easing.OutQuart } }
                    Behavior on width { enabled: cell.settled && !view.mission.reduceMotion; NumberAnimation { duration: view.mission.duration; easing.type: Easing.OutQuart } }
                    Behavior on height { enabled: cell.settled && !view.mission.reduceMotion; NumberAnimation { duration: view.mission.duration; easing.type: Easing.OutQuart } }

                    contentItem: Item {
                        id: face

                        // How small the window is drawn.
                        readonly property real ratio: cell.window.width > 0 ? width / cell.window.width : 1
                        readonly property bool lit: (over.hovered || cell.chosen) && cell.settled && !carry.active
                        // How far it has been carried from its place.
                        property real dx: carry.active ? carry.activeTranslation.x : 0
                        property real dy: carry.active ? carry.activeTranslation.y : 0
                        Behavior on dx { enabled: !carry.active && !view.mission.reduceMotion; NumberAnimation { duration: Theme.spring.snappy.duration; easing.type: Easing.OutCubic } }
                        Behavior on dy { enabled: !carry.active && !view.mission.reduceMotion; NumberAnimation { duration: Theme.spring.snappy.duration; easing.type: Easing.OutCubic } }

                        readonly property bool peeked: view.peekedIndex === cell.index && cell.settled && !carry.active
                        parent: stage
                        visible: cell.wanted
                        z: carry.active || dx !== 0 || dy !== 0 ? 100000 : (peeked ? 99999 : cell.window.stackingOrder)
                        // A minimized window has no place to fly from.
                        opacity: cell.window.minimized ? view.spread : 1
                        scale: peeked ? Math.min(1.35, Math.max(1.18, 0.85 / Math.max(0.25, face.ratio))) : 1.0
                        Behavior on scale { enabled: !view.mission.reduceMotion; NumberAnimation { duration: Theme.spring.snappy.duration; easing.type: Easing.OutCubic } }
                        transform: Translate { x: face.dx; y: face.dy }

                        RectangularShadow {
                            anchors.fill: parent
                            radius: Theme.radius.window * face.ratio
                            blur: 48 * Math.max(0.5, face.ratio)
                            offset.y: 16 * Math.max(0.5, face.ratio)
                            color: Qt.rgba(0, 0, 0, 0.3)
                            opacity: cell.window.minimized ? 1 : Math.min(1, view.spread * 2)
                        }

                        KWin.WindowThumbnail {
                            anchors.fill: parent
                            wId: cell.window.internalId
                        }

                        // The window the pointer or the arrows are on (or targeted for Split View).
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: -Theme.size.mission.ring
                            radius: Theme.radius.window * face.ratio + Theme.size.mission.ring
                            color: "transparent"
                            border.width: Theme.size.mission.ring
                            border.color: Theme.accent.bg
                            visible: face.lit || (view.carrying && view.splitTargetIndex === cell.index)
                        }

                        // Frosted Split View badge when dragging another window over this one.
                        Rectangle {
                            visible: view.carrying && view.splitTargetIndex === cell.index
                            anchors.centerIn: parent
                            width: splitBadgeText.implicitWidth + 24
                            height: 30
                            radius: 15
                            color: Theme.dark ? Qt.rgba(0.14, 0.14, 0.16, 0.86) : Qt.rgba(1, 1, 1, 0.88)
                            border.width: 1
                            border.color: Theme.accent.bg
                            z: 5
                            Text {
                                id: splitBadgeText
                                anchors.centerIn: parent
                                text: {
                                    const loc = String(Qt.locale().name || "");
                                    if (/^ko(?:$|[_-])/i.test(loc)) return "화면 분할";
                                    if (/^ar(?:$|[_-])/i.test(loc)) return "العرض المقسّم";
                                    return "Split View";
                                }
                                color: Theme.color.label.primary
                                font.family: Theme.uiFont
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                            }
                        }

                        WindowLabel {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: parent.bottom
                            anchors.topMargin: Theme.size.mission.gap
                            // One app's windows are told apart by their names.
                            visible: (face.lit || !view.all) && !carry.active
                            opacity: view.all ? 1 : view.spread
                            maxWidth: Math.max(parent.width, 240)
                            text: cell.window.caption
                            icon: Kirigami.Icon { anchors.fill: parent; source: cell.window.icon }
                        }

                        HoverHandler {
                            id: over
                            onHoveredChanged: {
                                if (hovered) {
                                    view.chosen = -1;
                                    view.hoveredIndex = cell.index;
                                } else if (view.hoveredIndex === cell.index) {
                                    view.hoveredIndex = -1;
                                }
                            }
                        }

                        TapHandler { gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: view.pick(cell.window) }
                        TapHandler {
                            acceptedButtons: Qt.MiddleButton
                            gesturePolicy: TapHandler.ReleaseWithinBounds
                            onTapped: if (cell.window && !cell.window.deleted) cell.window.closeWindow()
                        }

                        // Carried onto a desktop in the strip (or onto + to create a
                        // new desktop, or onto another window for Split View), the
                        // window moves there; let go anywhere else it comes back.
                        DragHandler {
                            id: carry
                            target: null
                            enabled: view.all && cell.settled
                            grabPermissions: PointerHandler.CanTakeOverFromAnything
                            onActiveTranslationChanged: {
                                if (!active) return;
                                const at = centroid.scenePosition;
                                const overBar = at.y >= bar.y && at.y <= bar.y + bar.height;
                                bar.plusDropHighlight = overBar && bar.isOverPlus(at.x - bar.x, at.y - bar.y);
                                view.splitTargetIndex = overBar ? -1 : view.cellIndexAtScene(at.x, at.y, cell.index);
                            }
                            onActiveChanged: {
                                view.carrying = active;
                                if (active) return;
                                bar.plusDropHighlight = false;
                                const targetIdx = view.splitTargetIndex;
                                view.splitTargetIndex = -1;
                                const at = centroid.scenePosition;
                                if (bar.isOverPlus(at.x - bar.x, at.y - bar.y)) {
                                    if (!cell.window || cell.window.deleted) return;
                                    KWin.Workspace.createDesktop(KWin.Workspace.desktops.length, "");
                                    const created = KWin.Workspace.desktops[KWin.Workspace.desktops.length - 1];
                                    if (created && !cell.window.deleted)
                                        cell.window.desktops = [created];
                                    return;
                                }
                                const row = bar.indexAt(at.x - bar.x, at.y - bar.y);
                                const desktop = row >= 0 ? KWin.Workspace.desktops[row] : null;
                                if (desktop && desktop !== KWin.Workspace.currentDesktop && cell.window && !cell.window.deleted) {
                                    cell.window.desktops = [desktop];
                                    return;
                                }
                                if (targetIdx >= 0 && cell.window && !cell.window.deleted) {
                                    const other = cells.itemAt(targetIdx);
                                    if (other && other.wanted && other.window && !other.window.deleted)
                                        view.enterSplitView(other.window, cell.window);
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // The desktops. Out of the way while one app's windows are shown.
    SpacesBar {
        id: bar
        reduceMotion: view.mission.reduceMotion

        // Once the pointer has been on it, it stays open, as a Mac's does.
        property bool visited: false

        z: 3
        y: view.room.y - (1 - view.spread) * closedHeight
        width: parent.width
        height: implicitHeight
        visible: view.all
        opacity: view.spread
        aspect: view.width / Math.max(1, view.height)
        open: visited || view.carrying
        spaces: KWin.Workspace.desktops.map(desktop => ({
            name: (KWin.Workspace.desktops.length === 1 && desktop.name === "Desktop 1") ? "Desktop" : desktop.name,
            current: desktop === KWin.Workspace.currentDesktop,
            desktop: desktop,
        }))

        HoverHandler { onHoveredChanged: if (hovered) bar.visited = true }

        onPicked: index => {
            if (index >= 0 && index < KWin.Workspace.desktops.length)
                KWin.Workspace.currentDesktop = KWin.Workspace.desktops[index];
            view.leave();
        }
        onRemoved: index => {
            if (KWin.Workspace.desktops.length > 1 && index >= 0 && index < KWin.Workspace.desktops.length)
                KWin.Workspace.removeDesktop(KWin.Workspace.desktops[index]);
        }
        onAdded: KWin.Workspace.createDesktop(KWin.Workspace.desktops.length, "")
        onReordered: (fromIndex, toIndex) => {
            const desks = KWin.Workspace.desktops;
            if (fromIndex < 0 || toIndex < 0 || fromIndex >= desks.length || toIndex >= desks.length || fromIndex === toIndex)
                return;
            // Build oldIndex -> newIndex map so moving Space `fromIndex` to `toIndex`
            // shifts every window's desktop assignment and keeps the active Space in place.
            const order = [];
            for (let i = 0; i < desks.length; i++) order.push(i);
            const moved = order.splice(fromIndex, 1)[0];
            order.splice(toIndex, 0, moved);
            const destForOld = new Map();
            for (let newIdx = 0; newIdx < order.length; newIdx++)
                destForOld.set(desks[order[newIdx]], desks[newIdx]);

            const wins = KWin.Workspace.windowList();
            for (let i = 0; i < wins.length; i++) {
                const w = wins[i];
                if (!w || w.deleted || w.onAllDesktops || !w.desktops || w.desktops.length === 0)
                    continue;
                const mapped = w.desktops.map(d => destForOld.get(d) ?? d);
                w.desktops = mapped;
            }
            const nextCur = destForOld.get(KWin.Workspace.currentDesktop);
            if (nextCur)
                KWin.Workspace.currentDesktop = nextCur;
        }

        // The wallpaper again, blurred, where the bar is.
        backdrop: Item {
            visible: !Theme.reduceTransparency
            Repeater {
                model: onScreen

                delegate: Loader {
                    required property QtObject window

                    x: window.x - view.screen.geometry.x - bar.x
                    y: window.y - view.screen.geometry.y - bar.y
                    active: false
                    Component.onCompleted: active = view.isBackdrop(window)
                    sourceComponent: KWin.WindowThumbnail {
                        wId: window.internalId
                        width: window.width
                        height: window.height
                        layer.enabled: true
                        layer.effect: MultiEffect {
                            blurEnabled: true
                            blur: 1
                            blurMax: 64
                            saturation: Theme.dark ? 0.33 : Math.min(1, Theme.material.regular.saturate - 1)
                        }
                    }
                }
            }
        }

        // A desktop in small: the wallpaper and the windows on it.
        shot: Item {
            id: small

            readonly property QtObject desktop: (parent && parent.entry) ? parent.entry.desktop : null

            Item {
                width: view.width
                height: view.height
                scale: small.width / Math.max(1, view.width)
                transformOrigin: Item.TopLeft

                Repeater {
                    model: KWin.WindowFilterModel {
                        windowModel: everyWindow
                        screenName: view.screen.name
                        desktop: small.desktop
                        minimizedWindows: false
                    }

                    delegate: KWin.WindowThumbnail {
                        required property QtObject window
                        property bool backdrop: false
                        Component.onCompleted: backdrop = view.isBackdrop(window)

                        wId: window.internalId
                        x: window.x - view.screen.geometry.x
                        y: window.y - view.screen.geometry.y
                        width: window.width
                        height: window.height
                        z: backdrop ? -1 : window.stackingOrder
                        visible: backdrop || !window.skipSwitcher
                    }
                }
            }
        }
    }
}
