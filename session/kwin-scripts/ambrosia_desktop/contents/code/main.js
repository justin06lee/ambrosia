// KWin's own Show Desktop (Super+D with the Linux-first keyboard, an app or
// a panel asking for it) hides everything that isn't a desktop or a dock to
// KWin, and the shell's wallpaper and menu bar are neither: the screen goes
// black but for the Dock. Show Desktop here is the windows effect's
// (session/kwin-effects/ambrosia_windows): the windows slide off and the
// shell stays. So the moment KWin's switches on it is switched off again,
// and ours is asked for in its place.
//
// A script isn't told that Show Desktop changed, only each window that it
// was hidden by it or shown again. KWin's is never left on, so the first
// window to say so means it has just been switched on. KWin says it from
// the middle of its pass over the windows: nothing is done until that pass
// is over.
let ours = false;
const after = new QTimer();
after.singleShot = true;
after.interval = 0;
after.timeout.connect(() => {
    ours = true;
    try {
        workspace.slotToggleShowDesktop();
    } finally {
        ours = false;
    }
    callDBus("org.kde.kglobalaccel", "/component/kwin", "org.kde.kglobalaccel.Component",
        "invokeShortcut", "Ambrosia Show Desktop");
});

function watch(window) {
    if (!window) return;
    window.hiddenByShowDesktopChanged.connect(() => {
        if (!window.deleted && !ours && !after.active) {
            after.start();
        }
    });
}

workspace.windowList().forEach(watch);
workspace.windowAdded.connect(watch);

// Fallback for software OpenGL / environments where KWin's scripted animation
// effect `ambrosia_windows` is unavailable (`animationsSupported() == false`):
// register ⌘H (Hide App), ⌥⌘H (Hide Others), Show All, and F11 (Show Desktop)
// directly in this KWin script so core macOS shortcuts always work.
let fallbackHidden = [];
let fallbackAside = [];

function isHideable(w) {
    return !!w && !w.deleted && !w.skipSwitcher && (w.normalWindow || w.dialog);
}
function appKey(w) {
    return String((w && (w.resourceClass || w.desktopFileName)) || "").trim().toLowerCase();
}
function hideWindows(list, store) {
    for (const w of list) {
        if (!isHideable(w) || w.minimized) continue;
        w.minimized = true;
        if (w.minimized && store.indexOf(w) < 0) store.push(w);
    }
}
function restoreWindows(store) {
    const alive = store.filter(w => w && !w.deleted);
    store.length = 0;
    let front = null;
    for (const w of alive) {
        w.minimized = false;
        front = w;
    }
    if (front && !front.deleted) workspace.activeWindow = front;
}
function registerHideFallbacks() {
    registerShortcut("Ambrosia Hide App", "Hide the App in Front", "Meta+Ctrl+Alt+H", () => {
        const front = workspace.activeWindow;
        if (!isHideable(front)) return;
        const app = appKey(front);
        if (!app) { hideWindows([front], fallbackHidden); return; }
        hideWindows(workspace.windowList().filter(w => isHideable(w) && appKey(w) === app), fallbackHidden);
    });
    registerShortcut("Ambrosia Hide Others", "Hide Every App but the One in Front", "Meta+Ctrl+Alt+Shift+H", () => {
        const front = workspace.activeWindow;
        const app = isHideable(front) ? appKey(front) : "";
        hideWindows(workspace.windowList().filter(w => isHideable(w) && w !== front && (!app || appKey(w) !== app)), fallbackHidden);
    });
    registerShortcut("Ambrosia Show All", "Show Every Hidden App", "", () => {
        fallbackHidden = fallbackHidden.filter(w => w && !w.deleted && w.minimized);
        restoreWindows(fallbackHidden);
    });
    registerShortcut("Ambrosia Show Desktop", "Show the Desktop, or the Windows Again", "Meta+Ctrl+Alt+D", () => {
        fallbackAside = fallbackAside.filter(w => w && !w.deleted && w.minimized);
        if (fallbackAside.length > 0) {
            restoreWindows(fallbackAside);
            return;
        }
        const cur = workspace.currentDesktop;
        const onCur = workspace.windowList().filter(w => isHideable(w) && !w.minimized && (w.onAllDesktops || (w.desktops && w.desktops.indexOf(cur) >= 0)));
        hideWindows(onCur, fallbackAside);
    });
}

const probeWindowsEffect = new QTimer();
probeWindowsEffect.singleShot = true;
probeWindowsEffect.interval = 600;
probeWindowsEffect.timeout.connect(() => {
    callDBus("org.kde.KWin", "/Effects", "org.kde.kwin.Effects", "isEffectLoaded", "ambrosia_windows", loaded => {
        if (!loaded) registerHideFallbacks();
    });
});
probeWindowsEffect.start();
