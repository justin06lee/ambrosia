import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Ambrosia
import org.ambrosia.glass
import "icons.js" as Icons
import "focus_schedule.mjs" as FocusSched

// The control center: one capsule module per control, on a grid of
// size.controlCenter.unit cells, floating on a pure blur with no panel.
// Opening and closing follow choreography.controlCenter: the modules fade in
// together and the on-states light up a beat later; closing drops the
// on-states first, then fades the modules.
Item {
    id: cc
    LayoutMirroring.enabled: Tr.isRtl
    LayoutMirroring.childrenInherit: true

    property bool open: false
    // Up while open and while fading out.
    readonly property bool shown: open || fade.running || modules.opacity > 0
    readonly property Region blurArea: Region { item: cc; radius: Theme.radius.controlCenter }
    readonly property var blurAreas: [
        wifiMod.blurArea, btMod.blurArea, nowPlaying.blurArea,
        airdropMod.blurArea, stageMod.blurArea, mirrorMod.blurArea,
        darkMod.blurArea, nightMod.blurArea, focusMod.blurArea,
        displayMod.blurArea, sound.blurArea, editControlsMod.blurArea
    ]

    // macOS 27.3 Control Center uses crystal-clear Liquid Glass capsules with
    // luminous specular meniscus rims and pure white typography in Dark and Light.
    readonly property color ccInk: Qt.rgba(1, 1, 1, 0.96)
    readonly property color ccSubInk: Theme.dark ? Qt.rgba(1, 1, 1, 0.80) : Qt.rgba(1, 1, 1, 0.90)
    readonly property color ccGlassTint: Theme.dark ? Qt.rgba(1, 1, 1, 0.06) : Qt.rgba(0.05, 0.07, 0.12, 0.18)
    readonly property color ccRimColor: Qt.rgba(1, 1, 1, Theme.dark ? 0.54 : 0.86)
    readonly property color ccEdgeColor: Qt.rgba(0, 0, 0, Theme.dark ? 0.18 : 0.08)

    // Measured directly on live macOS 27.3 Golden Gate (mac27-cc-dark-srgb.png):
    // 63pt cells, 13pt gap (76pt pitch), 14pt pad, 24pt Edit Controls pill 17pt below Sound.
    readonly property int unit: 63
    readonly property int gap: 13
    readonly property int pad: Theme.size.controlCenter.padding
    readonly property int rowCount: 6
    readonly property int editControlsGap: 17
    readonly property int editControlsHeight: 24
    // Lit on-states; off while closing and until a beat after opening.
    property bool lit: false
    // Keyboard focus index (-1 at rest so zero visual change until keyboard navigation).
    property int focusIndex: -1
    readonly property int moduleCount: 12
    // Live active PipeWire microphone & camera capture apps (drives top macOS Privacy capsule; 0 px when idle).
    readonly property var micApps: {
        const out = [];
        for (const node of Pipewire.nodes?.values ?? []) {
            if (!node || !node.isStream || node.isSink || !node.audio) continue;
            const nm = String(node.properties?.["application.name"] || node.nickname || node.description || node.name || "").trim();
            if (!nm || /monitor|ambrosia/i.test(nm)) continue;
            if (!out.includes(nm)) out.push(nm);
        }
        return out;
    }
    readonly property var cameraApps: {
        const out = [];
        for (const node of Pipewire.nodes?.values ?? []) {
            if (!node || !node.isStream || node.isSink || node.audio) continue;
            const mc = String(node.properties?.["media.class"] || "");
            if (mc !== "Stream/Input/Video") continue;
            const nm = String(node.properties?.["application.name"] || node.nickname || node.description || node.name || "").trim();
            if (!nm || /ambrosia|spectacle|kwin/i.test(nm)) continue;
            if (!out.includes(nm)) out.push(nm);
        }
        return out;
    }
    readonly property bool privacyActive: cameraApps.length > 0 || micApps.length > 0 || Popups.recordingActive
    readonly property color privacyColor: cameraApps.length > 0 ? "#30d158" : micApps.length > 0 ? "#ff9500" : "#af52de"
    readonly property string privacySummary: {
        if (cameraApps.length > 0 && micApps.length > 0) {
            const merged = cameraApps.slice();
            for (const m of micApps) if (!merged.includes(m)) merged.push(m);
            return Tr.fmt("Camera & Mic · %1", merged.join(", "));
        }
        if (cameraApps.length > 0) return Tr.fmt("Camera · %1", cameraApps.join(", "));
        if (micApps.length > 0) return Tr.fmt("Microphone · %1", micApps.join(", "));
        if (Popups.recordingActive) return Tr.t("Screen Recording Active");
        return "";
    }
    readonly property int privacyOffset: privacyActive ? 36 : 0
    readonly property real popoverX: Tr.isRtl ? 160 : ((QsWindow.window?.width ?? 1440) - 160)

    width: 4 * unit + 3 * gap + 2 * pad
    height: privacyOffset + rowCount * unit + (rowCount - 1) * gap + editControlsGap + editControlsHeight + 2 * pad
    visible: shown
    Accessible.role: Accessible.Dialog
    Accessible.name: Tr.t("Control Center")

    function cell(column, row) {
        return Qt.point(pad + column * (unit + gap), privacyOffset + pad + row * (unit + gap));
    }
    function span(cells) {
        return cells * unit + (cells - 1) * gap;
    }

    function moveFocus(delta) {
        if (focusIndex < 0) {
            focusIndex = delta >= 0 ? 0 : moduleCount - 1;
            return;
        }
        focusIndex = (focusIndex + delta + moduleCount) % moduleCount;
    }

    function jumpFocus(first) {
        focusIndex = first ? 0 : moduleCount - 1;
    }

    function toggleMute() {
        if (sound.sink?.audio)
            sound.sink.audio.muted = !sound.sink.audio.muted;
    }
    function openModuleMenu(menuBarKey, settingsPane, settingsTitle, gx, gy) {
        const items = [];
        if (menuBarKey !== "") {
            const hidden = Array.from(Settings.menuBarHidden ?? []);
            const isHidden = hidden.includes(menuBarKey);
            items.push({
                text: isHidden ? Tr.t("Show in Menu Bar") : Tr.t("Hide from Menu Bar"),
                action: () => {
                    const cur = Array.from(Settings.menuBarHidden ?? []);
                    Settings.menuBarHidden = cur.includes(menuBarKey)
                        ? cur.filter(x => x !== menuBarKey)
                        : cur.concat([menuBarKey]);
                }
            });
            if (menuBarKey === "focus" || menuBarKey === "nowplaying" || menuBarKey === "sound" || menuBarKey === "hearing" || menuBarKey === "mirror" || menuBarKey === "display") {
                const always = Array.from(Settings.menuBarAlways ?? []);
                const isAlways = always.includes(menuBarKey);
                items.push({
                    text: Tr.t("Always Show in Menu Bar"),
                    checked: isAlways,
                    action: () => {
                        const cur = Array.from(Settings.menuBarAlways ?? []);
                        Settings.menuBarAlways = cur.includes(menuBarKey)
                            ? cur.filter(x => x !== menuBarKey)
                            : cur.concat([menuBarKey]);
                        if (!isAlways) {
                            const h = Array.from(Settings.menuBarHidden ?? []);
                            if (h.includes(menuBarKey))
                                Settings.menuBarHidden = h.filter(x => x !== menuBarKey);
                        }
                    }
                });
            }
            items.push({ separator: true });
        }
        if (settingsPane !== "")
            items.push({ text: settingsTitle, action: () => { Popups.close(); Session.settings(settingsPane); } });
        items.push({ text: Tr.t("Menu Bar Settings…"), action: () => { Popups.close(); Session.settings("menubar"); } });
        const screen = QsWindow.window?.screen ?? Popups.screen ?? (Quickshell.screens && Quickshell.screens.length > 0 ? Quickshell.screens[0] : null);
        if (!screen) return;
        const x = Math.max(8, Math.min((screen?.width ?? 1440) - 220, gx));
        Popups.openMenu(screen, "cc-mod-" + (menuBarKey || settingsPane), items, x, Math.max(8, gy));
    }

    function stepHorizontal(delta) {
        if (focusIndex < 0) {
            focusIndex = 0;
            return;
        }
        switch (focusIndex) {
        case 0:
            if (delta > 0) wifiMod.opened();
            break;
        case 1:
            if (delta > 0) btMod.opened();
            break;
        case 2:
            if (delta > 0) {
                const pt = nowPlaying.mapToItem(null, nowPlaying.width / 2, 0);
                Popups.toggleStatusPopover(QsWindow.window?.screen ?? null, "nowplaying", pt.x);
            }
            break;
        case 3:
            if (delta > 0) airdropMod.opened();
            break;
        case 8:
            if (delta > 0) focusMod.opened();
            break;
        case 9:
            if (Brightness.available)
                Brightness.set(Math.max(0.05, Math.min(1, Brightness.value + (delta > 0 ? 0.05 : -0.05))));
            break;
        case 10:
            if (sound.sink?.audio) {
                const cur = sound.sink.audio.muted ? 0 : sound.sink.audio.volume;
                const next = Math.max(0, Math.min(1, cur + (delta > 0 ? 0.05 : -0.05)));
                sound.sink.audio.muted = next <= 0.005;
                sound.sink.audio.volume = next;
                Session.sound("audio-volume-change");
            }
            break;
        case 11:
            Popups.close();
            Session.settings("menubar");
            break;
        default:
            moveFocus(delta > 0 ? 1 : -1);
            break;
        }
    }

    function activateFocused(isReturn) {
        if (focusIndex < 0) {
            focusIndex = 0;
            return;
        }
        switch (focusIndex) {
        case 0:
            if (isReturn) wifiMod.opened(); else wifiMod.toggled();
            break;
        case 1:
            if (isReturn) btMod.opened(); else if (btMod.enabled) btMod.toggled();
            break;
        case 2:
            if (nowPlaying.player && !isReturn && nowPlaying.player.canTogglePlaying) {
                nowPlaying.player.togglePlaying();
            } else {
                const pt = nowPlaying.mapToItem(null, nowPlaying.width / 2, 0);
                Popups.toggleStatusPopover(QsWindow.window?.screen ?? null, "nowplaying", pt.x);
            }
            break;
        case 3:
            if (isReturn) airdropMod.opened(); else airdropMod.toggled();
            break;
        case 4:
            stageMod.toggled();
            break;
        case 5:
            mirrorMod.toggled();
            break;
        case 6:
            darkMod.toggled();
            break;
        case 7:
            nightMod.toggled();
            break;
        case 8:
            if (isReturn) focusMod.opened(); else focusMod.toggled();
            break;
        case 9:
            if (Brightness.available)
                Brightness.set(Brightness.value < 0.5 ? 0.8 : 0.3);
            break;
        case 10:
            if (isReturn) sound.endClicked();
            else sound.lowIconClicked();
            break;
        case 11:
            Popups.close();
            Session.settings("menubar");
            break;
        }
    }

    onOpenChanged: {
        lit = false;
        focusIndex = -1;
        if (open) {
            Brightness.refresh();
            lightUp.restart();
        }
    }
    Timer {
        id: lightUp
        interval: Theme.choreography.controlCenter.lightUpDelay
        onTriggered: cc.lit = true
    }

    // Clicks between modules land here, not on the Overlay behind.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    Item {
        id: modules
        anchors.fill: parent
        opacity: cc.open ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                id: fade
                duration: Settings.reduceMotion ? 0 : (cc.open ? Theme.choreography.controlCenter.fadeIn : Theme.choreography.controlCenter.fadeOut)
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [...Theme.fade.curve, 1, 1]
            }
        }

        // macOS 27 live Privacy Indicator banner (Camera green / Mic orange / Screen purple; 0 px when idle).
        Item {
            id: micBanner
            visible: cc.privacyActive
            x: cc.pad
            y: cc.pad
            width: cc.width - 2 * cc.pad
            height: visible ? 28 : 0

            Glass {
                anchors.fill: parent
                material: "clear"
                radius: 14
                tint: cc.ccGlassTint
                rimColor: cc.ccRimColor
                edgeColor: cc.ccEdgeColor
                ring: true
            }
            Rectangle {
                anchors.fill: parent
                anchors.margins: 1.5
                visible: !Theme.dark
                radius: 12.5
                color: Qt.rgba(0.04, 0.06, 0.10, Theme.increaseContrast ? 0.44 : 0.30)
            }
            Row {
                anchors.centerIn: parent
                spacing: 6
                Rectangle {
                    width: 8
                    height: 8
                    radius: Theme.differentiateWithoutColor && cc.cameraApps.length === 0 ? 1.5 : 4
                    rotation: Theme.differentiateWithoutColor && cc.cameraApps.length === 0 && cc.micApps.length === 0 ? 45 : 0
                    anchors.verticalCenter: parent.verticalCenter
                    color: cc.privacyColor
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: cc.privacySummary
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: cc.ccInk
                    elide: Text.ElideRight
                    width: Math.min(implicitWidth, micBanner.width - 36)
                }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    Popups.close();
                    Session.settings("privacy");
                }
            }
        }

        // Wi-Fi
        Pill {
            id: wifiMod
            focused: cc.focusIndex === 0
            position: cc.cell(0, 0)
            icon: "wifi"
            title: Tr.t("Wi-Fi")
            on: Networking.wifiEnabled
            readonly property var device: (Networking.devices?.values ?? []).find(d => d && d.type === DeviceType.Wifi) ?? null
            readonly property var network: (device?.networks?.values ?? []).find(n => n && n.connected) ?? null
            detail: !Networking.wifiEnabled ? Tr.t("Off") : network ? network.name : Tr.t("Not Connected")
            onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
            onOpened: Popups.toggleStatusPopover(QsWindow.window?.screen ?? null, "wifi", cc.popoverX)
            onAltOpened: { Popups.close(); Session.settings("wifi"); }
            onRightOpened: (gx, gy) => cc.openModuleMenu("wifi", "wifi", Tr.t("Wi‑Fi Settings…"), gx, gy)
        }

        // Bluetooth
        Pill {
            id: btMod
            focused: cc.focusIndex === 1
            position: cc.cell(0, 1)
            icon: "bluetooth"
            title: Tr.t("Bluetooth")
            readonly property var adapter: Bluetooth.defaultAdapter
            readonly property var device: (Bluetooth.devices?.values ?? []).find(d => d && d.connected) ?? null
            on: adapter?.enabled ?? false
            enabled: adapter !== null
            detail: !adapter ? Tr.t("Unavailable") : !adapter.enabled ? Tr.t("Off") : device ? (device.name || device.address || Tr.t("Connected")) : Tr.t("On")
            onToggled: { if (adapter) adapter.enabled = !adapter.enabled; }
            onOpened: Popups.toggleStatusPopover(QsWindow.window?.screen ?? null, "bluetooth", cc.popoverX)
            onAltOpened: { Popups.close(); Session.settings("bluetooth"); }
            onRightOpened: (gx, gy) => cc.openModuleMenu("bluetooth", "bluetooth", Tr.t("Bluetooth Settings…"), gx, gy)
        }

        // Now Playing
        Module {
            id: nowPlaying
            focused: cc.focusIndex === 2
            readonly property point position: cc.cell(2, 0)
            readonly property var player: (Mpris.players?.values ?? []).find(p => p && p.isPlaying) ?? (Mpris.players?.values ?? [])[0] ?? null
            x: position.x
            y: position.y
            width: cc.span(2)
            height: cc.span(2)
            radius: 32

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        const pt = nowPlaying.mapToItem(null, mouse.x, mouse.y);
                        cc.openModuleMenu("nowplaying", "sound", Tr.t("Sound Settings…"), pt.x, pt.y);
                        return;
                    }
                    const pt = nowPlaying.mapToItem(null, nowPlaying.width / 2, 0);
                    Popups.toggleStatusPopover(QsWindow.window?.screen ?? null, "nowplaying", pt.x);
                }
            }

            // Translucent rounded album-art placeholder when idle, real art when playing (macOS 27.3).
            Item {
                id: art
                anchors.left: parent.left
                anchors.leftMargin: 15
                y: 14
                width: 42
                height: 42

                Rectangle {
                    anchors.fill: parent
                    radius: 10
                    color: Qt.rgba(1, 1, 1, 0.12)
                    border.width: 0.75
                    border.color: Qt.rgba(1, 1, 1, 0.18)
                    visible: nowPlaying.player === null
                }

                Repeater {
                    model: nowPlaying.player !== null ? Theme.color.shadow.control.layers : []

                    RectangularShadow {
                        required property var modelData
                        x: modelData.x
                        y: modelData.y
                        width: art.width
                        height: art.height
                        radius: 12
                        blur: modelData.blur
                        color: Qt.alpha(Theme.color.shadow.control.color, modelData.opacity)
                    }
                }
                Shape {
                    anchors.fill: parent
                    visible: nowPlaying.player !== null
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: "transparent"
                        fillGradient: LinearGradient {
                            x2: art.width
                            y2: art.height
                            GradientStop { position: 0; color: Theme.color.palette.yellow }
                            GradientStop { position: 0.55; color: Theme.color.palette.orange }
                            GradientStop { position: 1; color: Theme.color.palette.pink }
                        }
                        PathSvg { path: Icons.rect(0, 0, art.width, art.height, 12) }
                    }
                }
                ClippingRectangle {
                    anchors.fill: parent
                    visible: nowPlaying.player !== null
                    radius: 12
                    color: "transparent"

                    Image {
                        anchors.fill: parent
                        source: {
                            const u = String(nowPlaying.player?.trackArtUrl ?? "");
                            return /^(?:https?|file):\/\//i.test(u) ? u : "";
                        }
                        sourceSize: Qt.size(128, 128)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        visible: status === Image.Ready
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: nowPlaying.player?.canRaise ?? false
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        if (nowPlaying.player) nowPlaying.player.raise();
                        Popups.close();
                    }
                }
            }

            Column {
                anchors.left: parent.left
                anchors.leftMargin: 15
                anchors.right: parent.right
                anchors.rightMargin: 15
                y: nowPlaying.player !== null ? 66 : 74

                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    text: nowPlaying.player?.trackTitle || Tr.t("Not Playing")
                    style: Theme.text.headline
                    color: cc.ccInk
                    elide: Text.ElideRight
                }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    visible: text !== ""
                    text: nowPlaying.player?.trackArtist ?? ""
                    style: Theme.text.caption
                    color: cc.ccSubInk
                    elide: Text.ElideRight
                }
            }

            Row {
                id: transport
                LayoutMirroring.enabled: false
                LayoutMirroring.childrenInherit: true
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 15; rightMargin: 15; bottomMargin: 13 }
                spacing: (width - 28 - 34 - 28) / 2
                enabled: nowPlaying.player !== null

                Transport { icon: "back"; size: 28; enabled: nowPlaying.player?.canGoPrevious ?? false; onClicked: { if (nowPlaying.player) nowPlaying.player.previous(); } }
                Transport {
                    icon: nowPlaying.player?.isPlaying ? "pause" : "play"
                    size: 34
                    enabled: nowPlaying.player?.canTogglePlaying ?? false
                    onClicked: { if (nowPlaying.player) nowPlaying.player.togglePlaying(); }
                }
                Transport { icon: "forward"; size: 28; enabled: nowPlaying.player?.canGoNext ?? false; onClicked: { if (nowPlaying.player) nowPlaying.player.next(); } }
            }
        }

        // AirDrop / local sharing
        Pill {
            id: airdropMod
            focused: cc.focusIndex === 3
            position: cc.cell(0, 2)
            icon: "airdrop"
            glyph: 26
            title: Tr.t("AirDrop")
            on: Settings.airdrop !== "off"
            detail: Settings.airdrop === "off" ? Tr.t("Off") : Settings.airdrop === "everyone" ? Tr.t("Everyone") : Tr.t("Contacts\nOnly")
            onToggled: Settings.airdrop = Settings.airdrop === "off" ? "contacts" : "off"
            onOpened: Popups.toggleStatusPopover(QsWindow.window?.screen ?? null, "airdrop", cc.popoverX)
            onAltOpened: { Popups.close(); Session.settings("sharing"); }
            onRightOpened: (gx, gy) => cc.openModuleMenu("airdrop", "sharing", Tr.t("AirDrop & Handoff Settings…"), gx, gy)
        }

        // Stage Manager
        Circle {
            id: stageMod
            focused: cc.focusIndex === 4
            position: cc.cell(2, 2)
            icon: "stageManager"
            accessibleTitle: Tr.t("Stage Manager")
            iconSize: 38
            on: Settings.stageManager
            monochromeOn: true
            onToggled: Settings.stageManager = !Settings.stageManager
            onAltOpened: { Popups.close(); Session.settings("dock"); }
            onRightOpened: (gx, gy) => cc.openModuleMenu("", "dock", Tr.t("Desktop & Dock Settings…"), gx, gy)
        }

        // Screen Mirroring
        Circle {
            id: mirrorMod
            focused: cc.focusIndex === 5
            position: cc.cell(3, 2)
            icon: "screenMirroring"
            accessibleTitle: Tr.t("Screen Mirroring")
            iconSize: 36
            on: Quickshell.screens.length > 1
            onToggled: Popups.toggleStatusPopover(QsWindow.window?.screen ?? null, "displays", cc.popoverX)
            onAltOpened: { Popups.close(); Session.settings("displays"); }
            onRightOpened: (gx, gy) => cc.openModuleMenu("mirror", "displays", Tr.t("Display Settings…"), gx, gy)
        }

        // Appearance (Dark / Light)
        Circle {
            id: darkMod
            focused: cc.focusIndex === 6
            position: cc.cell(0, 3)
            icon: "contrast"
            accessibleTitle: Tr.t("Dark Mode")
            iconSize: 28
            on: Settings.dark
            monochromeOn: true
            onToggled: Appearance.setDark(!Settings.dark)
            onAltOpened: { Popups.close(); Session.settings("appearance"); }
            onRightOpened: (gx, gy) => cc.openModuleMenu("", "appearance", Tr.t("Appearance Settings…"), gx, gy)
        }

        // Night Shift
        Circle {
            id: nightMod
            focused: cc.focusIndex === 7
            position: cc.cell(1, 3)
            icon: "nightlight"
            accessibleTitle: Tr.t("Night Shift")
            on: Appearance.nightLight
            onToggled: Appearance.setNightLight(!Appearance.nightLight)
            onAltOpened: { Popups.close(); Session.settings("displays"); }
            onRightOpened: (gx, gy) => cc.openModuleMenu("", "displays", Tr.t("Night Shift Settings…"), gx, gy)
        }

        // Focus: Do Not Disturb holds notification banners back.
        Pill {
            id: focusMod
            focused: cc.focusIndex === 8
            position: cc.cell(2, 3)
            icon: "moonSolid"
            glyph: 21
            title: Tr.t("Focus")
            detail: !on ? "" : (Settings.dndUntil > Date.now()
                ? Tr.fmt("Until %1", Qt.formatTime(new Date(Settings.dndUntil), Settings.clock24 ? "HH:mm" : "h:mm\u202FAP"))
                : Tr.t(FocusSched.activeFocusLabel(Settings.doNotDisturb, Settings.focusMode, Settings.focusCustomList)))
            on: Settings.doNotDisturb
            onToggled: {
                Settings.doNotDisturb = !Settings.doNotDisturb;
                if (!Settings.doNotDisturb) {
                    Settings.dndUntil = 0;
                    Settings.focusMode = "";
                } else if (Settings.focusMode === "") {
                    Settings.focusMode = "dnd";
                }
            }
            onOpened: Popups.toggleStatusPopover(QsWindow.window?.screen ?? null, "focus", cc.popoverX)
            onAltOpened: { Popups.close(); Session.settings("focus"); }
            onRightOpened: (gx, gy) => cc.openModuleMenu("focus", "focus", Tr.t("Focus Settings…"), gx, gy)
        }

        // Display brightness: macOS 27.3 Golden Gate removed the right-end monitor
        // button so the track runs full width between sunMin and sunMax.
        Bar {
            id: displayMod
            focused: cc.focusIndex === 9
            position: cc.cell(0, 4)
            title: Tr.t("Display")
            sliderEnabled: Brightness.available
            value: Brightness.available ? Brightness.value : 0
            lowIcon: "sunMin"
            highIcon: "sunMax"
            endButton: ""
            onMoved: value => { if (Brightness.available) Brightness.set(value); }
            onLowIconClicked: { if (Brightness.available) Brightness.set(Math.max(0.05, Brightness.value - 0.1)); }
            onHighIconClicked: { if (Brightness.available) Brightness.set(Math.min(1, Brightness.value + 0.1)); }
            onAltOpened: { Popups.close(); Session.settings("displays"); }
            onRightOpened: (gx, gy) => cc.openModuleMenu("display", "displays", Tr.t("Display Settings…"), gx, gy)
        }

        // Sound, and its output at the end.
        Bar {
            id: sound
            focused: cc.focusIndex === 10
            readonly property var sink: Pipewire.defaultAudioSink
            position: cc.cell(0, 5)
            title: Tr.t("Sound")
            sliderEnabled: !!sink?.audio
            value: sink?.audio?.muted ? 0 : (sink?.audio?.volume ?? 0)
            lowIcon: sink?.audio?.muted ? "speakerOff" : "speakerLow"
            highIcon: "speakerHigh"
            endButton: "airplayAudio"
            onMoved: value => {
                if (!sink?.audio) return;
                sink.audio.muted = value <= 0.001;
                sink.audio.volume = value;
            }
            onReleased: {
                if (sink?.audio && !sink.audio.muted && sink.audio.volume > 0.001)
                    Session.sound("audio-volume-change");
            }
            onLowIconClicked: { if (sink?.audio) sink.audio.muted = !sink.audio.muted; }
            onHighIconClicked: {
                if (!sink?.audio) return;
                sink.audio.muted = false;
                sink.audio.volume = Math.min(1, sink.audio.volume + 0.1);
                Session.sound("audio-volume-change");
            }
            onEndClicked: Popups.toggleStatusPopover(QsWindow.window?.screen ?? null, "sound", cc.popoverX)
            onAltOpened: { Popups.close(); Session.settings("sound"); }
            onRightOpened: (gx, gy) => cc.openModuleMenu("sound", "sound", Tr.t("Sound Settings…"), gx, gy)

            PwObjectTracker { objects: [sound.sink] }
        }

        // Centered macOS 27.3 "Edit Controls" Liquid Glass pill (24 pt tall, 17 pt below Sound).
        Module {
            id: editControlsMod
            focused: cc.focusIndex === 11
            width: Math.max(102, editControlsLabel.implicitWidth + 28)
            height: cc.editControlsHeight
            x: Math.round((cc.width - width) / 2)
            y: cc.cell(0, 5).y + cc.unit + cc.editControlsGap
            radius: height / 2
            Accessible.role: Accessible.Button
            Accessible.name: Tr.t("Edit Controls")

            Label {
                id: editControlsLabel
                anchors.centerIn: parent
                text: Tr.t("Edit Controls")
                font.pixelSize: 12
                font.weight: Font.Medium
                color: cc.ccInk
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        const pt = editControlsMod.mapToItem(null, mouse.x, mouse.y);
                        cc.openModuleMenu("", "menubar", Tr.t("Menu Bar & Control Center Settings…"), pt.x, pt.y);
                        return;
                    }
                    Popups.close();
                    Session.settings("menubar");
                }
            }
        }
    }

    // Soft floating elevation for Control Center modules, passed to Glass.shadow
    // so Glass's hole-cutout keeps the shadow strictly outside the glass pane.
    readonly property QtObject moduleShadow: QtObject {
        readonly property color color: "#000000"
        readonly property var layers: [{ x: 0, y: 4, blur: 18, spread: 0, opacity: Theme.dark ? 0.14 : 0.12 }]
    }

    // A module: a floating Liquid Glass capsule with hole-cutout drop shadow
    // and crystal-clear specular meniscus rim (no container backdrop blur).
    component Module: Item {
        id: mod
        property real radius: Theme.radius.module
        property bool focused: false
        readonly property Region blurArea: Region { item: mod; radius: mod.radius }

        Glass {
            anchors.fill: parent
            material: "clear"
            tint: cc.ccGlassTint
            rimColor: cc.ccRimColor
            edgeColor: cc.ccEdgeColor
            radius: mod.radius
            shadow: cc.moduleShadow
            ring: true
        }
        // Light contrast scrim inset inside the specular rim so white typography
        // and disabled tiles remain legible even over a pure #ffffff window while
        // keeping the bright specular meniscus rim crisp.
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1.5
            visible: !Theme.dark
            radius: Math.max(0, mod.radius - 1.5)
            color: Qt.rgba(0.04, 0.06, 0.10, Theme.increaseContrast ? 0.44 : 0.30)
        }
        // Crisp luminous specular top/bottom glass catch-light matching macOS 27.3 Control Center capsules.
        Rectangle {
            anchors.fill: parent
            radius: mod.radius
            color: "transparent"
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, Theme.dark ? 0.28 : 0.46)
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: -3
            z: 5
            visible: mod.focused
            radius: mod.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: Theme.accent.bg
        }
    }

    // A round toggle: on is a solid white circle with accent glyph (matching
    // macOS 26 Control Center in both Dark and Light); off is translucent glass.
    component Toggle: Rectangle {
        id: toggle
        property string icon
        property bool on
        property real glyph: 18
        signal clicked

        readonly property bool showOn: on && cc.lit
        width: Theme.size.controlCenter.toggle
        height: width
        radius: width / 2
        color: showOn ? "#ffffff" : Qt.rgba(1, 1, 1, 0.18)
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: showOn ? Theme.accent.bg : Qt.rgba(1, 1, 1, 0.48)
        scale: (!Settings.reduceMotion && toggleArea.pressed) ? 0.92 : 1
        Behavior on color { ColorAnimation { duration: (!Settings.reduceMotion && cc.lit) ? Theme.choreography.controlCenter.lightUp : 0 } }
        Behavior on scale { enabled: !Settings.reduceMotion; SpringAnimation { spring: 8; damping: 0.5 } }

        Icon {
            anchors.centerIn: parent
            name: toggle.icon
            size: toggle.glyph
            color: toggle.showOn ? Theme.accent.bg : cc.ccInk
        }
        MouseArea {
            id: toggleArea
            anchors.fill: parent
            onClicked: toggle.clicked()
        }
    }

    // Toggle, title and detail on a two-cell capsule. The toggle switches it;
    // the rest of the capsule opens its settings.
    component Pill: Module {
        id: pill
        property point position
        property string icon
        property real glyph: 18
        property string title
        property string detail
        property bool on
        signal toggled
        signal opened
        signal altOpened
        signal rightOpened(real gx, real gy)

        x: position.x
        y: position.y
        width: cc.span(2)
        height: cc.unit

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => {
                if (mouse.button === Qt.RightButton) {
                    const pt = pill.mapToItem(null, mouse.x, mouse.y);
                    pill.rightOpened(pt.x, pt.y);
                    return;
                }
                if (mouse.modifiers & Qt.AltModifier) pill.altOpened();
                else pill.opened();
            }
        }
        Toggle {
            id: pillToggle
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            icon: pill.icon
            glyph: pill.glyph
            on: pill.on
            opacity: pill.enabled ? 1 : (Theme.dark ? 0.55 : 0.72)
            onClicked: pill.toggled()
        }
        Column {
            anchors { left: pillToggle.right; right: parent.right; leftMargin: 7; rightMargin: 10; verticalCenter: parent.verticalCenter }
            opacity: pill.enabled ? 1 : (Theme.dark ? 0.62 : 0.80)

            Label {
                width: parent.width
                horizontalAlignment: Text.AlignLeft
                text: pill.title
                style: Theme.text.headline
                color: cc.ccInk
                elide: Text.ElideRight
            }
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignLeft
                visible: text !== ""
                text: pill.detail
                style: Theme.text.caption
                color: cc.ccSubInk
                lineHeightMode: Text.FixedHeight
                lineHeight: 13
                elide: Text.ElideRight
            }
        }
    }

    // A one-cell round Liquid Glass control: floating clear glass when off,
    // solid white disc with black/accent glyph when on (matching macOS 26).
    component Circle: Item {
        id: circ
        property point position
        property string icon
        property string accessibleTitle: ""
        property real iconSize: 22
        property bool on
        property bool monochromeOn: false
        property bool focused: false
        signal toggled
        signal altOpened
        signal rightOpened(real gx, real gy)

        readonly property bool showOn: on && cc.lit
        readonly property Region blurArea: Region { item: circ; radius: circ.width / 2 }
        x: position.x
        y: position.y
        width: cc.unit
        height: cc.unit
        Accessible.role: Accessible.Button
        Accessible.name: circ.accessibleTitle || circ.icon
        Accessible.checked: circ.on
        scale: (!Settings.reduceMotion && circArea.pressed) ? 0.92 : 1
        Behavior on scale { enabled: !Settings.reduceMotion; SpringAnimation { spring: 8; damping: 0.5 } }

        Rectangle {
            anchors.fill: parent
            anchors.margins: -3
            z: 5
            visible: circ.focused
            radius: (circ.width + 6) / 2
            color: "transparent"
            border.width: 2.5
            border.color: Theme.accent.bg
        }

        Glass {
            anchors.fill: parent
            visible: !circ.showOn
            material: "clear"
            tint: cc.ccGlassTint
            rimColor: cc.ccRimColor
            edgeColor: cc.ccEdgeColor
            radius: circ.width / 2
            shadow: cc.moduleShadow
            ring: true
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1.5
            visible: !circ.showOn && !Theme.dark
            radius: Math.max(0, circ.width / 2 - 1.5)
            color: Qt.rgba(0.05, 0.06, 0.10, 0.13)
        }
        Rectangle {
            anchors.fill: parent
            visible: !circ.showOn
            radius: circ.width / 2
            color: "transparent"
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, Theme.dark ? 0.28 : 0.46)
        }

        RectangularShadow {
            visible: circ.showOn
            x: 0
            y: 4
            width: circ.width
            height: circ.height
            radius: circ.width / 2
            blur: 18
            color: Qt.rgba(0, 0, 0, Theme.dark ? 0.14 : 0.12)
        }

        Rectangle {
            anchors.fill: parent
            visible: circ.showOn
            radius: circ.width / 2
            color: "#ffffff"
        }

        Icon {
            anchors.centerIn: parent
            name: circ.icon
            size: circ.iconSize
            color: circ.showOn
                ? (circ.monochromeOn ? "#000000" : Theme.accent.bg)
                : cc.ccInk
        }
        MouseArea {
            id: circArea
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => {
                if (mouse.button === Qt.RightButton) {
                    const pt = circ.mapToItem(null, mouse.x, mouse.y);
                    circ.rightOpened(pt.x, pt.y);
                    return;
                }
                if (mouse.modifiers & Qt.AltModifier) circ.altOpened();
                else circ.toggled();
            }
        }
    }

    component Transport: Item {
        id: transportButton
        property string icon
        property real size
        signal clicked
        width: size
        height: size
        Accessible.role: Accessible.Button
        Accessible.name: transportButton.icon
        opacity: enabled ? 1 : (Theme.dark ? 0.45 : 0.62)
        scale: (!Settings.reduceMotion && transportArea.pressed) ? 0.9 : 1
        Behavior on scale { enabled: !Settings.reduceMotion; SpringAnimation { spring: 8; damping: 0.5 } }

        Icon {
            anchors.centerIn: parent
            name: transportButton.icon
            size: transportButton.size
            color: cc.ccInk
        }
        MouseArea {
            id: transportArea
            anchors.fill: parent
            hoverEnabled: true
            onClicked: transportButton.clicked()
        }
    }

    // A titled slider across the grid, the title over it, both centered in
    // the module. Drag or click the track to set it. `endButton` puts a round
    // button at its end, as Display & Sound's outputs.
    component Bar: Module {
        id: barModule
        property point position
        property string title
        property real value
        property bool sliderEnabled: true
        property string lowIcon
        property string highIcon
        property string endButton
        signal moved(real value)
        signal released()
        signal lowIconClicked
        signal highIconClicked
        signal endClicked
        signal altOpened
        signal rightOpened(real gx, real gy)

        x: position.x
        y: position.y
        width: cc.span(4)
        height: cc.unit
        radius: 24
        Accessible.role: Accessible.Slider
        Accessible.name: barModule.title

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => {
                if (mouse.button === Qt.RightButton) {
                    const pt = barModule.mapToItem(null, mouse.x, mouse.y);
                    barModule.rightOpened(pt.x, pt.y);
                    return;
                }
                if (mouse.modifiers & Qt.AltModifier) barModule.altOpened();
            }
        }

        Column {
            anchors { left: parent.left; right: parent.right; leftMargin: 17; rightMargin: 14; top: parent.top; topMargin: 10 }
            spacing: 2

            Label {
                width: parent.width
                horizontalAlignment: Text.AlignLeft
                text: barModule.title
                style: Theme.text.headline
                color: cc.ccInk
            }

            Row {
                width: parent.width
                height: 30
                spacing: 8

                Row {
                    id: sliderRow
                    LayoutMirroring.enabled: false
                    LayoutMirroring.childrenInherit: true
                    width: parent.width - (end.visible ? end.width + parent.spacing : 0)
                    height: 30
                    spacing: 8

                    Icon {
                        id: low
                        anchors.verticalCenter: parent.verticalCenter
                        name: barModule.lowIcon
                        size: barModule.lowIcon === "sunMin" ? 17 : 16
                        color: cc.ccInk
                        opacity: (barModule.lowIcon === "sunMin" ? 0.84 : 0.94) * (barModule.sliderEnabled ? 1 : 0.78)

                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -4
                            enabled: barModule.sliderEnabled
                            onClicked: barModule.lowIconClicked()
                        }
                    }

                    Item {
                        id: track
                        anchors.verticalCenter: parent.verticalCenter
                        width: sliderRow.width - low.width - sliderRow.spacing
                            - (high.visible ? high.width + sliderRow.spacing : 0)
                        height: 16

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width
                            height: Theme.size.controlCenter.track
                            radius: height / 2
                            color: Theme.increaseContrast ? Qt.rgba(1, 1, 1, 0.44) : Qt.rgba(1, 1, 1, 0.24)
                            border.width: (Theme.increaseContrast || Theme.showBorders) ? 0.75 : 0
                            border.color: Qt.rgba(1, 1, 1, 0.52)

                            Rectangle {
                                width: parent.width * Math.max(0, Math.min(1, barModule.value))
                                height: parent.height
                                radius: Math.min(width, height) / 2
                                color: "#ffffff"
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            anchors.topMargin: -8
                            anchors.bottomMargin: -8
                            enabled: barModule.sliderEnabled
                            preventStealing: true
                            function set(mouseX) {
                                barModule.moved(Math.max(0, Math.min(1, mouseX / Math.max(1, track.width))));
                            }
                            onPressed: mouse => set(mouse.x)
                            onPositionChanged: mouse => { if (pressed) set(mouse.x); }
                            onReleased: barModule.released()
                            onWheel: wheel => {
                                const dy = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x;
                                if (dy === 0) return;
                                const step = dy > 0 ? 0.05 : -0.05;
                                barModule.moved(Math.max(0, Math.min(1, barModule.value + step)));
                                wheel.accepted = true;
                            }
                        }
                    }

                    Icon {
                        id: high
                        visible: barModule.highIcon !== ""
                        anchors.verticalCenter: parent.verticalCenter
                        name: barModule.highIcon
                        size: barModule.highIcon === "sunMax" ? 20 : 18
                        color: cc.ccInk
                        opacity: barModule.highIcon === "sunMax" ? 0.85 : 0.94

                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -4
                            enabled: barModule.sliderEnabled
                            cursorShape: Qt.PointingHandCursor
                            onClicked: barModule.highIconClicked()
                        }
                    }
                }

                Rectangle {
                    id: end
                    visible: barModule.endButton !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    width: 30
                    height: 30
                    radius: 15
                    color: Qt.rgba(1, 1, 1, 0.16)
                    scale: (!Settings.reduceMotion && endArea.pressed) ? 0.92 : 1
                    Behavior on scale { enabled: !Settings.reduceMotion; SpringAnimation { spring: 8; damping: 0.5 } }

                    Icon {
                        anchors.centerIn: parent
                        name: barModule.endButton
                        size: barModule.endButton === "display" ? 18 : 16
                        color: cc.ccInk
                    }
                    MouseArea {
                        id: endArea
                        anchors.fill: parent
                        onClicked: barModule.endClicked()
                    }
                }
            }
        }
    }
}
