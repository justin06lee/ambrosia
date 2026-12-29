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
const previousGeometry = Object.create(null);
const arrangedWindows = Object.create(null);
const placingWindows = Object.create(null);
const placingGen = Object.create(null);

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

function saveGeometry(window, force) {
    if (!window || window.deleted || !window.normalWindow)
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
    if (!wasTiled && window.normalWindow)
        saveGeometry(window);
    window.tileChanged.connect(() => {
        if (window.deleted) return;
        const nowTiled = !!window.tile;
        if (!wasTiled && nowTiled)
            pad(window);
        else if (nowTiled)
            pad(window);
        wasTiled = nowTiled;
    });
    window.frameGeometryChanged.connect(() => {
        if (window.deleted) return;
        const k = keyOf(window);
        if (placingWindows[k])
            return;
        if (!window.tile && !window.fullScreen && window.normalWindow) {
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
    });
    pad(window);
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

function placeRect(window, x, y, width, height) {
    if (!window || window.deleted)
        return;
    if (!Number.isFinite(x) || !Number.isFinite(y) || !Number.isFinite(width) || !Number.isFinite(height))
        return;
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
    window.frameGeometry = {
        x: Math.round(x),
        y: Math.round(y),
        width: Math.max(100, Math.round(width)),
        height: Math.max(80, Math.round(height)),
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

function fillActive() {
    const active = workspace.activeWindow;
    if (!active || active.deleted || !active.normalWindow)
        return;
    const area = workspace.clientArea(KWin.MaximizeArea, active);
    if (!area || area.width < 1 || area.height < 1)
        return;
    placeRect(active, area.x + margin, area.y + margin, Math.max(100, area.width - 2 * margin), Math.max(80, area.height - 2 * margin));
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
    placeRect(active, area.x + (area.width - w) / 2, area.y + (area.height - h) / 2, w, h);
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
    placeRect(active, area.x + (area.width - w) / 2, area.y + (area.height - h) / 2, w, h);
}

function arrangeWindows(slotsBuilder) {
    const active = workspace.activeWindow;
    if (!active || active.deleted || !active.normalWindow)
        return;
    const wins = eligibleWindows(active);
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
        placeRect(wins[i], s[0], s[1], s[2], s[3]);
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
    if (!active || active.deleted || !active.normalWindow)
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
    if (kind === "left") placeRect(active, x0, y0, halfW, H);
    else if (kind === "right") placeRect(active, x0 + halfW + margin, y0, halfW, H);
    else if (kind === "top") placeRect(active, x0, y0, W, halfH);
    else if (kind === "bottom") placeRect(active, x0, y0 + halfH + margin, W, halfH);
    else if (kind === "tl") placeRect(active, x0, y0, halfW, halfH);
    else if (kind === "tr") placeRect(active, x0 + halfW + margin, y0, halfW, halfH);
    else if (kind === "bl") placeRect(active, x0, y0 + halfH + margin, halfW, halfH);
    else if (kind === "br") placeRect(active, x0 + halfW + margin, y0 + halfH + margin, halfW, halfH);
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
        [x0, y0, halfW, H],
        [x0 + halfW + margin, y0, halfW, H],
    ]);
});
registerShortcut("Ambrosia Arrange Right Left", "Arrange Windows Right & Left", "Ctrl+Alt+Shift+Right", () => {
    arrangeWindows((x0, y0, W, H, halfW) => [
        [x0 + halfW + margin, y0, halfW, H],
        [x0, y0, halfW, H],
    ]);
});
registerShortcut("Ambrosia Arrange Top Bottom", "Arrange Windows Top & Bottom", "Ctrl+Alt+Shift+Up", () => {
    arrangeWindows((x0, y0, W, H, halfW, halfH) => [
        [x0, y0, W, halfH],
        [x0, y0 + halfH + margin, W, halfH],
    ]);
});
registerShortcut("Ambrosia Arrange Bottom Top", "Arrange Windows Bottom & Top", "Ctrl+Alt+Shift+Down", () => {
    arrangeWindows((x0, y0, W, H, halfW, halfH) => [
        [x0, y0 + halfH + margin, W, halfH],
        [x0, y0, W, halfH],
    ]);
});
registerShortcut("Ambrosia Arrange Left Quarters", "Arrange Windows Left & Quarters", "", () => {
    arrangeWindows((x0, y0, W, H, halfW, halfH) => [
        [x0, y0, halfW, H],
        [x0 + halfW + margin, y0, halfW, halfH],
        [x0 + halfW + margin, y0 + halfH + margin, halfW, halfH],
    ]);
});
registerShortcut("Ambrosia Arrange Right Quarters", "Arrange Windows Right & Quarters", "", () => {
    arrangeWindows((x0, y0, W, H, halfW, halfH) => [
        [x0 + halfW + margin, y0, halfW, H],
        [x0, y0, halfW, halfH],
        [x0, y0 + halfH + margin, halfW, halfH],
    ]);
});
registerShortcut("Ambrosia Arrange Quarters", "Arrange Windows in Quarters", "", () => {
    arrangeWindows((x0, y0, W, H, halfW, halfH) => [
        [x0, y0, halfW, halfH],
        [x0 + halfW + margin, y0, halfW, halfH],
        [x0, y0 + halfH + margin, halfW, halfH],
        [x0 + halfW + margin, y0 + halfH + margin, halfW, halfH],
    ]);
});
registerShortcut("Ambrosia Return Previous Size", "Return Window to Previous Size", "Ctrl+Alt+Backspace", returnPreviousSize);
registerShortcut("Ambrosia Move Next Screen", "Move Window to Next Display", "", moveNextScreen);
