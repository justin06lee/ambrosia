// A window tiled to half or a quarter of the screen (dragged to an edge, or
// by a key or the green button's menu) keeps a margin from the screen's
// edges and from the tile beside it, as a Mac's tiled windows do, and lands
// where the preview showed it (session/kwin-outline, which is drawn as far
// inside the place).
//
// Also implements macOS 27 Window ▸ Fill (with 8 pt margin), multi-window
// Arrange (Left & Right, Left & Quarters, Quarters), and Return to Previous Size.
function readMargin() {
    const raw = Number(readConfig("Margin", 8));
    return Number.isFinite(raw) ? Math.max(0, Math.min(64, Math.round(raw))) : 8;
}
let margin = readMargin();
const sessionStartMs = Date.now();
const previousGeometry = Object.create(null);
const arrangedWindows = Object.create(null);
const placingWindows = Object.create(null);
const placingGen = Object.create(null);
const seededFocusChain = Object.create(null);
let lastActiveWindow = null;

function isFocusableWindow(w) {
    if (!w || w.deleted || w.minimized || w.skipTaskbar || w.dock || w.desktopWindow || w.splash)
        return false;
    return !!(w.normalWindow || w.dialog);
}
function isOnCurrentDesktop(w) {
    if (!w || w.deleted) return false;
    if (w.onAllDesktops) return true;
    const desk = workspace.currentDesktop;
    return !desk || !w.desktops || w.desktops.length === 0 || w.desktops.indexOf(desk) >= 0;
}
function hasBlockingOverlay() {
    const wins = workspace.windowList();
    for (let i = 0; i < wins.length; ++i) {
        const w = wins[i];
        if (!w || w.deleted || w.minimized) continue;
        const cls = String(w.resourceClass || "").toLowerCase();
        if (cls.indexOf("kscreenlocker") >= 0) return true;
        // Do not steal keyboard focus back from an active input-taking shell
        // layer surface (Force Quit, Welcome, Installer, Spotlight, Screenshot bar).
        if (cls === "quickshell" && w.wantsInput) return true;
    }
    return false;
}
function restoreActiveFocus() {
    if (workspace.activeWindow && !workspace.activeWindow.deleted)
        return;
    if (typeof workspace.screensLocked === "boolean" && workspace.screensLocked)
        return;
    if (hasBlockingOverlay())
        return;
    if (isFocusableWindow(lastActiveWindow) && isOnCurrentDesktop(lastActiveWindow)) {
        workspace.activeWindow = lastActiveWindow;
        return;
    }
    const order = workspace.stackingOrder ? workspace.stackingOrder.slice().reverse() : workspace.windowList();
    for (let i = 0; i < order.length; ++i) {
        const w = order[i];
        if (isFocusableWindow(w) && isOnCurrentDesktop(w)) {
            workspace.activeWindow = w;
            return;
        }
    }
}
const restoreFocusTimer = new QTimer();
restoreFocusTimer.singleShot = true;
restoreFocusTimer.interval = 80;
restoreFocusTimer.timeout.connect(restoreActiveFocus);
function scheduleRestoreFocus() {
    if (restoreFocusTimer.restart) restoreFocusTimer.restart();
    else restoreFocusTimer.start(80);
}
function cancelRestoreFocus() {
    if (restoreFocusTimer.stop) restoreFocusTimer.stop();
}

function raiseWindowTop(w) {
    if (!w || w.deleted || w.keepAbove || w.keepBelow)
        return;
    w.keepAbove = true;
    w.keepAbove = false;
}
function lowerWindowBehind(w) {
    if (!w || w.deleted || w.keepAbove || w.keepBelow)
        return;
    w.keepBelow = true;
    w.keepBelow = false;
}

if (workspace.windowActivated) {
    workspace.windowActivated.connect(w => {
        if (isFocusableWindow(w)) {
            raiseWindowTop(w);
            lastActiveWindow = w;
            cancelRestoreFocus();
        } else if (!w) {
            scheduleRestoreFocus();
        }
    });
}
if (workspace.screensLockedChanged) {
    workspace.screensLockedChanged.connect(() => {
        if (!workspace.screensLocked)
            scheduleRestoreFocus();
    });
}
if (workspace.windowRemoved) {
    workspace.windowRemoved.connect(w => {
        if (w && w === lastActiveWindow)
            lastActiveWindow = null;
        if (!workspace.activeWindow)
            scheduleRestoreFocus();
    });
}

function seedMinimizedFocusChain(window) {
    if (!window || window.deleted || !window.minimized || window.skipSwitcher || !isAppWindow(window))
        return false;
    const k = keyOf(window);
    if (seededFocusChain[k])
        return false;
    seededFocusChain[k] = true;
    // KWin's xdg_session_manager_v1 session restore maps minimized windows
    // without inserting them into FocusChain, causing TabBox (Cmd-Tab) to
    // omit apps whose windows were all restored minimized. Toggling
    // onAllDesktops synchronously runs Window::setDesktops -> FocusChain::update
    // with zero un-minimize flash and zero focus steal.
    if (window.onAllDesktops) {
        window.onAllDesktops = false;
        window.onAllDesktops = true;
    } else {
        const prev = window.desktops;
        window.onAllDesktops = true;
        window.onAllDesktops = false;
        if (prev && prev.length > 0)
            window.desktops = prev;
    }
    return true;
}

function reloadMargin() {
    margin = readMargin();
    workspace.windowList().forEach(w => {
        if (w && !w.deleted && w.tile)
            w.tile.padding = margin;
    });
}
if (typeof options !== "undefined" && options && options.configChanged)
    options.configChanged.connect(reloadMargin);

function keyOf(window) {
    return window ? String(window.internalId) : "";
}

function isAppWindow(window) {
    if (!window || window.deleted || !window.normalWindow)
        return false;
    if (window.skipTaskbar || window.dock || window.desktopWindow || window.splash)
        return false;
    return true;
}

function saveGeometry(window, force) {
    if (!isAppWindow(window))
        return;
    const k = keyOf(window);
    if (!k)
        return;
    if (!force && (placingWindows[k] || arrangedWindows[k]))
        return;
    const g = window.frameGeometry;
    if (!g || !Number.isFinite(g.x) || !Number.isFinite(g.y) || g.width <= 0 || g.height <= 0)
        return;
    previousGeometry[k] = { x: g.x, y: g.y, width: g.width, height: g.height };
}

function windowMinW(window) {
    const w = window && window.minSize ? Number(window.minSize.width) : 0;
    return Number.isFinite(w) && w > 0 ? Math.round(w) : 100;
}
function windowMinH(window) {
    const h = window && window.minSize ? Number(window.minSize.height) : 0;
    return Number.isFinite(h) && h > 0 ? Math.round(h) : 80;
}
function windowMaxW(window) {
    const w = window && window.maxSize ? Number(window.maxSize.width) : 0;
    return Number.isFinite(w) && w > 0 && w < 100000 ? Math.round(w) : 0;
}
function windowMaxH(window) {
    const h = window && window.maxSize ? Number(window.maxSize.height) : 0;
    return Number.isFinite(h) && h > 0 && h < 100000 ? Math.round(h) : 0;
}
function isFixedSize(window) {
    if (!window) return false;
    if (window.resizeable === false) return true;
    const minW = windowMinW(window), maxW = windowMaxW(window);
    const minH = windowMinH(window), maxH = windowMaxH(window);
    return maxW > 0 && maxH > 0 && minW >= maxW && minH >= maxH;
}

// Clamps a target tile rect to the window's minimum and maximum sizes (and the
// usable screen area) and anchors it to the chosen edge(s), matching macOS:
// a window whose minimum exceeds a tile keeps its minimum size instead of
// clipping, and a fixed-width window (e.g. System Settings at 740 pt) never
// shrinks below or stretches beyond its fixed width.
function clampRect(window, area, x, y, width, height, anchorH, anchorV) {
    const x0 = area.x + margin;
    const y0 = area.y + margin;
    const W = Math.max(100, area.width - 2 * margin);
    const H = Math.max(80, area.height - 2 * margin);
    const minW = windowMinW(window);
    const minH = windowMinH(window);
    const maxW = windowMaxW(window);
    const maxH = windowMaxH(window);

    let w = Math.max(100, Math.round(width));
    if (minW > 0) w = Math.max(w, Math.min(minW, W));
    if (maxW > 0 && maxW >= minW) w = Math.min(w, maxW);
    w = Math.min(w, W);

    let h = Math.max(80, Math.round(height));
    if (minH > 0) h = Math.max(h, Math.min(minH, H));
    if (maxH > 0 && maxH >= minH) h = Math.min(h, maxH);
    h = Math.min(h, H);

    let nx = Math.round(x);
    if (anchorH === "left") nx = x0;
    else if (anchorH === "right") nx = x0 + W - w;
    else if (anchorH === "center") nx = area.x + Math.round((area.width - w) / 2);
    else nx = Math.max(x0, Math.min(x0 + W - w, nx));

    let ny = Math.round(y);
    if (anchorV === "top") ny = y0;
    else if (anchorV === "bottom") ny = y0 + H - h;
    else if (anchorV === "center") ny = area.y + Math.round((area.height - h) / 2);
    else ny = Math.max(y0, Math.min(y0 + H - h, ny));

    return { x: Math.round(nx), y: Math.round(ny), width: Math.round(w), height: Math.round(h) };
}

function violatesBounds(window, area) {
    if (!isAppWindow(window) || window.fullScreen || !area || area.width < 1 || area.height < 1)
        return false;
    const g = window.frameGeometry;
    if (!g || g.width <= 0 || g.height <= 0)
        return false;
    const W = Math.max(100, area.width - 2 * margin);
    const H = Math.max(80, area.height - 2 * margin);
    const minW = Math.min(windowMinW(window), W);
    const minH = Math.min(windowMinH(window), H);
    const maxW = windowMaxW(window);
    const maxH = windowMaxH(window);
    if (g.width < minW - 1 || g.height < minH - 1)
        return true;
    if (maxW > 0 && maxW >= minW && g.width > maxW + 1)
        return true;
    if (maxH > 0 && maxH >= minH && g.height > maxH + 1)
        return true;
    return false;
}

function enforceBounds(window) {
    if (!isAppWindow(window) || window.fullScreen)
        return;
    const k = keyOf(window);
    if (placingWindows[k])
        return;
    const area = workspace.clientArea(KWin.MaximizeArea, window);
    if (!area || area.width < 1 || area.height < 1)
        return;
    if (window.tile && isFixedSize(window)) {
        const g = window.frameGeometry;
        placeRect(window, g.x, g.y, g.width, g.height, undefined, undefined, true);
        return;
    }
    if (!violatesBounds(window, area))
        return;
    const g = window.frameGeometry;
    const midX = area.x + area.width / 2;
    const midY = area.y + area.height / 2;
    const anchorH = (g.x + g.width / 2) <= midX ? "left" : "right";
    const anchorV = g.height >= area.height - 2 * margin - 8 ? "top"
        : ((g.y + g.height / 2) <= midY ? "top" : "bottom");
    placeRect(window, g.x, g.y, g.width, g.height, anchorH, anchorV, true);
}

function pad(window) {
    if (!window || window.deleted)
        return;
    const tile = window.tile;
    if (tile && tile.padding !== margin) {
        tile.padding = margin;
    }
}

function watch(window) {
    if (!window)
        return;
    let wasTiled = !!window.tile;
    if (!wasTiled && isAppWindow(window))
        saveGeometry(window);
    window.tileChanged.connect(() => {
        if (window.deleted) return;
        const nowTiled = !!window.tile;
        if (nowTiled) {
            pad(window);
            enforceBounds(window);
        }
        wasTiled = nowTiled;
    });
    window.frameGeometryChanged.connect(() => {
        if (window.deleted) return;
        const k = keyOf(window);
        if (placingWindows[k])
            return;
        if (window.tile && violatesBounds(window, workspace.clientArea(KWin.MaximizeArea, window))) {
            enforceBounds(window);
            return;
        }
        if (!window.tile && !window.fullScreen && isAppWindow(window)) {
            const area = workspace.clientArea(KWin.MaximizeArea, window);
            const g = window.frameGeometry;
            const nearFull = g.width >= area.width - 2 * margin - 4 && g.height >= area.height - 2 * margin - 4;
            if (!nearFull) {
                delete arrangedWindows[k];
                saveGeometry(window, true);
            }
        }
    });
    window.closed.connect(() => {
        const k = keyOf(window);
        delete previousGeometry[k];
        delete arrangedWindows[k];
        delete placingWindows[k];
        delete placingGen[k];
        delete seededFocusChain[k];
    });
    pad(window);
    if (isAppWindow(window)) {
        if (!window.minimized && workspace.activeWindow && workspace.activeWindow !== window && !window.transientFor) {
            lowerWindowBehind(window);
            raiseWindowTop(workspace.activeWindow);
        }
        // Self-heal windows restored from a previous session (xdg_session_manager_v1)
        // whose saved tile/size is narrower or shorter than their minSize, ensure
        // login-restored minimized windows are registered in KWin's FocusChain so
        // Cmd-Tab lists them, and on login activate the frontmost restored window
        // if nothing has focus yet (never steals from Welcome or an active window).
        const initTimer = new QTimer();
        initTimer.singleShot = true;
        initTimer.timeout.connect(() => {
            try {
                if (!window.deleted) {
                    enforceBounds(window);
                    if (window.minimized) {
                        seedMinimizedFocusChain(window);
                    } else if (!workspace.activeWindow) {
                        workspace.activeWindow = (isFocusableWindow(lastActiveWindow) && isOnCurrentDesktop(lastActiveWindow))
                            ? lastActiveWindow : window;
                    } else if (workspace.activeWindow !== window && !window.transientFor) {
                        lowerWindowBehind(window);
                        raiseWindowTop(workspace.activeWindow);
                    }
                }
            } finally {
                initTimer.destroy();
            }
        });
        initTimer.start(50);
    }
}

workspace.windowList().forEach(watch);
workspace.windowAdded.connect(watch);

function eligibleWindows(active) {
    const desk = workspace.currentDesktop;
    const out = active ? active.output : null;
    const order = workspace.stackingOrder ? workspace.stackingOrder.slice().reverse() : workspace.windowList();
    const list = [];
    for (let i = 0; i < order.length; ++i) {
        const w = order[i];
        if (!w || w.deleted || !w.normalWindow || w.minimized || w.fullScreen || w.skipTaskbar)
            continue;
        if (desk && w.desktops && w.desktops.length > 0 && w.desktops.indexOf(desk) < 0)
            continue;
        if (out && w.output !== out)
            continue;
        list.push(w);
    }
    if (active && list.indexOf(active) > 0) {
        list.splice(list.indexOf(active), 1);
        list.unshift(active);
    }
    return list;
}

function placeRect(window, x, y, width, height, anchorH, anchorV, allowFixed) {
    if (!window || window.deleted)
        return null;
    if (!Number.isFinite(x) || !Number.isFinite(y) || !Number.isFinite(width) || !Number.isFinite(height))
        return null;
    if (!allowFixed && isFixedSize(window))
        return null;
    const area = workspace.clientArea(KWin.MaximizeArea, window);
    const rect = (area && area.width >= 1 && area.height >= 1)
        ? clampRect(window, area, x, y, width, height, anchorH, anchorV)
        : {
            x: Math.round(x),
            y: Math.round(y),
            width: Math.max(100, Math.round(width)),
            height: Math.max(80, Math.round(height)),
        };
    const k = keyOf(window);
    if (!previousGeometry[k] || !arrangedWindows[k])
        saveGeometry(window, false);
    arrangedWindows[k] = true;
    placingWindows[k] = true;
    const gen = (placingGen[k] || 0) + 1;
    placingGen[k] = gen;
    if (window.fullScreen)
        window.fullScreen = false;
    if (window.tile)
        window.tile = null;
    if (window.setMaximize)
        window.setMaximize(false, false);
    window.frameGeometry = rect;
    const timer = new QTimer();
    timer.singleShot = true;
    timer.timeout.connect(() => {
        try {
            if (placingGen[k] === gen)
                delete placingWindows[k];
        } finally {
            timer.destroy();
        }
    });
    timer.start(0);
    return rect;
}

function fillActive() {
    const active = workspace.activeWindow;
    if (!active || active.deleted || !active.normalWindow || isFixedSize(active))
        return;
    const area = workspace.clientArea(KWin.MaximizeArea, active);
    if (!area || area.width < 1 || area.height < 1)
        return;
    const maxW = windowMaxW(active);
    const W = Math.max(100, area.width - 2 * margin);
    const H = Math.max(80, area.height - 2 * margin);
    const anchorH = (maxW > 0 && maxW < W) ? "center" : "left";
    placeRect(active, area.x + margin, area.y + margin, W, H, anchorH, "top", false);
}

function centerActive() {
    const active = workspace.activeWindow;
    if (!active || active.deleted || !active.normalWindow)
        return;
    const area = workspace.clientArea(KWin.MaximizeArea, active);
    if (!area || area.width < 1 || area.height < 1)
        return;
    const g = active.frameGeometry;
    const w = Math.max(100, Math.min(g.width, area.width - 2 * margin));
    const h = Math.max(80, Math.min(g.height, area.height - 2 * margin));
    placeRect(active, area.x + (area.width - w) / 2, area.y + (area.height - h) / 2, w, h, "center", "center", true);
}

function moveNextScreen() {
    const active = workspace.activeWindow;
    const screens = workspace.screens;
    if (!active || active.deleted || !active.normalWindow || !screens || screens.length < 2)
        return;
    const idx = screens.indexOf(active.output);
    const next = screens[(idx + 1 + screens.length) % screens.length];
    if (!next) return;
    const area = workspace.clientArea(KWin.MaximizeArea, next, workspace.currentDesktop);
    if (!area || area.width < 1 || area.height < 1)
        return;
    const g = active.frameGeometry;
    const w = Math.max(100, Math.min(g.width, area.width - 2 * margin));
    const h = Math.max(80, Math.min(g.height, area.height - 2 * margin));
    placeRect(active, area.x + (area.width - w) / 2, area.y + (area.height - h) / 2, w, h, "center", "center", true);
}

function arrangeWindows(slotsBuilder) {
    const active = workspace.activeWindow;
    if (!active || active.deleted || !active.normalWindow)
        return;
    const wins = eligibleWindows(active).filter(w => !isFixedSize(w));
    if (wins.length === 0)
        return;
    const area = workspace.clientArea(KWin.MaximizeArea, active);
    if (!area || area.width < 1 || area.height < 1)
        return;
    const x0 = area.x + margin;
    const y0 = area.y + margin;
    const W = Math.max(100, area.width - 2 * margin);
    const H = Math.max(80, area.height - 2 * margin);
    const halfW = Math.max(100, (W - margin) / 2);
    const halfH = Math.max(80, (H - margin) / 2);
    const slots = slotsBuilder(x0, y0, W, H, halfW, halfH);
    const n = Math.min(wins.length, slots.length);
    for (let i = 0; i < n; ++i) {
        const s = slots[i];
        placeRect(wins[i], s[0], s[1], s[2], s[3], s[4], s[5], false);
    }
    if (!wins[0].deleted)
        workspace.activeWindow = wins[0];
}

function returnPreviousSize() {
    const active = workspace.activeWindow;
    if (!active || active.deleted || !active.normalWindow)
        return;
    const k = keyOf(active);
    const prev = previousGeometry[k];
    if (!prev)
        return;
    placingWindows[k] = true;
    const gen = (placingGen[k] || 0) + 1;
    placingGen[k] = gen;
    delete arrangedWindows[k];
    if (active.fullScreen)
        active.fullScreen = false;
    if (active.tile)
        active.tile = null;
    if (active.setMaximize)
        active.setMaximize(false, false);
    active.frameGeometry = {
        x: Math.round(prev.x),
        y: Math.round(prev.y),
        width: Math.max(100, Math.round(prev.width)),
        height: Math.max(80, Math.round(prev.height)),
    };
    const timer = new QTimer();
    timer.singleShot = true;
    timer.timeout.connect(() => {
        try {
            if (placingGen[k] === gen)
                delete placingWindows[k];
        } finally {
            timer.destroy();
        }
    });
    timer.start(0);
}

function tileSlot(kind) {
    const active = workspace.activeWindow;
    if (!active || active.deleted || !active.normalWindow || isFixedSize(active))
        return;
    const area = workspace.clientArea(KWin.MaximizeArea, active);
    if (!area || area.width < 1 || area.height < 1)
        return;
    const x0 = area.x + margin;
    const y0 = area.y + margin;
    const W = Math.max(100, area.width - 2 * margin);
    const H = Math.max(80, area.height - 2 * margin);
    const halfW = Math.max(100, (W - margin) / 2);
    const halfH = Math.max(80, (H - margin) / 2);
    const maxW = windowMaxW(active);
    const topBotAnchorH = (maxW > 0 && maxW < W) ? "center" : "left";
    if (kind === "left") placeRect(active, x0, y0, halfW, H, "left", "top", false);
    else if (kind === "right") placeRect(active, x0 + halfW + margin, y0, halfW, H, "right", "top", false);
    else if (kind === "top") placeRect(active, x0, y0, W, halfH, topBotAnchorH, "top", false);
    else if (kind === "bottom") placeRect(active, x0, y0 + halfH + margin, W, halfH, topBotAnchorH, "bottom", false);
    else if (kind === "tl") placeRect(active, x0, y0, halfW, halfH, "left", "top", false);
    else if (kind === "tr") placeRect(active, x0 + halfW + margin, y0, halfW, halfH, "right", "top", false);
    else if (kind === "bl") placeRect(active, x0, y0 + halfH + margin, halfW, halfH, "left", "bottom", false);
    else if (kind === "br") placeRect(active, x0 + halfW + margin, y0 + halfH + margin, halfW, halfH, "right", "bottom", false);
}

registerShortcut("Ambrosia Tile Left", "Tile Window to Left Half", "Ctrl+Alt+Left", () => tileSlot("left"));
registerShortcut("Ambrosia Tile Right", "Tile Window to Right Half", "Ctrl+Alt+Right", () => tileSlot("right"));
registerShortcut("Ambrosia Tile Top", "Tile Window to Top Half", "Ctrl+Alt+Up", () => tileSlot("top"));
registerShortcut("Ambrosia Tile Bottom", "Tile Window to Bottom Half", "Ctrl+Alt+Down", () => tileSlot("bottom"));
registerShortcut("Ambrosia Tile Top Left", "Tile Window to Top Left Quarter", "", () => tileSlot("tl"));
registerShortcut("Ambrosia Tile Top Right", "Tile Window to Top Right Quarter", "", () => tileSlot("tr"));
registerShortcut("Ambrosia Tile Bottom Left", "Tile Window to Bottom Left Quarter", "", () => tileSlot("bl"));
registerShortcut("Ambrosia Tile Bottom Right", "Tile Window to Bottom Right Quarter", "", () => tileSlot("br"));
registerShortcut("Ambrosia Tile Fill", "Fill Window with Margin", "Ctrl+Alt+Return", fillActive);
registerShortcut("Ambrosia Tile Center", "Center Window", "Ctrl+Alt+C", centerActive);
registerShortcut("Ambrosia Arrange Left Right", "Arrange Windows Left & Right", "Ctrl+Alt+Shift+Left", () => {
    arrangeWindows((x0, y0, W, H, halfW) => [
        [x0, y0, halfW, H, "left", "top"],
        [x0 + halfW + margin, y0, halfW, H, "right", "top"],
    ]);
});
registerShortcut("Ambrosia Arrange Right Left", "Arrange Windows Right & Left", "Ctrl+Alt+Shift+Right", () => {
    arrangeWindows((x0, y0, W, H, halfW) => [
        [x0 + halfW + margin, y0, halfW, H, "right", "top"],
        [x0, y0, halfW, H, "left", "top"],
    ]);
});
registerShortcut("Ambrosia Arrange Top Bottom", "Arrange Windows Top & Bottom", "Ctrl+Alt+Shift+Up", () => {
    arrangeWindows((x0, y0, W, H, halfW, halfH) => [
        [x0, y0, W, halfH, "left", "top"],
        [x0, y0 + halfH + margin, W, halfH, "left", "bottom"],
    ]);
});
registerShortcut("Ambrosia Arrange Bottom Top", "Arrange Windows Bottom & Top", "Ctrl+Alt+Shift+Down", () => {
    arrangeWindows((x0, y0, W, H, halfW, halfH) => [
        [x0, y0 + halfH + margin, W, halfH, "left", "bottom"],
        [x0, y0, W, halfH, "left", "top"],
    ]);
});
registerShortcut("Ambrosia Arrange Left Quarters", "Arrange Windows Left & Quarters", "", () => {
    arrangeWindows((x0, y0, W, H, halfW, halfH) => [
        [x0, y0, halfW, H, "left", "top"],
        [x0 + halfW + margin, y0, halfW, halfH, "right", "top"],
        [x0 + halfW + margin, y0 + halfH + margin, halfW, halfH, "right", "bottom"],
    ]);
});
registerShortcut("Ambrosia Arrange Right Quarters", "Arrange Windows Right & Quarters", "", () => {
    arrangeWindows((x0, y0, W, H, halfW, halfH) => [
        [x0 + halfW + margin, y0, halfW, H, "right", "top"],
        [x0, y0, halfW, halfH, "left", "top"],
        [x0, y0 + halfH + margin, halfW, halfH, "left", "bottom"],
    ]);
});
registerShortcut("Ambrosia Arrange Quarters", "Arrange Windows in Quarters", "", () => {
    arrangeWindows((x0, y0, W, H, halfW, halfH) => [
        [x0, y0, halfW, halfH, "left", "top"],
        [x0 + halfW + margin, y0, halfW, halfH, "right", "top"],
        [x0, y0 + halfH + margin, halfW, halfH, "left", "bottom"],
        [x0 + halfW + margin, y0 + halfH + margin, halfW, halfH, "right", "bottom"],
    ]);
});
registerShortcut("Ambrosia Return Previous Size", "Return Window to Previous Size", "Ctrl+Alt+Backspace", returnPreviousSize);
registerShortcut("Ambrosia Move Next Screen", "Move Window to Next Display", "", moveNextScreen);
