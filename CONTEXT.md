# ambrosia: context for the next session

Read this first when picking the project back up. It records where things
stand, how the work runs, and what's next. The README covers the project
itself, `design/DESIGN.md` the rules, and `design/DECISIONS.md` the choices.

**The standing goal (Justin, 2026-11-18; updated 2026-12-19 to macOS 27 Golden Gate):**
keep building until Ambrosia can't be told from **macOS 27 (Golden Gate,
27.3 build 26C62)** in look and feel. Work in rounds: take the biggest visible
gap, build it, check it pixel-for-pixel (`pixeq` + 4-panel quad against live
macOS 27.3 on `charizard`), commit, take the next. `docs/GAPS.md` is the
running list, ranked, with a log of the rounds; keep it current. Ask Justin
only about architecture (platforms, the base distro, the compositor); decide
the rest.

## What this is

A Linux distro on Arch that looks and feels identical to macOS 27 (Golden Gate): glass, springs, one
consistent design across every toolkit. Its fonts, icons and wallpapers are its
own. The user wants it to feel identical to a Mac in the hands, and judges
details by comparing against their own Mac (screenshots, screen recordings).

**The end product is an installer image**: flash it, boot it, and it installs
Ambrosia. The user asked for that explicitly, over configuring their own
machine, so everything is built as Arch packages plus an archiso image from the
start (DECISIONS: "Ship as an installer image from the start").

## Where it stands

The source is private on GitHub: `origin` is
`github.com/justin06lee/ambrosia` (master). It must never be made public. The
built packages are public, in `github.com/justin06lee/ambrosia-packages` (the
package repo below), and they carry `shell/` and `session/` as they are.

- **Design system (phase 1), done.** `design/tokens.ts` holds every value;
  `tools/gen` generates GTK 4/3, KDE color schemes plus session `kdeglobals`, a
  QML `Theme` singleton, fontconfig and CSS into `dist/`. `preview/` is the HTML
  mock of the desktop the real shell must match; `site/` is the review site.
- **Distro pipeline, first cut** (branch `feat/distro-pipeline`):
  - `packaging/PKGBUILD` builds `ambrosia-keyring` (the repo's key and
    address), `ambrosia-theme` (themes, wallpapers, icons), `ambrosia-shell`
    (the QML shell, the session, KDE/KWin defaults), `ambrosia-files` (Files,
    built with CMake from `files/`), `ambrosia-settings` (Settings, from
    `settings/`; both x86_64), `ambrosia-input` (the session's input method,
    from `input/`, x86_64), `ambrosia-glass` (the glass effect and its QML
    module, from `glass/`, x86_64) and `ambrosia-desktop` (the meta package: SDDM,
    portals, NetworkManager, PipeWire, Bluetooth, power-profiles-daemon, CUPS
    and Avahi, Konsole, Dolphin, Files, Settings, GTK skel, os-release).
  - `packaging/quickshell/PKGBUILD` is our Quickshell build: upstream v0.3.2
    with the DBusMenuSource patch, served from the hosted repo.
  - `session/`: `startambrosia` runs Plasma's session (`startplasma-wayland`)
    with `XDG_SESSION_DESKTOP=ambrosia`; `ambrosia-shell.service` runs
    Quickshell and a drop-in keeps plasmashell from starting, both keyed on that
    variable (so does a drop-in for Plasma's splash). Defaults in
    `/etc/xdg/ambrosia` (via `XDG_CONFIG_DIRS`): window buttons left in Mac
    order, no hot corner, Inter fonts, and the `org.ambrosia.desktop`
    look-and-feel package (`session/look-and-feel/`), which carries the
    Ambrosia color scheme.
  - `shell/` (working on real hardware since 2026-10-13): the menu bar (the
    Ambrosia menu, the focused app's name and its own menus over DBus, apps'
    own status items (round 12: Quickshell's tray service, each a
    `MenuBarItem` with a picture; `StatusIcon.qml` draws a mostly gray icon
    as its shape in the bar's text color; a press opens the app's menu),
    Wi-Fi, Search, control center, clock), Search on Super+Space, the Dock, the
    control center (every control acts) and notification banners. KWin's
    window list comes through Plasma's task manager model (`Apps.qml`),
    granted by `session/org.ambrosia.shell.desktop`. Menus, the control
    center and confirmations draw on each screen's `Overlay`; their state is
    `Popups.qml`. The look still trails the preview: function came first.
  - `iso/`: archiso profile from Arch's releng: live user autologin into the
    Ambrosia session, NetworkManager, the Ambrosia packages as a local repo on
    the image (`/opt/ambrosia/repo`, listed first in pacman.conf), and the
    installer (`ambrosia-install` opens the shell's assistant,
    `shell/Installer.qml`, and answers its questions; `--dialogs` asks with
    kdialog instead; `ambrosia-install-system` installs as root; needs the
    internet).
  - **The package repo** (2026-10-20): installed systems update from
    `[ambrosia]`, the rolling `repo` release of the public
    `justin06lee/ambrosia-packages`. Its address is
    `/etc/pacman.d/ambrosia-mirrorlist` and its key is trusted by
    `ambrosia-keyring` (as archlinux-keyring does Arch's). The installer lists
    it first in the installed pacman.conf with `SigLevel = Required`.
    `make publish` on the Mac fills it. Our Quickshell is served from it.
    Verified 2026-10-20 with `tools/repo-test.sh`, twice: fresh installs from
    images carrying r62 and r64 upgraded to r64 and r67 from GitHub, every
    signature checked. That image (r64, with the installer's repo setup) is
    `out/iso/ambrosia-2026.10.20-x86_64.iso` on tenet.
  - **The system is called Ambrosia** (2026-10-20): ambrosia-desktop ships an
    os-release (`ID=ambrosia`, `ID_LIKE=arch`, `LOGO=ambrosia-logo`, the
    mark from `assets/icon.svg`) that a pacman hook copies over Arch's
    `/etc/os-release` symlink, and again whenever filesystem puts it back.
    About This Computer (`kcm_about-distro`), the console's `/etc/issue` and
    `hostnamectl` read it.
- **Verified in a VM on tenet** (2026-10-07): the image boots into the live
  Ambrosia session with the installer open; both the interactive installer
  (driven with keys) and the unattended one install, and the installed system
  boots to SDDM (Breeze theme, Wayland greeter, Ambrosia preselected) and logs
  into the menu bar desktop with no splash. Not yet tried on real hardware.
  The current image is `out/iso/ambrosia-2026.10.07-x86_64.iso` on tenet.
- **tenet runs Ambrosia** (flashed from the SanDisk on 2026-10-13, account
  justin06lee). Its old setup isn't restored yet: `/Volumes/T7/Backups/tenet`
  `./restore.sh` brings it back (makima, services, home) whenever the user
  wants. The restore leaves our quickshell and ambrosia-* packages alone.
  Since 2026-10-20 its pacman.conf lists `[ambrosia]` first (the old one is
  `/etc/pacman.conf.before-ambrosia`). On 2026-11-09 it had a full
  `pacman -Syu` (214 packages, r316 of every ambrosia-* package, Arch
  current; backups in `/var/tmp/ambrosia-syu`), and avahi-daemon, cups.socket
  and power-profiles-daemon were enabled as the installer does. Kernel 7.2.14
  is installed but it still runs 7.2.10 until a reboot (the running kernel's
  modules were put back in `/usr/lib/modules`). On 2026-11-11 it got r385
  of every ambrosia-* package but ambrosia-desktop (still r316: the new one
  pulls in keyd and switches the login screen, see Needs Justin), from
  local packages (`pacman -U`). Reach it as `ssh tenet`
  (Tailscale, 100.97.46.114); its LAN address is now 192.168.1.232. gpg
  prints `release_dotlock: lockfile error` when its keyring is populated, but
  the key ends up trusted.

## Next

1. **Make it look like the preview.** A first parity pass is done
   (2026-10-20, branch `feat/visual-parity`): glass rims and specular ring,
   menus, Dock tiles and tooltip, banner motion, control center spacing,
   KWin's blur, Breeze's frames and menus. Side-by-side screenshots are in
   `out/parity/` on the Mac. Windows have traffic lights since 2026-10-20;
   since 2026-10-28 they're our own KWin decoration plugin (`decoration/`,
   its sizes and colors from `dist/kdecoration/tokens.h`), with rounded
   corners all round and all three glyphs on hover, as on a Mac. The glyphs
   are macOS 27's shapes, fitted at 2x and kept once in the tokens; the frame,
   Files and GTK's titlebuttons all draw them. GTK 3's lights match too (14
   wide, 23 apart), and GTK 4's since round 32 (measured in the test VM;
   there the light is the button's image, see GTK apps' controls below). A
   running KWin keeps the plugin it loaded, so a new frame shows after the
   next login (test it in a nested `kwin_wayland --wayland-display`).
   The Dock's Trash is Mac-style since 2026-10-21: the current macOS
   frosted bin, redrawn by hand and matched 1:1 against a screenshot (empty
   is the full bin without its paper: no empty screenshot to match), full or empty with the home trash
   (other drives' trashes aren't watched), and it takes dropped files.
   Files has its own Finder-style icon (2026-10-21, `assets/icons/`, hicolor
   `org.ambrosia.files`); until Ambrosia's Files app exists, Dolphin's Dock
   pin shows as Files with it (`standIns` in `shell/Dock.qml`).
   **There is an "Ambrosia" icon theme** (2026-11-18, built into
   `dist/icons/Ambrosia`, shipped in ambrosia-theme as
   `/usr/share/icons/Ambrosia`, inheriting Breeze). It holds **the pointer**
   (`design/cursors.ts`, `tools/gen/targets/cursors.ts`: 24 shapes and 90
   other names, as Xcursor files from 24 to 96 and as SVGs for KWin) and
   **app icons** (`design/icons.ts`, `tools/gen/targets/icons.ts`: Terminal,
   a text editor, picture and document viewers, Calculator, an archiver,
   the store, Screenshot, a system monitor, system information, Font Book, Disk Utility, Notes, Reminders, Calendar and Photos, under the icon names
   Konsole, Kate, Gwenview, Okular, KCalc, Ark, Discover, Spectacle and
   Info Center ask for; KDE's settings and Dolphin wear Settings' and
   Files', our Preview the picture viewer's, our TextEdit the text
   editor's, our Activity Monitor the system monitor's and our Font Book
   KDE's font viewer's; a font file is a page with "Aa"). The look-and-feel names the theme for icons and pointer,
   `startambrosia` keeps Plasma's copy of both current for existing users,
   GTK gets them through the session's dconf defaults and the login screen
   its pointer through sddm.conf. The Dock shows every icon of ours at tile
   size (`Theme.tileIcons`, generated; Settings' icon wasn't on the old
   list). **An app icon that isn't ours sits on a plain tile** (round 10,
   `shell/AppTile.qml`: the Dock, Search's app results, ⌘Tab; it is only
   QtQuick and is linked into the switcher's folder like Glass.qml).
   "Ours" is `Theme.tileIcons`; in ⌘Tab the icon's name comes from the
   KWin module (`Apps.icon`), or the desktop file's own name where a
   running KWin still holds an older module. A notification's icon gets
   the tile too when it came by name (round 13, `NotificationStore.plainOf`:
   the app's icon, or a name notify-send hands over as the picture, which
   Quickshell turns into `image://icon/<name>`); a picture or a file's
   path is shown as it is. **Folders and kinds of
   file are in the theme too** (round 11; `places/`, `mimetypes/`,
   `actions/` under `dist/icons/Ambrosia`): built on Files' art
   (`files/art/folder.svg`, `document.svg`, `document-small.svg`,
   `audio.svg`) and the Dock's Trash, with glyphs, colors, marks and every
   name in `design/icons.ts`. Each has a drawing for 32 px and up and one
   under it (`small`, with `small@2x` and `@3x` as links for doubled
   screens); a special folder's small drawing is its line glyph, which KDE
   recolors with the scheme. **How KDE picks an icon decides what a theme
   over Breeze may name** (`tools/gen/lookup.ts`, Gotchas): seen on tenet
   in Dolphin, Kate's file dialog and the stack, light, dark and at 2×.
   Drawn on the Mac (`dist/icons/sheet.html`,
   `dist/cursors/sheet.html`, the review site's Input and Iconography
   chapters) and **seen on tenet's KWin (2026-11-18)**: the arrow, I-beam
   and pointing hand over Firefox, both resize arrows at a window's edge
   and corner, and our icons in the Dock, Search and ⌘Tab. Not looked at
   yet: the wheel turning, an Xwayland app, the login screen (its KWin
   reads no Ambrosia config, so it may keep Breeze's arrow under a greeter
   that draws its own), Files' Applications, and Breeze's one-color icons
   following dark mode under our theme (`FollowsColorScheme`).
   **Qt apps wear a widget style of ours** (2026-11-18, `style/`, package
   ambrosia-style, key `ambrosia`): a QProxyStyle over Breeze (Fusion where
   Breeze isn't installed) that repaints push buttons, checkboxes, radio
   buttons, text fields, pop-up buttons, steppers, sliders, progress bars,
   scroll bars (thin, no arrows), tool buttons, menus (rounded, a rounded
   accent highlight, 22-point rows) and tooltips with the Mac's measured
   sizes (`controls` and `controlColor` in the tokens, the numbers
   Settings' Look.qml carries), takes the accent and text from the app's
   palette, lays dialog buttons out the Mac's way and drops underlined
   letters. A menu row's shortcut is printed with the Mac's glyphs (round
   14, `macShortcut`: Ctrl is ⌘, Meta ⌃, as in the shell's menus; the
   menu's width is corrected for what QMenu measured, `shortcutsSaved`;
   Qt on a Mac prints glyphs by itself, so look at this in a gallery
   drawn on tenet). Its second cut (round 4, the same day) adds: a tab view's tabs
   as a segmented control in the middle of its pane's top edge, and a
   window's own tabs (Qt's document mode: Konsole, Kate, Dolphin) as a
   quiet row with the chosen one on a face and a close button that shows
   under the pointer, on the left; group boxes as a bold heading over a
   faint rounded box; lists', trees' and tables' rows 24 tall with a
   rounded highlight that joins chosen neighbors and is gray where the
   keyboard isn't (a list without the focus, a window behind); tree arrows
   in place of branch lines; table headers small, the sorted column bold
   with its arrow; a pop-up button's choices as a menu over the button with
   the current one ticked; flat toolbars, menu bar items, splitters and
   status bars; the focus ring on checkboxes and radio buttons; a busy
   progress bar that moves. `make gallery` builds it and draws every control into
   `out/shots/style-{light,dark}.png` with no display, on the Mac too (it
   has Homebrew's qtbase, cmake and ninja for this since 2026-11-18).
   **Seen on tenet over Breeze (2026-11-18) and switched on:** Kate (its
   window, a context menu, its settings, the file dialog), Konsole, Dolphin
   and a Qt Quick settings module (`kcmshell6 kcm_mouse`, which draws
   through the style) all came out clean, so the look-and-feel says
   `widgetStyle=ambrosia` and `startambrosia` keeps Plasma's copy current
   for users from before. Fixed from that look: a menu's panel was painted
   through the helper that dims disabled controls (QMenu hands its panel
   over with no state), so every menu was 45% see-through by accident; it
   is glass on purpose now, as solid as breezerc's `MenuOpacity` (the
   session's says 72) because that setting is also what makes Breeze, under
   us, ask KWin to blur behind menus, and solid where Breeze isn't
   underneath (`blurredMenuOpacity`). A chosen row is one color from edge
   to edge even where a view's own delegate draws it (the file dialog
   calls `PE_PanelItemViewItem` directly). A push button with a title
   draws no picture (KDE's apps set one whatever the style hint says).
   Round 21 (2026-11-23) drew the rest: the list a combo to type in
   drops, dials, tool boxes, a dock widget's title and the calendar, and
   asks KWin itself to blur behind a combo's list (KWindowSystem, when
   it is there to build against; Breeze only asks for menus). **Breeze
   doesn't always ask the style on top:** it paints a progress bar's
   pieces and a menu button's arrow by calling itself, and gives a combo's
   list rows of its own when the combo is polished, so those three are
   put together in ours (`CE_ProgressBar`, `CE_PushButtonLabel`, the rows
   swapped in before Breeze's polish). The picture `make gallery` draws
   has no hover and no real popup: `ambrosia-style-gallery --show` opens
   the same controls as a window (on tenet: `tools/live.sh run
   ~/work/ambrosia/out/build/style/ambrosia-style-gallery --show`), which
   is how the progress bars were caught. Not drawn: scroll bars that hide
   (a Mac with a mouse shows them always, as ours do).
   **GTK apps' controls are ours too** (round 32, 2026-11-25,
   `tools/gen/targets/gtkcontrols.ts`): CSS over the stock themes, from
   the tokens the Qt style reads, written into `dist/gtk-4.0/gtk.css` and
   `dist/gtk-3.0/gtk-{light,dark}.css`, which each user's `gtk.css`
   imports. A user's stylesheet outranks a theme's rule whatever its
   selector, so a rule on `button` reaches every button and each kind a
   theme tells apart (flat, linked, round, in a bar, a stepper's, a
   table header's) has to be told apart again there; anything named
   after the controls (the traffic lights) must be at least as specific
   as the controls' rules that would touch it (`button.image-button`
   pads). GTK 4 names colors by `--amb-*` variables, defined for light
   and dark; GTK 3 has neither variables nor a dark query, and Adwaita
   there has its colors written in, so its file per mode also sets
   windows, views, lists and selections. Don't put rules on `.view` or
   `window` in the GTK 4 file: they outrank libadwaita's own exceptions
   (a pop-up row's label got a dark box). GTK recolors a symbolic picture
   by filling its paths, so a mark is a filled outline, never a stroke.
   Dark: GTK 4 and libadwaita ask the portal (it answers from KDE's
   color scheme; `gsettings color-scheme` is not what they read here,
   as the session sets `GDK_DEBUG=portals`); GTK 3 is told by
   `/usr/lib/ambrosia/gtk-appearance light|dark`, which the shell runs
   at its start and on a change (`Appearance.qml`), for apps opened
   after. To try a change: `bun tools/gen/index.ts`, copy
   `dist/gtk-{3,4}.0` over `/usr/share/ambrosia/` in the test VM
   (`pacman -S gtk3-demos gtk4-demos python-gobject`), run
   `gtk3-widget-factory` or `gtk4-widget-factory` as the user and read
   `journalctl --user` for "Theme parsing error". What can be measured is
   better measured than looked at: `tools/px.py shot.png row Y X0 X1`
   prints the runs of color along a line of a screenshot (a control's
   width, the gap between two, the color a row took), and
   `tools/vm-try.sh pull` brings a file out of the VM.
   **The volume and brightness keys have a display** (round 5, 2026-11-18,
   `shell/Hud.qml` and `HudPanel.qml`): a glass capsule under the menu
   bar's right end with a glyph and a level, or the name of the output
   sound moved to. Plasma handles the keys (plasma-pa's kded module,
   PowerDevil) and tells plasmashell's `org.kde.osdService` what to show;
   plasmashell isn't here, so `Hud.qml` runs `busctl --user monitor` for
   those calls and shows what they say. **Seen on tenet (2026-11-18):**
   the volume keys bring it up with the right level, so the bus does hand
   a monitor calls nobody takes. By hand:
   `quickshell ipc --path /usr/share/ambrosia/shell call hud -- show volume 45`
   (the `--` matters: without it quickshell reads "show" as its own
   `ipc show`). Brightness was only shown that way: tenet's display has no
   brightness keys.
   **⌘Tab has a switcher of ours** (round 6, 2026-11-18): the
   look-and-feel package's `contents/windowswitcher/` (KWin looks there
   first for the layout kwinrc names, `LayoutName=org.ambrosia.desktop`),
   with `ApplicationsMode=1` so it walks apps. `SwitcherStrip.qml` is the
   picture (seen, by `make shell-shots`); `WindowSwitcher.qml` is KWin's
   side (`KWin.TabBoxSwitcher`, a plain transparent `Window`, icons through
   Kirigami, the mode from KWin's palette). Glass.qml, Label.qml and
   icons.js are symlinks to the shell's (the PKGBUILD copies with `-L`).
   **Seen on tenet's KWin (2026-11-18):** hold, Tab on, arrows, let go,
   with ⌘ and with Alt. Two things it lacked there come from a small QML
   module of ours that KWin loads (`decoration/qml`, `org.ambrosia.kwin`,
   in ambrosia-decoration): `BlurBehind` gives KWin's blur the strip's
   rounded outline (one of KWin's own windows isn't a Wayland client and
   can't ask as the shell does; `KWindowEffects` can, from C++ only), and
   `Apps.name()` gives the app's name from its desktop file. KWin's QML
   has `KWin.Workspace.windows`, not `windowList()`, and warns about any
   binding that reads it, so the list is read once when the strip opens.
   **A running KWin keeps the layout it first loaded** (and the module):
   the new one ran there from a copy under another name
   (`~/.local/share/plasma/look-and-feel/<name>/contents/windowswitcher/`,
   `LayoutName=<name>` in the user's kwinrc), and the installed one shows
   at the next login. Dark, the pointer choosing and Q were looked at the
   same day (round 10) and work. In KWin's QML don't chain `?.` into a
   call (`a?.b?.(x)` threw "of null"): test for the function plainly, as
   `ask()` does.
   **The whole app forward, Q, badges** (round 142, 2026-12-11): KWin's
   switcher lists one window an app and activates only that one, so the
   session's `ambrosia_windows` effect brings the rest (`forward`, on
   `windowActivated` within 200 ms of `tabBoxClosed`; `tabBoxAdded`'s
   mode 2 or 3 is ⌘` and gathers nothing). An effect has no raise:
   `effects.activeWindow = w` in turn, the chosen one last, `busy` set
   meanwhile. Q is `WindowSwitcher.quit` (every window of the chosen
   one's `resourceClass` gets `closeWindow()`); the chosen row is
   `SwitcherStrip.currentEntry`. Badges: KWin's QML has no D-Bus and its
   switcher is made at the first ⌘Tab, so the shell (`Badges.keep`)
   writes what shows to `$XDG_RUNTIME_DIR/ambrosia-badges.json` and
   `Apps.badges()` in org.ambrosia.kwin reads it as the strip opens;
   `shell/Badge.qml` and `IconProgress.qml` draw for the Dock and the
   strip alike (symlinks in the switcher's folder). Nothing in the
   switcher's QML reaches a scripted effect, which is why H there is
   still nothing. **Trying an effect in the test VM**: mina now has
   `~/.config/environment.d/kwin.conf` (`KWIN_EFFECTS_FORCE_ANIMATIONS=1`);
   without it `isEffectLoaded ambrosia_windows` says false and nothing
   of hide, Show Desktop or this can be seen there. `loadEffect` by hand
   said false even for the unchanged effect: reboot the VM instead.
   Holding ⌘Tab there: `vmui.sh kdown leftmeta sleep 0.3 key tab sleep 6
   kup leftmeta` in the background and the picture taken meanwhile (the
   keys let go when ui.py ends).
   **A right-click on the desktop opens a menu** (round 9, 2026-11-18;
   `shell/Wallpaper.qml`): New Folder (makes "untitled folder", or
   "untitled folder 2"…, in ~/Desktop and asks Files to show it, since
   nothing is drawn on the desktop yet) and Change Wallpaper…. **Seen on
   tenet (2026-11-18):** KWin hands the wallpaper's layer the press, the
   menu opens at the pointer, New Folder makes the folder and Files shows
   it, Change Wallpaper… opens Settings' pane. Not tried: the screen's
   edges, a right-click while another menu is open.
   **A window minimizes into its Dock tile with the Genie** (round 15,
   2026-11-18): KWin's Magic Lamp is the session's default
   (`session/xdg/kwinrc`, 400 ms by eye), and the Dock publishes each
   tile's place to KWin (`publish()` in `shell/Dock.qml`; check with
   `tools/live.sh js` printing a window's `iconGeometry`). Seen on tenet
   slowed down, with the Dock at the bottom and on the left (KWin types
   a layer surface by its namespace: the Dock's is "dock", or the Genie
   finds no panel and pours downwards). A running KWin doesn't load or unload effects when the
   defaults file changes, even on reconfigure: call `/Effects` `loadEffect`
   and `unloadEffect` as Settings does, or log in again. **Opening and
   closing are an effect of ours** (round 16, `session/kwin-effects/
   ambrosia_windows`, in ambrosia-shell, on in the session's kwinrc with
   KWin's Scale off): a window swells open from 90% with a fade and
   closes at once. To look at it, write `Duration=20000` under
   `[Effect-ambrosia_windows]` in the user's kwinrc, `reconfigureEffect`,
   photograph two seconds after starting an app, and delete the key.
   **The preview of where a dragged window will tile is ours** (round 17,
   `session/kwin-outline/outline.qml`, `[Outline] QmlPath` in the
   session's kwinrc; it needs `org.ambrosia.kwin` from
   ambrosia-decoration for the blur). KWin loads the outline's QML once,
   the first time it shows one: after an edit, only a new KWin (a login,
   or a nested one) shows the change.
   **Tiled windows keep a margin, and the green light has a menu**
   (round 22). `session/kwin-scripts/ambrosia_tiles` sets a padding of 8
   on KWin's own halves and quarters (`window.tile.padding`, which KWin
   leaves at nothing; a layout drawn in KWin's tile editor has its own
   and is left alone); KWin loads a newly enabled script on
   `reconfigure`. The frame's zoom light (`decoration/src/button.cpp`)
   runs `ambrosia window-menu X Y` when the pointer has rested on it for
   600 ms, and the shell opens Left, Right, Top, Bottom, the quarters,
   Center and Enter Full Screen there (`Apps.placeEntries`,
   `placeWindow`: KWin's actions through kglobalaccel's
   `invokeShortcut`). KWin doesn't tell a frame where it is on the
   screen: `QCursor::pos()` works inside KWin, and the pointer's place in
   the frame comes with its hover events. **To try a frame plugin in a
   running KWin** (which keeps the one it loaded): build a copy under
   another name and Id (`sed` over `CMakeLists.txt` and
   `metadata.json`), install it beside ours, name it in the user's
   `kwinrc` (`[org.kde.kdecoration2] library=`), `reconfigure`; put the
   name back and delete the copy after. **A menu opened by a command
   comes up before the shell has had any input** only with our Quickshell
   (round 24, `packaging/quickshell/popup-grab.patch`, pkgrel 4): the
   Overlay is a grabbing popup of the bar's, and Qt refuses one until a
   press or a key has reached the program ("Failed to create grabbing
   popup"); the patch hands Qt the seat with no serial, which KWin takes
   (it doesn't check a grab's serial).
   **⌘H hides the app, with no motion** (round 24): the session's KWin
   effect (`session/kwin-effects/ambrosia_windows/contents/code/main.js`)
   registers Ambrosia Hide App, Hide Others, Show All and Show Without
   Motion as KWin shortcuts (the first two on Super+Ctrl+Alt+H and
   +Shift, which keyd sends for ⌘H and ⌥⌘H); the shell's menus and Dock
   run them by name (`Apps.kwin`). Hidden windows are minimized ones.
   KWin's Genie plays for every minimize unless some effect has the whole
   screen, so ours takes it (an animation with `fullScreen: true`) for
   the instant, holding blur on meanwhile. **An animation on a window
   that isn't drawn never ends** (KWin advances it when it paints the
   window): the effect cancels its own, or puts it on the bottom window.
   KWin's `animationEnded` gives no id (always 0); the effect listens to
   `isActiveFullScreenEffectChanged`. **To slow an effect down in a
   running KWin**: write its key to the user's `kwinrc`, `qdbus6
   org.kde.KWin /KWin reconfigure`, then unload and load the effect
   (without the reconfigure it keeps the old value); `/Effects
   activeEffects` then says whether it is running. **keyd leaves
   `/root/ui.py`'s device alone** (a pointer with keys isn't a keyboard
   to it): to press a ⌘ chord through keyd on tenet, make a uinput
   device with keys only and a whole board of them (python-evdev,
   `UInput({EV_KEY: list(range(1, 128))})`: with a handful of keys keyd
   says "ignoring"), wait two seconds for keyd to take it, then write
   the keys. keyd stopped by
   systemd is left "failed" (it exits 15): `systemctl reset-failed keyd`.
   **What is in ~/Desktop lies on the desktop as icons** (round 25,
   `shell/DesktopIcons.qml`, loaded by the first screen's
   `Wallpaper.qml`): a `FolderListModel` only watches the folder; each
   change re-runs one `sh` loop (`stat -c %Y`, `file -bL --mime-type`)
   whose lines become the icons, ordered by `Settings.desktopSort`. The
   wallpaper is a background layer surface that never has the keyboard,
   so the icons take the pointer only. A drag out is Qt's own
   (`Drag.Automatic`, `text/uri-list`), which the Dock's Trash and apps
   take; `shell/FileKinds.qml` picks icons for the stack too. The Mac
   pictures answer the two commands through `Quickshell.shotRun` (sheet
   `desktop-icons`; HOME there is `/home/ada`, so the Mac's own Desktop
   is never read).
   **Open and Save are Files** (round 30): the resident Files owns
   `org.freedesktop.impl.portal.desktop.ambrosia` and answers
   `FileChooser` (`files/src/portal.cpp`; `files/ambrosia.portal` and a
   D-Bus service file that starts it). A request makes a `FinderWindow`
   with `panel` set (kind, title, accept, multiple, name, filters); its
   `panelAccepted(urls, filter)` or its closing is the answer.
   xdg-desktop-portal picks Files from `/etc/xdg/ambrosia/
   xdg-desktop-portal/portals.conf` (it reads the first portals.conf on
   `XDG_CONFIG_DIRS`), and apps ask the portal because `startambrosia`
   sets `PLASMA_INTEGRATION_USE_PORTAL`, `GTK_USE_PORTAL` and
   `GDK_DEBUG=portals` (a session from before keeps KDE's dialog until
   the next login). **To try the panel without the portal**:
   `ambrosia-files --panel open|save|folder [folder]` opens a stand-in
   one (`files/tools/tenet.sh grab NAME --panel save …` photographs it),
   and a real request can be sent over the bus: `busctl --user
   --timeout=300 call org.freedesktop.impl.portal.desktop.ambrosia
   /org/freedesktop/portal/desktop org.freedesktop.impl.portal.FileChooser
   SaveFile osssa{sv} /org/freedesktop/portal/desktop/request/t/a1 "" ""
   "Save As" 1 current_name s "notes.txt"` prints the answer (`0` and
   the URLs, `1` cancelled). **End to end**: `kdialog --getopenfilename
   ~` started inside the session prints what the panel chose.
   **The picture while starting up is a Plymouth theme** (round 29,
   generated: `tools/gen/targets/plymouth.ts` → `dist/plymouth/ambrosia`,
   installed by ambrosia-theme; `dist/plymouth/sheet.png` is a drawing of
   it to look over on the Mac). Plymouth's script plugin knows nothing of
   a display's scale, so the script sizes everything by the screen's
   height (1080 is 1x) from pictures drawn at 1x to 4x. It is switched on
   by `/usr/lib/ambrosia/boot-picture` (ambrosia-desktop; the installer
   runs it in the new system, which is why `plymouth` is in the
   installer's list and only an optional dependency of the package: as a
   dependency it would make `pacman -U` on an installed system pull from
   a newer package list). **To see it**: `tools/vm-try.sh up`, install
   plymouth and the packages there, run `boot-picture`, `systemctl
   reboot`, and photograph in a loop (`screendump` through the monitor
   socket every 0.2 s: the splash is up for under two seconds in the VM).
   `plymouthd --mode=boot --tty=tty1; plymouth show-splash` with SDDM
   stopped holds it still, and `plymouth ask-for-password` shows the
   field. **Run from an image** (2026-11-24, `ambrosia-2026.11.24`): the
   live image and an install made from it both start behind the picture.
   `tools/vm.sh install` deletes `out/vm/vars.fd` (and stale variables
   make `live` hang in the firmware: delete the file first); give it
   `VM_DISK` to spare `disk.qcow2`. `tools/vm-try.sh` takes
   `VM_TRY_DISK` and `VM_TRY_VARS` to copy another install than
   `fresh.qcow2`: that day's is kept as `out/vm/fresh-1124.qcow2` with
   `vars-fresh-1124.fd` (today's Arch, KDE 6.8.3, plymouth on; user
   test, password ambrosia).
   **The shell is the polkit agent** (round 28, `shell/Authorization.qml`
   on `Quickshell.Services.Polkit`): a session has one agent, so
   `plasma-polkit-agent.service` has a drop-in that skips it in our
   session (in a session from before the upgrade: `systemctl --user stop
   plasma-polkit-agent`, then restart the shell). A request is shown by
   `Popups.confirm` with `hold` (stays up until `Popups.finish()` or
   `refused()`) and `cancel` (run when it is put away by anything).
   **To ask for one by hand**, from inside the session and not from
   SSH's own (polkit looks for the agent of the caller's session, and
   pkexec there ends with 127): `systemd-run --user --collect sh -c
   'pkexec true; echo $? > /tmp/out'`; 126 is a refusal, 0 a yes.
   **The lock screen is the login screen's file** (round 27): KDE's
   locker (`kscreenlocker_greet`, started by KWin at each lock) loads
   `contents/lockscreen/LockScreen.qml` from the Plasma shell package
   that `plasmashellrc`'s `[Shell] ShellPackage` names (the session's is
   `/etc/xdg/ambrosia/plasmashellrc`; ours is `session/plasma-shell/
   org.ambrosia.desktop`, and what a package lacks comes from Plasma's).
   `LockScreen.qml` has ids named `sddm`, `userModel`, `sessionModel`,
   `keyboard` and `config`, which `Login.qml` (a link to
   `packaging/sddm-theme/Main.qml`) finds as SDDM's: a change to that
   file changes both screens, so look at both. The locker's
   `authenticator.respond(password)` drops a password PAM hasn't asked
   for yet: ours keeps `startAuthenticating()` going once a second and
   holds a password typed early until `promptForSecretChanged`. The
   picture behind is the locker's own doing, from `kscreenlockerrc`
   (`[Greeter][Wallpaper][org.kde.image][General] Image`), which
   `shell/Wallpaper.qml` writes. **To look at it without locking**:
   `/usr/lib/kscreenlocker_greet --testing --shell org.ambrosia.desktop`
   (it covers the screen and takes the keyboard all the same; end it
   with `pkill -x kscreenlocker_g`, never `pkill -f`, which matches the
   shell that runs it). **To try a real lock where the password is
   known**: `tools/vm-try.sh` on tenet as root (user `test`, password
   `ambrosia`; `loginctl lock-session`, type, `loginctl show-session
   -p LockedHint`). A lock screen that loads and doesn't unlock keeps
   its user out: `loginctl unlock-session <id>` from SSH or a console
   lets in.
   **Mission Control is a KWin effect of ours** (round 26,
   `session/kwin-effects/ambrosia_mission`, a `SceneEffect` in QML:
   KWin draws nothing else while it is up, so the wallpaper, the menu
   bar and the Dock are drawn there as `WindowThumbnail`s; the shell's
   surfaces are told apart by `window.layer`, 0 the wallpaper, 3 and up
   the bars, since KWin types only the Dock). The windows are laid out
   by KWin's private `ExpoLayout`/`ExpoCell` (`org.kde.kwin.private.
   effects`, what its Overview uses: it may change with a KWin release).
   Shortcuts "Ambrosia Mission Control" and "Ambrosia App Windows"
   (Super+Ctrl+Alt+↑/↓; keyd's `[control]` layer sends them for ⌃↑ ⌃↓,
   and KWin's own Super+Ctrl+←/→ for ⌃← ⌃→). KWin's Overview is off in
   the session's `kwinrc` (same four-finger swipe). Global shortcuts
   still fire while a scene effect has the keyboard, so the same key
   closes it. **To try an edit in the running KWin**: copy the package
   to `~/.local/share/kwin/effects/<a new id>` (the id in
   `metadata.json` too; a new one each edit, KWin keeps loaded QML),
   `qdbus6 org.kde.KWin /Effects loadEffect <id>`, and run it with
   `qdbus6 org.kde.kglobalaccel /component/kwin invokeShortcut
   "Ambrosia Mission Control"`; errors are in `journalctl --user
   _COMM=kwin_wayland`. **KWin holds the `Theme` it first loaded**: QML
   of ours inside KWin sees a new token only after a login (for a try,
   put numbers in the copy).
   **⇧⌘3 and ⇧⌘4 save to the Desktop and float a thumbnail** (round 23,
   `shell/Screenshot.qml`, `ambrosia screenshot screen|region`): Spectacle
   takes the picture in the background (`--background --nonotify
   --fullscreen|--region --output`), the shell shows it in the bottom
   right corner for five seconds and opens it on a click. The two chords
   are desktop files of ours (Super+Ctrl+Alt+3 and 4, sent by keyd); the
   Print key's chords are still Spectacle's. Spectacle is one instance:
   another started while its crosshair is up ends that shot.
   **Force Quit… in the Ambrosia menu opens a list of apps** (round 20,
   `shell/ForceQuit.qml`, `ambrosia force-quit`): choose one, confirm,
   and its windows' processes are killed (`Apps.forceQuit`). ⌥⌘Esc opens
   it since round 24 (`session/org.ambrosia.force-quit.desktop`,
   Super+Ctrl+Alt+Esc); `ambrosia quit` asks the app in front's windows
   to close (`org.ambrosia.quit.desktop`, for apps named "quit" in
   `keys.json`).
   **⌃⌘Space opens an emoji picker of ours** (round 31,
   `shell/EmojiPicker.qml` on the Overlay, kind "emoji"; `ambrosia emoji`;
   `session/org.ambrosia.emoji.desktop` holds Super+Ctrl+Alt+Space, which
   keyd's ⌃⌘Space sends). Its list is `shell/emoji.js`, written by
   `bun tools/emoji.ts` from Unicode's emoji-test.txt and CLDR's English
   annotations (run by hand when Unicode adds emoji; the result is in the
   repo). The ones chosen lately are kept in Quickshell's state folder
   (`emoji.json`). A choice is typed into the app in front by
   **`ambrosia-input`** (`input/`, its own package): KWin starts it as the
   session's input method (`[Wayland] InputMethod` in the session's
   `kwinrc`, the one program KWin gives the input-method protocol), it
   listens on `$XDG_RUNTIME_DIR/ambrosia-input`, and `ambrosia-input type
   TEXT` commits TEXT at the insertion point of whatever field has the
   keyboard (ends 1 when none does: the picker then copies its choice). The
   picker has the keyboard while it is up, so the helper waits for the
   app's field to come back before it writes. Someone who chooses another
   input method in KDE's settings (fcitx5 for Chinese, Japanese or Korean)
   displaces it; the picker falls back to copying.
   **Trackpad gestures** (round 34, 2026-11-25): the fingers are heard
   in the Mission Control effect's `main.qml` (`SwipeGestureHandler`,
   `PinchGestureHandler`; KWin's own three- and four-finger sideways
   swipe switches desktops). An effect can't run a program or call
   another effect, so the pinches press shortcuts by name through
   kglobalaccel (`KWin.DBusCall`, `invokeShortcut`). Show Desktop is in
   `ambrosia_windows/contents/code/main.js`; KWin's own (Super+D, an
   app's request, `org.kde.KWin.showDesktop`) would hide the shell's
   wallpaper and menu bar, so `session/kwin-scripts/ambrosia_desktop`
   switches it off the moment it comes on and presses ours (round 35; a
   script hears of it only as each window's `hiddenByShowDesktopChanged`,
   from inside KWin's pass over the windows, so it acts on a 0 ms timer). Three traps from building
   it: KWin emits `animationEnded` from inside its own pass over the
   animations, so a handler there must not `animate`, `set` or `cancel`
   (it crashed KWin seconds later; it may minimize); a `set` or
   `animate` keeps a closing window alive unless `keepAlive: false`;
   an effect's window has `geometry`, not `frameGeometry`. The test VM's
   KWin renders in software and loads no scripted animation effect
   (`isEffectSupported` false) unless the account has
   `KWIN_EFFECTS_FORCE_ANIMATIONS=1` in `~/.config/environment.d/`. A
   changed effect QML needs a new KWin (in the VM: reboot); reloading a
   JS effect by `unloadEffect`/`loadEffect` works but check
   `coredumpctl list` after any effect test. Fingers for the VM:
   `tools/fake-touchpad.py` as root there (`systemd-run
   --unit=fake-touchpad python3 /root/fake-touchpad.py`, needs
   python-evdev), then `echo "swipe 3 up" > /run/fake-touchpad`,
   `pinch 4 out`.
   **A new account gets a welcome** (round 33, 2026-11-25,
   `shell/Welcome.qml`): a layer surface over the first screen with two
   pages, Welcome to Ambrosia and Choose Your Look (Light, Dark, Auto;
   the choice goes through `Appearance`, so everything follows at once).
   Who sees it: `Settings.qml` sets `welcome` true only in the branch
   where it finds neither `~/.config/ambrosia/settings.json` nor the old
   state file, which is an account's first login; the end clears it.
   That branch must also do what `onLoaded` does (migrate, then
   `loaded = true`): nothing is read back after the shell writes the
   defaults, and until round 33 a new account's first session never had
   `Settings.loaded`, so nothing waiting on it ran. An
   existing account never has the key, so it reads false. The live
   image's user must not see it (the installer starts there by itself):
   `ambrosia-live-user.service` writes that user an empty settings file.
   To see it again: `ambrosia welcome`; as a new account would, in the
   test VM: remove the user's settings.json and
   `~/.local/state/quickshell/by-shell/*/settings.json`, restart
   ambrosia-shell. Its sizes are `size.welcome` in the tokens.
   **A shell that crashes comes back by itself** (2026-11-25):
   `ambrosia-shell.service` sets `QS_DISABLE_CRASH_HANDLER=1` (and our
   Quickshell, pkgrel 5, is built without the handler), so a crash ends
   the process and systemd starts it again within seconds (`kill -SEGV`
   in the test VM: no window, `NRestarts` up by one, the notification
   server's name with the new shell). With Quickshell's handler the
   shell came back under a "Quickshell has crashed" window whose default
   button opens a bug report in the browser, and the dead shell's
   parent kept `org.freedesktop.Notifications`, so banners were gone
   until the next login. The crash that showed this: once, in the test
   VM, while `pacman -S` ran its icon-cache hooks, in
   `KIconEngine::createPixmap` under Quickshell's icon provider as a
   list gained a row (a status item or a banner); two more installs did
   not repeat it. KDE's or Qt's to fix, not found again.
   **The installer is an assistant of the shell's** (round 37,
   2026-11-25, `shell/Installer.qml`, `Popups.installerOpen`, `ambrosia
   install`): pages on the welcome's panel; nothing in it touches a disk.
   The live image's `/usr/local/bin/ambrosia-install` is its other half:
   `disks`, `online`, `wifi`, `join SSID` (password on standard input),
   `timezone`, `timezones` print tab-separated lines; `run` reads
   `key=value` lines and then `start` from standard input (it must not
   wait for the end of input: Quickshell's `Process` keeps the pipe
   open) and prints `progress FRACTION words`, then `done` or `failed`.
   To look at the assistant without a disk to lose, on any installed
   system: put the script somewhere, a wrapper at
   `/usr/local/bin/ambrosia-install` that sets
   `AMBROSIA_INSTALL_PRETEND=1` and runs it, then `ambrosia install`.
   With no arguments the script asks the shell for ten seconds (it may
   still be starting at login) and then opens the old dialogs in a
   terminal. A window that opens while it or the welcome is up takes
   the keyboard: KWin hands a layer surface the keyboard at the moment
   it starts to ask (`handleAcceptsFocusChanged`), not for as long as it
   asks. Both watch `Window.active` and, when it goes, stop asking for
   80 ms and ask again; Quickshell sends a changed keyboard mode only
   with the window's next frame, so the change must draw one (the 1 px
   `redrawn`). From the packages, with the VM's screen dimmed, that
   alone did not bring it back, so 300 ms later a window still without
   the keyboard is unmapped and mapped again (`shown`), which always
   does (seen with `redrawn` taken out). `quickshell log --path /usr/share/ambrosia/shell` is
   where the shell's `console.log` goes, not the journal.
   **Seen from an image** (`ambrosia-2026.11.24`, built 2026-11-25 from
   r487): `tools/vm.sh live` with `VM_DISK` a new file, the assistant
   driven by `tools/vm.sh key` and `type`, the install real, then
   `tools/vm.sh installed`. Kept as `out/vm/fresh-1125.qcow2` with
   `vars-fresh-1125.fd` (user mina, password nectar; `tools/vm-try.sh`
   takes it by `VM_TRY_DISK` and `VM_TRY_VARS`).
   **Sounds** (round 36, 2026-11-25): a freedesktop sound theme of ours,
   `ambrosia`, synthesized at build from recipes (`design/sounds.ts`:
   layers of tones, noise bursts, grains; `tools/gen/targets/sounds.ts`
   → `dist/sounds/ambrosia/stereo/*.wav`, other names as links), in
   ambrosia-theme. The session's kdeglobals names it (`[Sounds] Theme`,
   which KWin's bell, KDE's notifications and the volume keys read) and
   dconf does for GTK. What nothing else plays goes through
   `/usr/lib/ambrosia/sound NAME` (`session/sound`): the shell's
   `Session.sound()` for a screenshot and Empty Trash, Files for a move
   to the Trash. The volume pop is off by default
   (`session/xdg/plasmaparc`), as a Mac's. **Nobody has heard them**: to
   judge one, `paplay dist/sounds/ambrosia/stereo/bell.wav` on a machine
   with ears (or `afplay` on the Mac), then tune its recipe. To see what
   plays without ears, in the test VM: `pactl list sink-inputs` in a
   loop names each stream's file; `parec -d auto_null.monitor` records
   the output to measure; `strace -e openat` shows which file
   libcanberra or KWin opened; `pactl list samples` shows the volume
   pop once cached.
   **Downloads in the Dock opens as a stack** (round 7, 2026-11-18): a
   grid of the folder's newest things on the Overlay (`Popups.toggleStack`,
   kind "stack"; `shell/Stack.qml` reads the folder, `StackGrid.qml` is the
   picture, seen by `make shell-shots`). **Seen on tenet (2026-11-18)**
   with a bottom Dock: just clear of the Dock's glass and centered on the
   tile, newest first, icons by kind, a picture as its own icon, a long
   name with spaces cut, Open in Files; and with the Dock on the left and
   on the right (round 10). Not tried: clicking a thing, an empty folder
   and no folder at all.
   **The shell itself can be drawn on the Mac** (pieces since round 5,
   the whole desktop since round 8): `make shell-shots` builds
   `tools/qmlshot` (a Qt Quick window that is never shown, drawn into a
   picture with the real renderer) and draws each sheet in
   `tools/qmlshot/sheets/` in light and dark. The shell's own files load
   unchanged, over stand-ins for Quickshell and Plasma
   (`tools/qmlshot/stubs/`, `stubs.h`; its README says what each is and
   what a picture from here doesn't show: Quickshell's agreement, Inter's
   metrics, KWin's blur). `parts/Desk.qml` puts up the wallpaper, menu
   bar, Dock, Search, banners and the menus' layer with a few apps
   running; a `desktop-*` sheet then opens something on it, by calling the
   shell or with `shotPointer` (real moves, clicks and typing): an app's
   menu and submenu, the Ambrosia menu, the Dock's tooltip and menu,
   Control Center, Notification Center, banners, a confirmation, Search.
   A new surface gets a sheet; one that is only a picture (HudPanel,
   StackGrid, SwitcherStrip) can still have a sheet of its own.
   The first look found and fixed three things: Notification Center's
   cards' shadows were cut in a straight line by the list's clip, a card
   whose text wrapped was overlapped by the next app's, and the Dock
   placed its menus by `mapToItem(null)` (now its own `contentItem`).
   Still apart from the preview: Breeze's menu radius and row height (ours once
   the style above is switched on), real apps' icons (no Ambrosia icon theme).
   (Per-surface blur and saturation, and the rim's bend, came with the
   glass effect, 2026-11-25: see "Glass" under the traps.)
2. Gaps in the shell (Shell lane, 2026-11-10). **Notification Center** is
   on the clock, as macOS 27 (`NotificationCenter.qml`, its store
   `NotificationStore.qml`, one card for it and the banners): past
   notifications by app as stacks that spread, clear one, an app's or all,
   the Focus state on top, kept across restarts; Focus holds back banners,
   not the center. The moon shows in the bar while Do Not Disturb is on.
   **Dock**: drag an app to reorder, a running app's tile in to keep it, a
   pin out (Remove) to drop it; magnification follows `dockMagnification`
   (it did already). Files in the first place stays there, as Finder does:
   it isn't dragged or removed and nothing drops ahead of it. **Recent
   apps** (round 143, 2026-12-11): `Apps.recents` (ids in the shell's
   state file `dock-recents.json`; `Settings.dockRecents`) are launchers
   after the kept ones in `launcherList`, so a closed one keeps a row;
   the Dock's line stands before row `Apps.keptRows`. Plasma's task
   model does NOT re-sort a running app's row when it stops being a
   launcher or becomes one again: `Apps.arrange()` moves rows with
   `tasksModel.move(row, to)` after every change (400 ms, `noteSoon`),
   and only with the setting on. A row in the Dock is now a Grid (line +
   `DockItem`): `appRepeater.itemAt(row)` is that Grid, with `appId` and
   `anchored` as aliases; a `Grid` with `columns: 2` keeps the spacing
   for an empty second column, hence one column where there is no line.
   To try in the VM: `/var/tmp/setk.py key=json…`, `pin.py`, `unpin.py`
   (as mina; they rewrite settings.json by rename) and the recents file
   under `~/.local/state/quickshell/by-shell/*/`. Checked
   headless on tenet (a copy of the shell showing
   the center in a layer window, `scratch/shell/mkview.sh`: menus and the
   center never map on a headless KWin) and in the VM (the clock opens it;
   stacks, the Calendar widget under it, light and dark; the Dock's drag
   reorders and saves, magnification swells the icon under the pointer,
   2026-11-10). Not tried in the VM: pulling a pin out, dragging a running
   app in. GTK menus: ambrosia-desktop depends on appmenu-gtk-module
   (tenet's settings.ini already loads it), which reaches the bar for GTK 3
   windows on X11 only: KWin offers no `gtk_shell1` (checked with
   wayland-info), so a Wayland GTK window can't name its menu, and GTK 4 has
   no modules (libadwaita apps have no menu bar anyway). Native GTK menus
   would need a bridge of our own (match the app's exported menu by PID).
3. **The Mac-first keyboard is built** (Packaging lane, 2026-11-10;
   `docs/keyboard.md` has the tables, the gaps and what was driven).
   ambrosia-desktop depends on keyd and carries `/etc/keyd/ambrosia.conf`:
   Super held is Ctrl for the app, with the system's shortcuts and a Mac's
   text keys written out; terminals get Ctrl+Shift and Files keeps ⌘ with
   the arrows, switched by the shell (`shell/KeyLayer.qml` writes the kind
   of app to `/run/ambrosia-keys`; `ambrosia-keys.service`, as its own user
   in keyd's group, applies the bindings filed under it). The installer and
   the live image enable keyd. **It is on only where `keyd.service` is
   enabled**: an existing system (tenet) changes nothing by upgrading, and
   gets it with `systemctl enable --now keyd` (Linux-first is `disable`).
   Driven in the VM from a fresh install. Konsole no longer hands ⌘ chords
   it has no use for to the shell (⌘C with nothing selected interrupted the
   job): the session's Konsole profile uses a key table of ours
   (`session/konsole/`, 2026-11-11; in the VM the chords did nothing, copy
   with a selection and paste worked, a plain Ctrl+C still interrupted; a
   profile of the user's own must choose the "Ambrosia" key bindings).
   Open: ⌘Q only where the app has Ctrl+Q; the question at install and the switch
   in Settings › Keyboard. **Trackpads too**: one nobody has set up comes up
   with natural scrolling and two-finger secondary click
   (`session/xdg/kcminputrc`, KWin's `[Libinput][Defaults][Touchpad]`; a
   value Settings saved wins, setting by setting), from the next login.
4. Distro gaps. **The login screen is ours** (2026-11-10,
   `packaging/sddm-theme`, current in ambrosia-desktop's sddm.conf; logged in
   through it in the VM; it replaces Breeze's at the next start of SDDM once
   the package is installed, unless System Settings' `kde_settings.conf`
   names another). **BIOS computers install too** (2026-11-10): the
   installer makes the disk boot the way the computer started, GPT and
   systemd-boot on UEFI, an MBR disk and syslinux (the new system's own) on
   a BIOS, the kernel on a FAT `/boot` either way; `VM_FIRMWARE=bios
   tools/vm.sh live|install|installed` tests it on SeaBIOS. **The BIOS boot
   menu has our picture** (`iso/syslinux/splash.svg`, rendered by
   `tools/build-iso.sh`); the UEFI menu is systemd-boot's text, which can't
   show one. The installer also puts mdns in nsswitch's hosts line (printers'
   `.local` names) and ambrosia-desktop brings ipp-usb; on a system installed
   before this, add `mdns_minimal [NOTFOUND=return]` ahead of `resolve` by
   hand. Still open: a license (Justin's call; the packages are public now,
   `license=(LicenseRef-TBD)`).
5. **The current image is `out/iso/ambrosia-2026.11.10-x86_64.iso`** in
   tenet's `~/work/ambrosia` (r385 of every ambrosia-* package, built from
   local packages, nothing published). Installed from it in the VM on
   2026-11-11 (UEFI, unattended, four minutes) and read back: every package
   at r385 with its files intact, no failed unit, `[ambrosia]` first in
   pacman.conf, our login screen taking the password, the shell and Files
   running from the first login, keyd and its pipe up. With real keys
   (QEMU's keyboard, so through keyd): Search opens Konsole, which is on
   our profile (⌘C with nothing selected leaves a job alone, Ctrl+C
   interrupts it, ⌘Q quits), opens Settings at a pane, finds a file and
   ⌘Return shows it in Files. The BIOS way was last installed from the r352
   image (2026-11-10, `~/work/ambrosia-packaging`); nothing in it has
   changed since. Not tried on real hardware; the SanDisk still has the
   2026-10-08 image. The whole test is one job on tenet, as root, holding
   the VM lock: `/var/tmp/fresh-all.sh` (image, install to
   `out/vm/fresh.qcow2`, log in, the checks in `/var/tmp/fresh2b.sh`, power
   off; 25 minutes; `tools/vm.sh install` alone would delete the Settings
   VM's firmware variables and its disk's backing file, which the job keeps).
   The Packaging lane's VM scripts are on tenet in
   `/var/tmp/ambrosia-packaging` (`vm-up.sh uefi|bios` boots an install with
   root SSH through systemd credentials, under either firmware).
6. Files (Finder parity, `docs/finder/PLAN.md`): search is Finder's since
   2026-11-10 (This Computer, names or contents read without touching Date
   Last Opened, Name/Kind/Date Last Opened), and so is the right-click menu
   with its tag colors and Tags…, with Undo Tags, sidebar tag colors and
   tags set while Files was off. Quick Look full screen and in the Trash and
   ⌘I on several items are checked. The sidebar's Locations lists other
   disks since 2026-11-10 (Solid; a click mounts and opens, the eject button
   unmounts and ejects the media or powers the drive down): driven in the
   VM with a hot-plugged QEMU USB stick and USB disk (lsblk and window
   titles read back; a disk in use gets Finder's alert and stays); a disc
   and drops on a disk's row weren't tried. Applications is in the sidebar
   too (`applications:/`: the desktop entries a launcher shows, by name and
   icon, in every view; opening one starts it): driven in the VM by keys
   (a new entry found and started, a NoDisplay one not listed, Kate
   started, ⇧⌘A); a double-click couldn't be made with the VM's `ui.py`
   (it didn't open a plain folder either). A copy or move that runs for
   over a second gets Finder's progress window (`FileOps.jobs`,
   `qml/ProgressWindow.qml`: a bar, the amount done, the time left, a stop
   button): driven in the VM with a stick read at 4 MB/s (a 48 MB paste
   shown and finished, another stopped by its button, a tiny one with no
   window); two at once, a move and the Trash weren't tried. Files runs
   from the first login of a fresh install (checked in the VM,
   2026-11-11). Next: the plan's "Still short of
   Finder" list (Open With and Compress in the menu, tag rename and
   delete, spring-loaded folders, Quick Look's black full screen).
   Tabs (round 65) are snapshots, not live views: `FinderWindow`'s own
   properties (url, view, history, selection) are the tab in front and
   `tabs` holds each as it was left; `showTab` puts the front one away
   (`tabState`) and takes the other (`takeTab`), whose folder is read
   again. Anything new a tab should remember goes in both. The bar
   (`TabBar.qml`) has one MouseArea for all tabs, with `preventStealing`:
   the window's DragHandler otherwise takes a drag along the bar as a
   move of the window. A double click's modifiers are the handler's
   (`tap.point.modifiers`), not the signal's point's. A dev build of
   Files in the VM: `u systemctl --user stop ambrosia-files`, then `u
   systemd-run --user --quiet ambrosia-files-dev DIR` (`--appearance
   light` for the light look).
7. Settings (docs/settings/PLAN.md): steps 1–6 are built. Step 6 (Battery/
   Energy, Lock Screen, Login Password, Users & Groups, Privacy & Security)
   was driven for real in the VM on 2026-11-10 (Battery against
   scratch/settings/fake-upower.py, as no machine here has a battery); its
   sheets' layouts (Battery Health, Charging, Options…, Change Password, a
   user's ⓘ, Add User…, Privacy's lists) are ours until the Mac's photos:
   run scratch/settings/mac-sheets7.sh when the Mac is unlocked and idle.
   Update Now now asks for an administrator's password (our polkit rule).
   Step 7 has begun: Keyboard (repeat and delay in the Mac's steps,
   backlight, Input Sources) and Mouse (KWin's InputDevice settings,
   double-click speed) were driven in the VM on 2026-11-10: each slider step
   read back from KWin (`wayland-info` for the repeat, the InputDevice
   properties for the mouse), and the run found double-click speed never
   reaching kdeglobals (fixed). Not seen there: the keyboard backlight row
   (no such keyboard on the VM or tenet). Trackpad (tracking speed,
   secondary click, tap to click, natural scrolling; KWin's touchpad
   settings) was driven the same day against a virtual clickpad
   (`scratch/settings/fake-touchpad.py`, uinput): real taps and presses on
   it clicked or didn't as set. No real trackpad has been tried. Its
   gesture demo, tabs and More Gestures are left out (nothing here acts on
   them). Printers & Scanners is on CUPS (2026-11-11): its own queues and
   the printers it finds on the network (which print without being added),
   the default printer and paper size (yours, `~/.cups/lpoptions`, written
   by us: lpoptions saves nothing while CUPS has no queue of its own), Add
   Printer… by address (driverless only), a printer's sheet with a test
   page and Remove Printer…. Driven in the VM against two `ippeveprinter`
   printers: found, made default, paper size, added by address as the wheel
   user with no password, test page received, removed, an unreachable
   address's error; a removed printer's saved defaults go with it.
   Left out: scanners, the queue window, Options &
   Supplies…, sharing, USB printers that need a driver. No real printer
   has been printed to. Accessibility (2026-11-11) lists the Mac's
   sections that act here: Zoom (or the lens, with KWin's own keys shown),
   Display (color filters, shake to locate, pointer size), Motion (reduce
   motion, a steady cursor), Audio (flash for an alert), Keyboard (Sticky
   and Slow Keys), Pointer Control (Mouse Keys, and with a trackpad that
   taps, dragging by tapping with or without drag lock: read back from
   KWin in the VM, the drag itself not performed). Driven in the VM: every
   switch read back from kwinrc, kaccessrc, kcminputrc and kdeglobals, the
   effects loaded and unloaded in the running KWin, and Sticky Keys
   latched Shift for real; the others' effect on screen wasn't watched.
   Left out: VoiceOver and speech (no screen reader installed), Invert
   (KWin can't say whether it's on), captions, Voice and Switch Control.
   Spotlight (2026-11-11) says which kinds of result Search shows: the
   shell's Search finds apps, Settings' panes, sums, and now files and
   folders by name, asked of Files' index over D-Bus
   (`org.ambrosia.Files.Find`; Files runs from login) and drawn with Files'
   folder and document art (`ambrosia-folder`, `ambrosia-document` in
   hicolor, from ambrosia-theme) or the thumbnail the cache already has.
   The pane's switches (Calculator, System Settings; Apps, Files, Folders)
   write settings.json's `searchOff`. Driven in the VM: names with accents
   found, Return opened a file in Kate and a folder in Files, each switch
   read back and seen to drop its kind, light and dark. ⌘Return shows a
   file in its folder, selected: Files answers
   `org.freedesktop.FileManager1` (ShowItems, ShowFolders,
   ShowItemProperties), so other apps' Show in Folder comes to Files too
   (driven in the VM by busctl and from Search; a browser's own Show in
   Folder wasn't tried). Where a Dolphin already holds that name (tenet's
   session has one), Files waits in line for it and Search asks Files by
   its own name (driven in the VM through the shell with another program
   holding the name; on tenet since r383).
   Files' ⓘ opens the Mac's sheet of file kinds (Developer, Documents,
   Images, Movies, Music, Others, PDFs, Presentations, Spreadsheets): the
   shell sorts a file by its name's ending and leaves out the kinds turned
   off (`files:images` in `searchOff`; driven in the VM). Left out: what
   Search doesn't have (history, clipboard, other apps' content, menu
   items), Hidden File Types, Search Privacy…, and searching inside files.
   Mac-first trackpad
   defaults (KWin starts a new pad with corner clicks and natural scrolling
   off) are with the Packaging lane. Step 6's Mac photos were taken 2026-11-11
   (`out/settings/mac/sheets/bat-*`, `lock-*`, `pw-change`, `priv-*`) and
   our wording and menus follow them now, and a user's ⓘ sheet is laid out
   as the Mac's (`users-info-nosheet.png`: picture on top, User name and
   Password, the admin switch, Cancel and OK; seen in the VM).
   Add User… and the lock message's Set… weren't reached (an earlier sheet
   was still up), and Battery Health's ⓘ opened nothing: those stay our
   own design.

## Needs Justin

- **tenet's session wants a fresh login** (not urgent). Its KWin has run
  since 2026-10-16, across a system upgrade (it is 6.8.0 in memory, 6.8.2
  on disk). It keeps the ⌘Tab layout and window frame it loaded, so the
  blur behind ⌘Tab and anything else KWin-side from 2026-11-18 show after
  logging out and in. Its own shortcuts (Alt+Tab, Meta+W…) were also dead
  in the global-shortcut daemon, cause unknown; they were switched back on
  by hand (see Gotchas), which a login does properly.
- Publishing needs the signing key copied from its backup into
  `~/.config/ambrosia/gnupg`.
- tenet starts in text still: the picture (round 29) needs `sudo pacman -S
  plymouth && sudo /usr/lib/ambrosia/boot-picture` there and a restart to
  see it. It rebuilds the initramfs, so it was left for Justin.
- The image's UEFI boot menu is plain text (systemd-boot draws no pictures).
  A picture there means starting the image with GRUB instead (archiso's
  `uefi.grub`), a boot path not yet proven on tenet's hardware: wanted?
- Master's packages (Settings through step 7, the shell's Notification
  Center, Dock and Search, the keyboard layer, the login screen) are not
  published: publishing pushes to the public ambrosia-packages repo. Say
  when.
- tenet runs master's packages since 2026-11-18, ambrosia-desktop
  included. That pulled in keyd, which is **off** (`systemctl enable --now
  keyd` remaps the live keyboard: Super becomes Command) and makes SDDM use
  our login screen at its next start: say whether tenet should get the
  keyboard layer too.
- Files' memory target #13 (≤120 MB): count own memory (USS, met at 119-123
  MB with the 100k folder) or RSS (a bare Qt Quick window is already 177 MB)?

## Machines

- **This Mac** (since 2026-11-16): a Mac mini (M4, 16 GB, macOS 27.3 Golden Gate build 26C62, updated 2026-12-16 from macOS 26,
  `justins-mac-mini-1` on the tailnet); the repo is at
  `~/code/github.com/justin06lee/ambrosia`. bun and gh are set up, and Homebrew's qtbase, cmake and
  ninja (for `make gallery`, the Qt widget style) and qtdeclarative with
  qtsvg (for `make shell-shots`, pieces of the shell); no Quickshell, KDE,
  GTK, Inter, Docker or VM tool. tenet takes this Mac's key since
  2026-11-18 (`ssh tenet` is justin06lee, `ssh root@tenet` root). Two things didn't come across from the MacBook and the
  T7 drive: **the signing key**
  (`~/.config/ambrosia/gnupg`; its backup is on the T7, so nothing can be
  published from here until it's restored) and the old worktrees
  (`.worktrees/` on the T7; their branches are all merged). The Makefile
  and `tools/remote.sh` reach tenet by its Tailscale name now
  (`justin06lee@tenet`), with the MacBook's key where it exists and this
  Mac's usual one otherwise.
- **The MacBook** (8 GB, before 2026-11-16): where the repo used to live
  (`/Volumes/T7/Stockpile/Workspace/github.com/justin06lee/ambrosia`), with
  the key tenet knows (`~/.ssh/id_ed25519_justin`).
- **tenet:** i7-10700, 16 GB, GTX 1660 Ti on nvidia-open, an LG UltraGear
  over HDMI at 2560x1440, now running Ambrosia (one 915 GB root partition).
  **The user gave full permission to run any command on tenet as root**
  (2026-10-07).
  - Until the restore brings makima back, reach it over plain SSH:
    `ssh -i ~/.ssh/id_ed25519_justin -o IdentitiesOnly=yes root@192.168.1.172`
    (Wi-Fi, DHCP; the address may change); `justin06lee@` the same for
    user work. The repo's tools default to that over SSH.
  - **Its checkout is a real git clone** (since 2026-10-21):
    `~/work/ambrosia` (`/home/justin06lee/work/ambrosia`), cloned from the
    bare repo `~/git/ambrosia.git`, which the Mac pushes to over SSH (no
    GitHub credentials on tenet). Build output, the ISO and the VM live in its
    `out/`. The old rsynced `~/ambrosia` is no longer used.

## How the work runs

- **The Mac (8 GB) only edits, runs git and signs packages; heavy work runs
  on tenet.** `make remote-build` runs the build gate (tests, generator,
  review site) on tenet, capped; it must pass after the last change.
  `make review-remote` serves the review site from tenet through an SSH
  tunnel on localhost:4747. `make shot-remote` photographs the preview in
  headless Firefox on tenet into `out/shots/preview.png` (`PAGE='preview/index.html?theme=dark'`
  or a URL such as the review site's, `SHOT=name`); it shows layout and
  colour but not the glass blur. `qmllint` is
  `tools/remote.sh justin06lee@tenet '/usr/lib/qt6/bin/qmllint shell/*.qml'`.
  `open preview/index.html` opens the preview
  (`?theme=dark&accent=honey&open=cc|view-menu`; D and A switch theme and
  accent).
- **tenet, from the Mac:** `tools/remote.sh justin06lee@tenet <cmd>`
  pushes HEAD to tenet's bare repo, checks it out in `~/work/ambrosia`, lays
  any uncommitted changes over it (rsync, without `.git`, `.ruri` and `out/`),
  and runs `<cmd>` there. Put heavy commands under the cap (below).
  - `make package` (user) builds the ambrosia packages into `out/pkg/`;
    `make quickshell` rebuilds Quickshell. Install with
    `pacman -U out/pkg/*.pkg.tar.zst` as root.
  - `make iso` as root, in `/home/justin06lee/work/ambrosia`
    builds `out/iso/ambrosia-*.iso` (~15 minutes; the pacman cache makes
    rebuilds faster). Cap it like every build on tenet:
    `systemd-run --unit=ambrosia-iso -p MemoryMax=6G -p Nice=19 -p IOSchedulingClass=idle -p WorkingDirectory=/home/justin06lee/work/ambrosia make iso`.
  - **Testing the shell in the live session** (2026-10-13 loop): rsync
    `shell/` onto `/usr/share/ambrosia/shell/` and
    `systemctl --user -M justin06lee@ restart ambrosia-shell`; photograph
    with `spectacle -b -n -f -o` run as the user with `XDG_RUNTIME_DIR`,
    `DBUS_SESSION_BUS_ADDRESS` and `WAYLAND_DISPLAY=wayland-0`; click and
    type with `/root/ui.py` (a python-evdev absolute pointer and keyboard:
    `ui.py click X Y`, `rclick`, `key super+space`, `type text`). The
    session's Wayland socket is `wayland-1` now. A locked
    or blanked screen photographs black: `tools/live.sh unlock` (and `lock` after; they look the session up, as its number changes with each login; by hand `loginctl unlock-session`),
    `kscreen-doctor --dpms on`, and hold `kde-inhibit --screenSaver` while
    testing. The shell logs to the user journal.
  - `tools/shot.sh out.png` photographs the installed shell on a headless KWin
    (virtual backend, private D-Bus), without touching the logged-in desktop.
    `AMBROSIA_SHELL=$HOME/ambrosia/shell AMBROSIA_WALLPAPERS=/usr/share/ambrosia/wallpapers`
    runs the checkout's shell instead.
  - `tools/vm.sh live|install|installed|shot|key|stop` runs the image in a
    headless QEMU VM (state in `out/vm/`). `install` boots with
    `ambrosia.autoinstall`, which installs to the VM's disk with test answers
    (user `test`, password `ambrosia`) and powers off.
  - `sudo tools/repo-test.sh` tests the hosted repo: it installs the newest
    image in the VM, boots the installed system into `tools/repo-check.sh`
    alone (a 9p share, and a command line systemd-boot reads from SMBIOS),
    which runs `pacman -Syu` and installs from the repo, and prints its
    report. Publish packages newer than the image first, so it upgrades.
- **Publishing packages, from the Mac:** `make publish` (or
  `tools/publish-repo.sh [user@host]`). It syncs to tenet's checkout with
  tools/remote.sh and builds there (`make package`, plus
  `make quickshell` when the release lacks the version in
  `packaging/quickshell/PKGBUILD` and tenet's `out/pkg` doesn't have it yet),
  signs on the Mac, uploads, and drops the versions it replaced. **Builds on
  tenet are capped** (`systemd-run --user --scope -p MemoryMax=6G nice -n 19
  ionice -c3 env MAKEFLAGS=-j2 CMAKE_BUILD_PARALLEL_LEVEL=2`: two jobs,
  without which ninja's 18 run into the 6G and the build is killed;
  `make quickshell` takes about six minutes so): tenet has no swap and runs other projects'
  services (mira's gateway), and an uncapped Quickshell build (ninja's 18
  jobs) starved it on 2026-10-21. Its disk is one hard drive: when other
  work saturates it (`/proc/pressure/io` above ~50%), the idle-class build
  waits, so run `make publish` with room to finish (it took 2 hours on
  2026-10-21). If its Mac side dies, makepkg on tenet dies too; stop its
  `run-*.scope` there if it lingers and rerun: with a clean tree, a run whose
  build had finished picks the packages up from tenet's `out/pkg`.
  **The signing key** (ed25519, fingerprint
  `2DB46FDF911241FC9406002BCF43580DA0F59EB8`, no passphrase) lives only in
  `~/.config/ambrosia/gnupg` on the Mac, backed up with its revocation
  certificate in `/Volumes/T7/Backups/ambrosia-signing/`. Without it, installed
  systems can't trust new packages: keep the backup.
- **The review server** may still be running detached from an earlier
  session: PID in `/tmp/ambrosia-review.pid`, logs in `/tmp/ambrosia-review.log`.
- **Conventions** (the zanka and omniscience skills): bun only; the default
  branch is `master`; one branch per feature, merged with `--no-ff` and tagged
  (`feat-<slug>`); conventional commits ending with the Co-Authored-By line;
  the README stays current; stop any server you start unless asked to keep it.
- **Change design values in `design/tokens.ts`, never in `dist/`.** Keep
  `DESIGN.md` general: exact numbers belong in tokens and the preview.
- **ruri:** the component library has "the design preview desktop", "the
  design review site" and "the real menu bar" (the QML one in `shell/`). After changing one, `ruri edit <slug> --shot …`.
- **Check visual work** by looking at it: the bridge browser for the preview,
  `tools/shot.sh` or `tools/vm.sh shot` for the real shell.

## Gotchas

- **A picture of the Mac's screen holds its display's values, not sRGB.**
  `screencapture` writes what went to the display and tags the picture with
  the display's profile ("LG ULTRAFINE" on this Mac): a mid gray reads up
  to 11 of 255 darker than what the app asked for, a strong color less
  pure (the text view's `#1e1e1e` reads `#1c1c1c`, system green `#30d158`
  reads `#3ec95a`, sRGB red reads 246, 33, 27). Ours is drawn as sRGB on a
  different display, so **a color read off a capture is converted before
  it is written down**: `tools/tosrgb.py HEX…` on the Mac (ColorSync
  through `sips`; `--back` for the other way), or a whole picture with
  `sips -m "/System/Library/ColorSync/Profiles/sRGB Profile.icc" in.png
  --out out.png`. Round 129 converted everything measured until then: the
  apps' Look files and `files/qml/Finder.qml` (both arms: the light ones
  that weren't measured are Files' and Settings', so they moved with
  them), Calculator, the kit's panels, Files' tag colors, the measured
  tokens (window lights, `controlColor`). A white laid over a ground at
  some strength was measured as what the two show together, so its
  strength changed too (a control's face in Dark 7.5% to 9.3%). **Not
  converted, on purpose**: Apple's documented system colors (`#ff453a`,
  `#ffd60a`, `#0a84ff`…: a Look file's color that equals one is nominal
  already), palettes (TextEdit's crayons, the Colors panel), colors of file
  formats, art, Terminal's profiles (stored values), and **the glass's
  laws** (its arithmetic is on the display's values: `glass/MEASURE.md`).
  A sign a value is still the display's: a system color near, not at, its
  documented value with red no higher than 247.

- **A QML Canvas reads pixels back in the screen's units and a frame
  late.** `getImageData(0, 0, w, h)` takes device pixels (the top-left
  quarter at 2×), and after `drawImage(anImageItem)` it returned the frame
  before. `shell/StatusIcon.qml` has the canvas load the icon itself
  (`loadImage`), reads `size × Screen.devicePixelRatio`, and only counts
  pixels; the recolor is a `source-in` fill, never a write of pixel data.

- **A name in the icon theme answers for more than itself.** KDE looks a
  name up in one theme at a time, and inside a theme cuts a missing name
  down word by word before it asks the next theme: with "folder" in ours,
  Breeze's `folder-new` is our folder; with `preferences-desktop`, every
  settings module was our gear (rounds 2 to 10); a bare `audio-x-generic`
  would take `audio-volume-high`. So: never name a whole type's fallback
  (`text-x-generic`, `image-x-generic`, …), spell kinds out, and when a
  name is added run `bun test`: it replays KDE's rule
  (`tools/gen/lookup.ts`) over Breeze's names
  (`tools/gen/breeze-names.txt`, with the command that lists them again)
  and fails on an action, status or settings icon we'd take. KDE also
  merges a theme's folders from every data dir: a copy in
  `~/.local/share/icons/Ambrosia` adds to `/usr/share/icons/Ambrosia`, it
  doesn't replace it.
- **`tools/remote.sh` leaves `.worktrees/` behind** (old worktrees, 9 MB,
  untracked on tenet, so each run cleaned and re-sent them: a sync could
  take two minutes on a slow link).

- **Looking at a change on tenet's live session** (`tools/live.sh`: run,
  click, type, photograph, run a KWin script). What cost time on 2026-11-18:
  - Start an app with `tools/live.sh run <app>` (systemd-run, the session's
    whole environment). From the SSH shell it lacks
    `~/.config/kdedefaults` in `XDG_CONFIG_DIRS` and comes up in Breeze's
    colors and style.
  - **A running KWin keeps the QML and plugins it loaded**: a changed
    ⌘Tab layout or frame shows at the next login. To try a layout now,
    copy it under a new name (see ⌘Tab in Next 1), a new name each edit.
  - **`kwriteconfig6 --delete` on a key a system file sets leaves
    `Key[$d]`** in the user's file, which hides the system's value: take
    the line out by hand.
  - **KWin's own shortcuts can be dead while every other app's work**
    (Alt+Tab and Meta+W did nothing; the volume keys did). They were "not
    present" in the global-shortcut daemon KWin itself hosts:
    `qdbus6 org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.isActive`
    said false. `tools/live.sh keys` marks them present again. Why they
    dropped out isn't known (the session was a month old and had been
    upgraded under); locking and `reconfigure` don't do it.
  - **Wake the display first** (`tools/live.sh ui move 600 400`): locked,
    it sleeps, KWin draws nothing, and a picture comes out dim with the
    shell's old windows still fading under the new.
  - The shell's settings are `~/.config/ambrosia/settings.json`, watched:
    edit `dockPosition`, `appearance` and `dark` there to see a left Dock
    or dark mode, from a backup you put back.
  - To hold a key for a picture: `ui.py kdown alt key tab sleep 5 kup alt`
    in the background and `spectacle` meanwhile, both on tenet (an SSH
    round trip is too slow).
- **Quickshell must be built against the Qt it runs on** (it uses Qt
  internals). When Arch updates qt6-base, bump `pkgrel` in
  `packaging/quickshell/PKGBUILD` and `make publish`.
- **pacman takes a package from the first repo that has it**, whatever the
  version: on `-Syu` it compares only with that repo's, and says "local is
  newer" rather than downgrade. So ours wins where `[ambrosia]` comes first
  (and ambrosia-shell needs `quickshell-dbusmenu-source`, which only our build
  provides). A system without `[ambrosia]` takes Arch's quickshell on `-Syu`
  and loses the app menus: tenet did on 2026-10-16.
- **GitHub renames release assets**: `:` and `~` become `.` (`+` survives),
  so a package version with an epoch would 404; `publish-repo.sh` refuses such
  names. Assets can't be symlinks, so `ambrosia.db` and `.files` are uploaded
  as real files.
- **Plasma writes its look-and-feel's defaults into `~/.config/kdedefaults`
  at login and puts that directory first in `XDG_CONFIG_DIRS`**, ahead of
  `/etc/xdg/ambrosia`. Anything a look-and-feel sets (color scheme, widget
  style, icons, cursor, decoration, splash) must be set in our look-and-feel
  package, not in `/etc/xdg/ambrosia` alone.
- **KWin's blur is one setting for every surface**: `[Effect-blur]`
  `BlurStrength` (its default is stronger than 9) and `Saturation` (an
  integer, 100 = none; its default boosts color like the preview's 160-180%
  glass). `org.kde.KWin.reconfigure` doesn't reload them: call
  `/Effects reconfigureEffect blur`. It doesn't unload effects either
  (`unloadEffect fadingpopups`). It only draws where our glass effect
  could not load.
- **Glass** (`glass/`, 2026-11-25). The effect (`ambrosia_glass`) draws
  behind *sheets*: a pane a client named over `ambrosia_glass_v1`, or all of
  a blur region asked for the usual way (regular; thick for a popup). A
  surface with a glass object gets its panes and its blur region is
  ignored, so the shell still lists blur regions for the day only KWin's
  blur is there.
  - **A pane is a `GlassPane` item** (`import org.ambrosia.glass`):
    `shell/Glass.qml` holds one, so `Glass { material: "thick" }` is all a
    surface says. It reads its place, the clips above it and the opacities
    above it just before each frame (`afterAnimating`), so it follows
    animations with no bindings; panes are drawn in the order they were
    made (a backdrop goes first in its file). On the Mac a stand-in
    (`tools/qmlshot/stubs/org/ambrosia/glass`) does nothing.
  - **Regular and clear are drawn whole, by a law** (round 128; the
    protocol's version 2): the tokens' `law` (saturate, gain, knee, lift,
    in each appearance), set to a Mac's as measured (`glass/MEASURE.md`).
    `Glass.qml` names such a material by its dark name in Dark
    (`regular_dark`, `clear_dark`) and lays no tint over it where
    `GlassPane.whole` (the compositor is at version 2). An older effect
    still loaded in a running KWin is at version 1: it is sent what it
    knows and the tint is laid over as before. A pane of KWin's own
    windows (the window strip, the outline) lays its tint itself: the
    effect draws those by the row's `tinted` law. The knee goes by the
    pane's smaller side (`glass.tone`), set in `glass.cpp`.
  - **Try it with `tools/glass-try.sh`** (a KWin of its own on this
    computer's card; `GLASS_DARK=1`, `GLASS_WALLPAPER=`, `GLASS_RUN=` for a
    banner). It runs in a home of its own: the shell reads
    `~/.config/ambrosia/settings.json` whatever `XDG_CONFIG_HOME` says, and
    a test shell in your home reads and writes your settings. For pixels:
    a picture of flat bands behind, and `glassShows()` in
    `tools/gen/targets/glass.ts` says what each should show as.
  - **Measure, don't look**: `tools/blur.py picture` makes a wallpaper of
    one hard edge, `tools/blur.py measure` reads a pane's softness off a
    screenshot as the Gaussian it equals; the token is that number. One
    edge, never stripes: a wide blur reaches the next stripe and reads
    narrow (a Dock of 28 read 20). In the VM the wallpaper is set in
    `~/.config/ambrosia/settings.json` (`"wallpaper": "/path.png"`).
  - **The blur's numbers are generated**: `tools/gen/kawase.ts` runs
    KWin's passes on an edge and solves for a token's `blur`; KWin's own
    strength 6 measures 17.5 in the VM and the model says 17.6.
  - **It is built for one KWin version** (the plugin's IID carries it).
    KWin refuses another's with a line in the journal ("built for a
    different version of KWin") and nothing else happens: our effect retires
    KWin's blur only once it is up, so the session keeps `blurEnabled=true`.
    After a KWin update: `make package`, install ambrosia-glass, log in
    again. The test VM's KWin must be tenet's (`pacman -U` the one in
    `/var/cache/pacman/pkg`).
  - **KWin keeps "blur can be had" as one flag**, not a count
    (`ExtBackgroundEffectManagerV1`): unloading its blur takes the flag down
    even with ours up, and KDE's apps then stop asking for blur. Ours puts
    it up again right after.
  - **Never overwrite the effect's `.so` in place while a KWin has it
    loaded** (`scp`, `cp`, `vm-try.sh push` straight onto it): KWin's mapped
    code changes under it and it crashes at the next call. Copy beside it
    and `mv` over, or let pacman. A changed effect needs KWin started again
    (it is linked never to unload: clients' glass objects call into it
    until KWin ends).
  - **The lens** (round 124; it was "the rim", a slight outward bend) is
    in the last pass only (`shaders/onscreen.frag`): a rounded pane is a
    slab of glass with a convex squircle bevel, and each pixel in the
    bevel reads the picture further *in* by Snell's law through the
    glass's height (`lensShift`), each color with its own index, with
    Fresnel's share of the room's light over it (`lensShine`). The same
    arithmetic is `tools/gen/lens.ts`, tested (`lens.test.ts` also holds
    the shader to the same lines). Reading inward is why it needs no
    margin: the effect captures a pane's own rectangle and no more (a
    margin round the pane would need repaints KWin doesn't promise there,
    its `BackgroundEffectItem` is cut to the window). The lens goes by
    the pane's size (round 126, as a Mac's): all of the depth from a
    half-side of `whole`, a share below, the bevel ≤ three half-sides,
    none for a square-cornered pane (in the shader, from `box` and
    `cornerRadius`; `lensFor` in lens.ts). **Round 126 set the glass to
    a Mac's, measured** (`glass/MEASURE.md`): AppKit's `NSGlassEffectView`
    in a window of ours that is never active and ordered behind every
    other can be photographed by its number, glass and all
    (`~/.cache/amb-measure/glass/glassprobe.swift OUT.png [--light]
    [--radius N] [--dheight N]`, read with `an.py`): no need to show
    anything on his screen. A material that the compositor treats
    differently in Dark has a second entry (`regular_dark`: its own
    saturation and a tone, `gain − knee × lightness`), named by
    `Glass.qml` there; an effect older than the shell takes the unknown
    number as regular. The shader's `tone` uniform must be set on every
    draw (unset it is 0, 0: black). **GLSL's reserved words bite silently**: a variable
    named `half` or `flat` fails the compile, the effect stays down, KWin's
    own blur draws instead and nothing is logged; `tools/glass-try.sh`
    then lists `blur` among the effects (it must not be there).
    A lens shows only where the glass is clear enough to see through and
    what is behind it has things in it: try with
    `GLASS_WALLPAPER=picture.png tools/glass-try.sh out.png`, not on the
    house wallpaper (a smooth gradient) and not behind a heavy blur.
  - **KWin's own windows and pictures of windows** (round 40). A window
    of KWin's (⌘Tab's strip, the tiling preview) names its pane by a
    property of its `QWindow`, `ambrosia_glass_pane` (x, y, width, height,
    radius, material), which `BlurBehind { material: "thick" }` writes.
    Mission Control draws the bar and the Dock as `WindowThumbnail`s, which
    no compositor blur gets behind: `FixtureGlass.qml` asks the effect for
    their panes (`import org.ambrosia.glass.kwin`, `Panes.panesOf(window)`)
    and blurs the wallpaper's picture itself. It is loaded with
    `Loader.setSource`, never imported: the module only exists once the
    glass effect has loaded. `MultiEffect`'s `blurMax` against the Gaussian
    it gives is a table in that file, measured by running a strip a setting
    as a Quickshell window in the VM; `autoPaddingEnabled: false` keeps the
    blur from fading at the screen's edge. KWin keeps QML it has loaded:
    an edited effect file shows after KWin starts again, not after
    `unloadEffect`.
  - **Calculator** (`calculator/`, 2026-11-27) is the pattern for a small
    app of ours: a frameless Qt Quick window that draws its corners and
    lights, `App.decorate` for KWin's shadow (`src/shadow.cpp`, lifted from
    Settings), menus by `Qt.labs.platform`, the logic in an `.mjs` module
    that QML imports and bun tests (`calculator/calc.test.ts`; QML's `.js`
    files can't `export`). Dev build on tenet: rsync `calculator/` to
    `/root/ambrosia-calculator/src`, `cmake -S src -B build -G Ninja`,
    `cmake --build build -j2` under `systemd-run --scope -p MemoryMax=3G`.
    `ui.py type` can't type `+`: use `key shift+8` for × and the pointer.
    Its Programmer view (round 102) has its own arithmetic,
    `qml/prog.mjs`: Qt's JavaScript engine has no BigInt, so a 64-bit
    number is `[high, low]` and nothing there may use one (bun would
    pass a test the window then fails). The window's `sum` is a state
    of `calc.mjs` or of `prog.mjs` by `mode`; only `setMode` changes
    the mode, starting a new sum first (an empty one is the only state
    both can show). Every sum in `prog.test.ts` was typed into a Mac's
    Calculator: `/tmp/amb-measure/mcalc.py KEY… '?'` presses its
    Programmer keys in the background and reads the display (button
    N+2 of group 1 of group 1 of window 1, row by row), so a rule in
    doubt is asked there, not guessed. The Mac's precedence is its
    own (AND binds before + and −, the shifts after): `levels`.
    **A new key goes last in a QtCore `Settings`** (round 103): at
    start it reads its properties in the order written, and at the
    first one the file doesn't have it queues a write of every
    property as it stands, the ones further down still at their
    defaults: new keys put before `mode` set a kept view back to
    Basic at the launch after. Its History (round 103) is
    `history.mjs` and a JSON string in `calculator.conf`; a sum
    chosen in the sidebar becomes a `calc.mjs` state by `restored`.
    On the Mac, answering Calculator's delete sheet through
    accessibility brought it to the front: menu items and plain
    buttons don't.
    How numbers are written (round 104) is `calc.mjs`'s `format(x,
    places)` and `display(state, look)`: a result to eight places
    unless View ▸ Decimal Places says otherwise, a Mac's rule (not
    fifteen figures, as it was), the History always to three. A
    Mac app is read fastest by `/tmp/amb-measure/axtree APP` (its
    whole accessibility tree with identifiers and frames, a second)
    and pressed by `axpress APP IDENTIFIER AXButton`; `mconv.sh` and
    `mrpn.sh` press Calculator's keys by identifier (`One`, `Add`,
    `Equals`, `AllClear` or `Clear`) and print what its texts say.
    Sums worked out there land in its History: choose every row
    (`axselall Calculator HistoryView`), press the toolbar's Delete
    and the sheet's `action-button-1`, and put its preferences back
    (`defaults read com.apple.calculator` before and after).
    Convert (round 105) is `units.mjs` (the kinds, units and
    arithmetic), `ConvertDisplay.qml` and `UnitPicker.qml`. The
    picker is the first popover of ours larger than its window: a
    QML `Window` with `flags: Qt.Popup | Qt.FramelessWindowHint`,
    `transientParent` the calculator and `x`/`y` set from the
    parent's own before `show()`: on Wayland that is an xdg popup
    placed where asked (KWin slides it back on screen), closed by
    a click outside. Its shadow is drawn inside its own margin
    (KWin gives a popup none). Currency rates are the European
    Central Bank's daily XML through Qt Network, asked for only
    while a currency is one of the two units; to try without a
    network, `AMBROSIA_RATES=/path/rates.json` (`{"at": ms,
    "rates": {"USD": 1.1}}`).
    RPN Mode (round 106) is a third arithmetic, `rpn.mjs`: the
    window's `sum` is a state of `calc.mjs`, `prog.mjs` or `rpn.mjs`
    by `mode` and `reverse`, and only `setMode` and `setReverse`
    change those (each starts a new sum of the right kind first).
    One `.mjs` may import another by `./name.mjs` (bun and Qt both
    resolve it; without the `./` bun does not).
  - **Preview** (`preview-app/`, 2026-11-27; `preview/` was taken by the
    mock desktop) follows it, with windows that resize and one process for
    all of them: `Main.qml` is a windowless root that makes a
    `PreviewWindow` per document (pictures of one launch together, each PDF
    alone), and a second launch hands its files over the bus
    (`org.ambrosia.preview`, `Open`). PDFs go through Qt's PDF library by
    its C++ classes only (`Document`, and `Pages`, an image provider that
    draws a page off the main thread): the `QtQuick.Pdf` QML module is
    built on Qt Quick's private classes and Arch's qt6-webengine, which
    carries it, isn't always the same Qt as qt6-base. PDFium selects text
    only between two points that are on letters, so `Document::select`
    moves each end of a drag onto the nearest line first. Its corner mask
    (a `MultiEffect` over the document) doesn't draw off-screen:
    `--grab` shows the toolbar and a blank body, so look in the VM.
  - **TextEdit** (`textedit/`, 2026-11-27) is Preview's shape again (a
    window per document, one process, `org.ambrosia.textedit` on the
    bus). The text is Qt Quick's `TextEdit`, one made per kind (rich or
    plain) by a `Loader`, since changing `textFormat` on a live one turns
    the document into its HTML source; nothing ever sets its `text`. The
    `Editor` (C++) holds its `textDocument` and does the rest through
    `QTextCursor`. Qt has no RTF: `qml/rtf.mjs` turns RTF into a plain
    model and back, tested on Cocoa's own files, and `Editor::setModel`
    and `model` are the only code that knows both. QML's JavaScript has no
    object spread and no `??=`: the module keeps to what it runs. Traps
    met: a format chosen with nothing selected can't be given to the
    TextEdit's own cursor, so it waits and is put on what is typed next
    from a queued call (never inside `contentsChange`), joined to the
    typing's undo step; Qt Quick paints a paragraph's own character
    format's background across the whole paragraph, so no paragraph may
    keep a highlight as its own (`Editor::settle` strips it after each
    change, `setModel` on loading); `QTextDocument::print` adds 2 cm
    inside the page's margins; `QT_FONT_DPI=72` (in `main.cpp`) makes a
    point a pixel, as on a Mac, and touches nothing of the interface,
    which is all in pixels. Files a rich document holds (round 110, an
    .rtfd) are text objects of our own kind (`src/attachments.cpp`):
    their bytes live in a store for the program's life, by what they
    are made of, so the object's format names only that and the file's
    name. The window draws them itself, over the text, where
    `Editor::attachmentsIn` says each is (`image://attachment/ID`), and
    `drawObject` draws only on paper: Qt Quick places an object that is
    the first thing on its line by the line's origin, not where the
    line's text starts, so one beginning a centered or right-aligned
    line was drawn at the left (and its selection is still colored from
    there: the overlay covers that gap). A copy with attachments in it
    can't go through Qt's own (its HTML loses them): the Editor keeps
    the fragment and marks the clipboard. An .rtfd is a folder to the
    system: Files shows `Format::isPackage` names as files and starts
    TextEdit itself (`App::openFile`), and `xdg-open` of one still
    opens the folder. A link (round 111) is an anchor format dressed by
    the Editor (`Links` in `editor.cpp`): the link color and an
    underline in the standard properties, the characters' own color and
    underline in two of ours beside them, so `model()` gives the file
    what a Mac's would hold and `recolor` can tell a link's blue from a
    document color. Qt types in the format of the character before the
    cursor, link and all: `leaveLink` (on every move of the cursor)
    chooses the characters' own format at a link's edges, through the
    same pending format a ⌘B with nothing selected uses, and `settle`
    takes the link off only what inherited it (a rich paste there keeps
    its formats). The click on a link is a MouseArea over the text that
    refuses every other press, so the TextEdit's own selecting is
    untouched. RTF scopes a field's formatting words to its group:
    `rtf.mjs`'s writer puts its character state back after one.
    AppKit's sheets can be measured without opening anyone's app: a
    small AppKit program (`~/.cache/amb-measure/linkpanel.swift`) shows
    a text view's panel in a window ordered behind everything and
    prints its views' frames. A table (round 114) is the document's own
    `QTextTable`, and Qt draws nothing of it (no border, padding or
    spacing in its format): what a Mac shows is in each cell's format
    as properties of ours (`src/tables.h`), the window draws fills under
    the selection and borders under the text from `Editor.tableCells`,
    and paper gets them from `exportPdf`'s own page loop. Traps met: a
    cell's format is also its first paragraph's character format (Qt
    keeps the two as one), so a cell is never given a format made from
    nothing nor its first paragraph one not made from the cell's; in a
    cell `QTextLayout::position()` is relative to the cell and
    `frameBoundingRect(table)` begins at the first cell's text, so
    places come from `blockBoundingRect`; Qt Quick draws a cell's text
    at the cell's top whatever its format says, so upright alignment is
    `Tables::lay` moving the lines' layout positions after every layout
    (it finds a row's top from its tallest cell, which it never moves,
    so doing it twice changes nothing); Qt gives an empty paragraph
    right before a table no line unless its format has a background
    property (ours sets an empty brush) and one right after it none
    either (the table keeps the room as its bottom margin and `lay`
    puts the paragraph there); a selection across cells is reported
    only up to the second cell's first place (`hasComplexSelection`,
    `selectedTableCells` say the rest); a table put in by
    `insertFragment` isn't among `rootFrame()->childFrames()` until the
    edit block ends; and Qt Quick's TextEdit, told to draw part of a
    text again, adds every table's blocks from the table's start and the
    first paragraph after the place to what it already drew of them
    (`updatePaintNode`), so text showed twice: `kit/tableredraw.h` marks
    everything from the first table to the paragraph after the last at
    each of the TextEdit's own selection signals, each change and each
    block moved (Notes has it too). AppKit's Table panel can be driven
    in a helper of ours (`~/.cache/amb-measure/tablepanel.swift`:
    `setClient:` and `addDefaultTable` on the panel's controller; the
    text view needs `usesRuler`). Fontconfig lists a family's weights as
    families too ("Inter Black"), which `App::families` drops; an item
    property called `left` or `right` can't be declared (Item's anchor
    lines). In Dark the QTextDocument holds colors as they show
    (lightness turned over, `Editor::shown`) and the model the true ones
    (`Editor::stored`, with a table of what came from the file so writing
    gives it back exactly); `setDark` re-colors an open document without
    touching undo's history or "Edited". Its mask doesn't draw off-screen either, so there `--grab`
    goes without it and shows the whole window. In the VM, `ui.py type`
    takes one word: `key space` between words.
    Word documents (.docx, round 115) go through the same model:
    `qml/docx.mjs` reads a document's XML parts (`App::read` hands them
    over as text under their zip paths, `src/docx.cpp` having unzipped
    them with KArchive and put the media folder's files where
    `Editor::setModel` reads attachments from) and writes them back
    (`Editor::writeDocx` zips). It has an XML reader of its own (QML's
    engine has none): names come under the usual prefixes whatever
    namespace prefix a file uses. We read more than Cocoa does (styles,
    numbering, links, pictures: `textutil -convert rtf` shows what Cocoa
    makes of a .docx, and it is little), so the oracle for words is
    `textutil -convert txt`, for looks the document's own XML, and for
    what we write the standard's schema (`xmllint --schema wml.xsd`;
    a copy sits in the docx skill's folder under `~/.claude/skills`).
    A document from a format that loses on saving is `lossy`: its first
    change asks (a Mac's alert, `askLossy`), and `format` says what an
    untitled one saves as. A list's first number is `list.start`
    (`QTextListFormat::start`), there only when it isn't 1. Traps met:
    a tool call that types a backslash-u escape into a file writes the
    character itself, and QML's engine refuses a line separator inside
    a string (bun doesn't): `~/.cache/amb-measure/escapes.py FILE` puts
    the escapes back, and tests pass under bun either way, so run it;
    `tidyTables` inside the edit block that made the tables finds none
    (Qt lists a new table among the frames only once the block ends).
    OpenDocument texts (.odt, round 116) go the same way through
    `qml/odt.mjs`; the XML reader both use is `qml/xml.mjs` (one .mjs
    importing another works in QML's engine, compiled in too: write the
    path as `"./xml.mjs"`, which bun wants). An .odt's paragraphs are
    words and elements in turn, so its content is read `mixed` (text as
    elements named "#"); a docx part never is. `src/docx.cpp` tells the
    two zips apart (`[Content_Types].xml`, or a `mimetype` entry) and
    writes an .odt's `mimetype` first, stored, with no extra field
    (`KZip::setExtraField(KZip::NoExtraField)`), which is what `file`
    and every other program look for. Oracles: `textutil -convert txt`
    for words, OASIS's RELAX NG schema for what we write
    (`~/.cache/amb-measure/odt-validate.sh DIR`, the schema fetched to
    `~/.cache/amb-measure/odf/`), and LibreOffice itself in the test VM
    when it matters (`pacman -S libreoffice-fresh`, then as mina from a
    folder mina can read: `soffice --headless --convert-to png|odt
    --outdir DIR FILE`; remove it again, it takes the office types'
    defaults). LibreOffice gives a line between two cells to one of
    them, so a cell's border is read from its neighbors too; it writes a
    font it couldn't name as a declared face without a family (not a
    font: fall through to the default). Readers put `style` and `tight`
    on paragraphs for `closeUp` (space left out between paragraphs of
    one style); they are gone from the model handed on.
    TextEdit's view (round 125): everything in the Flickable is on
    one Item (`sheet`) scaled by `win.zoom` from its top left; what
    measures in the view (reveal, SelectionShape's and Spelling's
    viewTop/viewBottom, the ruler's origin and marks, the popup's
    place) divides or multiplies by it; a popup must not be parented
    into the sheet (it would scale). `zoomTo` is where an animated
    zoom is going: rows and sizes that shouldn't flicker use it.
    **QQuickTextEdit::setReadOnly moves the cursor to the end**
    (`moveCursor(End)` in Qt's own code): put selection and scroll
    back after toggling. **`reveal` before the window has a size
    scrolled the view down** (flick.height negative): it now returns
    while there is no view. `Editor.readOnly` is off while `filling`
    (setModel builds through the guarded methods). The dark-paper
    flag is `Look.paperDark`; `Look.dark` stays the window's. zsh
    doesn't split `$g` into arguments: pass a window's geometry to
    `nvshot.sh` as literal numbers (a hung screenshot otherwise).
    TextEdit's Page Setup… and Styles… (round 141): a document's
    paper is the window's `paperSize` (points, wider than tall when
    on its side), given to the model by `whole()` and taken from a
    file in `load` (`paperOf`; an RTF that names none is US Letter,
    as Cocoa); `paper` is what pages are laid out on (`paperSize`
    over `pageScale`), and everything paged goes by `win.paper` and
    `win.pageMargin`, never `Look.pageMargin` (that is the inch they
    start from). The panel is the kit's `PageSetupPanel.qml`, a
    window like the Print panel, made by the window that asks (only
    TextEdit's build lists it; another app that wants it adds it to
    its CMakeLists beside PrintPanel.qml). A Print job may name its
    `paper`. AppKit's Page Setup can be asked of `NSPageLayout`
    `beginSheet` on a window never ordered in
    (`~/.cache/amb-measure/pagesetup.swift`); a Mac's TextEdit in
    the background has Page Setup… off, so its behavior can't be
    watched. A style (Styles…) is a model run without its words, in
    the file's colors (`Editor::styleOf`); it is put on text through
    `applyStyle`, which goes by `changeChars` (links, attachments
    and the highlight's ink stay right) and takes a ruler in the
    same edit block; a ruler kept in Prefs is `{ props, tabs, said }`
    with Qt's property numbers as keys (whole numbers and measures
    told apart in `rulerHere`/`applyRuler`: JSON makes them all
    doubles). The Styles sheet keeps its mode and favorite while the
    program runs; its Add Style sheet is a second Sheet over it
    (both count in `asking`).
    TextEdit's highlighter, Spacing… and List… (round 140): a
    highlight is `Type::Mark` on the characters (a scheme's name);
    its ink is the foreground Qt draws, put on and taken off by
    `Links::made`/`Links::own` with the run's own color kept beside
    (the same dressing a link has: call `made(own(f), link, dark)`,
    never `own` alone, on what stays in the document), and its fill
    is drawn by the window from `Editor::marks` (not a background
    brush, which is the run's own `\cb` color); no paragraph's own
    character format is marked (`settle` strips it, as it does a
    background). A paragraph's four line settings are `Para`
    properties and Qt's one line height is chosen from them in
    `setLines`; go through `linesOf`/`setLines`, never
    `setLineHeight`. A list's marker beyond Qt's eight, its prefix,
    suffix and "prepend" are `Lists` properties on the list's format
    (`dressList`); Qt's `numberPrefix` is ours to set (it holds the
    item over a prepending list too: `numberLists`, run in `settle`
    and after every list change, only once a document has such a
    list). The sheets are `Sheet.qml` cards; AppKit's own panels can
    be asked of a text view that is in no shown window
    (`~/.cache/amb-measure/panels.swift`: the nib's views filled in,
    pop-up rows and all). NSTextAlignment on this Mac counts as iOS
    does (1 is center, 2 right) when reading a nib dump.
    TextEdit's menus (round 123): what AppKit's text actions do is
    asked of an NSTextView in no window
    (`~/.cache/amb-measure/tvact.swift [--text T|--rtf F] --sel A N
    ACTION… [--out F.rtf] [--draw F.png W]`: attributes after each
    action, Cocoa's RTF, a drawing to measure with `boxes.py`), a
    document's own attributes of `docattr.swift`. The model's new
    keys are only where set (rtf.mjs's header). A page break is the
    paragraph after it (`page`), Qt's `PageBreak_AlwaysBefore`;
    `Editor::settle` takes it off a paragraph that typing split from
    one, and only where text was added: Qt reports a change of looks
    (and of the page margins, whenever Wrap to Page is switched) as
    the whole text taken out and put back. Qt Quick's text drawing
    (qquicktextnodeengine) knows only its own super- and subscript:
    no baseline offset, no outline; QTextLayout on paper knows the
    offset. **Qt.labs.platform: a Menu inside a Menu inside a Menu,
    written in place, crashes the app under the D-Bus menu bar**: it
    is completed before its parent has a handle, gets a
    QWidgetPlatformMenu, and QDBusMenuLayoutItem casts it; taking it
    out and putting it back crashes too. `MenuBar.qml`'s `nest` makes
    such a menu empty once the bar is whole, inserts it, then adds
    its rows (written as a `property list<QtObject>`); the same goes
    for any app of ours that wants a third level
    (`QT_LOGGING_RULES=qt.labs.platform.menus=true` in the journal
    shows each menu's kind). keyd's ⌘ layer takes ⌘[ and ⌘] with ⌥
    held too unless the ⌥⌘ layer names them. Dev runs log to the
    journal, not the log file. When the link to tenet is slow,
    `rshot.sh` crops and compresses a screenshot there.
    Document properties and nibs (round 122): a Mac app's nib can be
    read without opening the app or showing anything:
    `~/.cache/amb-measure/nibdump.swift APP.app NIB [--transformer NAME]
    [--bool NAME] [--tab N]` prints each window's views with their
    frames (y from the content's top: add the 32 of the title bar for
    a window's own y), fonts and control sizes, and any menu with its
    keys. TextEdit's `Edit` nib is its whole menu bar (ours still
    lacks: Outline, Styles…, Page Setup…,
    Speech, Show Spelling and Grammar, Substitutions' panel); `Preferences` gave TextEdit's Settings (the
    first tab's measured rows equal the nib's y + 32 to half a point;
    what is in the box is small controls, 11 pt); `DocumentProperties`
    the panel. A nib's hosted controls don't draw off screen
    (`cacheDisplay` gives blank boxes; the window server gives no
    picture of a window outside the screens), so colors still need a
    look at the real thing. A picture the Read tool shows is scaled
    down when large: never measure from what was looked at, only from
    the file's pixels (round 57's second tab was 13/14 of its size).
    `props.swift write|read FILE` is Cocoa's document properties in
    any format. The model's `info` is the one shape (`properties()`
    in rtf.mjs) for RTF, .docx, .odt and .html; Cocoa keeps no
    copyright in a .docx and neither that nor a company in an .odt
    (ours keeps both in the .odt as user-defined properties), reads
    no title from a page (ours does), splits keywords at ", ".
    `kit/recents.h` is File ▸ Open Recent for any app of ours.
    Web pages in TextEdit (round 121): `qml/html.mjs` reads and
    writes HTML through the same model. Reading follows Cocoa's
    (`textutil -convert rtf PAGE.html` is the oracle; `rd.mjs`-style
    dumps of both models side by side): px = points, pt × 4/3,
    medium = 12, monospace 13, a heading's space after from its exact
    size (floored to 1/20), margin-bottom → `after`, an author's
    margin-top → `before` (Cocoa drops it), `<br>` a line separator,
    no-break spaces among spaces → kept spaces. Writing follows
    Cocoa's HTML writer (`~/.cache/amb-measure/htmlout.swift IN OUT
    [--xhtml] [--transitional] [--inline|--nocss] [--preserve]` is the
    oracle, headless): paragraph and list-item looks share one
    numbering (`p.p1`, `li.li1` for the same CSS), a last empty
    paragraph isn't written and reading adds one, as Cocoa does both.
    Its samples and Cocoa's outputs are `samples/html`. A string
    escape like `\u2028` typed into a file through the Write tool came
    out as the character itself: write such files with escapes
    checked (`grep -c $'\u2028'`). TextEdit does not claim text/html
    in its desktop file: Open With finds it through text/plain, and a
    browser stays the default.
    Quick Look's whole documents (round 119): `Previews::Flow` reads
    a document of words whole through the same readers (`wordText`,
    `odfText`, `richText` with `whole`: no stop at a page's end) and
    lays it out once, a point a pixel, keeping each block's top; a
    strip of it is drawn by `drawBlock` over the blocks that reach
    into it, scaled by the painter, so text wraps the same at any
    scale. QML's `DocumentFlow` reads on the thread pool and names
    the flow for `image://flow/ID/N`; `QuickLook.qml` lists the
    strips (512 points each; a `ListView` keeps only those in view).
    Strips are see-through: the panel's page shows under them (white
    for a Word document). The geometry is a Mac's panel as measured:
    a text view for rich text and OpenDocument (`vieww` + 16 across,
    806 where none; 33 of it are no words: a scroller's 17, 3 and 5
    on each side), a sheet for Word (the page + 25 across, words
    inside its margins). Measure a Mac's panel without Finder:
    `~/.cache/amb-measure/qlpanel.swift FILE [dark|light] --shot
    OUT.png` (the real `QLPreviewPanel`, ordered behind everything;
    its text view's total height is an estimate until scrolled, don't
    compare totals). `flow-run.sh [DIR] [INK]` runs the bench over
    `thumbs/DIR` and fetches the first strips. A Word list's markers
    (round 120) are made in the reader's `finish` from `wordLists`;
    `Block.marker` stands at `markerLeft`, the words at `left`, and a
    marked paragraph's `first` is never negative.
    Files' pages of documents (round 118): every reader in
    `files/src/previews.cpp` (Word, OpenDocument, RTF) fills the same
    `Block`s (a paragraph, a picture or a `Grid`) and `drawBlocks`
    draws them; a new format is a reader, not a drawer. RTF there is
    `Rtf`, a port of `rtf.mjs`'s reading rules: change the two
    together. Its page is a Mac's thumbnail as measured, not the
    paper's margins: `vieww` (780 points where none) + 10 across the
    page, 50/1024 around. A picture in a line is a letter nobody sees
    with letter spacing as wide as the picture (QTextLayout gives an
    object no room without a document). Compare with a Mac's without
    Finder: `~/.cache/amb-measure/qlt.swift` (QLThumbnailGenerator;
    kind 2 is the page; `qlmanage -t` is not what Finder shows) and
    `ink.py IMG` for where the ink is. Pictures read back into a
    session are dear: compare by numbers, look at small JPEGs.
    A cell's four sides (round 117): the model's `cell.edges` (top,
    left, bottom, right, each `{ w, color }`) is there only where they
    aren't alike, and `border` is then the widest, which the padding
    and the widths go by; in the document it is the `Tables::Edges`
    property, a text (a list would not compare or hash as a format's
    property must). `xml.mjs`'s `sided` and `sideOf` are the one place
    readers and writers turn sides into the model's keys. The window
    draws such a cell's lines as rectangles (`tables.lines`), a border
    all round as before; nothing drawn is thinner than a screen pixel,
    because a Rectangle with a border under half a pixel and a
    transparent fill draws a hole through the window (seen with
    LibreOffice's 0.002 cm lines). An .odt TextEdit wrote says each
    cell's own sides (`meta:generator`), so they come back as they
    were; anyone else's are read from neighbors too. Files' picture of
    an .odt with no saved thumbnail is `opendocument()` in
    `files/src/previews.cpp`; look at what it draws without a window:
    `~/.cache/amb-measure/thumbs-run.sh` (the dev build's
    `--bench-thumbs DIR` with `AMBROSIA_THUMBS_OUT=DIR`, files in
    `DIR/Kinds`) and `sheet.sh OUT H IMG…` to set pictures side by
    side with ffmpeg. Quick Look shows an office document's page
    (`ItemInfo::preview` "page"): a Quick Look window whose size changes
    in the moment it first appears keeps the old size (the compositor's
    answer to the first size comes after), so the panel waits for the
    page before it shows (`waiting` counts an Image not asked yet,
    status Null, too); and `page` is an item's id in that file, which a
    property of that name would lose to.
  - **Activity Monitor** (`activity-monitor/`, 2026-11-27) is one window
    and an inspector per process, one process (`org.ambrosia.activitymonitor`
    on the bus). The `Sampler` (C++) only reads the kernel and counts;
    `qml/monitor.mjs` says what a view lists, in what order and words, and
    is what bun tests. Traps met: a `QVariantList` property read in QML is
    the C++ list seen through a window, each element converted afresh at
    every reading, so a value written to an element is gone at once and
    `slice()`/`sort()` crawl: `MonitorWindow.absorb` copies it into a
    JavaScript array first; an item property can't be called `top` (Item's
    anchor line: the graph's is `most`); a window whose `height` is bound
    loses the binding when the compositor hands it a size, so the
    inspector sets its height by hand (lowering the minimum and raising
    the maximum first); a Flickable takes the mouse's drags unless
    `acceptedButtons: Qt.NoButton`. The table is not a ListView: a
    screenful of row items each showing `rows[at]` for the place it stands
    at, so a new reading rewrites words and nothing moves or jumps.
    `/proc/PID/fd` and `io` are the user's own processes' only (and not
    even those the kernel marks undumpable: `systemd --user` shows no
    file), so other users' rows leave those cells empty; per-process
    network bytes come from the kernel's TCP socket diagnostics (netlink,
    no root needed) matched to sockets by inode, so UDP isn't counted.
    Its corner mask is switched off off-screen (`App.offscreen`), so
    `--grab` shows the whole window with square corners; `--tab NAME` and
    `--inspect PID` choose what a grab shows. In the VM, `ui.py`'s Return
    is `key return` (`ret` is `vm-try.sh key`'s word).
  - **Font Book** (`fontbook/`, 2026-11-28) is one window and a preview
    per font file that isn't installed, one process (`org.ambrosia.fontbook`
    on the bus; a second launch hands its files over). The `Library` (C++)
    lists the fonts with a fontconfig configuration of its own, read anew
    at each refresh (`FcInitLoadConfigAndFonts`): the one Qt draws by is
    never swapped, and a font added a moment ago is in ours. Qt reads the
    system's fonts once, as the app starts, so a file just installed (or
    one only being looked at) is told to it by hand
    (`QFontDatabase::addApplicationFont`) or its samples would draw in the
    fallback font. A variable font is listed by fontconfig once as itself
    and once per style it names: the named ones are its styles, itself
    only where it names none; the low half of fontconfig's index is the
    face in the file (what FreeType wants), the high half the named style.
    A typeface's samples are drawn with `font.family` and
    `font.styleName`. Fixed-size (bitmap) fonts are left out. A font's own
    words (copyright, version, glyph count) are read with FreeType only
    when the info pane asks. `qml/fontbook.mjs` says what a place lists,
    which letters stand for a typeface (by the script its name or its
    characters say it is for), the info pane's rows and the collections,
    and is what bun tests. Collections are names kept in the app's own
    settings (`~/.config/ambrosia/ambrosia-fontbook.conf`), nothing
    fontconfig knows of. Installing copies into `~/.local/share/fonts`;
    removing moves the user's files of the family to the Trash
    (`QFile::moveToTrash`), and a watcher on the folder lists what other
    hands put there. Traps met: a menu of the platform's can't reach above
    its window's top on Wayland (a window doesn't know where it is), so a
    pop-up opened with its current row over the button comes up scrolled
    when that row is far down: long lists drop under the button
    (`kit/PrefPopup.qml`'s `below`, the toolbar's styles); Qt writes its
    messages to the journal, not stderr, when run over ssh
    (`QT_FORCE_STDERR_LOGGING=1` shows why a grab left with 1); a GridView's
    header that changes height leaves the view scrolled past it unless
    `contentY` is put back to `originY`; a GridView as wide as its cells
    (not its pane) needs its scroll bar parented to the pane. Its corner
    mask is off off-screen, so `--grab` shows square corners; `--view`,
    `--family NAME`, `--info` and a font file choose what a grab shows.
  - **Disk Utility** (`disk-utility/`, 2026-11-28) is one window, an Info
    window per disk or volume asked about, one process
    (`org.ambrosia.diskutility` on the bus; a second launch hands over the
    disk images it was given). `Disks` (C++) reads UDisks2 on the system
    bus (`GetManagedObjects`, again 200 ms after anything there changes,
    and every five seconds for the room on each volume, which `statvfs`
    tells, not UDisks2) into plain maps and does every deed through
    UDisks2's own methods (Mount, Unmount, Lock and Unlock, Check and
    Repair, Format, CreatePartitionAndFormat, SetLabel, LoopSetup,
    Loop.Delete, PowerOff, Eject), so each asks for a password by polkit exactly when
    UDisks2's rules say so and nothing of ours runs as root.
    `qml/disks.mjs` makes of the maps the disks, their volumes, the
    sidebar, a page's words, what each button may do and the Info rows,
    and is what bun tests. A volume is a block holding a file system or an
    encrypted one (its `fs` is the opened inside, when there is one); the
    EFI partition (UDisks2's `HintIgnore`), swap and an extended
    partition's shell are parts of the disk's bar and child count but not
    rows. A disk with no partition map is one volume under the key
    `PATH#whole`. Nothing unmounts, checks or erases what is mounted
    outside `/run/media`, `/media` and `/mnt` (`systemMount`), nor a
    device that shows no mount point but is in use all the same: one the
    kernel lists holders for (`/sys/class/block/X/holders`: LVM, RAID, an
    encrypted volume with something standing on its inside), a ZFS pool's
    member, another device of a mounted Btrfs (same UUID). Which file
    systems Erase offers and First Aid checks is asked of UDisks2
    (`CanFormat`, `CanCheck`: the tools installed). A disk image opened
    is a loop device; its volumes are mounted as UDisks2 comes to know
    them (`mountNew`, a few seconds), as is an unlocked volume's inside.
    Opening an image asks for an administrator's password: UDisks2's
    `loop-setup` is `auth_admin_keep` since 2025, and we ship no rule
    against it. A rename is Unmount, `SetLabel`, Mount again (so the
    mount point follows the name); its field is one item over the
    sidebar's list, not in a row, because the rows are built again at
    every read of the disks. A new blank image (`Disks::newImage`) is a
    file of the size asked whose blocks are taken as written, a loop
    device over it, then what Erase does (`Disks::make`, shared); the
    device and the file go again when any step fails or its prompt is
    dismissed. Its sheet is a Mac's small Save sheet (`Sheets.qml`, mode
    `image`); another folder comes from Files' panel (`App::chooseFolder`).
    The toolbar has no Volume, Partition or Restore: nothing
    is behind them. `--show sda1`, `--all` and
    `--sheet erase|firstaid|info|image|rename` choose what a grab shows. In the VM a test disk is a file: `truncate
    -s 300M x.img`, then `ambrosia-disk-utility x.img`.
  - **Preview's Markup** (round 100): marks are plain objects kept by
    the picture view (`ImageView.marksBy`, by the picture's place in the
    window), drawn over the picture by `MarkupLayer.qml` from
    `markup.mjs`'s SVG paths, and only drawn into the picture
    (`ImageView.burn` → `App::draw`) when something must read it whole:
    Save, Copy, Export, Print, a turn, a crop, a flip, a new size. A
    burn is an Undo step of its own that gives the marks back as marks.
    `App::draw` and `markup.mjs` draw the same shapes twice (QPainter
    and Shape): change the one, change the other (the arrow's head and
    the sketch's midpoint curve above all). A mark's weight and its
    words' size are the picture's pixels; the bar's are the screen's,
    multiplied by `unit` (a screen pixel in the picture's at the zoom
    it was made at). In QML an id named `layer` or `palette` is never
    reached from inside an Item or a Popup: they have properties of
    those names (`sheet`, `swatches` here). Annotate's rows have no
    keys: Meta+Ctrl+R is Spectacle's Record Window and Meta+Ctrl+A
    KWin's Activate Window Demanding Attention, and the ⌃⌘ layer of
    keyd passes only the combinations it names
    (`packaging/keyd/command-control`). Not done: marks on a PDF.
  - **Notes** (`notes/`, 2026-11-28) is one window and one process
    (`org.ambrosia.notes` on the bus; a second launch brings the first
    forward; `--store DIR` runs one apart on a directory of its own, for
    tests). A note is a Markdown file, a line a paragraph, under a few
    lines of dates (`created`, `modified`, `pinned`, and for a deleted one
    `deleted` and `folder`); a folder is a directory of
    `~/.local/share/ambrosia/notes`, `Notes` always there, `.deleted`
    Recently Deleted. `qml/notes.mjs` reads and writes the format and
    decides what is listed (bun tests); the C++ `Store` only moves files.
    The TextEdit's document holds no list of Qt's: a paragraph's kind,
    level, check and quote are properties of its block format
    (`src/editor.cpp`), its inset is the block's left margin, and the
    bullets, numbers, rings and quote bars are QML items placed by
    `positionToRectangle` (`NotePane.qml`), so Qt Quick's own markers
    never draw. After every change `Editor::settle` dresses the touched
    paragraphs as their kinds, as one undo step with the change: whatever
    comes in (a paste, a join of two paragraphs) ends up a note's text.
    Bold by choice is a property of the character format of its own
    (a heading's weight is its kind's). The clipboard carries paragraphs
    as JSON beside the text; from another app only text is taken. The
    list is a Flickable drawing the rows in sight (a ListView with a JS
    array for its model lost its place at every change). The Format
    menu's card is a layer with a shadow: it doesn't draw off-screen
    (`--show format` is for the VM). The `Store` watches its directories
    (a file made, renamed or removed: how programs save) and says
    `changed`; `NotesWindow.sync` then compares every file's time with
    the one each row was read or written at and reads only what differs,
    leaving the note being typed in alone until it is saved; it runs too
    when the window comes forward, which is when a file changed in place
    is seen. Monostyled paragraphs go between fences, but one with bold
    or another mark is a `<code>…</code>` line of its own. The Find bar
    (`FindBar.qml`, in `NotePane`) is TextEdit's in Notes' colors. A
    note is dragged from its row by the row's MouseArea (the list never
    moves under a held pointer); the window holds what is dragged and
    asks the sidebar which folder is under it. Links and pictures
    (round 99): a link is the character format's anchor, drawn in
    `linkColor` and underlined by `Editor::dress`; "underlined by
    choice" is therefore a property of its own, as bold is. A picture is
    one U+FFFC whose format has the object type `PictureObject` and the
    file's name: a text object of our own, registered on the document's
    layout in `setDocument`, because Qt's image format can only be as
    wide as the page (not an inset paragraph) and is drawn at the
    screen's dots only with its size written into the document, which a
    resize would then have to rewrite (an Undo step each time). Every
    walk over fragments skips `isPicture` ones; text typed after one
    inherits the leftover property and `tidy` dresses it. Pictures live
    in one directory for the whole store, `.attachments`, named by
    their SHA-1: a note is moved, copied or deleted without touching
    them, and `Store::prune` clears the unused at launch (older than a
    day, for Undo's sake). `settle`'s two typing rules (an address left
    becomes a link; typing after a link's end is plain) run only after
    `keyed()`, so Undo and Redo bring text back as it was. Don't name a
    QML property `onSomething`: it reads as a signal handler and is
    never set (`context.linked`). `Qt.openUrlExternally` on a file asks
    the portal, which raises "Choose Application" each time: pictures
    open by `App.openFile` (xdg-open). What the Editor inserts moves
    the TextEdit's insertion point without a signal: `NotesWindow.paste`
    and `addPictures` call `pane.reveal(true)` themselves, and a note
    just shown stays at its top (`NotePane.fresh`) until a key or a
    click. Not done: other kinds of attachment.
    **Tables** (round 108): a table is a `QTextTable` of the note's
    document, as wide as the note with columns alike
    (`Editor::tableShape`), every cell one paragraph of body text; in
    notes.mjs a cell is a paragraph with `table` (1, 2, … in the note),
    `row`, `column`, and the file holds Markdown's table (first row over
    the rule; a bar in a cell behind a backslash). Qt draws nothing of
    it: `Editor.tables` gives each cell's first and last place and
    `NotePane.gridOf` asks the TextEdit where those are
    (`positionToRectangle`), as the marks are placed; `Editor.cells` is
    the cell the cursor is in or the rectangle of cells selected
    (`chosen()`: a `QTextCursor` from the selection's ends says
    `selectedTableCells`). Among cells the TextEdit's own selection runs
    from the first to the last in reading order, so while `cells.range`
    its `selectionColor` and `selectedTextColor` are transparent (Qt
    draws selected text a second time over the first: with the
    highlight hidden it looked bold) and the pane draws the rectangle.
    Qt keeps a paragraph before a table and one after it, always; a
    table taken out joins the two, so `removeTable` parts them again.
    Every deed on a table answers `{ start, end }` and `NotePane.go`
    moves the TextEdit's selection there; after anything the Editor puts
    in by its own cursor the caret is drawn stale until
    `NotePane.redraw` nudges it. Not done: a column's width, moving rows
    and columns by their handles, a paste of cells over cells.
    **A note in a window of its own** (round 101, `NoteWindow.qml`):
    the main window (`NotesWindow`) stays the one keeper of `rows` and
    the one writer to the Store, shown or closed; a note window has its
    own Editor and a copy of the note (`open`), saves through
    `main.keepFrom`, and is told by `main.echo`/`rekey`/`gone` when its
    note was written, moved or deleted elsewhere. Only one window is
    typed in at a time and each flushes when it stops being active, so
    the other is never dirty when it is told to read again; anything
    new in `NotesWindow` that writes a note or changes its key must
    flush the note's window first (`windowOf(key)?.flush()`) and echo
    or rekey after. What both windows do to the note in the pane lives
    once in `Editing.qml` (each window forwards `format`, `find`,
    `addLink` … to its `deeds`), the keys once in `Shortcuts.qml`, and
    `MenuBar.qml` serves either (`notes` is whichever window): a new
    menu row must work on both, so a deed of the main window's needs a
    forwarder in `NoteWindow`. `App.picturesChosen` names the window
    that asked. Notes ends when its last window closes
    (`NotesWindow.closed`, `Main.qml`).
  - **Reminders** (`reminders/`, round 130, 2026-12-10) is one window
    and one process (`org.ambrosia.reminders` on the bus; `--store DIR`
    runs one apart, for tests; never run a test one in a real home
    without it). A list is `~/.local/share/ambrosia/reminders/NAME.ics`,
    an iCalendar file of VTODOs: `qml/ical.mjs` is the format
    (components, properties in order, folding, escapes; Calendar can
    read VEVENTs through it later), `qml/reminders.mjs` the model
    (`parseList`/`writeList` keep what they don't know; `sections` says
    what a view lists and under which headings; a day is "2026-12-10"
    and a time "09:30", this computer's: DUE is written as a day or a
    floating time, one read in UTC is turned to here, one in a named
    zone is taken as said and written back untouched while unchanged).
    The file's order is the list's order. The lists are changed in
    place: `RemindersWindow.revision` goes up with every change, and
    anything that shows a reminder's or a list's own values must read
    it (a binding on the same object never runs again: the card's date
    stepped from a stale value until it did). Every change goes
    through `change(ids, deed)`, which keeps what those lists' files
    said for Undo and writes them; `amend` is the same with nothing
    kept (naming a reminder just made is one change with making it:
    the entry's `fresh`). The title being typed is one field over the
    rows (`ListPane.qml` editor), not in them: the rows are made again
    with every change. A field keeps what was typed when the keys go
    elsewhere in the window, not when the whole window loses them (a
    menu took them): `!activeFocus && window.active`. A reminder left
    with no title goes. Ticked, one stays 1.6 s (`keep`). The Mac's
    sizes are in `Look.qml`; its colors are not measured (the Mac's
    window stood under a sheet): to be read again once Justin has
    pressed Continue in his Reminders. **The watch** (round 131,
    `src/watch.cpp`) is the same program with `--watch`: no window, a
    QCoreApplication and a plain QJSEngine that imports
    `:/qt/qml/Reminders/qml/watch.mjs` (the model, from the binary's
    resources), started by `ambrosia-reminders-watch.service`. It tells
    of what fell due in (last, now] by org.freedesktop.Notifications
    (timeout 0: the banner stays; actions `complete`, `later`,
    `default`), keeps `last` in
    `~/.local/state/ambrosia/reminders-watch.conf`, and reads
    `todayNotify`/`todayAt` straight from the Prefs file
    (`~/.config/ambrosia/reminders.conf`, INI, group `reminders`). To
    try it: a list file with a DUE two minutes on, then
    `ambrosia-reminders --watch` in the session. **Since round 139**:
    several are chosen (`picked`, the keys; `chosen` stays the one the
    keys and the card go from, and setting it alone leaves it alone
    chosen; `targets` is `picked` in the order shown; what the menus
    do, they do to `targets` in one `change`). A **subtask** names its
    parent (`parent`, RELATED-TO; one level: what a file nests deeper
    shows under the topmost, and `place` puts under a subtask's
    parent); `sections` nests only in a list and in All (`window.tree`),
    elsewhere each stands by itself; `folded` (keys, kept in the
    window's settings) puts a parent's away. The list's order is the
    file's: `Logic.place(lists, keys, { list, parent, before })` is
    every move (a drop, Indent, another list), `arrange` first puts a
    file in the order shown. **Tags** are CATEGORIES (`tags`, no #,
    told apart whatever their capitals); a view is `tag:NAME` or
    `tags`. The drag is all in `ListPane` (`startDrag` … `endDrag`):
    the rows are made again by the drop, so nothing runs in the pressed
    row after it; no drag starts while a title is typed (ending that
    makes the rows again and the press is lost), and the files aren't
    read while one is on (`window.dragging`). Since round 134 a
    reminder **repeats** (`repeat`: none, daily, weekdays, weekends,
    weekly, biweekly, monthly, quarterly, halfyearly, yearly, or
    custom for an RRULE that is more; `rule` keeps the RRULE as it
    came; only with a due date): `Logic.complete(list, reminder,
    now)` (the window's tick and the banner's Complete) leaves a done
    copy and moves the due date to `dueAgain` (the first time round
    not yet passed). **The Dock's badge**: the watch says Today's
    count at each look and at midnight as
    `com.canonical.Unity.LauncherEntry.Update("application://org.ambrosia.reminders.desktop",
    { count, count-visible })`; the shell's `Badges.qml` hears every
    app's such signals through `busctl --user monitor --json=short`
    (count and progress by app id; dropped when the sender leaves
    the bus) and `Dock.qml` draws them (`DockItem.badge`,
    `progress`). A shell hears only while it listens: the watch says
    its count again shortly after it starts and when the
    notifications' name (the shell's) comes onto the bus
    (`badgeAgain`). To try another app's: a program that stays on the
    bus while it says it (`/var/tmp/badge.py` pattern: Gio
    `emit_signal`, then sleep). Not done: drag to order, subtasks,
    tags, hourly or custom repeats made here.
  - **Calendar** (`calendar/`, round 132, 2026-12-10) is one window
    over `~/.local/share/ambrosia/calendars/`, one iCalendar file of
    VEVENTs for each calendar (`Store`, as Reminders'; `--store DIR`
    for tests, `--view` and `--day` open it somewhere). The model is
    `qml/calendar.mjs` over **`kit/ical.mjs`** (the iCalendar reader
    and writer, moved from Reminders) and **`kit/days.mjs`** (day
    arithmetic, UIDs, file names; `reminders.mjs` re-exports from it).
    Both apps put the kit's modules in their resources at
    `:/qt/qml/kit` (`qt_add_resources` in each CMakeLists), which is
    where "../../kit/…" from `qml/X.mjs` lands, so bun and Qt read the
    same import. An event: `{ uid, title, location, notes, allDay,
    start, end, repeat, rule, excluded, added, recurrence, kept }`:
    whole days end on their last day (a file names the day after);
    `kept` holds the DTSTART/DTEND lines as they came, written back
    while the times are unchanged (TZID and all); `rule` the RRULE as
    it came, `repeat` what is followed of it (`odd`: more than that).
    A key is `calendar/uid/copy/day`: `copy` is the day a
    RECURRENCE-ID copy stands for (empty for the event itself), `day`
    the time round shown; `locate` reads it from both ends (a UID may
    hold a slash). A change goes through `CalendarWindow.alter(key,
    deed, which)`: one that repeats is first detached (`"one"`) or
    split (`"future"`), after the alert unless `which` says; the key
    then changes, and `chosen`/`card` follow. As in Reminders,
    calendars are changed in place: bindings read `revision`. The
    views take `window.events` (`Logic.shown` over the view's span)
    and lay them out with `weekLayout` (Month's weeks, the all-day
    row) and `dayBlocks`; each has `rectOf(key)` for the card to
    stand beside. Qt logs to the journal, not stderr, when started
    from the session (`journalctl -o cat | grep qrc`). The sizes and
    Dark's grounds are a Mac's (`Look.qml`,
    `~/.cache/amb-measure/cal/NOTES.md`); events' looks and the card
    are ours. Since round 133 an event has an **alert**: minutes
    from its start (`event.alert`; whole days count from the first
    day's midnight, so a Mac's "On day of event (9 AM)" is 540), read
    from the first VALARM that tells (`alarmOffset`: a duration,
    RELATED=END, or a moment for an event that doesn't repeat; a
    Mac's ACTION:NONE is no alert) and kept beside it (`event.alarm`)
    to be written back unchanged; more alarms stay in `parts` and are
    told of too. **The watch** (`src/watch.cpp`, `qml/watch.mjs`,
    `ambrosia-calendar --watch`, `ambrosia-calendar-watch.service`
    from login) is Reminders' over again: `alertsDue`/`nextAlert`,
    `last` in `~/.local/state/ambrosia/calendar-watch.conf`, plus
    `snoozed` there (a JSON list; Snooze is 15 minutes); a click runs
    `ambrosia-calendar --day D`, which a running Calendar takes over
    D-Bus (`Go`). The body is escaped and its line break `<br/>`
    (the shell reads bodies as markup). Defaults for new events:
    `Prefs.alert`/`dayAlert` (strings; "" none), the Settings' Alerts
    tab. **Cut, copy, paste**: `CalendarWindow.clip` (one time round,
    `Logic.lifted`), put down by `Logic.dropped` on `picked` (the day
    last clicked where nothing is). By Year `Logic.busyDays` shades
    days (`Look.busy`). **The Dock's tile says today's date**:
    `design/icons.ts` draws the digits as strokes and
    `calendarDay(n)`; the theme holds `org.ambrosia.calendar-1` to
    `-31`; `Apps.iconName` (shell) picks today's for the Dock, Search,
    Force Quit and banners (a theme without them falls back to the
    plain name by itself). **Round 138. Time zones**: the engine the
    model runs in knows this computer's zone and no other, so
    `kit/ical.mjs` takes them from outside (`useZones({ here,
    offset(name, ms) })`: the window gives `App.zoneOffset`, the
    watch a `Zones` object, both `kit/zones.h` over QTimeZone, Windows
    names too; bun's tests an Intl hook). `pointOf(value, line)` turns
    a TZID's time to here; the lines are written back as they came
    while the times stand (`kept`, with `kept.zone`); what is made
    here is written `TZID=<here>` (no VTIMEZONE), UNTIL in UTC. A
    repeating event from another zone keeps its hour there:
    `turned(each, day)` in `spanOn` (keys stay by the nominal day). A
    rule's UTC UNTIL is fitted to the event's start (`readRule(value,
    start)`). **Reminders among the events**: `App.reminderFiles()`
    reads Reminders' directory (watched: `remindersChanged`;
    `--reminders DIR`, and none with `--store` alone);
    `Logic.withReminders` adds them to `win.events` as items with
    `reminder`, `done`, `list` and keys `@reminders/list/uid`
    (`find(key)` is null for them, so nothing of an event's happens
    to one: `oneEvent` gates the menus); `tickReminder` writes the
    list's file through `reminderTicked` (reminders.mjs's `complete`);
    the calendar list's row hides them by `Prefs.hidden` holding
    `@reminders`. `Tick.qml` is the circle. **A year's day**:
    `listDay`/`DayCard.qml` (a click on a row goes through
    `win.showListed`: the row is gone once the view changes).
    `weekNumber`, `occurrenceBeside`, `exportText`; Export's panel is
    `App.exportTo` (QFileDialog). Not done: CalDAV, time zone support
    as a Mac's switch, more than one alert set from the card, the
    event clipboard shared with other programs, reminders made or
    moved from Calendar.
  - **Photos** (`photos/`, round 135, 2026-12-11) shows the pictures
    under one folder (`~/Pictures`; `Prefs.library` in
    `~/.config/ambrosia/photos.conf` names another, read by
    `src/main.cpp` at launch and set live by `Library.setRoot`;
    `--library DIR` for a test keeps everything in `DIR/.photos`).
    Nothing is copied: a picture is its file. **`Library`**
    (`src/library.cpp`, a QML singleton made in main) walks the
    folder on the global thread pool (`rescan`: a walk number in a
    shared atomic, so an overtaken walk says nothing; results come
    back by `QMetaObject::invokeMethod(qApp, …)` every 400 ms while
    new files are read, then once at the end), reads each new or
    changed file once (`QImageReader` size and turn, `Shot::taken`
    for a JPEG's date; else the file's time) and keeps that in
    `~/.cache/ambrosia/photos/index.json` (shown at once at the next
    start); it watches every folder and rescans 700 ms after a
    change, and when the window comes to the front. Kept about
    pictures, by path, in `~/.local/share/ambrosia/photos/library.json`:
    favorites, hidden, titles, albums (lists of paths). **`Shelf`**
    (a QML element, a list model) is what one view shows: `source`
    ("library", "favorites", "recents", "screenshots", "hidden",
    "album:ID", "folder:PATH": a folder holds what is inside its
    folders too) and `query`; the Library tells every shelf of a
    change (`refill`: a model reset only when the rows differ;
    `retell` for a favorite). The grid keeps its place over a reset
    by the path it was at (`PhotoGrid` `heldPath`), or stays at its
    end. **Thumbnails**: `image://photo/SIZE/TIME/PATH64`
    (`src/thumbs.cpp`, an async provider on its own pool, the newest
    asking served first): SIZE 256/512/1024 is the shorter side, made
    once into `…/photos/thumbs/SIZE/sha1(path)-TIME.jpg`; 0 is the
    picture itself within the size asked (the viewer lays it over the
    1024 one when read). TIME is the file's time, so a changed file
    is another URL (Qt's own cache never shows a stale one).
    **Rotate**: `Shot::turn` changes a JPEG's orientation note in
    place; without one, `jpegtran -perfect`, else read and written
    again; the file's time is then set a second on from what it was,
    so an undated picture keeps its place. The choice is
    `PhotosWindow.picked` (an object by path, changed in place:
    bindings read `pickRevision`); deeds go to `targets()` (the open
    picture, else the chosen). Close closes the Info panel when it is
    in front (`closeFront`: the panel carries the window's menus).
    The tile is `iris` in `design/icons.ts`. **A grid's rows are
    measured from its `originY`** (`PhotoGrid.scrolled`, `scrollTo`):
    a GridView's contentY starts wherever it last laid its cells out,
    which is not the first line after a zoom; taken for the same, a
    click chose another picture (round 135's mistake, put right in
    136). Round 136: **a press in the grid** chooses at once, except
    on a picture chosen among others (`narrow`: only when let go, so
    the others can be dragged with it); moved from a picture it is a
    drag (`PhotosWindow.startDrag`: `Carried.qml`, behind everything
    in the window, is drawn to a picture by `grabToImage` once its
    top leaf is read, then `Drag.active` on `dragItem`, an Automatic
    drag of `text/uri-list` offered as `Qt.CopyAction` only; the
    press let go first is no drag: `dragWanted`); moved from the
    ground it is a rectangle (`photos.mjs` `banded` gives runs of
    rows, `bandChoice` the choice: only, add with ⇧, toggle with ⌘).
    While its own pictures are dragged (`dragging`) the window's
    import DropArea is off and the albums' rows take the drop
    (`dropOnAlbum`). **Whatever takes a drag must go by what it
    offers**: Files' `dropOn(urls, dir, offered)` copies what offers
    no move and its panes accept with the action offered; the Dock's
    Trash refuses it; the desktop asks `proposedAction`. **The
    slideshow** (`Slideshow.qml`) is a window of its own, full
    screen: two Image leaves, the hidden one reading the next slide
    (`prepare`), coming on when its turn has come and it is read
    (`arrive`; one that can't be read is passed over), `cross` the
    dissolve, each leaf its own drift; it ends when it is no longer
    the active window. `App.stayAwake` holds an
    org.freedesktop.ScreenSaver inhibition (KWin's; PowerDevil lists
    it). **Stale thumbnails**: `Library::sweep` after a walk that
    found changes and once a session removes every kept thumbnail
    whose name (`Thumbs::nameOf`: sha1 of the path, the file's time)
    is no present picture's. A dev build's QML errors are in the
    journal, not its log. **Films** (round 137): a film is a `Photo`
    with `duration` > 0 (ms; the eighth value of an index row).
    `src/video.cpp` runs `ffprobe` (size as shown, length, date) and
    `ffmpeg` (a still, scaled by its own filter, read from its
    output as a BMP) as programs: FFmpeg is not linked, and without
    the programs `kinds()` holds no films. A film's thumbnail and its
    `image://photo/0/…` are that still; `Viewer.qml` plays it with Qt
    Multimedia (`MediaPlayer`, `VideoOutput` and `AudioOutput` in a
    Loader that lives only while a film is open) over the still. The
    bar hides while it plays and the pointer rests: a HoverHandler's
    `onPointChanged` fires with every frame while something
    animates, so movement is judged by the position itself. Rows and
    questions name what is chosen through `PhotosWindow.named`
    (Photo, Video, Item). A grid that rested at its end stays there
    over a new layout (`PhotoGrid.restedAtEnd`). Not done: editing,
    Share, an order within an album, trimming a film.
  - **Terminal is Konsole, dressed** (round 52, `session/konsole/`,
    `session/xdg/konsolerc`). Its menus and toolbars come from two XML
    files built into its library (zstd frames in
    `libkonsoleprivate.so`; `konsoleui.rc` and `sessionui.rc`); ours in
    `/usr/share/kxmlgui5/konsole` win by a higher `version` number, and
    must be re-taken from Konsole's when it gains actions. KDE's reader
    takes the first word "version" after the doctype for the attribute: a
    comment holding that word makes it pass the file over silently. A
    menu named `file` gets KDE's own title whatever `<text>` says unless it
    says `noMerge="1"`, and a menu KDE's standard list doesn't know is put
    after View: ours is `file` with `noMerge`, titled Shell. Which toolbars show is remembered per user in
    `~/.local/state/konsolestaterc` (`[MainWindow] State`), which has no
    system-wide default: `startambrosia` drops it once. The light and
    dark profiles are `[LightDarkTheme]` in konsolerc, named by the
    profiles' display names, not their files. A stand-in's Mac name
    (round 54) is a line in `session/mac-names` (desktop id, name):
    `startambrosia` copies the app's own desktop entry at each login with
    only `Name` changed into `~/.cache/ambrosia/xdg/applications`, first
    in the session's `XDG_DATA_DIRS`, so it follows the app's entry and
    goes when the app does; unchanged copies are left alone (no ksycoca
    rebuild). Since round 108 the copy also drops a launch key with
    Ctrl+Alt in it (Konsole's Ctrl+Alt+T, which is ⌥⌘T on the session's
    keyboard and Notes' Table), and a second copy goes to
    `…/xdg/kglobalaccel`: kglobalaccel (inside KWin) reads an app's keys
    from `/usr/share/kglobalaccel/<id>.desktop` as well as from the
    applications' entry, the first of a name in `XDG_DATA_DIRS` winning,
    and its own `kglobalshortcutsrc` is read without the config cascade
    (a file in `/etc/xdg/ambrosia` would do nothing). The key is free
    from the next login. ⌥⌘ with an arrow is passed to apps as
    Ctrl+Alt+arrow (`packaging/keyd/command-option`); without keyd,
    Super+Alt+arrows are KWin's own (the window beside this one).
    The frame drops an app's own name from the end of a title
    (`title()` in `decoration/src/decoration.cpp`).
  - **Archive Utility is Files** (round 54, `files/src/expand.cpp`):
    `org.ambrosia.archive.desktop` (NoDisplay) runs `ambrosia-files
    --unarchive`, which hands the archive to the resident Files
    (`org.ambrosia.Files.Expand`); in a window `App.expands(url)` says
    whether the kind's app is ours (a user who gives zips to Ark keeps
    Ark). libarchive's formats are named one by one: `support_format_all`
    takes mtree, which reads any text as a list of files to make, and
    "raw" (a lone compressed file) takes any file at all unless a filter
    is required. KDE's jobs each hold the app open and Qt quits it when
    the last lets go with no window: the resident Files turns that off
    (`setQuitLockEnabled(false)` in `main.cpp`), or a job with no window
    open ended Files. `files/tools/archives.sh` makes the archives to
    try it on, the hostile ones too. A zip closed with a password fails
    `locked` (libarchive's errors say "passphrase"); `FileOps::expandOne`
    asks and runs the job again with what was typed. In the VM
    `bsdtar --format zip --options zip:encryption=aes256 --passphrase X
    -cf a.zip files` makes one (`zipcrypt` for the classic kind).
  - **What our apps share is in `kit/`** (round 55: the About panel),
    one source compiled into each app: its `CMakeLists.txt` lists
    `../kit/X.qml` with `QT_RESOURCE_ALIAS` (and `QT_QML_SINGLETON_TYPE`
    for `About.qml`), so the type is in the app's own QML module. A dev
    build needs `kit/` beside the app's `src/` on tenet
    (`files/tools/tenet.sh build` syncs it). Panels over a window are
    `Printing.show(job, window)` (round 64) and `Saving.show(job, window)`
    (round 67, `kit/SavePanel.qml`: a Mac's small Save sheet; `Places` in
    `kit/saving.cpp` is its C++, and hands "any other folder" to Files'
    panel through `QFileDialog`; since round 83 its rows have a `kind`:
    pop-up, `slider`, `check`, `field`, `words`, with `shown(values)` and
    the job's `changed(values, set)`): each a frameless `Qt.Dialog` with the
    window as `transientParent`, `WindowModal`, which KWin centers over
    it; an app that uses one lists its `.qml`, `.h` and `.cpp` in its
    `CMakeLists.txt` and has a `shadow.h` of its own. An alert with no
    window to stand on is `kit/AlertWindow.qml` (round 68), raised from
    C++ by `kitAlert(engine, "Module", { icon, heading, detail, buttons,
    secret }, then)` (`kit/alert.h`, listed in the app's sources for moc);
    it draws its own shadow inside a see-through window larger than its
    card, so it needs no `shadow.h`, and is deleted from its answer.
    A trackpad's scrolling is the kit's too (round 70): `kitScrolling(&app)`
    in each `main()` (`kit/scrolling.h`, a header alone) takes a
    trackpad's wheel events before any Flickable and moves the list
    itself: momentum, the rubber band at an end, the spring home. A
    Flickable's `moving` is therefore false under a trackpad: a thumb of
    our own drawing reads a `scrolling` property the filter sets if the
    Flickable has one (Settings' `Page.qml`); Qt's scroll bars are set
    active for it. Try it without a pad in the VM with
    `tools/fake-touchpad.py` (`flick`, `pull`, `across`) and
    `AMBROSIA_SCROLLING=trace` in the app's environment (for the whole
    session: `systemctl --user set-environment`, then restart the shell).
    Since round 71 the widget style calls it too (`Style::polish(QApplication
    *)`: every Qt app that draws with the style; a Widgets view's scroll
    bars glide by `KitWidgetScrolling`), and the shell gets it by
    `shell/Scrolling.qml` importing `org.ambrosia.scrolling`
    (`style/scrolling/`, a QML plugin built with the style); whoever asks
    first installs it, once an app. Fingers put down on the pad stop
    a glide (round 77): `kit/hold.h` hears libinput's hold gesture by
    binding `zwp_pointer_gestures_v1` on Qt's Wayland connection itself
    (interfaces by hand, libwayland's functions by name: nothing to
    link); in the VM, `rest 2 600` to the fake pad.
    A window's place is the kit's too (round 74, `kit/placing.h`):
    `KitPlacing placing(argc, argv, "<app id>")` before the application
    object and `kitPlacing(&app)` after it, and a window that says
    `property string frameName: "main"` opens where the last window of
    that name was left, as large (KWin keeps it, by the
    session-management protocol; the name reaches KWin through a private
    part of Qt, so the app links `Qt6::GuiPrivate` when it is there and
    the header does nothing under another Qt than it was built with).
    Give the name only to a window whose size is the user's to set: KWin
    puts the size back too, over whatever the QML says. Two windows of a
    name get `name`, `name-2`…; only an app's first process has the
    session. Files keeps what its windows show itself
    (`App::remember`/`restore`, `~/.local/state/ambrosia/files-windows.json`).
    A document's window is named for the document (`kitFrameName(url)`,
    one of 256 names: TextEdit's documents, Preview's PDFs), never a
    window whose size comes from what it shows (a picture's). What was
    open at the session's end comes back by `kit/resume.h` (round 75):
    `kitLeaving()` is Plasma's session manager saying a log out is under
    way, asked as a window closes; `kitKeepWindow`/`kitTakeKept` hold the
    windows so closed until the app's next start, which Plasma's own
    restore of open apps brings about at login (`session/xdg/ksmserverrc`
    leaves Files out of it: Files is running already). The shell's
    "Reopen windows when logging back in" (round 76, on the Log Out,
    Restart and Shut Down questions) is ksmserverrc's `loginMode`
    (`emptySession` for off), written by `Session.shutdownCall`; apps
    read it by `kitReopens()` and ask `kitKeeping()` (leaving and
    reopening) before keeping a window. KWin forces a log out two
    minutes after apps fail to close (`sm.cpp`, no setting); the shell
    dismisses KWin's notification about it at 100 s
    (`NotificationStore.callOff`), which cancels the log out instead,
    and says so on a card with OK alone (`Session.timedOut`, round 79).
    Files' Settings has Finder's Tags tab (round 80, the `tags`
    Component in `files/qml/SettingsWindow.qml` on `Tags`: hidden,
    favorites, order); pictures have Quick Actions (`FileOps.rotateLeft`
    by `jpegtran`, `createPdf`); a tab goes between Files' windows by
    the system's drag and drop as text (`TabBar.qml`'s carrier,
    `FinderWindow.addTab`), which is also how Merge All Windows moves
    them. A preview that must follow a file written to reads the folder
    model's `dataChanged` (`shownRevision`).
    Spelling (round 91) is the kit's too: `Spelling` (`kit/spelling.h`)
    judges words by Sonnet and says where the wrong ones lie; the window
    draws the dots itself, over the text. Not a QSyntaxHighlighter: Qt
    Quick's rich-text path drops a highlighter's underline wherever the
    run has an underline property of its own (ours all do), and never
    listen to the document layout's `update` signal to place marks (it
    comes with every frame). gdb is in the test VM for sampling a busy
    app (`gdb -p PID -batch -ex bt`), and
    `QT_LOGGING_RULES=qt.quick.dirty.debug=true` names the items that
    ask for a redraw (read from the journal by `_PID`).
    Preview's changes to a picture (round 93) live in `Edits`
    (`preview-app/src/edits.h`) until saved, and every reader of a
    picture goes through `Edits::read`; an Image shows a changed one by
    `image://edit/<count>/…`. A binding that must follow `App.revision`
    has to use the value (`revision >= 0 ? … : …`): a bare read in a
    statement is dropped by qmlcachegen's compiled bindings (seen: the
    title's Edited never came until a turn changed something else).
    A change to `kit/scrolling.h` can't be tried in an app's dev build
    as it is: the installed widget style (`ambrosia.so`) puts its own
    older copy in first ("whoever asks first"). Run the dev build with
    `-style fusion` (a QML app looks the same) and its own copy runs.
    Round 97: a Flickable sets `property bool letGo` true to make the
    kit drop the fingers' gesture after moving itself (Preview's page
    turn); the kit ignores a Flickable with nothing to scroll, and a
    `WheelHandler { blocking: false }` on it still hears those wheel
    events, phases and all (handlers come before the item the kit
    filters).
    Preview's inspector (round 96, `InspectorWindow.qml`) is a child
    window of its document's (`transientParent`), named `inspector` for
    its place: a window whose height the QML decides and KWin also
    keeps has to fit itself again after KWin's first word
    (`onHeightChanged`), and has to move `minimumHeight` and
    `maximumHeight` out of the way before a new `height` (Qt's Wayland
    window holds a height to them, silently). A Mac app's panel can be
    measured without opening it: `strings -n 3` on its `.nib` under
    `/System/Applications/<App>.app/Contents/Resources/Base.lproj` gives
    each label and frame (`{{x, y}, {w, h}}`, from the bottom left), and
    the `.loctable` beside it the words (`plutil -convert json`); a
    menu row of an app kept in the background is disabled, so a panel
    can't be raised by System Events there.
    A selection's Mac shape (round 112, `kit/selection.h`) is drawn
    under the TextEdit, not instead of Qt's: Qt Quick draws selected
    text a second time over its own selection rectangle, so that can't
    be turned off without the text doubling; the two colorings are the
    same opaque color and show as one. AppKit's selected text is drawn
    in `selectedTextColor` (colored text and links lose their color
    while selected), which is what Qt's `selectedTextColor` does too.
    What is typed in a key's place (round 92's curly quotes and long
    dash) goes to the TextEdit as a key event of our own making
    (`kit/typing.h`), because Qt Quick's TextEdit keeps a cursor nothing
    outside can reach: text put in by another QTextCursor moves that
    cursor without `cursorPositionChanged`, so after such a change
    (`Typing::pastePlain`) the place is set twice, a step apart. And an
    Item's function can't be called `transform`: Item has the property.
    Files' Share (round 89) is KDE's Purpose behind our own menus: a
    `Purpose::Menu` that is never shown lists the plugins that take the
    files and starts the one chosen (`App::shareWays`, `App::share`);
    which plugins are left out, and why, is the list in `app.cpp`.
    A menu of the bar's can be an app's own with rows of ours among
    them (round 85): `Popups.openMenu` takes `{ handle, compose }`, and
    `MenuBar.appWindowMenu` is one use (a Mac's Window menu),
    `appEditMenu` another (Emoji & Symbols at its foot). A menu can have
    a field over its rows (round 86): a source with `search`, the typed
    words in `Popups.query`, read by whoever makes the rows
    (`MenuBar.helpMenu`: Help finds the rows of every menu by
    `loadedChildren`). The field holds the keyboard and hands the keys
    to the Overlay's handler first (`MenuView.keysTo`); the Overlay's
    own key item gives up focus meanwhile (`fielded`). A title of the
    bar lights by a `HoverHandler`, never by a MouseArea's
    `containsMouse` (it sticks after a press without a move).
    Qt's PDF image plugin draws a page see-through where nothing is
    printed: whoever shows one puts white under it (round 84:
    `Pool::deliver` for thumbnails, a sheet in `QuickLook.qml`; Preview's
    export fills white). The VM's appearance is switched for a look by
    writing `appearance` and `dark` in `~/.config/ambrosia/settings.json`.
    TextEdit's Wrap to Page (round 82) paginates the live document:
    `Editor::setPaging` gives `pageSize` a height and the root frame
    top and bottom margins (set with Undo off: Qt keeps a frame's
    format as an edit); `page()` re-applies after text is set anew, and
    whenever it turns the page it emits the document's `contentsChange`
    over the whole text: a page size lays out again without telling the
    TextEdit, which would go on drawing each block where it was.
    Anything that clones the document for another layout (printing)
    must take those margins off its copy.
    A named window closing while full screen leaves full screen first
    (round 79, `KitPlacer::leaveFull`, from the Quick window's `closing`
    once accepted: Qt hides a window before it says its surface is
    going, so nothing later is in time), or KWin keeps the screen's size
    as the window's; at the session's end its name is kept
    (`<app id>-full` beside the windows' files) and the window is made
    full screen at its `Show` event at the next start. A view's
    Transition never reports `running` usefully: don't bind a window's
    `visible` to it (the banners' window stayed mapped).
    To click a notification's button by `ui.py` in the VM, move onto it
    and wait half a second first: a press straight after a jump is lost.
    To move a window in the VM for a test: a KWin script setting
    `frameGeometry`. An
    app's menu of its own
    name (`MenuBar.qml`'s first) is its app menu in Ambrosia's bar
    (`lifted.own` in `shell/AppMenu.qml`); the title must be the desktop
    entry's `Name` exactly ("System Settings"). Traps met: `baseline` is
    already a property of every Item, final (the error names only the
    line); a Window's empty or blank title becomes the app's name on the
    way to KWin, so the panel's is a zero-width space; `pkill -x` matches
    a process name only up to 15 letters (`ambrosia-texted`), and `pkill
    -f` with the path also kills the ssh shell that typed it.
  - **Every app takes Qt's first shortcut number itself**
    (`kit/firstshortcut.h`, `takeFirstShortcutId(&app)` right after the
    application object, round 59). Qt numbers shortcuts down from -1 and
    its platform menu items (`Qt.labs.platform`, our menu bars) keep -1
    to mean "none": the item that takes the app's first shortcut is never
    struck from Qt's table when its window closes, and the item next
    built at that address answers the key (About on every other ⌘, in a
    second Preview window), or nothing is there. Any new app of ours
    calls it too.
  - **Preview's settings are QML's own** (`preview-app/qml/Prefs.qml`,
    as TextEdit's): the ground, pictures apart or together, a PDF's
    100%, and the page each PDF was left at (the latest 200, as text).
    Its Settings window is the kit's at `wide: 500`, with `PrefRadio`.
  - **The Colors and Fonts panels are the kit's** (round 63):
    `Colors.show(color, apply, window)` and `Fonts.show(source, font,
    apply, window)` show the app's one panel of each (`ColorPanel.qml`,
    `FontPanel.qml`); `apply` hears every choice at once until the panel
    is asked for something else or closed, and `follow(…)` shows what a
    moved selection has without telling anyone. An app that uses them
    adds the four QML files (the two singletons marked so),
    `../kit/screencolor.h` among its module's SOURCES and `../kit` to
    its include directories (TextEdit, Preview). A panel is a `Qt.Tool`
    window with the asking window as `transientParent`, so KWin keeps
    it over that window; Qt then counts the two as one window for
    shortcuts, and a Shortcut for ⌘W in the panel took turns with the
    document's Close (the document closed): the panels claim the key in
    `Keys.onShortcutOverride` of whatever has the keys instead. The
    panel's own color is `value` (a Window's `color` is its ground).
    Rows of a Repeater over a JS array are made anew whenever the array
    is: the sliders' model is the parts' names only, each row asking
    `part(name)` for what it shows, or a held knob would lose its drag.
    The Mac's panels were measured from `/tmp/amb-measure/ambpanels`
    (Swift, `panels-src/main.swift`): AppKit's panels at the normal
    level with `hidesOnDeactivate` off, never activated.
  - **Printing is the kit's too** (round 64): `Printing.show(job,
    window)` raises `PrintPanel.qml` over a window, a frameless
    `Qt.Dialog` that is window-modal and made anew each time (KWin puts
    a window's dialog over its middle; a hidden window's shadow would
    have to be made again). `job` is `{ title, make(file, size), save }`
    for an app that writes its document as a PDF for the paper chosen
    (`size` in points, wider than tall when the paper lies on its side),
    or `{ title, file }` for a PDF as it is, which CUPS fits to the
    paper. `printing.h`'s `Cups` singleton does what waits on CUPS in
    threads of its own (printers, a printer's papers, the job, by the
    destination calls `lp` itself uses) and draws the pages
    (`image://printing/ID/PAGE`, Qt's PDF classes, not the QtQuick.Pdf
    module: see Preview). Its constructor is private on purpose: QML
    makes a singleton by its constructor when it can reach one, and
    only otherwise by `create()`, which is where the image provider is
    added to the engine. An app that prints adds `PrintPanel.qml`,
    `Printing.qml` (a singleton), `PrefRadio.qml`, `../kit/printing.h`
    and `printing.cpp` to its module, `Pdf` to its Qt components and
    `pkg_check_modules(CUPS … cups)` (TextEdit, Notes, Preview).
    The panel's rows for both sides and color (round 87) show only for
    a printer CUPS says has the choice (`Cups::ask` → `told`'s `can`),
    and the window grows a row for each; a test queue with both in the
    VM: `lpadmin -p Duplexer -E -v ipp://localhost:9/none -m
    drv:///sample.drv/generic.ppd -o Option1=True` (jobs wait there:
    read one with `ipptool -tv ipp://localhost/jobs/N
    get-job-attributes.test`, then `cancel -a Duplexer`).
    `QTextDocument::print` numbers the pages unless the document has a
    page size of its own: both editors set one (the paper less an inch
    all round, in the screen's dots) before printing. A test printer in
    the VM: `pacman -S cups-pdf`, `lpadmin -p Virtual_PDF -E -v
    cups-pdf:/ -P /usr/share/cups/model/CUPS-PDF_opt.ppd` (jobs land in
    `/var/spool/cups-pdf/mina/`); an IPP one: `ippeveprinter -k -d
    /tmp/ippout "Amb Test"` as the user, then `lpadmin -p Amb_Added -E
    -v ipp://localhost:8000/ipp/print -m everywhere`. A dev build must
    be started in the session's own way (`u systemd-run --user
    BINARY`): started bare it has no platform theme, so it is Light and
    its menus have boxes for check marks.
  - **An app's Settings window is the kit's** (round 56, Files' first):
    `kit/PreferencesWindow.qml` takes `tabs: [{ title, glyph, page }]`
    (a glyph by name from its own few, or paths; a page is a Component
    whose root gives `implicitHeight`), and is as tall as the page;
    `Preferences.show("Module", "Type")` shows the one; `PrefCheck` and
    `PrefPopup` are its controls and read the system's appearance
    themselves. Rows are placed by the Mac's measures less 88 (bar and
    strip). `PrefPopup`'s menu is `Qt.labs.platform`'s, so the app must
    be a QApplication (Files is): an in-window popup is cut off by a
    small window, and Qt's windowed popup (`popupType: Popup.Window`)
    came up beside its button on KWin, not over it. KWin 6.8 resizes a
    self-resizing window around its middle ("spontaneous gravity"):
    `session/kwin-scripts/ambrosia_anchor` puts the top left corner back
    for windows whose smallest and largest sizes are equal, which is how
    it knows the change was the app's own. Files' settings are
    `Prefs` (`files/src/prefs.cpp`), one object every window reads
    live; a new setting is a property there, a control in
    `files/qml/SettingsWindow.qml`, and whoever obeys it.
  - **TextEdit's settings are QML's own** (round 57):
    `textedit/qml/Prefs.qml`, a singleton holding a `QtCore` `Settings`
    with a `location` (aliases on the outer object, because a
    `FontMetrics` beside the values must not be saved with them). Its
    window is its own file, not the kit's tabbed one (a Mac's TextEdit
    has a box with two tabs), with the kit's `PrefCheck` and `PrefPopup`.
    `Platform.FontDialog` opens on `font`, not `currentFont`.
  - **Bringing a window of the app forward** (round 57): Qt's
    `raise()` + `requestActivate()` works from a key press in the app.
    From our menu bar it does not (the bar had the keyboard: the app has
    no key press to show, KWin refuses and sets `demandsAttention`);
    `session/kwin-scripts/ambrosia_forward` activates such a window when
    the active one has the same pid. `KWindowSystem::activateWindow`
    alone (TextEdit's `App.activate`) only works with a launcher's
    token. A window already marked gives no second signal: it stays
    behind until clicked.
  - **A full-screen window's Space** (round 78):
    `session/kwin-scripts/ambrosia_spaces` makes a desktop for a window
    going full screen and removes it after; ours are told from the
    user's by a zero-width space at the end of the name. Try a change
    in the VM without logging out: `/tmp/amb-measure/kwfile.sh main.js
    spaces` (Scripting.unloadScript, loadScript, start), then set
    `fullScreen` from another script and print `workspace.desktops`.
    A script that moves a window between desktops from inside that
    window's own state change is too early: do it from a 0 ms `QTimer`.
  - **A window of ours stays lit under the shell's own menus** (round
    56): `shell/MenuBar.qml` holds a `QsMenuOpener` on the app's
    own-name menu while `Popups.kind` is set for its screen, and that
    menu's `onAboutToShow`/`onAboutToHide` in each app's `MenuBar.qml`
    set the window's `shellOpen` (true or false, not a count: an opener
    whose menu object is replaced says "opened" twice).
  - **The app menu's About, Settings… and Quit are the app's own rows**
    (round 53, `shell/AppMenu.qml`'s `lifted`): found by their text among
    the rows right under the app's titles, shown in `MenuBar.appNameMenu`
    and left out of the app's menus by `MenuView` (each screen's bar reads
    the app's menus itself, so `Overlay.qml` hands MenuView its own bar's
    rows: the match is by object). The rows are read through
    `loadedChildren`, our Quickshell's (pkgrel 6): a `QsMenuOpener` on a
    submenu sends the app AboutToShow and, let go, "closed", and our own
    apps count open menus to know who has the keys, so never hold one open
    to read. QML's JavaScript has no `??=`. KDE's settings shortcut is
    moved to Ctrl+, in the session's kdeglobals (`[Shortcuts]
    Preferences`, read by every KDE app); an app's own rc can put it back
    (konsolerc does, a terminal's ⌘ being Ctrl+Shift).
  - **A key that is both a `Shortcut` and a menu item's shortcut**
    (Settings, Calculator, Preview: the window's `Shortcut`s beside
    `Qt.labs.platform` menu items) is ambiguous to Qt, which hands it to
    each of the two in turn: the menu item acts, the `Shortcut` only says
    `activatedAmbiguously`. Until round 49 that was unheard, and every
    second ⌘C in Calculator did nothing. Every such `Shortcut` now handles
    both signals (`act()` still runs each press once). Files reads its keys
    in `Keys.onPressed` and never had it.
  - **An app's window under its own glass** (round 41: Files' and
    Settings' sidebars). The window must be see-through there, so it must
    know the glass is really behind it: `GlassPane.available` is true only
    while the compositor offers the protocol, and the effect offers it only
    while it is loaded (`GlassProtocol::announce`). The frame is then a
    `Backing` (the window's color with a hole a pixel inside the pane) in
    place of a filled rectangle; without the effect nothing changes. A
    shadow under glass must be cut away (`maskInverted`), or the glass is
    as dark as its shadow. Only the active window's sidebar is see-through
    (`looksActive`). To try it in the VM: start the app inside the session
    (`systemd-run --user ambrosia-settings`), or it comes up light; make it
    active with a click; `/usr/local/bin/place X Y W H` there moves the
    active window (a KWin script). `pkill -x` wants `ambrosia-settin`: a
    process's name is 15 letters.
  - **To try it on a card without the session**: `tools/glass-try.sh
    out.png` (a headless KWin of its own; tenet's is NVIDIA on OpenGL ES,
    where KWin converts the `#version 140` shaders itself).
  - Off for one account: `kwriteconfig6 --file kwinrc --group Plugins --key
    ambrosia_glassEnabled false`, then log in again (or `qdbus6 org.kde.KWin
    /Effects unloadEffect ambrosia_glass` and `loadEffect blur` now).
- **The installed shell doesn't reload itself when its files change**
  (`settings.watchFiles` in `shell.qml`): pacman replaces them one at a time,
  and Quickshell reloading partway through found no `shell.qml` and stayed
  down. ambrosia-shell's pacman hook (`session/ambrosia-shell-restart.hook`)
  restarts running shells after an upgrade of the shell, the Theme module or
  Quickshell. After rsyncing `shell/` onto a system, restart it yourself.
- **Plasma rewrites `~/.config/kdedefaults` only when the look-and-feel
  package's name changes** (`kdedefaults/package`), so keys added to our
  look-and-feel's `defaults` never reach existing users. Settings no
  look-and-feel touches (Breeze's `breezerc`) go in `/etc/xdg/ambrosia`; the
  window decoration, which it does set, `startambrosia` copies from the
  look-and-feel into `kdedefaults/kwinrc` at every login.
- **KWin rounds a decorated window's content to the decoration's
  `setBorderRadius`** (KDecoration3, Plasma 6.3+), so the plugin rounds all
  four corners; the window shadow is the decoration's own image, painted
  once per mode and focus (`decoration/src/shadow.cpp`). Plasma's task model only puts a pinned app's windows at its
  launcher (`launchInPlace`) with `separateLaunchers: true`.
- **Quickshell loads QML from a virtual `qrc:/qs-blackhole` base**, so
  relative URLs and `Qt.resolvedUrl` don't point at files. Build file URLs
  from `Quickshell.shellDir` with an explicit `file://`. A file loaded that
  way gets its own copies of the shell's singletons (Apps, Popups...), so
  pass it values instead (see `AppMenu.qml`).
- **Apps only send their menus to the bar while `org.kde.kappmenuview` is on
  the bus** (Plasma's appmenu kded only collects them then). `Apps.qml` holds
  the name with `dbus-test-tool black-hole`. A process asks once, at its
  first menu bar, whether `com.canonical.AppMenu.Registrar` is there, and
  keeps the answer: an app started at login before the shell had the
  name up went without menus until started again. Ours wait for it
  (`kit/menubar.h`, `kitAwaitMenuBar()` in every `main()`, round 81); an
  app that isn't ours and is quicker than the shell still loses.
- **Menus keep the app's window active; Search doesn't.** Menus, the control
  center and confirmations draw on a grabbing popup of the menu bar
  (`Overlay.qml`): KWin sends it the keys without activating it. A layer
  surface taking the keyboard (Search) becomes KWin's active window. The
  popup spans the whole screen with the bar's strip masked out, since Qt
  hands it the bar's pointer events first, by position. The menu bar still
  freezes its app while one is open (`Apps.frozen`), and window actions
  capture their window when the menu opens.
- Pinned apps' ids from the task model end in `.desktop`; running ones don't
  (`Apps.entryFor`).
- **QML rejects ECMAScript keywords as property names.** The generator renames
  them with a trailing underscore (`Theme.size.switch_`); a test guards it.
- KWin's blur strength is one global setting, not per surface; per-material
  blur is our glass effect's (`glass/`), which stands in its place.
- Bun's hot reload re-imports `with { type: "text" }` markdown wrongly after a
  `.md` changes, so the review server runs with `hmr: false`.
- Fractional space tokens are `--amb-space-1_5` / `--amb-space-0_5` in CSS
  (underscore). An unknown `var()` silently breaks the property.
- Count tokens (like `columns`) are emitted without `px`.
- A blurred backdrop isn't clipped by a parent's rounded corners, so the
  surface must round itself. The same applies to KWin blur regions.
- Bun's CSS bundler can reorder `<link>`ed stylesheets, so the site
  `@import`s `preview/glass.css` to keep the cascade order.
- The Mac's `openrsync` works with `rsync -e 'makima possess'`; macOS `tar`
  adds AppleDouble files, so use rsync, not tar pipes.
