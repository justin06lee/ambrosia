import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Effects
import org.kde.taskmanager as TaskManager
import Ambrosia

// Force Quit Applications, matched pixel-for-pixel to macOS 26 (⌥⌘Esc):
// 370x310 solid utility window (radius 16) with active red/green and
// disabled yellow traffic lights, bold title at x=84, dynamic instruction
// text, sharp 1pt bordered scroll list well (22pt full-bleed rows, 16x16
// icons), Command-Option-Escape hint, and full-capsule #246ef7 button.
Item {
    id: panel
    LayoutMirroring.enabled: Tr.isRtl
    LayoutMirroring.childrenInherit: true

    readonly property Region blurArea: Region { item: panel; radius: 16 }
    signal dragMoved(real dx, real dy)
    // The apps with a window, as { row, name, icon, appId }, read when this opens.
    property var running: []
    property int current: 0
    property int anchor: 0
    property var selectedIndices: []
    property bool zoomed: false
    property string typed: ""
    onCurrentChanged: ensureVisible()
    Timer {
        id: clearTyped
        interval: 900
        onTriggered: panel.typed = ""
    }
    function isSelected(idx) {
        return selectedIndices.indexOf(idx) >= 0;
    }
    function selectedApps() {
        const list = [];
        for (let i = 0; i < selectedIndices.length; i++) {
            const idx = selectedIndices[i];
            if (idx >= 0 && idx < running.length) list.push(running[idx]);
        }
        if (list.length === 0 && current >= 0 && current < running.length)
            list.push(running[current]);
        return list;
    }
    function isFilesApp(app) {
        if (!app) return false;
        return app.appId === "org.ambrosia.files" || app.name === "Files" || app.name === "Finder";
    }
    readonly property bool isFiles: {
        const sel = selectedApps();
        return sel.length === 1 && isFilesApp(sel[0]);
    }
    readonly property color ground: Theme.dark ? "#222121" : "#ffffff"
    readonly property color ink: Theme.dark ? "#e8e8e8" : "#2c2c2c"
    readonly property color titleInk: Theme.dark ? "#a5a5a5" : "#575757"
    readonly property color wellBorder: (Theme.increaseContrast || Theme.showBorders) ? "#8c8c8c" : (Theme.dark ? "#3a3a3a" : "#e8e8e8")
    readonly property color selFill: Theme.accentName === "blue"
        ? (Theme.dark ? "#0059d1" : "#0064e1")
        : Theme.accent.bg

    function refresh(keepSelection) {
        if (!Apps.tasks) {
            running = [];
            current = -1;
            anchor = 0;
            selectedIndices = [];
            return;
        }
        const keyOf = (app) => app ? (app.appId !== "" ? ("id:" + app.appId) : ("name:" + app.name)) : "";
        const prevSelectedKeys = keepSelection ? selectedApps().map(keyOf) : [];
        const prevKey = keepSelection && running[current] ? keyOf(running[current]) : "";
        const list = [];
        for (let row = 0; row < Apps.tasks.rowCount(); row++) {
            if (Apps.windowsOf(row).length === 0) continue;
            const index = Apps.tasks.makeModelIndex(row);
            const appId = Apps.get(index, TaskManager.AbstractTasksModel.AppId) || "";
            const name = Apps.get(index, TaskManager.AbstractTasksModel.AppName) || Apps.get(index, Qt.DisplayRole) || "";
            const entry = Apps.entryFor(appId, name);
            list.push({ row: row, appId: appId, name: entry?.name || name, icon: entry?.icon ?? "",
                        active: !!Apps.get(index, TaskManager.AbstractTasksModel.IsActive) });
        }
        // As a Mac's: by name, the file manager always last, the app in
        // front chosen.
        const files = (app) => isFilesApp(app);
        list.sort((a, b) => (files(a) - files(b)) || a.name.localeCompare(b.name, undefined, { sensitivity: "base" }));
        running = list;
        if (keepSelection && prevKey !== "") {
            const idx = list.findIndex(app => keyOf(app) === prevKey);
            current = idx >= 0 ? idx : Math.max(0, Math.min(current, list.length - 1));
            const nextSel = [];
            for (let i = 0; i < list.length; i++) {
                if (prevSelectedKeys.indexOf(keyOf(list[i])) >= 0) nextSel.push(i);
            }
            selectedIndices = nextSel.length > 0 ? nextSel : (list.length > 0 ? [current] : []);
            anchor = Math.max(0, Math.min(anchor, Math.max(0, list.length - 1)));
        } else {
            current = Math.max(0, list.findIndex(app => app.active));
            anchor = current;
            selectedIndices = list.length > 0 ? [current] : [];
        }
    }
    function selectSingle(idx) {
        if (running.length === 0) return;
        const clamped = Math.max(0, Math.min(running.length - 1, idx));
        current = clamped;
        anchor = clamped;
        selectedIndices = [clamped];
    }
    function selectRange(idx) {
        if (running.length === 0) return;
        const clamped = Math.max(0, Math.min(running.length - 1, idx));
        current = clamped;
        const lo = Math.min(anchor, clamped);
        const hi = Math.max(anchor, clamped);
        const out = [];
        for (let i = lo; i <= hi; i++) out.push(i);
        selectedIndices = out;
    }
    function toggleSelect(idx) {
        if (running.length === 0) return;
        const clamped = Math.max(0, Math.min(running.length - 1, idx));
        current = clamped;
        anchor = clamped;
        const next = selectedIndices.slice();
        const pos = next.indexOf(clamped);
        if (pos >= 0 && next.length > 1) next.splice(pos, 1);
        else if (pos < 0) next.push(clamped);
        next.sort((a, b) => a - b);
        selectedIndices = next;
    }
    function selectAll() {
        const out = [];
        for (let i = 0; i < running.length; i++) out.push(i);
        selectedIndices = out;
    }
    function move(step, extend) {
        if (running.length === 0) return;
        const next = Math.max(0, Math.min(running.length - 1, current + step));
        if (extend) selectRange(next);
        else selectSingle(next);
    }
    function jump(index, extend) {
        if (running.length === 0) return;
        const next = Math.max(0, Math.min(running.length - 1, index));
        if (extend) selectRange(next);
        else selectSingle(next);
    }
    function typeAhead(ch) {
        const c = String(ch ?? "").trim().toLowerCase();
        if (!c || running.length === 0) return;
        typed += c;
        clearTyped.restart();
        let idx = running.findIndex(app => app.name.toLowerCase().startsWith(typed));
        if (idx < 0 && typed.length > 1) {
            typed = c;
            idx = running.findIndex(app => app.name.toLowerCase().startsWith(typed));
        }
        if (idx >= 0) selectSingle(idx);
    }
    function ensureVisible() {
        if (current < 0 || list.height <= 0) return;
        const rowY = 2 + current * 22;
        const rowH = 22;
        if (rowY < list.contentY)
            list.contentY = rowY;
        else if (rowY + rowH > list.contentY + list.height)
            list.contentY = Math.max(0, rowY + rowH - list.height);
    }
    function resolveLiveRow(app) {
        if (!Apps.tasks || !app) return -1;
        for (let row = 0; row < Apps.tasks.rowCount(); row++) {
            if (Apps.windowsOf(row).length === 0) continue;
            const index = Apps.tasks.makeModelIndex(row);
            const appId = Apps.get(index, TaskManager.AbstractTasksModel.AppId) || "";
            if (app.appId !== "" && appId === app.appId) return row;
            if (app.appId === "") {
                const name = Apps.get(index, TaskManager.AbstractTasksModel.AppName) || Apps.get(index, Qt.DisplayRole) || "";
                const entry = Apps.entryFor(appId, name);
                if ((entry?.name || name) === app.name) return row;
            }
        }
        return -1;
    }
    function performForceQuit(targets) {
        let relaunchFiles = false;
        for (let i = 0; i < targets.length; i++) {
            const app = targets[i];
            if (isFilesApp(app)) relaunchFiles = true;
            const liveRow = resolveLiveRow(app);
            if (liveRow >= 0) Apps.forceQuit(liveRow);
        }
        if (relaunchFiles) {
            Quickshell.execDetached(["sh", "-c", "sleep 0.35 && exec ambrosia-files"]);
            if (targets.length === 1) Popups.forceQuitOpen = false;
        }
    }
    function accept(immediate) {
        const targets = selectedApps();
        if (targets.length === 0) return;
        if (targets.length === 1 && isFilesApp(targets[0])) {
            performForceQuit(targets);
            return;
        }
        if (immediate) {
            performForceQuit(targets);
            return;
        }
        const title = targets.length === 1
            ? Tr.fmt("Do you want to force “%1” to quit?", targets[0].name)
            : Tr.fmt("Do you want to force %1 apps to quit?", targets.length);
        const fallbackScreen = (Quickshell.screens && Quickshell.screens.length > 0) ? Quickshell.screens[0] : null;
        const scr = Popups.forceQuitScreen ?? Popups.screen ?? fallbackScreen;
        if (!scr) {
            performForceQuit(targets);
            return;
        }
        Popups.confirm(scr, {
            title: title,
            text: Tr.t("You will lose any unsaved changes."),
            accept: Tr.t("Force Quit"),
            action: () => panel.performForceQuit(targets),
        });
    }

    onVisibleChanged: {
        if (visible) {
            zoomed = false;
            refresh(false);
        }
    }

    Timer {
        interval: 1500
        repeat: true
        running: panel.visible
        onTriggered: panel.refresh(true)
    }

    width: 370
    height: zoomed ? Math.max(310, Math.min(540, 152 + Math.max(7, running.length) * 22 + 8)) : 310
    Accessible.role: Accessible.Dialog
    Accessible.name: Tr.t("Force Quit Applications")

    // Soft macOS 26 floating utility window shadow.
    Rectangle {
        anchors.fill: parent
        radius: 16
        color: panel.ground
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "#000000"
            shadowOpacity: Theme.dark ? 0.55 : 0.28
            shadowBlur: 1.0
            shadowVerticalOffset: 10
            blurMax: 48
        }
    }

    Rectangle {
        id: frame
        anchors.fill: parent
        radius: 16
        color: panel.ground
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (Theme.dark ? "#8c8a8a" : "#8c8c8c") : "transparent"
        clip: true

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // Title bar (32pt): red active, yellow disabled, green active, bold title at leading 84pt.
        Item {
            id: titleBar
            width: parent.width
            height: 32
            readonly property bool lightsHovered: closeHit.containsMouse || zoomHit.containsMouse || Theme.differentiateWithoutColor

            MouseArea {
                anchors.fill: parent
                z: -1
                property real startX: 0
                property real startY: 0
                onPressed: (mouse) => { startX = mouse.x; startY = mouse.y; }
                onPositionChanged: (mouse) => {
                    if (pressed)
                        panel.dragMoved(mouse.x - startX, mouse.y - startY);
                }
                onDoubleClicked: panel.zoomed = !panel.zoomed
            }

            // Red close orb (leading 9, y=9, 14x14) — macOS 27.3 spherical glass gradient.
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 9
                y: 9
                width: 14
                height: 14
                radius: 7
                color: "transparent"
                Accessible.role: Accessible.Button
                Accessible.name: Tr.t("Close")
                Rectangle {
                    visible: Theme.dark
                    anchors.fill: parent
                    radius: width / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#f7c4bb" }
                        GradientStop { position: 0.26; color: "#c93d33" }
                        GradientStop { position: 0.74; color: "#c93d33" }
                        GradientStop { position: 1.0; color: "#f7c4bb" }
                    }
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 1
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#f8645a" }
                            GradientStop { position: 0.45; color: "#f65246" }
                            GradientStop { position: 1.0; color: "#ef6a61" }
                        }
                    }
                }
                Rectangle {
                    visible: !Theme.dark
                    anchors.fill: parent
                    radius: width / 2
                    border.width: 0.85
                    border.color: "#dc5047"
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#fd6860" }
                        GradientStop { position: 0.48; color: "#fc726a" }
                        GradientStop { position: 1.0; color: "#f7928c" }
                    }
                }
                MouseArea {
                    id: closeHit
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: Popups.forceQuitOpen = false
                }
                Text {
                    visible: titleBar.lightsHovered
                    anchors.centerIn: parent
                    text: "×"
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    color: "#4c0000"
                }
            }
            // Yellow minimize orb: disabled in macOS Force Quit Applications (leading 32, y=9).
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 32
                y: 9
                width: 14
                height: 14
                radius: 7
                color: "transparent"
                Rectangle {
                    visible: Theme.dark
                    anchors.fill: parent
                    radius: width / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#b2b2b1" }
                        GradientStop { position: 0.28; color: "#555451" }
                        GradientStop { position: 0.72; color: "#52514e" }
                        GradientStop { position: 1.0; color: "#aeaead" }
                    }
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 1
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#5b5a58" }
                            GradientStop { position: 1.0; color: "#504f4c" }
                        }
                    }
                }
                Rectangle {
                    visible: !Theme.dark
                    anchors.fill: parent
                    radius: width / 2
                    border.width: 0.75
                    border.color: "#d2d1d5"
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#efeff0" }
                        GradientStop { position: 0.55; color: "#ebebee" }
                        GradientStop { position: 1.0; color: "#ececf1" }
                    }
                }
            }
            // Green zoom orb (leading 55, y=9, 14x14).
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 55
                y: 9
                width: 14
                height: 14
                radius: 7
                color: "transparent"
                Accessible.role: Accessible.Button
                Accessible.name: Tr.t("Zoom")
                Rectangle {
                    visible: Theme.dark
                    anchors.fill: parent
                    radius: width / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#b0f690" }
                        GradientStop { position: 0.26; color: "#209400" }
                        GradientStop { position: 0.74; color: "#209400" }
                        GradientStop { position: 1.0; color: "#b0f690" }
                    }
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 1
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#44c316" }
                            GradientStop { position: 0.45; color: "#02bc00" }
                            GradientStop { position: 1.0; color: "#4fc33a" }
                        }
                    }
                }
                Rectangle {
                    visible: !Theme.dark
                    anchors.fill: parent
                    radius: width / 2
                    border.width: 0.85
                    border.color: "#44ac20"
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#59c923" }
                        GradientStop { position: 0.48; color: "#6bd241" }
                        GradientStop { position: 1.0; color: "#9ee082" }
                    }
                }
                MouseArea {
                    id: zoomHit
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: panel.zoomed = !panel.zoomed
                }
                Text {
                    visible: titleBar.lightsHovered
                    anchors.centerIn: parent
                    text: "+"
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    color: "#004d00"
                }
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 84
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: Tr.t("Force Quit Applications")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Bold
                font.variableAxes: ({ "opsz": 13 })
                color: panel.titleInk
                renderType: Text.NativeRendering
            }
        }

        // Dynamic instruction copy matching macOS 27.3 verbatim.
        Text {
            anchors { left: parent.left; leftMargin: 20; right: parent.right; rightMargin: 20 }
            y: 52.5
            horizontalAlignment: Text.AlignLeft
            wrapMode: Text.Wrap
            lineHeightMode: Text.FixedHeight
            lineHeight: 16
            text: panel.isFiles
                ? Tr.t("If an app doesn’t respond for a while, select its name and click Relaunch.")
                : Tr.t("If an app doesn’t respond for a while, select its name and click Force Quit.")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Tr.isArabic ? 0 : 0.04
            font.variableAxes: ({ "opsz": 13 })
            color: panel.ink
            renderType: Text.NativeRendering
        }

        // Sharp 1pt bordered scroll well (x=20, y=92, 330x158 at rest, radius 0).
        Rectangle {
            id: well
            x: 20
            y: 92
            width: 330
            height: panel.height - 152
            radius: 0
            color: panel.ground
            border.width: 1
            border.color: panel.wellBorder

            Text {
                visible: panel.running.length === 0
                anchors.centerIn: parent
                text: Tr.t("No apps are open")
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: panel.titleInk
                renderType: Text.NativeRendering
            }

            Flickable {
                id: list
                anchors.fill: parent
                anchors.margins: 1
                contentHeight: rows.height
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Controls.ScrollBar.vertical: Controls.ScrollBar {
                    id: vbar
                    width: 12
                    topPadding: 3
                    bottomPadding: 3
                    leftPadding: 2
                    rightPadding: 2
                    policy: list.contentHeight > list.height ? Controls.ScrollBar.AlwaysOn : Controls.ScrollBar.AlwaysOff
                    background: Rectangle {
                        anchors.fill: parent
                        anchors.margins: 2
                        radius: 4
                        color: Theme.dark ? "#2a2929" : "#f3f3f3"
                    }
                    contentItem: Rectangle {
                        implicitWidth: 8
                        radius: 4
                        color: Theme.dark ? "#8f8e8d" : "#8a8a8a"
                        opacity: vbar.pressed ? 1.0 : 0.96
                    }
                }

                Column {
                    id: rows
                    width: list.width - (list.contentHeight > list.height ? 12 : 0)
                    topPadding: 2

                    Repeater {
                        model: panel.running
                        Rectangle {
                            id: row
                            required property var modelData
                            required property int index
                            readonly property bool chosen: panel.selectedIndices.indexOf(index) >= 0
                            width: rows.width
                            height: 22
                            radius: 0
                            color: chosen ? panel.selFill : "transparent"
                            Accessible.role: Accessible.ListItem
                            Accessible.name: row.modelData.name
                            Accessible.selected: row.chosen

                            AppTile {
                                id: tile
                                anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                                width: 16
                                height: 16
                                tiled: Theme.tileIcons.includes(row.modelData.icon)
                                iconStyle: Settings.iconStyle
                                accentColor: Theme.accent.bg
                                IconImage {
                                    anchors.fill: parent
                                    source: Quickshell.iconPath(Apps.iconName(row.modelData.icon), "application-x-executable")
                                }
                            }
                            Text {
                                anchors {
                                    left: tile.right
                                    leftMargin: 6
                                    right: parent.right
                                    rightMargin: 12
                                    verticalCenter: parent.verticalCenter
                                }
                                horizontalAlignment: Text.AlignLeft
                                text: row.modelData.name
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                font.family: Theme.uiFont
                                font.pixelSize: 13
                                font.variableAxes: ({ "opsz": 13 })
                                color: row.chosen ? "#ffffff" : panel.ink
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                anchors.fill: parent
                                onPressed: mouse => {
                                    if (mouse.modifiers & Qt.ShiftModifier)
                                        panel.selectRange(row.index);
                                    else if (mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier))
                                        panel.toggleSelect(row.index);
                                    else
                                        panel.selectSingle(row.index);
                                }
                                onDoubleClicked: {
                                    const liveRow = panel.resolveLiveRow(row.modelData);
                                    if (liveRow >= 0) Apps.activate(liveRow);
                                }
                            }
                        }
                    }
                }
            }
        }

        // Bottom-left shortcut hint.
        Text {
            anchors { left: parent.left; leftMargin: 20; right: quit.left; rightMargin: 12 }
            y: panel.height - 43.5
            horizontalAlignment: Text.AlignLeft
            wrapMode: Text.Wrap
            lineHeightMode: Text.FixedHeight
            lineHeight: 13
            text: Tr.t("You can open this window by pressing\nCommand-Option-Escape.")
            font.family: Theme.uiFont
            font.pixelSize: 10
            font.weight: 400
            font.variableAxes: ({ "opsz": 10 })
            color: panel.ink
            renderType: Text.NativeRendering
        }

        // Bottom-right full-capsule primary button (h=28, r=14, true sRGB #007aff).
        Rectangle {
            id: quit
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: panel.height - 44
            width: Math.max(84, quitLabel.implicitWidth + 20)
            height: 28
            radius: 14
            activeFocusOnTab: panel.running.length > 0
            opacity: panel.running.length > 0 ? 1.0 : 0.45
            color: quitHit.pressed ? Theme.accent.pressed : (Theme.accentName === "blue" ? "#007aff" : Theme.accent.bg)
            Accessible.role: Accessible.Button
            Accessible.name: panel.isFiles ? Tr.t("Relaunch") : Tr.t("Force Quit")
            Keys.onSpacePressed: (event) => { if (panel.running.length > 0) { panel.accept(false); event.accepted = true; } }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (panel.running.length > 0) { panel.accept((event.modifiers & Qt.AltModifier) !== 0); event.accepted = true; } }
            Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (panel.running.length > 0) { panel.accept((event.modifiers & Qt.AltModifier) !== 0); event.accepted = true; } }
            Rectangle {
                visible: quit.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: 17
                color: "transparent"
                border.width: 2
                border.color: Theme.accent.bg
            }

            Text {
                id: quitLabel
                anchors.centerIn: parent
                text: panel.isFiles ? Tr.t("Relaunch") : Tr.t("Force Quit")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.DemiBold
                font.variableAxes: ({ "opsz": 13 })
                color: Theme.accent.fg
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: quitHit
                anchors.fill: parent
                enabled: panel.running.length > 0
                onClicked: mouse => panel.accept((mouse.modifiers & Qt.AltModifier) !== 0)
            }
        }
    }
}
