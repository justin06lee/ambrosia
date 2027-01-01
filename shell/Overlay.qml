import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Shapes
import Ambrosia

// A screen's layer for transient UI: menus, the control center, the
// notification center, a Dock stack, the emoji picker and confirmations. While something is open it covers the screen below the menu
// bar, so a click anywhere else closes it and goes no further, as on a Mac.
// The menu bar stays uncovered, so moving along its titles switches menus.
//
// It is a grabbing popup of the menu bar rather than a layer of its own: KWin
// sends a grabbing popup the keys without activating it, so the app's window
// stays active while a menu is open, as a Mac keeps it key. A layer surface
// that takes the keyboard becomes KWin's active window instead.
PopupWindow {
    id: overlay

    // The screen this window was made for (its live `screen` changes as it
    // maps and unmaps, which would loop through `visible`), and its menu bar.
    required property ShellScreen home
    required property PanelWindow bar
    readonly property bool active: home !== null && Popups.kind !== "" && Popups.screen === home

    property bool dismissed: false

    // Up while something is open, and while the control center fades out.
    // Drop immediately when Spotlight opens so a fading xdg_popup grab never
    // steals keyboard focus from Search's exclusive layer surface, and never
    // re-open a compositor-dismissed popup just to play a fade-out.
    visible: home !== null && !Popups.searchOpen && (active || (!dismissed && (controlCenter.shown || notificationCenter.shown)))
    // KWin closes a grabbing popup on its own, as when another window
    // activates; whatever was open on it closes too.
    onClosed: {
        dismissed = true;
        if (active) Popups.close();
    }
    onVisibleChanged: {
        if (!visible && active) {
            dismissed = true;
            Popups.close();
        } else if (visible && active && Popups.kind !== "emoji" && !keys.fielded) {
            keys.forceActiveFocus();
            focusRetry.restart();
            Qt.callLater(() => {
                if (overlay.visible && overlay.active && Popups.kind !== "emoji" && !keys.fielded)
                    keys.forceActiveFocus();
            });
        }
    }
    onActiveChanged: {
        if (active) {
            dismissed = false;
            if (Popups.kind !== "emoji" && !keys.fielded) {
                keys.forceActiveFocus();
                focusRetry.restart();
            }
        } else {
            focusRetry.stop();
        }
    }
    Timer {
        id: focusRetry
        interval: 45
        onTriggered: {
            if (!overlay.active) return;
            if (!overlay.visible) {
                overlay.dismissed = true;
                Popups.close();
                return;
            }
            if (Popups.kind !== "emoji" && !keys.fielded && !keys.activeFocus)
                keys.forceActiveFocus();
        }
    }
    Component.onDestruction: if (Popups.kind !== "" && Popups.screen === home) Popups.close()
    grabFocus: true
    // It spans the whole screen, menu bar included: Qt hands the popup the
    // menu bar's pointer events first, by screen position, and a popup that
    // began below the bar would take a press on a title for one on a menu
    // row. Over the bar it takes no input and holds nothing, so the bar
    // under it works as before.
    anchor.window: bar
    anchor.rect.width: 1
    anchor.rect.height: 1
    anchor.edges: Edges.Top | Edges.Left
    anchor.gravity: Edges.Bottom | Edges.Right
    anchor.adjustment: PopupAdjustment.None
    implicitWidth: home?.width ?? 0
    implicitHeight: home?.height ?? 0
    mask: Region { item: area }
    color: "transparent"

    BackgroundEffect.blurRegion: Region {
        regions: {
            const list = [];
            const lvls = Popups.levels ?? [];
            for (let i = 0; i < lvls.length; i++) {
                const menu = menus.itemAt(i);
                if (menu?.visible) list.push(menu.blurArea);
            }
            if (helpPreviewMenu.visible) list.push(helpPreviewMenu.blurArea);
            if (controlCenter.shown) {
                for (const r of controlCenter.blurAreas) if (r) list.push(r);
            }
            if (notificationCenter.shown) list.push(notificationCenter.blurArea);
            if (confirm.visible) list.push(confirm.blurArea);
            if (emoji.visible) list.push(emoji.blurArea);
            if (stack.visible && stack.blurArea) list.push(stack.blurArea);
            if (tilePopover.visible) list.push(tilePopover.blurArea);
            if (statusPopover.visible) list.push(statusPopover.blurArea);
            if (desktopViewOptions.visible) list.push(desktopViewOptions.blurArea);
            return list;
        }
    }

    // Everything below the menu bar.
    Item {
        id: area
        y: Settings.menuBarHeight
        width: overlay.width
        height: overlay.height - y

        // A click outside whatever is open closes it.
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: Popups.close()
        }

        Item {
            id: keys
            anchors.fill: parent
            // The emoji picker's field takes the keys itself; a menu's
            // field (Help's) hands them here first.
            readonly property bool fielded: Popups.menuOpen && (Popups.levels?.length ?? 0) > 0 && Popups.levels[0]?.search === true
            focus: overlay.active && Popups.kind !== "emoji" && !fielded

            Keys.onReleased: event => {
                if (event.key === Qt.Key_Alt) {
                    Popups.optionHeld = false;
                    if (tilePopover.visible) tilePopover.optionHeld = false;
                    event.accepted = true;
                }
            }
            Keys.onPressed: event => {
                const depth = Popups.menuOpen ? Popups.levels.length : 0;
                const menu = depth > 0 ? menus.itemAt(depth - 1) : null;
                if (event.key === Qt.Key_Alt) {
                    Popups.optionHeld = true;
                    if (tilePopover.visible) tilePopover.optionHeld = true;
                    event.accepted = true;
                    return;
                }
                // In a menu's field a space is typed, and the arrows move
                // in what is typed; with nothing typed they go to the
                // menus beside it.
                if (fielded && depth === 1) {
                    const key = event.key;
                    if (key === Qt.Key_Space || ((key === Qt.Key_Left || key === Qt.Key_Right) && Popups.query !== "")) return;
                }
                if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_C && confirm.visible && !confirm.confirmation?.password) {
                    confirm.copyAlertText();
                    event.accepted = true;
                    return;
                }
                if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                    if (depth > 1) Popups.closeSubmenus(depth - 2);
                    else if (fielded && depth === 1 && Popups.query !== "") Popups.query = "";
                    else if (notificationCenter.open && notificationCenter.handleEscape()) {}
                    else if (stack.visible && stack.canGoBack) stack.goBack();
                    else Popups.close();
                    event.accepted = true;
                    return;
                }
                switch (event.key) {
                case Qt.Key_Escape:
                    if (depth > 1) Popups.closeSubmenus(depth - 2);
                    else if (fielded && depth === 1 && Popups.query !== "") Popups.query = "";
                    else if (notificationCenter.open && notificationCenter.handleEscape()) {}
                    else if (stack.visible && stack.canGoBack) stack.goBack();
                    else Popups.close();
                    break;
                case Qt.Key_Up:
                    if (menu) menu.move(-1);
                    else if (stack.visible && (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && stack.canGoBack) stack.goBack();
                    else if (stack.visible) stack.move(0, -1);
                    else if (tilePopover.visible) tilePopover.move(0, -1);
                    else if (statusPopover.visible) statusPopover.move(-1);
                    else if (controlCenter.open) controlCenter.moveFocus(-1);
                    else if (notificationCenter.open) notificationCenter.moveFocus(-1);
                    break;
                case Qt.Key_Down:
                    if (menu) menu.move(1);
                    else if (stack.visible && (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier))) stack.openSelected();
                    else if (stack.visible) stack.move(0, 1);
                    else if (tilePopover.visible) tilePopover.move(0, 1);
                    else if (statusPopover.visible) statusPopover.move(1);
                    else if (controlCenter.open) controlCenter.moveFocus(1);
                    else if (notificationCenter.open) notificationCenter.moveFocus(1);
                    break;
                case Qt.Key_Tab:
                    if (tilePopover.visible) tilePopover.stepLinear(1);
                    else if (statusPopover.visible) statusPopover.move(1);
                    else if (controlCenter.open) controlCenter.moveFocus(1);
                    else if (notificationCenter.open) notificationCenter.moveFocus(1);
                    else return;
                    break;
                case Qt.Key_Backtab:
                    if (tilePopover.visible) tilePopover.stepLinear(-1);
                    else if (statusPopover.visible) statusPopover.move(-1);
                    else if (controlCenter.open) controlCenter.moveFocus(-1);
                    else if (notificationCenter.open) notificationCenter.moveFocus(-1);
                    else return;
                    break;
                case Qt.Key_Home:
                    if (fielded && depth === 1) return;
                    if (menu) menu.jump(true);
                    else if (stack.visible) stack.jump(true);
                    else if (tilePopover.visible) tilePopover.jump(true);
                    else if (statusPopover.visible) statusPopover.jump(true);
                    else if (controlCenter.open) controlCenter.jumpFocus(true);
                    else if (notificationCenter.open) notificationCenter.jumpFocus(true);
                    break;
                case Qt.Key_End:
                    if (fielded && depth === 1) return;
                    if (menu) menu.jump(false);
                    else if (stack.visible) stack.jump(false);
                    else if (tilePopover.visible) tilePopover.jump(false);
                    else if (statusPopover.visible) statusPopover.jump(false);
                    else if (controlCenter.open) controlCenter.jumpFocus(false);
                    else if (notificationCenter.open) notificationCenter.jumpFocus(false);
                    break;
                case Qt.Key_Right:
                    if (menu) {
                        if (Tr.isRtl) {
                            if (depth > 1) Popups.closeSubmenus(depth - 2);
                            else if (depth === 1) Popups.step(-1);
                        } else {
                            if (!menu.openCurrent()) Popups.step(1);
                        }
                    } else if (stack.visible) {
                        stack.move(1, 0);
                    } else if (tilePopover.visible) {
                        tilePopover.move(1, 0);
                    } else if (statusPopover.visible) {
                        statusPopover.stepHorizontal(1);
                    } else if (controlCenter.open) {
                        controlCenter.stepHorizontal(1);
                    } else if (notificationCenter.open) {
                        notificationCenter.expandFocused(true);
                    }
                    break;
                case Qt.Key_Left:
                    if (menu) {
                        if (Tr.isRtl) {
                            if (!menu.openCurrent()) Popups.step(1);
                        } else {
                            if (depth > 1) Popups.closeSubmenus(depth - 2);
                            else if (depth === 1) Popups.step(-1);
                        }
                    } else if (stack.visible) stack.move(-1, 0);
                    else if (tilePopover.visible) tilePopover.move(-1, 0);
                    else if (statusPopover.visible) statusPopover.stepHorizontal(-1);
                    else if (controlCenter.open) controlCenter.stepHorizontal(-1);
                    else if (notificationCenter.open) notificationCenter.expandFocused(false);
                    break;
                case Qt.Key_Return:
                case Qt.Key_Enter:
                    if (menu) menu.activateCurrent();
                    else if (confirm.visible) confirm.accept();
                    else if (stack.visible) stack.openSelected();
                    else if (tilePopover.visible) tilePopover.activateSelected();
                    else if (statusPopover.visible) statusPopover.activateSelected(false);
                    else if (controlCenter.open) controlCenter.activateFocused(true);
                    else if (notificationCenter.open) notificationCenter.activateFocused();
                    break;
                case Qt.Key_Space:
                    if (menu) menu.activateCurrent();
                    else if (confirm.visible) {
                        if (confirm.confirmation?.check) confirm.toggleCheck();
                        else confirm.accept();
                    }
                    else if (stack.visible) stack.quickLookSelected();
                    else if (tilePopover.visible) tilePopover.activateSelected();
                    else if (statusPopover.visible) statusPopover.activateSelected(true);
                    else if (controlCenter.open) controlCenter.activateFocused(false);
                    else if (notificationCenter.open) notificationCenter.activateFocused();
                    break;
                case Qt.Key_Backspace:
                case Qt.Key_Delete:
                    if (stack.visible && (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier))) {
                        if (event.modifiers & Qt.AltModifier) stack.deleteSelectedImmediately();
                        else stack.trashSelected();
                    }
                    else if (stack.visible && stack.canGoBack) stack.goBack();
                    else if (notificationCenter.open) {
                        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && (event.modifiers & Qt.ShiftModifier))
                            NotificationStore.clearAll();
                        else
                            notificationCenter.dismissFocused();
                    }
                    else return;
                    break;
                default:
                    if (tilePopover.visible && !(event.modifiers & (Qt.ControlModifier | Qt.MetaModifier))) {
                        if (event.key >= Qt.Key_1 && event.key <= Qt.Key_8) {
                            tilePopover.chooseSlot(event.key - Qt.Key_1);
                            break;
                        }
                        if (event.key === Qt.Key_F) {
                            tilePopover.activateFooter();
                            break;
                        }
                    }
                    if (statusPopover.visible && statusPopover.kind === "sound"
                            && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
                            && event.key === Qt.Key_M) {
                        statusPopover.toggleHeaderSwitch();
                        break;
                    }
                    if (controlCenter.open
                            && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
                            && event.key === Qt.Key_M) {
                        controlCenter.toggleMute();
                        break;
                    }
                    if (notificationCenter.open && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) && event.key === Qt.Key_E) {
                        notificationCenter.editingWidgets = !notificationCenter.editingWidgets;
                        break;
                    }
                    if (desktopViewOptions.visible && (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_J) {
                        Popups.close();
                        break;
                    }
                    if (confirm.visible && (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_C) {
                        confirm.copyAlertText();
                        break;
                    }
                    if (stack.visible && !menu && (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier))) {
                        if (event.key === Qt.Key_O) {
                            stack.openSelected();
                            break;
                        }
                        if (event.key === Qt.Key_D) {
                            stack.duplicateSelected();
                            break;
                        }
                        if (event.key === Qt.Key_C) {
                            stack.copySelected(Boolean(event.modifiers & Qt.AltModifier));
                            break;
                        }
                        if (event.key === Qt.Key_I) {
                            stack.infoSelected();
                            break;
                        }
                        if (event.key === Qt.Key_R) {
                            stack.revealSelected();
                            break;
                        }
                        return;
                    }
                    if (!(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
                            && event.text.length === 1 && event.text.charCodeAt(0) >= 32) {
                        if (menu && !(fielded && depth === 1)) {
                            menu.typeAhead(event.text);
                            break;
                        }
                        if (stack.visible && !menu) {
                            stack.typeAhead(event.text);
                            break;
                        }
                    }
                    return;
                }
                event.accepted = true;
            }
        }

        // A slot per menu depth. A slot changes only when its own menu does, so
        // opening a submenu leaves the menus around it as they are.
        Repeater {
            id: menus
            model: 4

            MenuView {
                id: slot
                required property int index
                property var level: null
                readonly property Region blurArea: Region { item: slot; radius: 14 }

                visible: level !== null && overlay.active && Popups.kind === "menu"
                depth: index
                entries: level?.build ? level.build() : (level?.entries ?? [])
                handle: level?.handle ?? null
                compose: level?.compose ?? null
                search: level?.search === true
                maxHeight: Math.max(240, area.height - 16)
                keysTo: keys
                lifted: overlay.bar.lifted ?? ({})
                // Kept on screen; in LTR a submenu prefers the right and flips left on overflow,
                // while in Arabic RTL it prefers the left and flips right only if < 0.
                x: {
                    if (!level) return 0;
                    if (index > 0) {
                        const parentMenu = menus.itemAt(index - 1);
                        if (Tr.isRtl) {
                            const leftX = parentMenu.x - width + padding;
                            return leftX >= 0 ? leftX : Math.max(0, Math.min(area.width - width, parentMenu.x + parentMenu.width - padding));
                        }
                        return Math.max(0, level.x + width > area.width
                            ? parentMenu.x - width + padding
                            : Math.min(level.x, area.width - width));
                    }
                    return Math.max(0, Math.min(area.width - width, level.alignRight ? level.x - width : level.x));
                }
                y: !level ? 0 : Math.max(0, Math.min(level.y - (index > 0 ? padding : 0), area.height - height))

                Connections {
                    target: Popups
                    function onLevelsChanged() {
                        const level = Popups.levels[slot.index] ?? null;
                        if (level === slot.level) return;
                        slot.current = -1;
                        slot.level = level;
                        // A submenu opened from the keyboard starts on its first row.
                        if (level?.fromKeyboard) Qt.callLater(() => slot.move(1));
                    }
                }
            }
        }

        // Help Search target menu preview + macOS animated bouncing blue pointer arrow.
        MenuView {
            id: helpPreviewMenu
            readonly property var preview: Popups.helpPreview
            readonly property var level: preview?.level ?? null
            readonly property Region blurArea: Region { item: helpPreviewMenu; radius: 14 }

            visible: level !== null && overlay.active && Popups.kind === "menu"
            enabled: false
            depth: 99
            entries: level?.build ? level.build() : (level?.entries ?? [])
            handle: level?.handle ?? null
            compose: level?.compose ?? null
            maxHeight: Math.max(240, area.height - 16)
            lifted: overlay.bar.lifted ?? ({})
            spotlightText: preview?.targetText ?? ""
            x: !level ? 0 : Math.max(0, Math.min(area.width - width, level.alignRight ? level.x - width : level.x))
            y: !level ? 0 : Math.max(0, Math.min(level.y, area.height - height))
        }

        Item {
            id: helpArrow
            visible: helpPreviewMenu.visible && helpPreviewMenu.spotlightY >= 0
            readonly property bool pointRight: Tr.isRtl
                ? (helpPreviewMenu.x + helpPreviewMenu.width + 56 > area.width)
                : (helpPreviewMenu.x >= 56)
            property real bounce: 0
            width: 38
            height: 26
            x: pointRight
                ? helpPreviewMenu.x - width - 6 + bounce
                : helpPreviewMenu.x + helpPreviewMenu.width + 6 - bounce
            y: helpPreviewMenu.y + helpPreviewMenu.spotlightY - height / 2
            z: 100

            SequentialAnimation on bounce {
                running: helpArrow.visible && !Theme.reduceMotion
                loops: Animation.Infinite
                NumberAnimation { from: 0; to: 6; duration: 480; easing.type: Easing.InOutSine }
                NumberAnimation { from: 6; to: 0; duration: 480; easing.type: Easing.InOutSine }
            }

            // Soft ambient drop shadow behind the floating macOS Help arrow.
            Shape {
                x: 0
                y: 2
                width: parent.width
                height: parent.height
                opacity: 0.34
                preferredRendererType: Shape.CurveRenderer
                transform: Scale {
                    origin.x: helpArrow.width / 2
                    xScale: helpArrow.pointRight ? 1 : -1
                }
                ShapePath {
                    strokeWidth: 0
                    fillColor: "#000000"
                    startX: 4; startY: 9
                    PathLine { x: 20; y: 9 }
                    PathLine { x: 20; y: 3 }
                    PathLine { x: 35; y: 13 }
                    PathLine { x: 20; y: 23 }
                    PathLine { x: 20; y: 17 }
                    PathLine { x: 4; y: 17 }
                    PathQuad { x: 4; y: 9; controlX: 1; controlY: 13 }
                }
            }

            // Crisp macOS accent-blue floating pointer arrow with glossy vertical gradient & light rim.
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                transform: Scale {
                    origin.x: helpArrow.width / 2
                    xScale: helpArrow.pointRight ? 1 : -1
                }
                ShapePath {
                    strokeWidth: 1.2
                    strokeColor: Qt.rgba(1, 1, 1, 0.62)
                    joinStyle: ShapePath.RoundJoin
                    capStyle: ShapePath.RoundCap
                    fillGradient: LinearGradient {
                        x1: 0; y1: 3; x2: 0; y2: 23
                        GradientStop { position: 0.0; color: Qt.lighter(Theme.accent.bg, 1.22) }
                        GradientStop { position: 1.0; color: Qt.darker(Theme.accent.bg, 1.08) }
                    }
                    startX: 4; startY: 9
                    PathLine { x: 20; y: 9 }
                    PathLine { x: 20; y: 3 }
                    PathLine { x: 35; y: 13 }
                    PathLine { x: 20; y: 23 }
                    PathLine { x: 20; y: 17 }
                    PathLine { x: 4; y: 17 }
                    PathQuad { x: 4; y: 9; controlX: 1; controlY: 13 }
                }
            }
        }

        ControlCenter {
            id: controlCenter
            open: overlay.active && Popups.kind === "controlCenter"
            x: Tr.isRtl ? 0 : (parent.width - width)
            anchors.top: parent.top
            anchors.topMargin: -2
        }

        NotificationCenter {
            id: notificationCenter
            open: overlay.active && Popups.kind === "notificationCenter"
            x: Tr.isRtl ? 16 : (parent.width - width - 16)
            anchors.top: parent.top
            anchors.topMargin: 12
            maxHeight: area.height - 12 - 16
        }

        // A Dock stack grows away from the Dock, from the point it was
        // opened at, and stays on the screen.
        Stack {
            id: stack
            visible: overlay.active && Popups.kind === "stack"
            request: Popups.stack
            readonly property string edge: request?.edge ?? "bottom"
            x: Math.max(Theme.space.s2, Math.min(area.width - width - Theme.space.s2,
                edge === "left" ? (request?.x ?? 0) : edge === "right" ? (request?.x ?? 0) - width : (request?.x ?? 0) - stack.anchorX))
            y: Math.max(Theme.space.s2, Math.min(area.height - height - Theme.space.s2,
                edge === "bottom" ? (request?.y ?? 0) - height : (request?.y ?? 0) - height / 2))
        }

        EmojiPicker {
            id: emoji
            visible: overlay.active && Popups.kind === "emoji"
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -parent.height / 8
        }

        ConfirmDialog {
            id: confirm
            visible: overlay.active && Popups.kind === "confirm"
            confirmation: Popups.confirmation
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -parent.height / 6
        }

        TilePopover {
            id: tilePopover
            visible: overlay.active && Popups.kind === "tile"
            request: Popups.tile
            x: !request ? 0 : Math.max(Theme.space.s2, Math.min(area.width - width - Theme.space.s2, request.x - 24))
            y: !request ? 0 : Math.max(Theme.space.s1, Math.min(area.height - height - Theme.space.s2, request.y))
        }

        StatusPopover {
            id: statusPopover
            visible: overlay.active && Popups.kind === "statusPopover"
            kind: Popups.statusPopover?.kind ?? "sound"
            x: !Popups.statusPopover ? 0
                : Math.max(8, Math.min(area.width - width - 8, Popups.statusPopover.x - width / 2))
            y: 6
        }

        DesktopViewOptions {
            id: desktopViewOptions
            visible: overlay.active && Popups.kind === "desktopViewOptions"
            anchors { top: parent.top; right: parent.right; topMargin: 18; rightMargin: 24 }
        }
    }
}
