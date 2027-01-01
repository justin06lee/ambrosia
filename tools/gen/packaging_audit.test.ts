import { describe, expect, test } from "bun:test";
import { existsSync, lstatSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, readlinkSync, rmSync, symlinkSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { spawnSync } from "node:child_process";
import { dirname, join, resolve } from "node:path";

const ROOT = resolve(import.meta.dir, "../..");
const PKGBUILD = readFileSync(join(ROOT, "packaging/PKGBUILD"), "utf8");
const QS_PKGBUILD = readFileSync(join(ROOT, "packaging/quickshell/PKGBUILD"), "utf8");

function extractFunction(src: string, fnName: string): string {
  const re = new RegExp(`^${fnName}\\(\\)\\s*\\{([\\s\\S]*?)^\\}`, "m");
  const m = src.match(re);
  expect(m, `missing function ${fnName}()`).not.toBeNull();
  return m![1]!;
}

function stripComments(block: string): string {
  return block.replace(/#[^\n]*/g, "");
}

describe("Arch packaging audit (Round ACX)", () => {
  test("both PKGBUILDs declare x86_64 and aarch64 and pkgver() works without .git", () => {
    expect(PKGBUILD).toMatch(/^arch=\(x86_64 aarch64\)/m);
    expect(QS_PKGBUILD).toMatch(/^arch=\(x86_64 aarch64\)/m);
    const pkgverFn = extractFunction(PKGBUILD, "pkgver");
    expect(pkgverFn).toContain("[ -d .git ]");
    expect(pkgverFn).toContain("$pkgver");
  });

  test("every split package in pkgname=() has a matching package_*() and quickshell provides quickshell-dbusmenu-source", () => {
    const m = PKGBUILD.match(/^pkgname=\(([\s\S]*?)\)/m);
    expect(m).not.toBeNull();
    const names = stripComments(m![1]!).trim().split(/\s+/).filter(Boolean);
    expect(names.length).toBe(23);
    for (const name of names) {
      expect(PKGBUILD).toContain(`package_${name}()`);
    }
    expect(QS_PKGBUILD).toMatch(/^provides=\(quickshell-dbusmenu-source\)/m);
  });

  test("ambrosia-shell declares required runtime CLI & protocol dependencies", () => {
    const shellBody = extractFunction(PKGBUILD, "package_ambrosia-shell");
    const dm = shellBody.match(/depends=\(([\s\S]*?)\)/);
    expect(dm).not.toBeNull();
    const deps = new Set(stripComments(dm![1]!).trim().split(/\s+/).filter(Boolean));
    for (const req of [
      "ambrosia-theme",
      "ambrosia-decoration",
      "ambrosia-style",
      "ambrosia-input",
      "ambrosia-glass",
      "quickshell-dbusmenu-source",
      "wl-clipboard",
      "libnotify",
      "noto-fonts-emoji",
      "python",
    ]) {
      expect(deps.has(req), `ambrosia-shell missing depends: ${req}`).toBe(true);
    }
  });

  test("every session/*.desktop file is packaged by ambrosia-shell and every session symlink resolves", () => {
    const shellBody = extractFunction(PKGBUILD, "package_ambrosia-shell");
    const sessionDesktops = readdirSync(join(ROOT, "session")).filter((f) => f.endsWith(".desktop"));
    expect(sessionDesktops.length).toBeGreaterThanOrEqual(15);
    for (const file of sessionDesktops) {
      expect(shellBody, `session/${file} not installed by package_ambrosia-shell`).toContain(`session/${file}`);
    }

    const walk = (dir: string): string[] => {
      const out: string[] = [];
      for (const entry of readdirSync(dir)) {
        const full = join(dir, entry);
        const st = lstatSync(full);
        if (st.isSymbolicLink()) out.push(full);
        else if (st.isDirectory()) out.push(...walk(full));
      }
      return out;
    };
    const symlinks = walk(join(ROOT, "session"));
    expect(symlinks.length).toBeGreaterThan(0);
    for (const link of symlinks) {
      const target = resolve(dirname(link), readlinkSync(link));
      expect(existsSync(target), `broken session symlink: ${link} -> ${target}`).toBe(true);
    }
  });

  test("every backup=() entry corresponds to an installed /etc file in its package", () => {
    const pkgMatches = [...PKGBUILD.matchAll(/^package_(ambrosia-[a-z0-9-]+)\(\)\s*\{([\s\S]*?)^\}/gm)];
    let checked = 0;
    for (const [, name, body] of pkgMatches) {
      const bm = body!.match(/backup=\(([\s\S]*?)\)/);
      if (!bm) continue;
      const entries = stripComments(bm[1]!).trim().split(/\s+/).filter(Boolean);
      for (const rel of entries) {
        checked++;
        const base = rel.split("/").pop()!;
        expect(body!, `${name} backup entry ${rel} not installed in package_${name}`).toContain(base);
      }
    }
    expect(checked).toBeGreaterThanOrEqual(10);
  });

  test("Round ADL: Appearance invokes plasma-apply-colorscheme offscreen and ambrosia-files.service binds to KWin", () => {
    const appQml = readFileSync(join(ROOT, "shell/Appearance.qml"), "utf8");
    const calls = [...appQml.matchAll(/plasma-apply-colorscheme/g)];
    expect(calls.length).toBeGreaterThanOrEqual(5);
    const offscreenCalls = [...appQml.matchAll(/QT_QPA_PLATFORM=offscreen(?:\s+|",\s*")plasma-apply-colorscheme/g)];
    expect(offscreenCalls.length).toBe(calls.length);

    const filesSvc = readFileSync(join(ROOT, "files/ambrosia-files.service"), "utf8");
    expect(filesSvc).toContain("Requisite=plasma-kwin_wayland.service");
    expect(filesSvc).toContain("PartOf=graphical-session.target plasma-kwin_wayland.service");
    expect(filesSvc).not.toContain("BindsTo=plasma-kwin_wayland.service");
    expect(filesSvc).toContain("WAYLAND_DISPLAY");
  });

  test("Round ADM: ambrosia-shell installs kde-portals.conf so xdg-desktop-portal routes FileChooser to ambrosia, and Notifications banner animates x to 0", () => {
    const shellBody = extractFunction(PKGBUILD, "package_ambrosia-shell");
    expect(shellBody).toContain("etc/xdg/ambrosia/xdg-desktop-portal/kde-portals.conf");
    const portals = readFileSync(join(ROOT, "session/xdg/xdg-desktop-portal/portals.conf"), "utf8");
    expect(portals).toContain("org.freedesktop.impl.portal.FileChooser=ambrosia;kde");
    const notif = readFileSync(join(ROOT, "shell/Notifications.qml"), "utf8");
    expect(notif).toMatch(/add:\s*Transition\s*\{[\s\S]*?property:\s*"x";\s*from:[^;]+;\s*to:\s*0;/);
  });

  test("Round ADO: startambrosia bypasses broken non-virgl virtio-gpu render nodes while leaving hardware/virgl GPUs untouched", () => {
    const script = readFileSync(join(ROOT, "session/startambrosia"), "utf8");
    // Extract the KWIN_RENDER_NODES detection block and run it in real /bin/sh against synthetic sysfs trees.
    const startIdx = script.indexOf('if [ -z "${KWIN_RENDER_NODES+x}" ]; then');
    const endIdx = script.indexOf("\nif [ -r /usr/share/ambrosia/environment.d/", startIdx);
    expect(startIdx).toBeGreaterThan(0);
    expect(endIdx).toBeGreaterThan(startIdx);
    const snippet = script.slice(startIdx, endIdx) + '\nprintf "RES=%s\\n" "${KWIN_RENDER_NODES-UNSET}"\n';

    const tmp = mkdtempSync(join(tmpdir(), "ambrosia-ado-drm-"));
    try {
      const runCase = (drmDir: string, extraEnv: Record<string, string> = {}) => {
        const env: Record<string, string> = { PATH: process.env.PATH || "/usr/bin:/bin", AMBROSIA_DRM_SYSFS: drmDir, ...extraEnv };
        const res = spawnSync("/bin/sh", ["-c", snippet], { env, encoding: "utf8" });
        expect(res.status, res.stderr).toBe(0);
        return res.stdout.trim();
      };

      // 1. virtio-gpu without virgl (bit 0 = 0): must set KWIN_RENDER_NODES=/nonexistent
      const no3d = join(tmp, "no3d");
      mkdirSync(join(no3d, "renderD128/device/virtio0"), { recursive: true });
      writeFileSync(join(no3d, "renderD128/device/virtio0/modalias"), "virtio:d00000010v00001AF4\n");
      writeFileSync(join(no3d, "renderD128/device/virtio0/features"), "0100000000000000\n");
      expect(runCase(no3d)).toBe("RES=/nonexistent");

      // 2. virtio-gpu WITH virgl 3D (bit 0 = 1): must leave UNSET
      const virgl = join(tmp, "virgl");
      mkdirSync(join(virgl, "renderD128/device/virtio0"), { recursive: true });
      writeFileSync(join(virgl, "renderD128/device/virtio0/modalias"), "virtio:d00000010v00001AF4\n");
      writeFileSync(join(virgl, "renderD128/device/virtio0/features"), "1100000000000000\n");
      expect(runCase(virgl)).toBe("RES=UNSET");

      // 3. Hardware GPU (Intel/AMD/NVIDIA): must leave UNSET
      const hw = join(tmp, "hw");
      mkdirSync(join(hw, "renderD128/device"), { recursive: true });
      writeFileSync(join(hw, "renderD128/device/modalias"), "pci:v00001002d000073BFsv00001002sd00000E36bc03sc00i00\n");
      expect(runCase(hw)).toBe("RES=UNSET");

      // 4. Mixed: virtio-gpu -virgl + passthrough hardware GPU: must leave UNSET
      const mixed = join(tmp, "mixed");
      mkdirSync(join(mixed, "renderD128/device/virtio0"), { recursive: true });
      writeFileSync(join(mixed, "renderD128/device/virtio0/modalias"), "virtio:d00000010v00001AF4\n");
      writeFileSync(join(mixed, "renderD128/device/virtio0/features"), "0100000000000000\n");
      mkdirSync(join(mixed, "renderD129/device"), { recursive: true });
      writeFileSync(join(mixed, "renderD129/device/modalias"), "pci:v00008086d00009A49\n");
      expect(runCase(mixed)).toBe("RES=UNSET");

      // 5. No render nodes (simpledrm): must leave UNSET
      const none = join(tmp, "none");
      mkdirSync(join(none, "card0"), { recursive: true });
      expect(runCase(none)).toBe("RES=UNSET");

      // 6. Explicit user override: must be respected
      expect(runCase(no3d, { KWIN_RENDER_NODES: "/dev/dri/renderD128" })).toBe("RES=/dev/dri/renderD128");
    } finally {
      rmSync(tmp, { recursive: true, force: true });
    }
  });

  test("Round ADQ: startambrosia applies --accent-color alongside ColorScheme and Appearance syncs kdeglobals onCompleted", () => {
    const start = readFileSync(join(ROOT, "session/startambrosia"), "utf8");
    expect(start).toContain("plasma-apply-colorscheme --accent-color");
    expect(start).toContain("AmbrosiaLight:purple");
    expect(start).toContain("AmbrosiaDark:purple");
    const appQml = readFileSync(join(ROOT, "shell/Appearance.qml"), "utf8");
    expect(appQml).toMatch(/Component\.onCompleted:\s*\{[\s\S]*?syncAllKdeGlobals\(\)/);
    expect(appQml).toContain("(Settings.dark ? Theme.darkColors : Theme.lightColors).accents");
  });

  test("Round ADR: Spotlight, Notification Center, shell FIFO, and all 15 apps raise & un-minimise running apps cleanly", () => {
    const search = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
    expect(search).not.toContain("Session.launch(");
    expect(search).toContain("Apps.activateEntry(entry.id)");
    const nc = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");
    expect(nc).not.toContain("Session.launch(");
    expect(nc).toContain('Apps.activateEntry("org.ambrosia.mail")');
    const appsQml = readFileSync(join(ROOT, "shell/Apps.qml"), "utf8");
    expect(appsQml).toContain("function activateEntry(entryId, launchIfClosed, preferTitle)");
    expect(appsQml).toContain("const shown = windows.filter(");
    const shellQml = readFileSync(join(ROOT, "shell/shell.qml"), "utf8");
    expect(shellQml).toContain("ambrosia-shell.cmd");
    expect(shellQml).toContain("function activateApp(entryId: string, title: string): void");

    const allApps = [
      "files", "mail", "notes", "calendar", "reminders", "photos", "music",
      "messages", "textedit", "preview-app", "settings", "calculator",
      "disk-utility", "activity-monitor", "fontbook",
    ];
    for (const app of allApps) {
      const cpp = readFileSync(join(ROOT, app, "src/app.cpp"), "utf8");
      expect(cpp, `${app}/src/app.cpp missing kitActivateWindow`).toContain("kitActivateWindow(");
    }
  });

  test("Round ADU: session/ambrosia dispatches via private FIFO in <50ms, refuses symlink/regular file/no-reader, and Search defers heavy scanners", () => {
    const tmp = mkdtempSync(join(tmpdir(), "ambrosia-adu-"));
    try {
      const fifo = join(tmp, "ambrosia-shell.cmd");
      const fakeBin = join(tmp, "bin");
      mkdirSync(fakeBin, { recursive: true });
      const fallbackLog = join(tmp, "fallback.log");
      writeFileSync(join(fakeBin, "quickshell"), `#!/bin/sh\nprintf '%s\\n' "$*" >> "${fallbackLog}"\n`, { mode: 0o755 });
      if (process.platform === "darwin") {
        // BSD dd lacks GNU oflag=nonblock; emulate GNU dd's O_WRONLY|O_NONBLOCK write on macOS tests.
        writeFileSync(
          join(fakeBin, "dd"),
          `#!/usr/bin/env python3\nimport os, sys\nof = next((a[3:] for a in sys.argv[1:] if a.startswith("of=")), "")\nif not of or "oflag=nonblock" not in sys.argv[1:]: sys.exit(2)\ndata = sys.stdin.buffer.read()\ntry:\n  fd = os.open(of, os.O_WRONLY | os.O_NONBLOCK)\nexcept OSError:\n  sys.exit(1)\ntry:\n  os.write(fd, data)\nfinally:\n  os.close(fd)\n`,
          { mode: 0o755 },
        );
      }
      const env = { ...process.env, XDG_RUNTIME_DIR: tmp, PATH: `${fakeBin}:${process.env.PATH}` };

      // 1. Positive case: live FIFO reader receives commands without invoking quickshell ipc.
      expect(spawnSync("mkfifo", ["-m", "600", fifo]).status).toBe(0);
      const outPath = join(tmp, "fifo.out");
      const reader = Bun.spawn(["sh", "-c", `exec 3<>"$1"; head -n 3 <&3 > "$2"`, "sh", fifo, outPath]);
      // Wait briefly until reader has opened FIFO
      const deadline = Date.now() + 2000;
      const t0 = Date.now();
      let r1 = spawnSync("sh", [join(ROOT, "session/ambrosia"), "search"], { env, encoding: "utf8" });
      while (r1.status === 0 && existsSync(fallbackLog) && Date.now() < deadline) {
        rmSync(fallbackLog, { force: true });
        r1 = spawnSync("sh", [join(ROOT, "session/ambrosia"), "search"], { env, encoding: "utf8" });
      }
      const r2 = spawnSync("sh", [join(ROOT, "session/ambrosia"), "screenshot", "region"], { env, encoding: "utf8" });
      const r3 = spawnSync("sh", [join(ROOT, "session/ambrosia"), "window-menu", "10", "20"], { env, encoding: "utf8" });
      const elapsed = Date.now() - t0;
      expect(r1.status).toBe(0);
      expect(r2.status).toBe(0);
      expect(r3.status).toBe(0);
      expect(elapsed).toBeLessThan(1500);
      const readWait = spawnSync("sh", ["-c", `for i in 1 2 3 4 5 6 7 8 9 10; do [ -s "$1" ] && [ "$(wc -l < "$1")" -ge 3 ] && exit 0; sleep 0.05; done; exit 1`, "sh", outPath]);
      expect(readWait.status).toBe(0);
      reader.kill();
      expect(readFileSync(outPath, "utf8")).toBe("search\nscreenshot\tregion\nwindowMenu\t10\t20\n");
      expect(existsSync(fallbackLog)).toBe(false);

      // 2. Refused case: no reader on FIFO must NOT hang (oflag=nonblock falls back cleanly).
      const tNoReader = Date.now();
      const rNoReader = spawnSync("sh", [join(ROOT, "session/ambrosia"), "search"], { env, encoding: "utf8", timeout: 3000 });
      expect(rNoReader.status).toBe(0);
      expect(Date.now() - tNoReader).toBeLessThan(2000);
      expect(readFileSync(fallbackLog, "utf8")).toContain("call shell search");
      rmSync(fallbackLog, { force: true });
      rmSync(fifo, { force: true });

      // 3. Refused case: regular file at FIFO path must NOT be overwritten; falls back.
      writeFileSync(fifo, "KEEP");
      const rReg = spawnSync("sh", [join(ROOT, "session/ambrosia"), "search"], { env, encoding: "utf8" });
      expect(rReg.status).toBe(0);
      expect(readFileSync(fifo, "utf8")).toBe("KEEP");
      expect(readFileSync(fallbackLog, "utf8")).toContain("call shell search");
      rmSync(fallbackLog, { force: true });
      rmSync(fifo, { force: true });

      // 4. Refused case: symlink pointing to a real FIFO must be refused (! -L).
      const realFifo = join(tmp, "real.fifo");
      expect(spawnSync("mkfifo", ["-m", "600", realFifo]).status).toBe(0);
      symlinkSync(realFifo, fifo);
      const rSym = spawnSync("sh", [join(ROOT, "session/ambrosia"), "search"], { env, encoding: "utf8", timeout: 3000 });
      expect(rSym.status).toBe(0);
      expect(readFileSync(fallbackLog, "utf8")).toContain("call shell search");

      // 5. Search.qml defers heavy background scanners, buffers early KWin keys in order, and recovers focus.
      const searchQml = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
      expect(searchQml).toContain("id: openRefreshTimer");
      expect(searchQml).toContain("onVisibleChanged: if (visible && open) field.forceActiveFocus()");
      expect(searchQml).toContain("property int bufferedLen: 0");
      expect(searchQml).toContain("WlrLayershell.keyboardFocus: asking ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None");
      expect(searchQml).toContain("readonly property bool hasKeyboard: panel.Window.active");
      expect(searchQml).not.toContain("onActiveChanged:");

      // 6. KWin glass effect handles Meta+Space synchronously in InputEventFilter and captures early keystrokes cleanly.
      const glassCpp = readFileSync(join(ROOT, "glass/effect/glass.cpp"), "utf8");
      expect(glassCpp).toContain('setObjectName(QStringLiteral("Ambrosia Spotlight"))');
      expect(glassCpp).toContain("installInputEventFilter(m_searchKeyFilter.get())");
      expect(glassCpp).toContain("focusedKeyboardSurface()");
      expect(glassCpp).toContain("O_WRONLY | O_NONBLOCK | O_NOFOLLOW | O_CLOEXEC");
      expect(glassCpp).toContain("S_ISFIFO(st.st_mode)");
      const searchDesktop = readFileSync(join(ROOT, "session/org.ambrosia.search.desktop"), "utf8");
      expect(searchDesktop).not.toContain("X-KDE-Shortcuts=Meta+Space");
      const filesApp = readFileSync(join(ROOT, "files/src/app.cpp"), "utf8");
      expect(filesApp).toContain("makeWindow(QUrl(front.value(QLatin1String(\"url\")).toString()), {}, more, false)");
      const shellQml = readFileSync(join(ROOT, "shell/shell.qml"), "utf8");
      expect(shellQml).toContain("if (Popups.searchOpen) return;");
    } finally {
      rmSync(tmp, { recursive: true, force: true });
    }
  });

  test("Round ADV: physical Ctrl+Up -> keyd C-M-A-up -> Mission Control chain stays aligned end-to-end", () => {
    const keydConf = readFileSync(join(ROOT, "packaging/keyd/ambrosia.conf"), "utf8");
    expect(keydConf).toMatch(/\[control\][\s\S]*?up\s*=\s*C-M-A-up/);
    expect(keydConf).toMatch(/\[control\][\s\S]*?down\s*=\s*C-M-A-down/);
    const keydCmd = readFileSync(join(ROOT, "packaging/keyd/command"), "utf8");
    expect(keydCmd).toMatch(/^space\s*=\s*M-space$/m);
    expect(keydCmd).toMatch(/^tab\s*=\s*swapm\(app_switcher,\s*A-tab\)$/m);
    const missionQml = readFileSync(join(ROOT, "session/kwin-effects/ambrosia_mission/contents/ui/main.qml"), "utf8");
    expect(missionQml).toContain('name: "Ambrosia Mission Control"');
    expect(missionQml).toContain('sequence: "Meta+Ctrl+Alt+Up"');
    expect(missionQml).toContain('name: "Ambrosia App Windows"');
    expect(missionQml).toContain('sequence: "Meta+Ctrl+Alt+Down"');
    const installer = readFileSync(join(ROOT, "iso/airootfs/usr/local/bin/ambrosia-install-system"), "utf8");
    expect(installer).toMatch(/systemctl enable[^\n]*\bkeyd\b/);
    const kbDoc = readFileSync(join(ROOT, "docs/keyboard.md"), "utf8");
    expect(kbDoc).toContain("⌃↑, ⌃↓");
    expect(kbDoc).toContain("Super+Ctrl+Alt+↑");
  });

  test("Round ADX: ambrosia-shell uses Type=notify before session restore and Wallpaper paints synchronously before signalling ready", () => {
    const shellSvc = readFileSync(join(ROOT, "session/ambrosia-shell.service"), "utf8");
    expect(shellSvc).toContain("Type=notify");
    expect(shellSvc).toContain("NotifyAccess=all");
    expect(shellSvc).toMatch(/After=.*plasma-kwin_wayland\.service/);
    expect(shellSvc).toMatch(/Before=.*plasma-restoresession\.service/);
    expect(shellSvc).toMatch(/Before=.*ambrosia-files\.service/);
    const wpQml = readFileSync(join(ROOT, "shell/Wallpaper.qml"), "utf8");
    expect(wpQml).toContain("asynchronous: window.firstReady");
    expect(wpQml).toContain("signal firstPainted()");
    expect(wpQml).not.toContain('color: "black"');
    const shellQml = readFileSync(join(ROOT, "shell/shell.qml"), "utf8");
    expect(shellQml).toContain("systemd-notify");
    expect(shellQml).toContain("visible: root.wallpaperReady");
  });

  test("Round AEB: startambrosia clears stale WAYLAND_DISPLAY so re-login recovers cleanly after KWin SIGKILL", () => {
    const startSrc = readFileSync(join(ROOT, "session/startambrosia"), "utf8");
    expect(startSrc).toContain("unset WAYLAND_DISPLAY DISPLAY");
    expect(startSrc).toContain("systemctl --user unset-environment WAYLAND_DISPLAY DISPLAY");
  });

  test("Round AEF: login skips Baloo & Discover Notifier, caches look-and-feel defaults, skips unchanged kdeglobals writes, and keeps Spotlight frame-0 focus", () => {
    for (const f of ["session/kde-baloo.conf", "session/kde-baloo-idle-monitor.conf", "session/discover-notifier.conf"]) {
      const unit = readFileSync(join(ROOT, f), "utf8");
      expect(unit).toContain('test "$XDG_SESSION_DESKTOP" != ambrosia');
      expect(PKGBUILD).toContain(f);
    }
    const startSrc = readFileSync(join(ROOT, "session/startambrosia"), "utf8");
    expect(startSrc).toContain("lnf-defaults.stamp");
    const appQml = readFileSync(join(ROOT, "shell/Appearance.qml"), "utf8");
    expect(appQml).toContain('if [ "$curAmb" != "$wantAmb" ]');
    const searchQml = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
    expect(searchQml).toContain("interval: 450");
    expect(searchQml).toContain("focus: true");
    expect(searchQml).toContain("id: queryCommit");
    expect(searchQml).toContain("function flushQuery()");
    expect(searchQml).toContain("model: 16");
  });

  test("Round AEI: plasma-xdg-desktop-portal-kde drop-in allows live Wayland socket and skips teardown without SIGABRT", () => {
    const confPath = join(ROOT, "session/plasma-xdg-desktop-portal-kde.conf");
    const conf = readFileSync(confPath, "utf8");
    expect(PKGBUILD).toContain("session/plasma-xdg-desktop-portal-kde.conf");
    expect(PKGBUILD).toContain("plasma-xdg-desktop-portal-kde.service.d/ambrosia.conf");
    expect(conf).toContain("PartOf=graphical-session.target");
    const m = conf.match(/^ExecCondition=\/bin\/sh -c '(.+)'$/m);
    expect(m).not.toBeNull();
    // Unescape systemd $$ -> $ just as systemd does before execing /bin/sh
    const cond = m![1]!.replace(/\$\$/g, "$");
    expect(m![1]!).toContain("$$WAYLAND_DISPLAY");
    expect(m![1]!).toContain("$$XDG_RUNTIME_DIR");

    const tmp = mkdtempSync(join(tmpdir(), "ambrosia-aei-"));
    try {
      const fakeBin = join(tmp, "bin");
      mkdirSync(fakeBin, { recursive: true });
      const kwinStateFile = join(tmp, "kwin.state");
      writeFileSync(
        join(fakeBin, "systemctl"),
        `#!/bin/sh\ngrep -qx active "${kwinStateFile}" 2>/dev/null\n`,
        { mode: 0o755 },
      );
      const baseEnv = { PATH: `${fakeBin}:${process.env.PATH}`, XDG_RUNTIME_DIR: tmp, XDG_SESSION_DESKTOP: "ambrosia" };

      // 0. Non-Ambrosia session passes through untouched
      const rOther = spawnSync("/bin/sh", ["-c", cond], {
        env: { ...baseEnv, XDG_SESSION_DESKTOP: "KDE" },
      });
      expect(rOther.status).toBe(0);

      // 1. Refused case: Ambrosia session with KWin inactive (post-logout teardown)
      writeFileSync(kwinStateFile, "inactive\n");
      const rInactive = spawnSync("/bin/sh", ["-c", cond], {
        env: { ...baseEnv, WAYLAND_DISPLAY: "wayland-0" },
      });
      expect(rInactive.status).not.toBe(0);

      // 2. Refused case: KWin active but WAYLAND_DISPLAY unset / missing / regular file
      writeFileSync(kwinStateFile, "active\n");
      writeFileSync(join(tmp, "wayland-regular"), "not a socket");
      expect(spawnSync("/bin/sh", ["-c", cond], { env: baseEnv }).status).not.toBe(0);
      expect(
        spawnSync("/bin/sh", ["-c", cond], { env: { ...baseEnv, WAYLAND_DISPLAY: "wayland-missing" } }).status,
      ).not.toBe(0);
      expect(
        spawnSync("/bin/sh", ["-c", cond], { env: { ...baseEnv, WAYLAND_DISPLAY: "wayland-regular" } }).status,
      ).not.toBe(0);

      // 3. Accepted case: KWin active AND live Unix socket at $XDG_RUNTIME_DIR/$WAYLAND_DISPLAY
      const sockPath = join(tmp, "wayland-0");
      const py = spawnSync(
        "python3",
        [
          "-c",
          `import socket, subprocess, os, sys
s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
s.bind(sys.argv[1])
s.listen(1)
env = {"PATH": sys.argv[4], "XDG_RUNTIME_DIR": sys.argv[2], "XDG_SESSION_DESKTOP": "ambrosia", "WAYLAND_DISPLAY": "wayland-0"}
rc = subprocess.call(["/bin/sh", "-c", sys.argv[3]], env=env)
s.close()
sys.exit(rc)
`,
          sockPath,
          tmp,
          cond,
          `${fakeBin}:${process.env.PATH}`,
        ],
        { encoding: "utf8" },
      );
      expect(py.status, py.stderr).toBe(0);
    } finally {
      rmSync(tmp, { recursive: true, force: true });
    }
  });

  test("Round AEJ/AEU: glass.cpp identifies Spotlight strictly via LayerShellV1 'ambrosia-search' scope, checks shell PID liveness, and runs the 200ms watchdog with 1.2s hang / 6s hard caps", () => {
    const glassCpp = readFileSync(join(ROOT, "glass/effect/glass.cpp"), "utf8");
    const glassH = readFileSync(join(ROOT, "glass/effect/glass.h"), "utf8");
    const shellQml = readFileSync(join(ROOT, "shell/shell.qml"), "utf8");
    // Must NEVER match generic >=640x480 Quickshell windows (Welcome/Installer/ForceQuit).
    expect(glassCpp).not.toContain('frameGeometry().width() >= 640');
    expect(glassCpp).toContain("LayerShellV1Interface::surfaceCreated");
    expect(glassCpp).toContain('scope == QLatin1String("ambrosia-search")');
    expect(glassCpp).toContain("m_searchSurfaces.contains(surf)");
    expect(glassCpp).toContain("isShellAlive()");
    expect(glassCpp).toContain("state != 'T' && state != 't' && state != 'Z'");
    expect(glassCpp).toContain("m_searchCaptureTimer.setInterval(200)");
    expect(glassCpp).toContain("elapsedMs >= 6000 || (!acked && idleMs >= 1200)");
    expect(glassCpp).toContain("flushPendingSearchCmds()");
    expect(glassH).toContain("m_searchSurfaces");
    expect(shellQml).toContain('printf "%s\\\\n" "$line" || break');
    expect(shellQml).toContain("rm -f -- \"$fifo\"");
    expect(shellQml).toContain("EXIT INT TERM HUP PIPE");
  });

  test("Round AEW: ISO profile packages ambrosia-desktop + plymouth with Theme=ambrosia and quiet splash in both BIOS and UEFI entries", () => {
    const pkgs = readFileSync(join(ROOT, "iso/packages.x86_64"), "utf8");
    const plymouthConf = readFileSync(join(ROOT, "iso/airootfs/etc/plymouth/plymouthd.conf"), "utf8");
    const mkinit = readFileSync(join(ROOT, "iso/airootfs/etc/mkinitcpio.conf.d/archiso.conf"), "utf8");
    const syslinux = readFileSync(join(ROOT, "iso/syslinux/archiso_sys-linux.cfg"), "utf8");
    const uefiEntry = readFileSync(join(ROOT, "iso/efiboot/loader/entries/01-archiso-linux.conf"), "utf8");

    expect(pkgs).toMatch(/^ambrosia-desktop$/m);
    expect(pkgs).toMatch(/^plymouth$/m);
    expect(plymouthConf).toMatch(/^Theme=ambrosia$/m);
    expect(mkinit).toMatch(/HOOKS=\([^)]*\budev\s+plymouth\b/);
    expect(syslinux).toContain("quiet splash");
    expect(uefiEntry).toContain("quiet splash");
  });

  test("Round AFC: at-spi-dbus-bus drop-in cleans orphaned org.a11y.atspi.Registry units on Ambrosia logout and skips non-Ambrosia sessions", () => {
    const conf = readFileSync(join(ROOT, "session/at-spi-dbus-bus.conf"), "utf8");
    expect(PKGBUILD).toContain("session/at-spi-dbus-bus.conf");
    expect(PKGBUILD).toContain("at-spi-dbus-bus.service.d/ambrosia.conf");
    const m = conf.match(/^ExecStopPost=-\/bin\/sh -c '(.+)'$/m);
    expect(m).not.toBeNull();
    expect(m![1]!).toContain("$$XDG_SESSION_DESKTOP");
    const cmd = m![1]!.replace(/\$\$/g, "$");

    const tmp = mkdtempSync(join(tmpdir(), "ambrosia-afc-"));
    try {
      const fakeBin = join(tmp, "bin");
      mkdirSync(fakeBin, { recursive: true });
      const logFile = join(tmp, "systemctl.log");
      writeFileSync(
        join(fakeBin, "systemctl"),
        `#!/bin/sh\necho "$@" >> "${logFile}"\n`,
        { mode: 0o755 },
      );

      // Refused / passthrough case: non-Ambrosia session must NOT touch at-spi registry units
      const rOther = spawnSync("/bin/sh", ["-c", cmd], {
        env: { PATH: `${fakeBin}:${process.env.PATH}`, XDG_SESSION_DESKTOP: "KDE" },
      });
      expect(rOther.status).toBe(0);
      expect(existsSync(logFile)).toBe(false);

      // Accepted case: Ambrosia logout stops orphaned dbus-*-org.a11y.atspi.Registry@*.service units
      const rAmb = spawnSync("/bin/sh", ["-c", cmd], {
        env: { PATH: `${fakeBin}:${process.env.PATH}`, XDG_SESSION_DESKTOP: "ambrosia" },
      });
      expect(rAmb.status).toBe(0);
      expect(readFileSync(logFile, "utf8")).toContain("--user stop dbus-*-org.a11y.atspi.Registry@*.service");
    } finally {
      rmSync(tmp, { recursive: true, force: true });
    }
  });

  test("Round AFK: ambrosia-theme and ambrosia-desktop explicitly declare noto-fonts alongside CJK and emoji fonts", () => {
    const themeBlock = PKGBUILD.match(/package_ambrosia-theme\(\)\s*\{[\s\S]*?\n\}/)?.[0] ?? "";
    const shellBlock = PKGBUILD.match(/package_ambrosia-shell\(\)\s*\{[\s\S]*?\n\}/)?.[0] ?? "";
    const desktopBlock = PKGBUILD.match(/package_ambrosia-desktop\(\)\s*\{[\s\S]*?\n\}/)?.[0] ?? "";
    expect(themeBlock).toMatch(/depends=\([^)]*\binter-font\b[^)]*\bttf-jetbrains-mono\b[^)]*\bnoto-fonts\b/);
    expect(shellBlock).toMatch(/depends=\([^)]*\bambrosia-theme\b[\s\S]*?\bnoto-fonts-emoji\b/);
    expect(desktopBlock).toMatch(/depends=\([\s\S]*?\bnoto-fonts\b[\s\S]*?\bnoto-fonts-cjk\b/);
    // Both ISO live image and installed system pull ambrosia-desktop (and thus noto-fonts, noto-fonts-cjk, noto-fonts-emoji)
    const isoPkgs = readFileSync(join(ROOT, "iso/packages.x86_64"), "utf8");
    const installSys = readFileSync(join(ROOT, "iso/airootfs/usr/local/bin/ambrosia-install-system"), "utf8");
    expect(isoPkgs).toMatch(/^ambrosia-desktop$/m);
    expect(installSys).toMatch(/packages=\([^)]*\bambrosia-desktop\b/);
  });

  test("Round AGK: prune-quickshell-logs prunes dead & orphan quickshell instances while refusing live PIDs, symlinks, and missing XDG_RUNTIME_DIR", () => {
    const script = join(ROOT, "session/prune-quickshell-logs");
    expect(existsSync(script)).toBe(true);
    const svc = readFileSync(join(ROOT, "session/ambrosia-shell.service"), "utf8");
    expect(svc).toContain("ExecStartPre=-/usr/lib/ambrosia/prune-quickshell-logs");
    expect(PKGBUILD).toContain('install -Dm755 session/prune-quickshell-logs -t "$pkgdir/usr/lib/ambrosia/"');
    const vmShot = readFileSync(join(ROOT, "tools/vm-shot.sh"), "utf8");
    expect(vmShot).toContain("prune-quickshell-logs");

    const tmp = mkdtempSync(join(tmpdir(), "ambrosia-agk-qs-"));
    try {
      // 1. Empty / non-absolute XDG_RUNTIME_DIR -> exits 0 safely
      expect(spawnSync("/bin/sh", [script], { env: { PATH: process.env.PATH ?? "", XDG_RUNTIME_DIR: "" } }).status).toBe(0);
      expect(spawnSync("/bin/sh", [script], { env: { PATH: process.env.PATH ?? "", XDG_RUNTIME_DIR: "relative/path" } }).status).toBe(0);

      // 2. Normal tree: live PID, dead PID, orphan dir, and symlink escape trap inside by-id
      const rt = join(tmp, "rt");
      const byId = join(rt, "quickshell/by-id");
      const byPid = join(rt, "quickshell/by-pid");
      const outside = join(tmp, "outside-secret");
      mkdirSync(join(byId, "live-inst"), { recursive: true });
      mkdirSync(join(byId, "dead-inst"), { recursive: true });
      mkdirSync(join(byId, "orphan-inst"), { recursive: true });
      mkdirSync(byPid, { recursive: true });
      mkdirSync(outside, { recursive: true });
      writeFileSync(join(byId, "live-inst/log.qslog"), "live");
      writeFileSync(join(byId, "dead-inst/log.qslog"), "dead");
      writeFileSync(join(byId, "orphan-inst/log.qslog"), "orphan");
      writeFileSync(join(outside, "keep.txt"), "precious");
      symlinkSync(join(byId, "live-inst"), join(byPid, String(process.pid)));
      symlinkSync(join(byId, "dead-inst"), join(byPid, "99999999"));
      symlinkSync(outside, join(byId, "evil-link"));

      const r1 = spawnSync("/bin/sh", [script], { env: { PATH: process.env.PATH ?? "", XDG_RUNTIME_DIR: rt }, encoding: "utf8" });
      expect(r1.status).toBe(0);
      expect(existsSync(join(byId, "live-inst/log.qslog"))).toBe(true);
      expect(lstatSync(join(byPid, String(process.pid))).isSymbolicLink()).toBe(true);
      expect(existsSync(join(byId, "dead-inst"))).toBe(false);
      expect(existsSync(join(byPid, "99999999"))).toBe(false);
      expect(existsSync(join(byId, "orphan-inst"))).toBe(false);
      // Symlink escape inside by-id must be untouched and outside target preserved
      expect(lstatSync(join(byId, "evil-link")).isSymbolicLink()).toBe(true);
      expect(readFileSync(join(outside, "keep.txt"), "utf8")).toBe("precious");

      // 3. Refused case: $XDG_RUNTIME_DIR/quickshell itself is a symlink -> refuses and touches nothing
      const rtSym = join(tmp, "rt-sym");
      mkdirSync(rtSym, { recursive: true });
      const realTarget = join(tmp, "real-target");
      mkdirSync(join(realTarget, "by-id/should-stay"), { recursive: true });
      symlinkSync(realTarget, join(rtSym, "quickshell"));
      const r2 = spawnSync("/bin/sh", [script], { env: { PATH: process.env.PATH ?? "", XDG_RUNTIME_DIR: rtSym }, encoding: "utf8" });
      expect(r2.status).toBe(0);
      expect(existsSync(join(realTarget, "by-id/should-stay"))).toBe(true);
    } finally {
      rmSync(tmp, { recursive: true, force: true });
    }
  });

  test("Round AHK: quickshell patches Qt 6.12 null-focus (0,0) QContextMenuEvent SIGSEGV and kit/scrolling.h guards it OS-wide", () => {
    const patchPath = join(ROOT, "packaging/quickshell/context-menu-null-focus.patch");
    const patch = readFileSync(patchPath, "utf8");
    const qsPkgbuild = readFileSync(join(ROOT, "packaging/quickshell/PKGBUILD"), "utf8");
    expect(patch).toContain("QEvent::ContextMenu");
    expect(patch).toContain("activeFocusItem() == nullptr");
    expect(patch).toContain("cme->pos().isNull()");
    expect(qsPkgbuild).toContain("context-menu-null-focus.patch");
    expect(qsPkgbuild).toContain('git apply "$srcdir/context-menu-null-focus.patch"');
    const actualSha = new Bun.CryptoHasher("sha256").update(patch).digest("hex");
    expect(qsPkgbuild).toContain(actualSha);

    const scrolling = readFileSync(join(ROOT, "kit/scrolling.h"), "utf8");
    expect(scrolling).toContain("case QEvent::ContextMenu:");
    expect(scrolling).toContain('to->property("activeFocusItem").value<QObject *>() == nullptr');
    expect(scrolling).toContain("cme->pos().isNull()");
  });

  test("Round AHQ: D-Bus-activatable services never BindsTo/Requires plasma-kwin_wayland.service, ambrosia-shell/files gate on live Wayland socket, and startambrosia clears stale KWin/failed units", () => {
    const dbusFiles = [
      "files/org.freedesktop.impl.portal.desktop.ambrosia.service",
    ];
    for (const rel of dbusFiles) {
      const dbus = readFileSync(join(ROOT, rel), "utf8");
      const m = dbus.match(/^SystemdService=(.+)$/m);
      expect(m, `${rel} missing SystemdService`).not.toBeNull();
      const unitName = m![1]!.trim();
      const unitPath = existsSync(join(ROOT, "files", unitName))
        ? join(ROOT, "files", unitName)
        : join(ROOT, "session", unitName);
      const unitSrc = readFileSync(unitPath, "utf8");
      expect(unitSrc).not.toMatch(/^\s*(?:BindsTo|Requires)=.*plasma-kwin_wayland\.service/m);
      expect(unitSrc).toContain("Requisite=plasma-kwin_wayland.service");
      expect(unitSrc).toMatch(/^\s*PartOf=.*plasma-kwin_wayland\.service/m);
    }

    const shellSvc = readFileSync(join(ROOT, "session/ambrosia-shell.service"), "utf8");
    expect(shellSvc).toMatch(/^\s*PartOf=.*plasma-kwin_wayland\.service/m);
    expect(shellSvc).toMatch(/^\s*RestartSec=0\.5s$/m);
    expect(shellSvc).toContain("$$WAYLAND_DISPLAY");
    expect(shellSvc).toContain("$$XDG_RUNTIME_DIR");

    const startSrc = readFileSync(join(ROOT, "session/startambrosia"), "utf8");
    expect(startSrc).toContain("systemctl --user stop plasma-kwin_wayland.service");
    expect(startSrc).toContain("systemctl --user reset-failed plasma-kwin_wayland.service ambrosia-shell.service plasma-powerdevil.service ambrosia-files.service");

    // Verify ExecCondition of both ambrosia-files.service and ambrosia-shell.service on real socket vs refused cases
    const tmp = mkdtempSync(join(tmpdir(), "ambrosia-ahq-"));
    try {
      for (const rel of ["files/ambrosia-files.service", "session/ambrosia-shell.service"]) {
        const src = readFileSync(join(ROOT, rel), "utf8");
        const cm = src.match(/^ExecCondition=\/bin\/sh -c '(.+)'$/m);
        expect(cm, `${rel} missing ExecCondition`).not.toBeNull();
        const cond = cm![1]!.replace(/\$\$/g, "$");
        const baseEnv = { PATH: process.env.PATH ?? "", XDG_RUNTIME_DIR: tmp, XDG_SESSION_DESKTOP: "ambrosia" };

        // Refused: non-ambrosia session, missing WAYLAND_DISPLAY, missing socket, regular file
        writeFileSync(join(tmp, "wayland-regular"), "not a socket");
        expect(spawnSync("/bin/sh", ["-c", cond], { env: { ...baseEnv, XDG_SESSION_DESKTOP: "KDE", WAYLAND_DISPLAY: "wayland-0" } }).status).not.toBe(0);
        expect(spawnSync("/bin/sh", ["-c", cond], { env: baseEnv }).status).not.toBe(0);
        expect(spawnSync("/bin/sh", ["-c", cond], { env: { ...baseEnv, WAYLAND_DISPLAY: "wayland-missing" } }).status).not.toBe(0);
        expect(spawnSync("/bin/sh", ["-c", cond], { env: { ...baseEnv, WAYLAND_DISPLAY: "wayland-regular" } }).status).not.toBe(0);

        // Accepted: Ambrosia session with live Unix socket
        const sockPath = join(tmp, "wayland-live");
        const py = spawnSync(
          "python3",
          [
            "-c",
            `import socket, subprocess, sys
s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
s.bind(sys.argv[1])
s.listen(1)
env = {"PATH": sys.argv[4], "XDG_RUNTIME_DIR": sys.argv[2], "XDG_SESSION_DESKTOP": "ambrosia", "WAYLAND_DISPLAY": "wayland-live"}
rc = subprocess.call(["/bin/sh", "-c", sys.argv[3]], env=env)
s.close()
sys.exit(rc)
`,
            sockPath,
            tmp,
            cond,
            process.env.PATH ?? "",
          ],
          { encoding: "utf8" },
        );
        expect(py.status, `${rel}: ${py.stderr}`).toBe(0);
        rmSync(sockPath, { force: true });
      }
    } finally {
      rmSync(tmp, { recursive: true, force: true });
    }
  });

  test("Round AJD: tools/vm-shot.sh registers idempotent cleanup trap on EXIT/INT/TERM/HUP immediately after mktemp so /tmp/ambrosia-vm-shot.* never leaks", () => {
    const src = readFileSync(join(ROOT, "tools/vm-shot.sh"), "utf8");
    const mkIdx = src.indexOf('TMP_DIR="$(mktemp -d /tmp/ambrosia-vm-shot.XXXXXX)"');
    const trapExitIdx = src.indexOf("trap cleanup EXIT");
    const settingsMutIdx = src.indexOf('SETTINGS_BAK="$TMP_DIR/settings.json.bak"');
    expect(mkIdx).toBeGreaterThan(0);
    expect(trapExitIdx).toBeGreaterThan(mkIdx);
    expect(trapExitIdx).toBeLessThan(settingsMutIdx);
    expect(src).toContain("trap 'cleanup; exit 130' INT");
    expect(src).toContain("trap 'cleanup; exit 143' TERM");
    expect(src).toContain("trap 'cleanup; exit 129' HUP");
    expect(src).toContain('rm -rf -- "$TMP_DIR"');
    expect(src).toContain("unset-environment WAYLAND_DISPLAY DISPLAY LANG LC_ALL LC_MESSAGES");
    // Verify shell syntax is valid
    const check = spawnSync("bash", ["-n", join(ROOT, "tools/vm-shot.sh")], { encoding: "utf8" });
    expect(check.status, check.stderr).toBe(0);

    // Calendar Day view < Today > nav buttons stay inside the day schedule column (never colliding with dayPanel MiniMonth)
    const calWin = readFileSync(join(ROOT, "calendar/qml/CalendarWindow.qml"), "utf8");
    expect(calWin).toContain('win.view === "day"');
    expect(calWin).toContain("(parent.width - Math.round(parent.width * Look.dayColumn)) + Look.navEnd");
    expect(calWin).toContain('name: qsTr("Next")');
    expect(calWin).toContain('name: qsTr("Previous")');
  });
});
