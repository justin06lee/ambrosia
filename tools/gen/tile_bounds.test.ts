import { describe, expect, test } from "bun:test";
import { existsSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { spawnSync } from "node:child_process";
import { join, resolve } from "node:path";

const ROOT = resolve(import.meta.dir, "../..");
const TILES_JS = readFileSync(join(ROOT, "session/kwin-scripts/ambrosia_tiles/contents/code/main.js"), "utf8");

interface Rect {
    x: number;
    y: number;
    width: number;
    height: number;
}

interface MockWindow {
    internalId: string;
    normalWindow: boolean;
    deleted: boolean;
    minimized: boolean;
    fullScreen: boolean;
    skipTaskbar: boolean;
    skipSwitcher: boolean;
    onAllDesktops: boolean;
    onAllDesktopsToggles: boolean[];
    resizeable: boolean;
    minSize: { width: number; height: number };
    maxSize: { width: number; height: number };
    frameGeometry: Rect;
    tile: { padding: number } | null;
    desktops: number[];
    output: number;
    tileChanged: { connect: (fn: () => void) => void; emit: () => void };
    frameGeometryChanged: { connect: (fn: () => void) => void; emit: () => void };
    closed: { connect: (fn: () => void) => void; emit: () => void };
    setMaximize: (v: boolean, h: boolean) => void;
}

function makeSignal() {
    const fns: Array<(...args: any[]) => void> = [];
    return {
        connect(fn: (...args: any[]) => void) {
            fns.push(fn);
        },
        emit(...args: any[]) {
            for (const fn of [...fns]) fn(...args);
        },
    };
}

function makeWindow(opts: {
    id: string;
    minW: number;
    minH: number;
    maxW?: number;
    maxH?: number;
    resizeable?: boolean;
    geom?: Rect;
    tile?: { padding: number } | null;
}): MockWindow {
    const maxW = opts.maxW ?? 16777215;
    const maxH = opts.maxH ?? 16777215;
    return {
        internalId: opts.id,
        normalWindow: true,
        deleted: false,
        minimized: false,
        fullScreen: false,
        skipTaskbar: false,
        skipSwitcher: false,
        onAllDesktopsToggles: [],
        get onAllDesktops() {
            return (this as any)._onAllDesktops ?? false;
        },
        set onAllDesktops(v: boolean) {
            (this as any)._onAllDesktops = v;
            this.onAllDesktopsToggles.push(v);
        },
        resizeable: opts.resizeable ?? !(maxW === opts.minW && maxH === opts.minH),
        minSize: { width: opts.minW, height: opts.minH },
        maxSize: { width: maxW, height: maxH },
        frameGeometry: opts.geom ?? {
            x: 100,
            y: 100,
            width: Math.min(Math.max(opts.minW, 600), maxW),
            height: Math.min(Math.max(opts.minH, 500), maxH),
        },
        tile: opts.tile ?? null,
        desktops: [1],
        output: 0,
        tileChanged: makeSignal(),
        frameGeometryChanged: makeSignal(),
        closed: makeSignal(),
        setMaximize() {},
    };
}

function loadTilesScript(area: Rect, initialWindows: MockWindow[] = []) {
    const shortcuts: Record<string, () => void> = {};
    const pendingTimers: Array<() => void> = [];
    const windowAdded = makeSignal();
    const windowActivated = makeSignal();
    const windowRemoved = makeSignal();
    const screensLockedChanged = makeSignal();
    const windows = [...initialWindows];
    const workspace = {
        activeWindow: windows[0] ?? null as MockWindow | null,
        currentDesktop: 1,
        screens: [0],
        screensLocked: false,
        windowList: () => windows,
        stackingOrder: windows,
        windowAdded,
        windowActivated,
        windowRemoved,
        screensLockedChanged,
        clientArea: () => ({ ...area }),
    };
    class FakeQTimer {
        singleShot = false;
        interval = 0;
        private cb: (() => void) | null = null;
        timeout = {
            connect: (fn: () => void) => {
                this.cb = fn;
            },
        };
        start(_ms?: number) {
            if (this.cb && pendingTimers.indexOf(this.cb) < 0) pendingTimers.push(this.cb);
        }
        restart() {
            this.start(this.interval);
        }
        stop() {
            if (!this.cb) return;
            const i = pendingTimers.indexOf(this.cb);
            if (i >= 0) pendingTimers.splice(i, 1);
        }
        destroy() {}
    }
    const fn = new Function(
        "readConfig",
        "workspace",
        "KWin",
        "QTimer",
        "registerShortcut",
        "options",
        TILES_JS,
    );
    fn(
        (_k: string, def: number) => def,
        workspace,
        { MaximizeArea: 2 },
        FakeQTimer,
        (name: string, _desc: string, _seq: string, cb: () => void) => {
            shortcuts[name] = cb;
        },
        {},
    );
    const flushTimers = () => {
        while (pendingTimers.length > 0) {
            const cb = pendingTimers.shift()!;
            cb();
        }
    };
    return { workspace, shortcuts, windows, flushTimers };
}

// All 15 Ambrosia apps' real minimum/maximum sizes (verified from *Window.qml / Look.qml)
const APPS = [
    { name: "Files", minW: 520, minH: 300 },
    { name: "Settings", minW: 740, minH: 420, maxW: 740 },
    { name: "Notes", minW: 620, minH: 320 },
    { name: "Mail", minW: 880, minH: 520 },
    { name: "Calendar", minW: 700, minH: 440 },
    { name: "Reminders", minW: 640, minH: 360 },
    { name: "Photos", minW: 720, minH: 460 },
    { name: "Music", minW: 760, minH: 480 },
    { name: "Messages", minW: 720, minH: 460 },
    { name: "TextEdit-rich", minW: 585, minH: 180 },
    { name: "Preview", minW: 708, minH: 300 },
    { name: "Calculator", minW: 230, minH: 408, maxW: 230, maxH: 408, resizeable: false },
    { name: "Activity Monitor", minW: 690, minH: 360 },
    { name: "Disk Utility", minW: 780, minH: 400 },
    { name: "Font Book", minW: 640, minH: 380 },
];

describe("Round ADG: ambrosia_tiles minimum/maximum size clamping across all 15 apps", () => {
    const screens = [
        { label: "1440x900 desktop", area: { x: 0, y: 28, width: 1440, height: 792 } },
        { label: "1366x768 laptop", area: { x: 0, y: 28, width: 1366, height: 660 } },
    ];
    const tileActions = [
        "Ambrosia Tile Left",
        "Ambrosia Tile Right",
        "Ambrosia Tile Top",
        "Ambrosia Tile Bottom",
        "Ambrosia Tile Top Left",
        "Ambrosia Tile Top Right",
        "Ambrosia Tile Bottom Left",
        "Ambrosia Tile Bottom Right",
        "Ambrosia Tile Fill",
    ];

    test("every app stays within [minSize, maxSize] and screen bounds on halves, quarters, and Fill (1440x900 and 1366x768)", () => {
        for (const scr of screens) {
            const x0 = scr.area.x + 8;
            const y0 = scr.area.y + 8;
            const W = scr.area.width - 16;
            const H = scr.area.height - 16;
            for (const app of APPS) {
                const win = makeWindow({
                    id: app.name,
                    minW: app.minW,
                    minH: app.minH,
                    maxW: app.maxW,
                    maxH: app.maxH,
                    resizeable: app.resizeable,
                });
                const initial = { ...win.frameGeometry };
                const env = loadTilesScript(scr.area, [win]);
                env.flushTimers();
                for (const action of tileActions) {
                    env.workspace.activeWindow = win;
                    env.shortcuts[action]!();
                    env.flushTimers();
                    const g = win.frameGeometry;
                    if (app.resizeable === false) {
                        // Refused case: fixed-size window (Calculator) is never tiled or resized
                        expect(g, `${scr.label} ${app.name} ${action}`).toEqual(initial);
                        continue;
                    }
                    expect(g.width, `${scr.label} ${app.name} ${action} width >= minW`).toBeGreaterThanOrEqual(Math.min(app.minW, W));
                    expect(g.height, `${scr.label} ${app.name} ${action} height >= minH`).toBeGreaterThanOrEqual(Math.min(app.minH, H));
                    if (app.maxW) {
                        expect(g.width, `${scr.label} ${app.name} ${action} width <= maxW`).toBeLessThanOrEqual(app.maxW);
                    }
                    expect(g.x, `${scr.label} ${app.name} ${action} inside left`).toBeGreaterThanOrEqual(x0);
                    expect(g.y, `${scr.label} ${app.name} ${action} inside top`).toBeGreaterThanOrEqual(y0);
                    expect(g.x + g.width, `${scr.label} ${app.name} ${action} inside right`).toBeLessThanOrEqual(x0 + W);
                    expect(g.y + g.height, `${scr.label} ${app.name} ${action} inside bottom`).toBeLessThanOrEqual(y0 + H);
                }
            }
        }
    });

    test("System Settings (fixed 740w) anchors cleanly at 740w on Left/Right/Fill, and self-heals KWin Quick Tile & 708px restored session", () => {
        const area = { x: 0, y: 28, width: 1440, height: 792 };
        const settings = makeWindow({
            id: "settings-restored",
            minW: 740,
            minH: 420,
            maxW: 740,
            geom: { x: 8, y: 36, width: 708, height: 776 },
            tile: { padding: 8 },
        });
        const env = loadTilesScript(area, [settings]);
        // Initial watch timer self-heals a restored 708px tiled Settings window to 740px untiled!
        env.flushTimers();
        expect(settings.tile).toBeNull();
        expect(settings.frameGeometry).toEqual({ x: 8, y: 36, width: 740, height: 776 });

        // Right half anchors flush right at 740px wide
        env.shortcuts["Ambrosia Tile Right"]!();
        env.flushTimers();
        expect(settings.frameGeometry).toEqual({ x: 1440 - 8 - 740, y: 36, width: 740, height: 776 });

        // Fill centers fixed-width Settings at 740px wide (never stretched to 1424px)
        env.shortcuts["Ambrosia Tile Fill"]!();
        env.flushTimers();
        expect(settings.frameGeometry).toEqual({ x: Math.round((1440 - 740) / 2), y: 36, width: 740, height: 776 });

        // Simulated KWin built-in Quick Tile Left (Meta+Left) forcing 708px immediately untiles & heals to 740px!
        settings.frameGeometry = { x: 0, y: 28, width: 708, height: 776 };
        settings.tile = { padding: 0 };
        settings.tileChanged.emit();
        env.flushTimers();
        expect(settings.tile).toBeNull();
        expect(settings.frameGeometry.width).toBe(740);
        expect(settings.frameGeometry.x).toBe(8);
    });

    test("Calculator (fixed 230x408) refuses tiles & KWin Quick Tile but still centers cleanly", () => {
        const area = { x: 0, y: 28, width: 1440, height: 792 };
        const calc = makeWindow({
            id: "calc",
            minW: 230,
            minH: 408,
            maxW: 230,
            maxH: 408,
            resizeable: false,
            geom: { x: 120, y: 120, width: 230, height: 408 },
        });
        const env = loadTilesScript(area, [calc]);
        env.flushTimers();

        env.shortcuts["Ambrosia Tile Left"]!();
        env.flushTimers();
        expect(calc.frameGeometry).toEqual({ x: 120, y: 120, width: 230, height: 408 });

        env.shortcuts["Ambrosia Tile Center"]!();
        env.flushTimers();
        expect(calc.frameGeometry).toEqual({ x: Math.round((1440 - 230) / 2), y: 28 + Math.round((792 - 408) / 2), width: 230, height: 408 });

        // If KWin quick-tiles Calculator, it is untiled and kept at 230x408
        calc.tile = { padding: 0 };
        calc.frameGeometry = { x: 0, y: 28, width: 708, height: 776 };
        calc.tileChanged.emit();
        env.flushTimers();
        expect(calc.tile).toBeNull();
        expect(calc.frameGeometry.width).toBe(230);
        expect(calc.frameGeometry.height).toBe(408);
    });

    test("Round ADH: login-restored window activates when activeWindow is null, never steals from Welcome/active, and menuview starts before Files", () => {
        const area: Rect = { x: 0, y: 28, width: 1440, height: 792 };
        const env = loadTilesScript(area, []);
        const filesWin = makeWindow({ id: "restored-files", minW: 520, minH: 300, geom: { x: 8, y: 38, width: 800, height: 560 } });
        env.windows.push(filesWin);
        env.workspace.activeWindow = null;
        env.workspace.windowAdded.emit(filesWin);
        env.flushTimers();
        expect(env.workspace.activeWindow as MockWindow | null).toBe(filesWin);

        // Refused case: Welcome or another active window must NOT lose focus.
        const welcome = makeWindow({ id: "welcome", minW: 640, minH: 440, geom: { x: 400, y: 200, width: 640, height: 440 } });
        env.workspace.activeWindow = welcome;
        const secondFiles = makeWindow({ id: "restored-files-2", minW: 520, minH: 300, geom: { x: 40, y: 60, width: 800, height: 560 } });
        env.windows.push(secondFiles);
        env.workspace.windowAdded.emit(secondFiles);
        env.flushTimers();
        expect(env.workspace.activeWindow).toBe(welcome);

        // Refused case: minimized restored window is not activated.
        env.workspace.activeWindow = null;
        const minWin = makeWindow({ id: "restored-min", minW: 520, minH: 300, geom: { x: 8, y: 38, width: 800, height: 560 } });
        minWin.minimized = true;
        env.windows.push(minWin);
        env.workspace.windowAdded.emit(minWin);
        env.flushTimers();
        expect(env.workspace.activeWindow).toBeNull();

        // Systemd ordering & MenuBar fallback check.
        const mvSvc = readFileSync(join(ROOT, "session/ambrosia-menuview.service"), "utf8");
        expect(mvSvc).toContain("org.kde.kappmenuview");
        expect(mvSvc).toContain("Before=ambrosia-files.service");
        const filesSvc = readFileSync(join(ROOT, "files/ambrosia-files.service"), "utf8");
        expect(filesSvc).toContain("ambrosia-menuview.service");
        const menuBar = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        expect(menuBar).toContain('(Apps.normAppId(Apps.activeId) === "org.ambrosia.files" || Apps.activeName === "Files") && bar.appTitles.length === 0');
    });

    test("Round ADS: login-restored minimized windows seed FocusChain without un-minimizing, Dock never dims minimized icons, and Cmd-Tab spans all Spaces", () => {
        const area: Rect = { x: 0, y: 28, width: 1440, height: 792 };
        const env = loadTilesScript(area, []);

        // Login-restored minimized app window gets seeded into FocusChain via onAllDesktops toggle
        // while preserving its desktops list, staying minimized, and never stealing activeWindow.
        const notesMin = makeWindow({ id: "notes-min", minW: 640, minH: 420 });
        notesMin.minimized = true;
        notesMin.desktops = [2];
        env.windows.push(notesMin);
        env.workspace.activeWindow = null;
        env.workspace.windowAdded.emit(notesMin);
        env.flushTimers();
        expect(notesMin.onAllDesktopsToggles).toEqual([true, false]);
        expect(notesMin.onAllDesktops).toBe(false);
        expect(notesMin.desktops).toEqual([2]);
        expect(notesMin.minimized).toBe(true);
        expect(env.workspace.activeWindow).toBeNull();

        // Refused cases: non-minimized window and skipSwitcher minimized window are not toggled.
        const openWin = makeWindow({ id: "mail-open", minW: 880, minH: 520 });
        env.windows.push(openWin);
        env.workspace.windowAdded.emit(openWin);
        const skipWin = makeWindow({ id: "skip-min", minW: 400, minH: 300 });
        skipWin.minimized = true;
        skipWin.skipSwitcher = true;
        env.windows.push(skipWin);
        env.workspace.windowAdded.emit(skipWin);
        env.flushTimers();
        expect(openWin.onAllDesktopsToggles).toEqual([]);
        expect(skipWin.onAllDesktopsToggles).toEqual([]);

        // Dock never dims minimized icons; context menu still uses allMinimized for Show/Hide.
        const dockQml = readFileSync(join(ROOT, "shell/Dock.qml"), "utf8");
        expect(dockQml).toContain("dimmed: false");
        expect(dockQml).toContain("allMinimized: hasWindows && model.IsMinimized === true");
        expect(dockQml).toContain('allMinimized ? Tr.t("Show") : Tr.t("Hide")');
        expect(dockQml).not.toContain("dimmed: hasWindows && model.IsMinimized === true");

        // WindowSwitcher shows all apps across Spaces at full opacity and reads saved accent.
        const kwinrc = readFileSync(join(ROOT, "session/xdg/kwinrc"), "utf8");
        expect(kwinrc).toContain("DesktopMode=0");
        const swQml = readFileSync(join(ROOT, "session/look-and-feel/org.ambrosia.desktop/contents/windowswitcher/WindowSwitcher.qml"), "utf8");
        expect(swQml).toContain("hiddenOf: entry => false");
        expect(swQml).toContain("tabBox.savedAccent");
    });

    test("Round ADY: Cmd-Tab snapshots Workspace.windows + badges before Instantiator, Music handles raiseRequested, and ambrosia_desktop provides Cmd-H/F11 fallback", () => {
        const swQml = readFileSync(join(ROOT, "session/look-and-feel/org.ambrosia.desktop/contents/windowswitcher/WindowSwitcher.qml"), "utf8");
        expect(swQml).not.toContain("property var windows: KWin.Workspace.windows");
        expect(swQml).toContain("snapshotWindows = KWin.Workspace.windows;");
        expect(swQml).toContain("snapshotSaid = tabBox.badges();");
        expect(swQml).toContain("property var windows: tabBox.snapshotWindows");
        const musicQml = readFileSync(join(ROOT, "music/qml/MusicWindow.qml"), "utf8");
        expect(musicQml).toContain("function onRaiseRequested() { App.activate(win); }");
        const desktopJs = readFileSync(join(ROOT, "session/kwin-scripts/ambrosia_desktop/contents/code/main.js"), "utf8");
        expect(desktopJs).toContain('isEffectLoaded", "ambrosia_windows"');
        expect(desktopJs).toContain('registerShortcut("Ambrosia Hide App", "Hide the App in Front", "Meta+Ctrl+Alt+H"');
        expect(desktopJs).toContain('registerShortcut("Ambrosia Hide Others", "Hide Every App but the One in Front", "Meta+Ctrl+Alt+Shift+H"');
        expect(desktopJs).toContain('registerShortcut("Ambrosia Show Desktop", "Show the Desktop, or the Windows Again", "Meta+Ctrl+Alt+D"');
    });

    test("Round AED: focus restores to prior active window after null activation, lock screen unlock, Spotlight, Mission Control, Overlay, and refuses while locked", () => {
        const area: Rect = { x: 0, y: 28, width: 1440, height: 792 };
        const mail = makeWindow({ id: "mail", minW: 880, minH: 520 });
        const files = makeWindow({ id: "files", minW: 520, minH: 300 });
        const env = loadTilesScript(area, [files, mail]);

        // Activate Mail -> becomes lastActiveWindow.
        env.workspace.activeWindow = mail;
        env.workspace.windowActivated.emit(mail);

        const getActive = () => env.workspace.activeWindow as MockWindow | null;

        // Transient overlay/Spotlight/dialog closes and leaves activeWindow === null -> Mail gets focus back!
        env.workspace.activeWindow = null;
        env.workspace.windowActivated.emit(null);
        env.flushTimers();
        expect(getActive()).toBe(mail);

        // Refused case: while screen is locked, focus must NOT be restored behind lock screen!
        env.workspace.screensLocked = true;
        env.workspace.activeWindow = null;
        env.workspace.windowActivated.emit(null);
        env.flushTimers();
        expect(getActive()).toBeNull();

        // Screen unlocks -> prior active window (Mail) gets focus back!
        env.workspace.screensLocked = false;
        env.workspace.screensLockedChanged.emit();
        env.flushTimers();
        expect(getActive()).toBe(mail);

        // If Mail closes, topmost remaining eligible window (Files) gets focus instead of null!
        mail.deleted = true;
        env.windows.splice(env.windows.indexOf(mail), 1);
        env.workspace.activeWindow = null;
        env.workspace.windowRemoved.emit(mail);
        env.flushTimers();
        expect(getActive()).toBe(files);

        // Mission Control saves & restores prevActiveWindow on Escape; Search drops Exclusive focus on close;
        // Overlay retries focus & closes stale highlight; TextEdit & Notes hide caret when inactive.
        const missionMain = readFileSync(join(ROOT, "session/kwin-effects/ambrosia_mission/contents/ui/main.qml"), "utf8");
        expect(missionMain).toContain("property var prevActiveWindow: null");
        expect(missionMain).toContain("function finishHide()");
        const missionScreen = readFileSync(join(ROOT, "session/kwin-effects/ambrosia_mission/contents/ui/MissionScreen.qml"), "utf8");
        expect(missionScreen).toContain("mission.markPicked()");
        const searchQml = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
        expect(searchQml).toContain("asking = open;");
        const overlayQml = readFileSync(join(ROOT, "shell/Overlay.qml"), "utf8");
        expect(overlayQml).toContain("id: focusRetry");
        const teQml = readFileSync(join(ROOT, "textedit/qml/EditorWindow.qml"), "utf8");
        expect(teQml).toContain("visible: win.looksActive && win.edit && win.edit.activeFocus");
        const notesQml = readFileSync(join(ROOT, "notes/qml/NotePane.qml"), "utf8");
        expect(notesQml).toContain("visible: pane.window.looksActive && edit.activeFocus");
    });

    test("Round AEE: staggered session restore + exact appId login pin + row-shift-safe reveal keep user-opened apps in front", () => {
        const filesMain = readFileSync(join(ROOT, "files/src/main.cpp"), "utf8");
        expect(filesMain).toContain("files.restoreAsync(false,");

        const appsQml = readFileSync(join(ROOT, "shell/Apps.qml"), "utf8");
        expect(appsQml).toContain("property string appId: \"\"");
        expect(appsQml).toContain("const targetRow = appId !== \"\" ? apps.rowOfAppId(appId) : row;");
        expect(appsQml).toContain("function markRestoringApp(id)");
        expect(appsQml).toContain("function pinUserApp(id, preferTitle)");
        expect(appsQml).toContain("function noteMappedRows(parent, first, last)");
        expect(appsQml).toContain("function guardPinnedUserApp(curActiveId)");
        expect(appsQml).toContain("id: reclaimPinned");
        expect(appsQml).toContain("apps.noteMappedRows(parent, first, last);");
        expect(appsQml).toContain("apps.fulfillPendingUserApp();");
        expect(appsQml).not.toContain("Ambrosia Pin User Front");
        const shellQml = readFileSync(join(ROOT, "shell/shell.qml"), "utf8");
        expect(shellQml).toContain('else if (cmd === "restoringApp") Apps.markRestoringApp(parts[1] || "");');
        const tilesJs = readFileSync(join(ROOT, "session/kwin-scripts/ambrosia_tiles/contents/code/main.js"), "utf8");
        expect(tilesJs).not.toContain("Ambrosia Pin User Front");
        expect(tilesJs).toContain("function lowerWindowBehind(w)");
        expect(tilesJs).toContain("function raiseWindowTop(w)");
        const settingsApp = readFileSync(join(ROOT, "settings/src/app.cpp"), "utf8");
        expect(settingsApp).toContain('kitShellActivateApp(QStringLiteral("org.ambrosia.settings"))');
        const calendarApp = readFileSync(join(ROOT, "calendar/src/app.cpp"), "utf8");
        expect(calendarApp).toContain('kitShellActivateApp(QStringLiteral("org.ambrosia.calendar"))');

        // Test session/ambrosia-restore-session with fake daemon & launcher:
        const script = join(ROOT, "session/ambrosia-restore-session");
        expect(spawnSync("bash", ["-n", script], { encoding: "utf8" }).status).toBe(0);

        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-aee-restore-"));
        try {
            const stateDir = join(tmp, "state");
            const binDir = join(tmp, "bin");
            mkdirSync(stateDir, { recursive: true });
            mkdirSync(binDir, { recursive: true });
            const daemonLog = join(tmp, "daemon.log");
            const launchLog = join(tmp, "launch.log");
            const fakeDaemon = join(binDir, "fake-daemon");
            const fakeLauncher = join(binDir, "fake-launcher");
            writeFileSync(fakeDaemon, `#!/bin/sh\necho "daemon:$XDG_SESSION_DESKTOP:$(test -f "$XDG_STATE_HOME/plasmasessionrestorestaterc" && echo has_file || echo empty)" >> "${daemonLog}"\nexit 0\n`, { mode: 0o755 });
            writeFileSync(fakeLauncher, `#!/bin/sh\necho "$1" >> "${launchLog}"\n`, { mode: 0o755 });

            // 1. Refused / non-Ambrosia session: execs real daemon directly without touching state file
            writeFileSync(join(stateDir, "plasmasessionrestorestaterc"), "[0]\nappId=org.ambrosia.calculator.desktop\n");
            const rPlasma = spawnSync("bash", [script], {
                env: {
                    ...process.env,
                    XDG_SESSION_DESKTOP: "KDE",
                    XDG_STATE_HOME: stateDir,
                    AMBROSIA_RESTORE_REAL_BIN: fakeDaemon,
                    AMBROSIA_RESTORE_LAUNCHER: fakeLauncher,
                    AMBROSIA_RESTORE_STAGGER_SEC: "0.05",
                },
                encoding: "utf8",
            });
            expect(rPlasma.status, rPlasma.stderr).toBe(0);
            expect(readFileSync(daemonLog, "utf8").trim()).toBe("daemon:KDE:has_file");
            expect(existsSync(launchLog)).toBe(false);

            // 2. Ambrosia session: daemon sees empty state file, valid apps launch staggered (Files & invalid traversal skipped)
            writeFileSync(join(stateDir, "plasmasessionrestorestaterc"), [
                "[0]",
                "appId=org.ambrosia.calculator.desktop",
                "[1]",
                "appId=org.ambrosia.files.desktop",
                "[2]",
                "appId=../evil.desktop",
                "[3]",
                "appId=org.ambrosia.notes.desktop",
                "",
            ].join("\n"));
            const rAmb = spawnSync("bash", [script], {
                env: {
                    ...process.env,
                    XDG_SESSION_DESKTOP: "ambrosia",
                    XDG_STATE_HOME: stateDir,
                    XDG_RUNTIME_DIR: tmp,
                    AMBROSIA_RESTORE_REAL_BIN: fakeDaemon,
                    AMBROSIA_RESTORE_LAUNCHER: fakeLauncher,
                    AMBROSIA_RESTORE_STAGGER_SEC: "0.05",
                    AMBROSIA_RESTORE_INITIAL_WAIT_SEC: "0.1",
                },
                encoding: "utf8",
            });
            expect(rAmb.status, rAmb.stderr).toBe(0);
            const dLines = readFileSync(daemonLog, "utf8").trim().split("\n");
            expect(dLines[dLines.length - 1]).toBe("daemon:ambrosia:empty");
            const launched = readFileSync(launchLog, "utf8").trim().split("\n");
            expect(launched).toEqual(["org.ambrosia.calculator", "org.ambrosia.notes"]);
            // When daemon exited without writing a fresh state file, saved apps are preserved!
            expect(existsSync(join(stateDir, "plasmasessionrestorestaterc"))).toBe(true);
            expect(existsSync(join(stateDir, "plasmasessionrestorestaterc.ambrosia-pending"))).toBe(false);
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 30000);

    test("Round AER: macOS background-window click/scroll bindings and active==front raise invariant", () => {
        const kwinrc = readFileSync(join(ROOT, "session/xdg/kwinrc"), "utf8");
        expect(kwinrc).toContain("[MouseBindings]");
        expect(kwinrc).toContain("CommandWindow1=Activate, raise and pass click");
        expect(kwinrc).toContain("CommandWindow2=Nothing");
        expect(kwinrc).toContain("CommandWindow3=Nothing");
        expect(kwinrc).toContain("CommandWindowWheel=Scroll");
        expect(kwinrc).toContain("CommandInactiveTitlebar1=Activate and raise");
        expect(kwinrc).toContain("CommandInactiveTitlebar2=Nothing");
        expect(kwinrc).toContain("CommandInactiveTitlebar3=Nothing");
        expect(kwinrc).toContain("CommandActiveTitlebar2=Nothing");
        expect(kwinrc).toContain("CommandActiveTitlebar3=Nothing");
        expect(kwinrc).toContain("CommandTitlebarWheel=Nothing");
        // Never allow KDE's activate-without-raise defaults
        expect(kwinrc).not.toContain("Activate and pass click");

        const glassCpp = readFileSync(join(ROOT, "glass/effect/glass.cpp"), "utf8");
        expect(glassCpp).toContain("&Workspace::windowActivated");
        expect(glassCpp).toContain("workspace()->raiseWindow(w)");

        const styleCpp = readFileSync(join(ROOT, "style/src/style.cpp"), "utf8");
        expect(styleCpp).toContain("_ambrosia_bg_popup");
        expect(styleCpp).toContain("wh->setTransientParent(nullptr)");
        expect(styleCpp).toContain("whGuard->setTransientParent(savedParent)");

        const finderQml = readFileSync(join(ROOT, "files/qml/FinderWindow.qml"), "utf8");
        expect(finderQml).toContain("onAboutToShow: wasActive = win.active");
        expect(finderQml).toContain("onClosed: if (wasActive) win.requestActivate()");

        // Background context menus must never light up an inactive window's traffic lights
        // Only scan window/panel/dialog QML files (avoids synchronously reading 2,000+ non-window pane components in settings/qml/)
        const qmlDirs = ["activity-monitor", "calculator", "calendar", "disk-utility", "files", "fontbook", "kit", "mail", "messages", "music", "notes", "photos", "preview-app", "reminders", "settings", "textedit"];
        let checkedWindows = 0;
        for (const d of qmlDirs) {
            const qdir = d === "kit" ? join(ROOT, "kit") : join(ROOT, d, "qml");
            for (const f of readdirSync(qdir)) {
                if (!/(Window|Panel|Dialog)\.qml$/.test(f)) continue;
                const src = readFileSync(join(qdir, f), "utf8");
                if (src.includes("property bool looksActive:") && src.includes("property int menusOpen:")) {
                    checkedWindows++;
                    expect(src, `${d}/${f}`).toContain("menuOpenedWhileActive");
                    expect(src, `${d}/${f}`).toContain("(menusOpen > 0 && menuOpenedWhileActive)");
                }
            }
        }
        expect(checkedWindows).toBeGreaterThanOrEqual(28);
    }, 30000);

    test("Round AES: Mission Control FixtureGlass resolves *_dark materials, saturation, optical tint, specular rim and cut-glass edge", () => {
        const protocolCpp = readFileSync(join(ROOT, "glass/effect/protocol.cpp"), "utf8");
        expect(protocolCpp).toContain('QStringLiteral("whole"), pane.whole');
        expect(protocolCpp).toContain('QStringLiteral("saturation"), double(m.saturation)');
        expect(protocolCpp).toContain('QStringLiteral("gain"), double(law.gain)');
        expect(protocolCpp).toContain('QStringLiteral("knee"), knee');
        expect(protocolCpp).toContain('QStringLiteral("lift"), double(law.lift)');

        const fixtureQml = readFileSync(join(ROOT, "session/kwin-effects/ambrosia_mission/contents/ui/FixtureGlass.qml"), "utf8");
        expect(fixtureQml).toContain('rawMaterial.endsWith("_dark")');
        expect(fixtureQml).toContain("rawMaterial.slice(0, -5)");
        expect(fixtureQml).toContain("Math.max(-1, Math.min(1, raw - 1))");
        expect(fixtureQml).toContain("Theme.color.material[baseName]");
        expect(fixtureQml).toContain("pane.reducedTransparency");
        expect(fixtureQml).toContain("pane.highContrast || pane.showBorders");
        expect(fixtureQml).toContain("pane.outerEdgePath");
        expect(fixtureQml).toContain("pane.ringPath");

        const missionQml = readFileSync(join(ROOT, "session/kwin-effects/ambrosia_mission/contents/ui/MissionScreen.qml"), "utf8");
        expect(missionQml).toContain("Theme.dark ? 0.33 : Math.min(1, Theme.material.regular.saturate - 1)");
        expect(missionQml).not.toContain("saturation: Theme.material.regular.saturate - 1");
    });

    test("Round AEU: Spotlight early-key capture queues keys across slow shell (1-4s), releases deadlocked/stopped/killed shell promptly, and cancels on click", () => {
        const glassCpp = readFileSync(join(ROOT, "glass/effect/glass.cpp"), "utf8");
        expect(glassCpp).toContain("focusedKeyboardSurfaceAboutToChange");
        expect(glassCpp).toContain("flushPendingSearchCmds()");
        expect(glassCpp).toContain("onSearchWatchdogTick");
        expect(glassCpp).toContain("readShellProcState");
        expect(glassCpp).toContain("/proc/%1/task/%1/stat");
        expect(glassCpp).toContain("deltaTicks >= 2");
        expect(glassCpp).toContain("hasSearchAck");
        expect(glassCpp).toContain("handleSearchPointerButton");
        expect(glassCpp).toContain("elapsedMs >= 6000 || (!acked && idleMs >= 1200)");
        expect(glassCpp).toContain("m_searchSubmitted = true");
        // Never allow fixed 600ms cutoff that leaks slow-shell typing to background app
        expect(glassCpp).not.toContain("m_searchCaptureTimer.start(600)");

        const shellQml = readFileSync(join(ROOT, "shell/shell.qml"), "utf8");
        expect(shellQml).toContain("ambrosia-search.ack");
        expect(shellQml).toContain('searchAckFile.setText("ack:" + seq + "\\n")');
        expect(shellQml).toContain("AMBROSIA_SEARCH_DELAY_MS");
    });

    test("Round AEV: mid-restore logout, power cut, multi-window apps, and refused emptySession preserve every unstarted app and window", async () => {
        const script = join(ROOT, "session/ambrosia-restore-session");
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-aev-"));
        try {
            const stateDir = join(tmp, "state");
            const binDir = join(tmp, "bin");
            const logFile = join(tmp, "launched.log");
            mkdirSync(stateDir, { recursive: true });
            mkdirSync(binDir, { recursive: true });

            // Fake Plasma daemon: records launched apps into STATE_FILE on SIGTERM
            // (simulating Plasma saving only the apps that had already started)
            const fakeDaemon = join(binDir, "fake-daemon");
            writeFileSync(
                fakeDaemon,
                `#!/usr/bin/env bash
STATE_FILE="$XDG_STATE_HOME/plasmasessionrestorestaterc"
FLUSH_MODE="\${FAKE_DAEMON_FLUSH:-partial}"
trap '
  if [ "$FLUSH_MODE" = "partial" ] && [ -s "$FAKE_LAUNCH_LOG" ]; then
    idx=0
    : > "$STATE_FILE"
    while IFS= read -r a; do
      [ -n "$a" ] || continue
      [ "$idx" -gt 0 ] && printf "\\n" >> "$STATE_FILE"
      printf "[%d]\\nappId=%s.desktop\\n" "$idx" "$a" >> "$STATE_FILE"
      idx=$((idx + 1))
    done < "$FAKE_LAUNCH_LOG"
  fi
  exit 0
' TERM INT
ORIG_PPID=$PPID
i=0
while [ $i -lt 150 ]; do
  [ "$(ps -o ppid= -p $$ 2>/dev/null | tr -d ' ')" = "$ORIG_PPID" ] || exit 0
  sleep 0.2
  i=$((i + 1))
done
`,
                { mode: 0o755 },
            );

            const fakeLauncher = join(binDir, "fake-launcher");
            writeFileSync(
                fakeLauncher,
                `#!/usr/bin/env bash
printf '%s\\n' "$1" >> "$FAKE_LAUNCH_LOG"
`,
                { mode: 0o755 },
            );

            // Fake kreadconfig6 that defaults to restorePreviousLogout
            const fakeKread = join(binDir, "kreadconfig6");
            writeFileSync(
                fakeKread,
                `#!/usr/bin/env bash
echo "\${FAKE_LOGIN_MODE:-restorePreviousLogout}"
`,
                { mode: 0o755 },
            );

            const stateFile = join(stateDir, "plasmasessionrestorestaterc");
            const remFile = join(stateDir, "plasmasessionrestorestaterc.ambrosia-remaining");
            const pendFile = join(stateDir, "plasmasessionrestorestaterc.ambrosia-pending");

            const baseEnv = {
                ...process.env,
                PATH: `${binDir}:${process.env.PATH ?? "/usr/bin:/bin"}`,
                XDG_SESSION_DESKTOP: "ambrosia",
                XDG_STATE_HOME: stateDir,
                AMBROSIA_RESTORE_REAL_BIN: fakeDaemon,
                AMBROSIA_RESTORE_LAUNCHER: fakeLauncher,
                AMBROSIA_RESTORE_INITIAL_WAIT_SEC: "0.05",
                AMBROSIA_RESTORE_STAGGER_SEC: "0.45",
                FAKE_LAUNCH_LOG: logFile,
            };

            // Case 1: Mid-restore clean logout (SIGTERM) with multi-window Konsole (3x)
            // + single-instance Ambrosia apps (mail, notes, calculator).
            // Plasma writes only the 1st Konsole on exit; remaining 2 Konsoles + 3 Ambrosia
            // apps must all be merged back into plasmasessionrestorestaterc!
            writeFileSync(
                stateFile,
                [
                    "[0]",
                    "appId=org.kde.konsole.desktop",
                    "count=2",
                    "",
                    "[1]",
                    "appId=org.kde.konsole.desktop",
                    "",
                    "[2]",
                    "appId=org.ambrosia.textedit.desktop",
                    "",
                    "[3]",
                    "appId=org.ambrosia.textedit.desktop",
                    "",
                    "[4]",
                    "appId=org.ambrosia.mail.desktop",
                    "",
                    "[5]",
                    "appId=org.ambrosia.calculator.desktop",
                    "",
                ].join("\n"),
            );
            writeFileSync(logFile, "");

            const p1 = Bun.spawn(["bash", script], { env: baseEnv, stdout: "pipe", stderr: "pipe" });
            // Wait until exactly 2 launches happen (konsole #1, konsole #2) then SIGTERM mid-restore
            const deadline1 = Date.now() + 5000;
            while (Date.now() < deadline1) {
                const lines = readFileSync(logFile, "utf8").trim().split("\n").filter(Boolean);
                const remLines = existsSync(remFile) ? readFileSync(remFile, "utf8").trim().split("\n").filter(Boolean) : [];
                if (lines.length >= 2 && remLines.length > 0 && remLines.length <= 4) break;
                await Bun.sleep(40);
            }
            p1.kill("SIGTERM");
            await p1.exited;

            const launched1 = readFileSync(logFile, "utf8").trim().split("\n").filter(Boolean);
            expect(launched1.length).toBeGreaterThanOrEqual(2);
            expect(launched1.length).toBeLessThan(6);
            const mergedState = readFileSync(stateFile, "utf8");
            const mergedIds = [...mergedState.matchAll(/^appId=(.+)\.desktop$/gm)].map((m) => m[1]);
            // All 3 Konsole windows preserved (running + unstarted), textedit deduped to 1, mail + calc preserved
            expect(mergedIds.filter((id) => id === "org.kde.konsole").length).toBe(3);
            expect(mergedIds.filter((id) => id === "org.ambrosia.textedit").length).toBe(1);
            expect(mergedIds).toContain("org.ambrosia.mail");
            expect(mergedIds).toContain("org.ambrosia.calculator");
            expect(existsSync(remFile)).toBe(false);
            expect(existsSync(pendFile)).toBe(false);

            // Case 2: Mid-restore hard power cut (SIGKILL) while Plasma already wrote
            // a partial STATE_FILE (only 1st app) AND REMAINING_FILE holds the rest.
            // Next login must recover ALL apps without dropping unstarted ones!
            writeFileSync(logFile, "");
            const p2 = Bun.spawn(["bash", script], { env: baseEnv, stdout: "pipe", stderr: "pipe" });
            const deadline2 = Date.now() + 5000;
            while (Date.now() < deadline2) {
                const lines = readFileSync(logFile, "utf8").trim().split("\n").filter(Boolean);
                const remLines = existsSync(remFile) ? readFileSync(remFile, "utf8").trim().split("\n").filter(Boolean) : [];
                if (lines.length >= 1 && remLines.length > 0 && remLines.length <= 5) break;
                await Bun.sleep(40);
            }
            // Simulate Plasma having saved the 1st already-started Konsole before power loss
            writeFileSync(stateFile, "[0]\nappId=org.kde.konsole.desktop\n");
            p2.kill("SIGKILL");
            await p2.exited;
            expect(existsSync(remFile)).toBe(true);

            // Next login after power cut (fast stagger so all restore completely)
            writeFileSync(logFile, "");
            const p3 = Bun.spawn(["bash", script], {
                env: { ...baseEnv, AMBROSIA_RESTORE_INITIAL_WAIT_SEC: "0", AMBROSIA_RESTORE_STAGGER_SEC: "0" },
                stdout: "pipe",
                stderr: "pipe",
            });
            const deadline3 = Date.now() + 5000;
            while (Date.now() < deadline3) {
                const lines = readFileSync(logFile, "utf8").trim().split("\n").filter(Boolean);
                if (lines.length >= 6 && !existsSync(remFile)) break;
                await Bun.sleep(40);
            }
            p3.kill("SIGTERM");
            await p3.exited;
            const launched3 = readFileSync(logFile, "utf8").trim().split("\n").filter(Boolean);
            expect(launched3.filter((id) => id === "org.kde.konsole").length).toBe(3);
            expect(launched3.filter((id) => id === "org.ambrosia.textedit").length).toBe(1);
            expect(launched3).toContain("org.ambrosia.mail");
            expect(launched3).toContain("org.ambrosia.calculator");

            // Case 3 (refused case): emptySession loginMode clears pending/remaining and
            // does NOT launch any saved apps.
            writeFileSync(logFile, "");
            writeFileSync(remFile, "org.ambrosia.mail\n");
            writeFileSync(pendFile, "[0]\nappId=org.ambrosia.calculator.desktop\n");
            const p4 = Bun.spawn(["bash", script], {
                env: { ...baseEnv, FAKE_LOGIN_MODE: "emptySession" },
                stdout: "pipe",
                stderr: "pipe",
            });
            await Bun.sleep(200);
            p4.kill("SIGTERM");
            await p4.exited;
            expect(readFileSync(logFile, "utf8").trim()).toBe("");
            expect(existsSync(remFile)).toBe(false);
            expect(existsSync(pendFile)).toBe(false);

            // Static checks on Files multi-window restore protection
            const filesAppCpp = readFileSync(join(ROOT, "files/src/app.cpp"), "utf8");
            expect(filesAppCpp).toContain("s_pendingRestore");
            expect(filesAppCpp).toContain("for (const QJsonObject &pending : std::as_const(s_pendingRestore))");
            expect(filesAppCpp).toContain("s_pendingRestore = *entries;");
            expect(filesAppCpp).toContain("s_pendingRestore.takeFirst()");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    }, 30000);

    test("Round AFF: MenuView submenu chevron aligns with shortcut column, flips in RTL, anchors rows for RTL, and Overlay blurArea matches radius 14", () => {
        const menuQml = readFileSync(join(ROOT, "shell/MenuView.qml"), "utf8");
        const overlayQml = readFileSync(join(ROOT, "shell/Overlay.qml"), "utf8");

        // Submenu chevron matches macOS 27.3 weight/size/right-edge alignment & flips horizontally in RTL.
        expect(menuQml).toContain("size: 16.5");
        expect(menuQml).toContain("weight: 2.8");
        expect(menuQml).toContain("rightMargin: 8.5");
        expect(menuQml).toContain("xScale: Tr.isRtl ? -1 : 1");

        // Leading row items use anchors.left (not raw x:) so Arabic RTL LayoutMirroring never collides with shortcuts.
        expect(menuQml).toContain("anchors { left: parent.left; leftMargin: row.textLeft;");
        expect(menuQml).not.toMatch(/id:\s*label[\s\S]{0,120}\bx:\s*row\.textLeft/);

        // Overlay menu blurArea radii match MenuView Glass radius: 14 (no stale radius: 12).
        expect(menuQml).toContain("radius: 14");
        expect(overlayQml).toContain("Region { item: slot; radius: 14 }");
        expect(overlayQml).toContain("Region { item: helpPreviewMenu; radius: 14 }");
        expect(overlayQml).not.toContain("Region { item: slot; radius: 12 }");
        expect(overlayQml).not.toContain("Region { item: helpPreviewMenu; radius: 12 }");
    });

    test("Round AFG: NotificationCenter peek/blurArea/focusRing and Notifications banner match NotificationCard radius 19, localize Edit Widgets/ago(), and anchor for RTL", () => {
        const cardQml = readFileSync(join(ROOT, "shell/NotificationCard.qml"), "utf8");
        const ncQml = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");
        const bannersQml = readFileSync(join(ROOT, "shell/Notifications.qml"), "utf8");

        expect(cardQml).toContain("radius: 19");
        expect(ncQml).toContain("readonly property real corner: 19");
        expect(ncQml).toContain("Region { item: card; radius: 19 }");
        expect(ncQml).not.toContain("readonly property real corner: 22");
        expect(ncQml).not.toContain("Region { item: card; radius: 22 }");
        expect(bannersQml).toContain("Region { item: banner; radius: 19 }");
        expect(bannersQml).not.toContain("Region { item: banner; radius: 22 }");

        expect(ncQml).toContain('text: nc.editingWidgets ? Tr.t("Done") : Tr.t("Edit Widgets")');
        expect(cardQml).toContain('Tr.t("now")');
        expect(cardQml).toContain('Tr.fmt("%1m ago"');
        expect(cardQml).toContain('Tr.t("Yesterday")');
        expect(cardQml).toContain("Qt.locale().toString(then,");
        expect(cardQml).toContain("anchors { left: parent.left; leftMargin: 14 }");
        expect(cardQml).toContain("id: titleLabel\n                    anchors.left: parent.left");
    });

    test("Round AFH: Control Center Bar Row locks height 30, shell surfaces unify Tr.isRtl, and Spotlight anchors/tracks Arabic RTL cleanly", () => {
        const ccQml = readFileSync(join(ROOT, "shell/ControlCenter.qml"), "utf8");
        const barQml = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        const searchQml = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");

        // Display & Sound slider rows share identical 30pt height so Display never shifts 5pt up.
        expect(ccQml).toContain("Row {\n                width: parent.width\n                height: 30\n                spacing: 8");

        // Unified Tr.isRtl across ControlCenter, MenuBar, and Search (honors AMBROSIA_LANG).
        expect(ccQml).toContain("LayoutMirroring.enabled: Tr.isRtl");
        expect(barQml).toContain("LayoutMirroring.enabled: Tr.isRtl");
        expect(searchQml).toContain("LayoutMirroring.enabled: Tr.isRtl");

        // Spotlight magnifier & placeholder mirror cleanly in RTL, and Arabic text uses 0 letterSpacing.
        expect(searchQml).toContain("anchors { left: parent.left; leftMargin: 18.5;");
        expect(searchQml).toContain("anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }");
        expect(searchQml).toContain("horizontalAlignment: Text.AlignLeft");
        expect(searchQml).toContain("font.letterSpacing: /[\\u0600-\\u06FF");
    });

    test("Round AFI: KDecoration3 Dark active titlebar matches macOS 27.3 RGB(172,170,169) and zeroes Arabic cursive letterSpacing", () => {
        const decCpp = readFileSync(join(ROOT, "decoration/src/decoration.cpp"), "utf8");
        expect(decCpp).toContain("static bool hasArabicScript(const QString &s)");
        expect(decCpp).toContain("font.setLetterSpacing(QFont::AbsoluteSpacing, hasArabicScript(shown) ? 0.0 : -0.15);");
        expect(decCpp).toContain("active ? QColor(172, 170, 169) : QColor(96, 95, 95)");
        expect(decCpp).not.toContain("QColor(158, 157, 157)");
    });

    test("Round AFO: Force Quit takes Overlay+Exclusive keyboard focus while unobstructed, yields to Top+None under Overlay dialogs, preserves empty-appId selection, and closes on Welcome/Installer", () => {
        const shellQml = readFileSync(join(ROOT, "shell/shell.qml"), "utf8");
        const fqBlock = shellQml.slice(shellQml.indexOf("id: fqWin"), shellQml.indexOf("FileView {\n        id: searchAckFile"));
        expect(fqBlock).toContain("WlrLayershell.layer: wantsFocus ? WlrLayer.Overlay : WlrLayer.Top");
        expect(fqBlock).toContain('readonly property bool wantsFocus: Popups.kind === "" && !Popups.searchOpen && !Popups.welcomeOpen && !Popups.installerOpen');
        expect(fqBlock).toContain("WlrLayershell.keyboardFocus: (wantsFocus && asking) ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None");
        expect(fqBlock).not.toContain("WlrKeyboardFocus.OnDemand");
        const fqQml = readFileSync(join(ROOT, "shell/ForceQuit.qml"), "utf8");
        expect(fqQml).toContain('const keyOf = (app) => app ? (app.appId !== "" ? ("id:" + app.appId) : ("name:" + app.name)) : "";');
        const popupsQml = readFileSync(join(ROOT, "shell/Popups.qml"), "utf8");
        expect(popupsQml).toContain("onWelcomeOpenChanged: if (welcomeOpen) forceQuitOpen = false");
        expect(popupsQml).toContain("onInstallerOpenChanged: if (installerOpen) forceQuitOpen = false");

        // Behavioral KWin script test: ambrosia_tiles must NOT steal keyboard focus
        // back from an input-taking quickshell layer surface (Force Quit, Welcome,
        // Spotlight), MUST still restore focus when only passive shell layers
        // (Dock/MenuBar/Wallpaper, wantsInput=false) exist, and MUST restore focus
        // to the prior app as soon as Force Quit closes!
        const area = { x: 0, y: 28, width: 1440, height: 792 };
        const filesWin = makeWindow({ id: "files", minW: 520, minH: 360, geom: { x: 80, y: 80, width: 900, height: 580 } });
        (filesWin as any).resourceClass = "org.ambrosia.files";
        const dockLayer = makeWindow({ id: "dock", minW: 100, minH: 40, geom: { x: 0, y: 769, width: 1440, height: 131 } });
        dockLayer.normalWindow = false;
        dockLayer.skipTaskbar = true;
        (dockLayer as any).dock = true;
        (dockLayer as any).resourceClass = "quickshell";
        (dockLayer as any).wantsInput = false;
        const fqLayer = makeWindow({ id: "fq", minW: 370, minH: 310, geom: { x: 0, y: 0, width: 1440, height: 900 } });
        fqLayer.normalWindow = false;
        fqLayer.skipTaskbar = true;
        (fqLayer as any).resourceClass = "quickshell";
        (fqLayer as any).wantsInput = true;

        const wins = [filesWin, dockLayer];
        const env = loadTilesScript(area, wins);
        const getActive = () => env.workspace.activeWindow;
        env.workspace.activeWindow = filesWin;
        env.workspace.windowActivated.emit(filesWin);
        env.flushTimers();

        // Force Quit maps with Exclusive keyboard focus -> workspace.activeWindow drops to null.
        env.workspace.windowList().push(fqLayer);
        env.workspace.activeWindow = null;
        env.workspace.windowActivated.emit(null);
        env.flushTimers();
        // Refused case: must NOT steal focus back to filesWin while fqLayer wantsInput!
        expect(getActive()).toBeNull();

        // Force Quit closes -> only passive dockLayer (wantsInput=false) remains -> focus restores to filesWin!
        const wlist = env.workspace.windowList();
        wlist.splice(wlist.indexOf(fqLayer), 1);
        fqLayer.deleted = true;
        env.workspace.windowRemoved.emit(fqLayer);
        env.flushTimers();
        expect(getActive()).toBe(filesWin);
    });
});
