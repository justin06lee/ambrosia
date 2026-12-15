# What still tells Ambrosia from a Mac

The running list. The goal is a desktop nobody can tell from macOS 26 in look
and feel; this is everything known to fall short of that, biggest first. Work
goes in rounds: take the top gap that can be built and checked, build it,
look at it (a screenshot, or the thing driven for real), commit, strike it
here, take the next.

**How it's ranked:** by how much of the time the gap is in front of you,
then by how wrong it looks. The pointer is on screen always; a print dialog
once a month.

**What each line says:** the gap, where it stands, and how it was (or will
be) checked. "Seen" means a screenshot or a real run; "from the code" means
nobody has looked yet since this list began (2026-11-18), and the line may be
kinder or harsher than the truth. `CONTEXT.md` says where each lane's work
stands in detail; `docs/finder/PLAN.md`, `docs/settings/PLAN.md` and
`docs/keyboard.md` keep their own lists, which this one points at rather than
repeats.

**Not ours to match:** Apple's own drawings, fonts and sounds. Every icon,
pointer, wallpaper and sound is drawn or made here (DESIGN, the Dock's rules).
A gap closes when ours sits where the Mac's does and reads the same, not when
it is a copy.

## Open, biggest first

### Always in front of you

1. **The pointer: ours, seen on KWin; a few places not looked at.** A theme
   of our own since round 1 (`design/cursors.ts`): a Mac's black arrow with
   its white rim and soft shadow, white hands, the I-beam, resize arrows,
   badges for copy, alias and not-allowed, and a wheel in the accent colors
   for busy. It lives in the same icon theme. Seen on tenet (2026-11-18):
   KWin draws the arrow, the I-beam and the pointing hand over Firefox and
   both resize arrows at a window's edge and corner. Not looked at yet: the
   wheel turning, an Xwayland app, the login screen. Shapes
   still Breeze's (through `Inherits`): the skull of Kill Window, the color
   picker, the pencil. With it, KWin's launch feedback (the app's icon
   bouncing beside the pointer) is off in the session
   (`session/xdg/klaunchrc`): the Dock's icon bounces instead, as a Mac's
   does.
2. **Other apps' icons, folders and files: ours, seen on KWin.** Since round 2 the
   "Ambrosia" icon theme (over Breeze) gives the apps a new install starts
   with an icon of ours on the tile: Terminal, the text editor, the picture
   and document viewers, Calculator, the archiver, the store, Screenshot,
   system information; KDE's settings and Dolphin wear Settings' and Files'.
   The names are the ones those apps' desktop files ask for (read from
   KDE's sources). Seen on tenet (2026-11-18): they sit right in the Dock,
   in Search's results and in ⌘Tab. Since round 10 an app whose icon isn't
   ours (Firefox's fox, Breeze's own) sits on a plain tile of the same
   shape in the Dock, Search and ⌘Tab, as macOS 26 does with icons not
   drawn for it, so a row of apps is a row of tiles (`shell/AppTile.qml`;
   seen on tenet, light and dark, the Dock on each side). Since round 11
   folders and kinds of file are ours wherever an app asks the theme: KDE's
   file dialog, Dolphin, the Downloads stack. The folder, the page, the
   song's tile and the Trash are the art Files and the Dock draw; a special
   folder (Home, Desktop, Documents, Downloads, Pictures, Music, Videos,
   Public, Network) has its glyph pressed into the front, a folder given a
   color is tinted as Files tints a tagged one, and a page carries its
   kind's mark (lines, `</>`, a red PDF label, a picture, a zip, a green
   table, an orange slide; a play mark on the song's tile for a film).
   Under 32 px a special folder is its line glyph alone, in the text's
   color, which makes a sidebar read as a Mac's does; a list of the home
   folder at that size shows the same glyphs between blue folders, because
   KDE asks for one name in both places. Seen on tenet in Dolphin, Kate's
   file dialog and the stack, light and dark, and at twice the scale.
   A notification's icon sits on the plain tile as well when it is an
   icon by name (round 13); a picture it brings is left as it is.
   Still Breeze's or the app's own: the art inside those plain tiles,
   an app icon a notification brings as a file, kinds of file not listed in
   `design/icons.ts` (fonts, disk images, programs, the long tail of text
   and application types: a whole type's fallback can't be drawn without
   taking Breeze's action icons with it, see `tools/gen/lookup.ts`),
   devices, and the one-color status and action icons inside Qt apps (a
   few of which, asked for by a name ending -symbolic, come out as one of
   our colored app icons: kate-symbolic, utilities-terminal-symbolic).
3. **Other Qt apps' controls: ours, switched on.** Since round 3 there is
   a style of ours over Breeze (`style/`, `make gallery`): push
   buttons, checkboxes, radio buttons, text fields, pop-ups, steppers,
   sliders, progress and scroll bars, tool buttons, menus and tooltips as
   the Mac draws them; since round 4 also tabs (a tab view's as a
   segmented control, a window's own as a quiet row), group boxes, the
   rows and headers of lists, trees and tables, a pop-up button's menu,
   toolbars and menu bars. Seen on tenet (2026-11-18) in Kate, Konsole,
   Dolphin, the file dialog and a settings module (which is Qt Quick drawing
   through the style), and the session names it since (`widgetStyle=ambrosia`
   in the look-and-feel). Menus are glass there: as see-through as the
   session tells Breeze to make its own, which is when KWin blurs behind
   them. Since round 21 the list a combo box to type in drops is a
   menu's panel with a menu's rows, and both kinds of combo list are glass
   (the style asks KWin to blur behind them itself; Breeze only asks for
   menus); a dial is a round knob with a dot; a tool box's tabs are
   headings with an arrow; a dock widget's title is a small quiet heading
   with two glyphs; the calendar is one sheet with the chosen day on a
   disc and today in the accent color. Seen on tenet in the gallery opened
   as a real window, which also showed two things Breeze had been drawing
   all along: every progress bar (Breeze paints its own track and lit
   part without asking the style on top) and a second arrow on a button
   with a menu. Both are ours now. A dock widget's title was seen in
   Dolphin too, its panels unlocked. Not seen in a real app yet: a
   calendar. Still not a
   Mac's: the calendar's bar is laid out Qt's way (the arrows at its two
   ends), a tool box's pages don't slide. A menu's shortcuts read as a Mac
   prints them since round 14 (⇧⌘S for Ctrl+Shift+S, as in the menu bar);
   a shortcut named anywhere else (a tooltip, a shortcuts dialog, a Qt
   Quick app's menu) is still Qt's spelling. Scroll bars always show, which is a Mac with a
   mouse; one with a trackpad hides them until you scroll.
4. **GTK apps' controls: ours, seen in the test VM and on tenet.** Since round 32 GTK 3
   and GTK 4 apps draw their controls as the Qt widget style does, from
   the same tokens (`tools/gen/targets/gtkcontrols.ts`, into the two
   stylesheets a user's `gtk.css` imports): push buttons (the default one
   in the accent color, a destructive one in red letters, a toolbar's with
   no face until pointed at), a switcher of pages as a segmented control,
   text fields with a hairline and the accent ring, steppers, pop-up
   buttons, checkboxes and radio buttons with our marks, switches, sliders
   with the capsule knob, progress and level bars, menus (rounded, 22-point
   rows, a rounded accent highlight), tooltips, tabs, a table's header,
   thin scroll bars, and a keyboard focus ring in the accent color. GTK 3's
   Adwaita has its colors written into it, so its windows, lists, text
   views, sidebars and selections are given ours too, per mode. GTK 3 apps
   now follow dark: the shell runs `gtk-appearance` (`session/`) at its
   start and on a change, which points the user's `gtk.css` at the other
   mode's file and asks for Adwaita's dark half in `settings.ini`. GTK 4's
   traffic lights were wrong and never seen (the theme stretches a window
   button to the bar's height: three tall ovals); the light is the
   button's image now, 14 wide and 23 apart by measure, the glyphs on all
   three under the pointer. Seen in the test VM (2026-11-25, GTK 3.24, GTK
   4.24, libadwaita 1.10; GTK's two widget demos and a libadwaita window
   of settings rows), light and dark: every control above, a GTK 3 context
   menu and its highlight, a libadwaita menu and a pop-up's list, dark
   reaching libadwaita through the portal when the shell changes. On
   tenet (2026-11-25, from the r472 packages, which has GTK 3 only): a
   GTK 3 window of buttons, a switch, a checkbox and a text to scroll, in
   light and in dark, the shell having moved GTK 3's two files each way
   by itself. Short of
   a Mac's: a GTK 3 app already open keeps the mode it opened in (GTK 3
   reads its CSS once); a menu's shortcuts read Ctrl+N, GTK's own
   spelling; a GTK 4 app not on libadwaita keeps that theme's own window
   and list colors under our controls; libadwaita's bars, rows and cards
   keep GNOME's sizes (a 47-point bar, 15-point window corners where the
   app draws its own); a notebook's tabs sit at the left, not as a
   centered segmented control; a switch's knob is a circle, Settings' a
   capsule; steppers keep GTK's − and + side by side; Flatpak apps don't
   read `~/.config/gtk-4.0` unless given it, and Firefox draws its own
   controls. Not seen: a tooltip (the pointer rested on a button and none
   came up in the picture), a file chooser of GTK's own, an info bar, a
   GTK app at 2x, a real GTK app on tenet (it has none but Firefox, left
   alone while running), Firefox restarted there under the new CSS (in
   the VM its settings page and menus looked as before).
5. **Glass: each pane its own material and a bent rim, seen on KWin.**
   Since round 38 glass is a KWin effect of ours (`glass/effect`, in
   ambrosia-glass) in KWin's blur's place. Every pane of the shell says
   where it is, how round, and of which material (a `GlassPane` in
   `shell/Glass.qml` and where the shell draws glass by hand; the
   `ambrosia_glass_v1` protocol carries it with the frame it belongs to),
   and the effect blurs and saturates behind each as the design's table
   says: the menu bar thin, the Dock and banners regular, menus and Search
   thick, the control center a light untinted blur with each module's own
   glass over it, which KWin's one setting could not do. Edges are drawn
   smooth to the pane's own corner. Measured in the test VM against a
   wallpaper of one hard edge (`tools/blur.py`): the bar blurs as a Gaussian
   of 19.8 px (the token says 20), the Dock 27.6 (28), Search and menus
   35.6 to 36.6 (36), the control center's backdrop 10.2 (10); over a flat
   color each lands on the color its saturation and tint compute to, to the
   last digit; the same in dark and at a 2x scale. Other apps that only ask
   for a blur get regular, and their menus thick (Konsole's: 36.4). On
   tenet's own card (NVIDIA, OpenGL ES) in a KWin of its own
   (`tools/glass-try.sh`): 20.0 and 27.6. Since round 39 a pane's rim
   bends what shows through it, the design's refraction: within 14 px of
   the edge the picture is taken from further out, 7.7 px at the edge
   itself and less inward by the square of the way, red a hair less than
   green and blue a hair more. Seen in the VM as numbers: at the control
   center's edge over a hard line the picture 4 px in is the one 3.9 px
   further out, and from 12 px in nothing has moved. To the eye it is
   slight behind the control center's light blur and nothing at all
   behind the Dock's heavy one, where a shift of a few pixels changes a
   level or none: the design's numbers, drawn as given, do not make a rim
   anyone would notice, and whether glass should clear toward its edge (as
   a Mac's does) is a question for the design. Since round 40 KWin's own
   windows name a pane too (⌘Tab's strip thick, the tiling preview clear),
   and Mission Control, which draws the bar and the Dock as pictures the
   compositor's glass can't get behind, puts the wallpaper behind each of
   their panes itself, blurred as the pane's material asks: seen in the VM,
   the Dock 27.2 and the bar 19.8 there, as on the desktop. Since round 41
   Files' and Settings' floating sidebars are glass too (regular): the
   window is open to the desktop under the sidebar and nowhere else, the
   sidebar's own color lies over what shows through at four parts in five,
   and only the window in front is see-through, as a Mac's is; behind
   another window, or where the compositor has no such effect, the sidebar
   is solid as before. Columns that scroll in under Files' sidebar show
   through it in the desktop's place. Seen in the VM: 28.4 through Files'
   sidebar over a hard edge. How much shows through was set by eye: this
   Mac's own Finder could not be measured in front without taking the
   keyboard from whoever is at it. Left: a banner's or the Dock's glass in
   Mission Control shows the wallpaper only, not the windows spread over it. The effect is built for one KWin
   version: a newer KWin leaves it out (it says so in the journal) and the
   session's own blur stands in, one strength for everything, until
   ambrosia-glass is rebuilt. Not seen: tenet's live session, which loads it
   at the next login.
   **Since round 124 the glass is liquid glass**: a rounded pane is a lens,
   a slab of glass whose rim rounds down along a convex squircle; in that
   bevel the picture is read further *in*, by Snell's law (index 1.5)
   through the glass's height, and the bevel throws back a little of the
   room's light where it stands steep (Fresnel). **Since round 126 it is
   set to macOS 27's own glass, measured** (`glass/MEASURE.md`: AppKit's
   glass view over test patches of ours, in a window kept behind every
   other): the lens reads 43 px in at the edge of a large pane, 16 px at
   6 px in, nothing by 30 (it read 19 px and ended at 20), goes by the
   pane's size and not its corners, and splits no color (ours split red
   and blue); regular and clear both soften as a Gaussian of 15 does
   (they were 12 and 5); clear, the Dock's, is a third of a neutral tint
   (light gray in Light, dim gray in Dark: it was a tenth of white);
   regular is six tenths of near-white over a picture twice as saturated
   in Light, and in Dark lets darks and mids through and holds whites
   down (black 0.08, mid gray itself, white 0.65), which the compositor
   does before the tint (`regular_dark`). Ours stays within 2.5 px of the
   measured lens for panes 40, 60 and 100 high and within 4 of 255 of the
   measured grays (the tests hold both). **Since round 128 the
   compositor draws regular and clear whole, each by its law as measured
   again** (sixteen grays and sixteen colors behind panes of many sizes):
   what is behind, saturated, times a gain less a knee times its
   lightness, plus a lift of white, with nothing clipped on the way, so a
   strong color behind glass keeps its strength (red showed at 198 under
   a banner in Dark and at 206 under the Dock, a Mac's shows 255 and 238:
   ours now too) and no tint is laid over such a pane. Regular in Dark
   goes by the pane's size, as a Mac's does: white behind shows as 179
   under a pane up to 64 on its smaller side and as 113 from 104 (ours
   showed 166 under any). A Mac's regular does not go by what else is
   behind a pane (round 126 read the pane's height for that). Our effect
   drawn on tenet's card over flat bands reads within 3 of 255 of the
   Mac's glass for the Dock and a banner, in Dark and in Light. Short of
   a Mac: its clear glass softens by the pane's size (a Gaussian of 10
   under a pane 40 high, 20 from 120) where ours has the Dock's 15 for
   any; its corners are of continuous curvature, ours circles; the Dock,
   a menu, a banner and Control Center themselves are unmeasured (the
   Dock hides, the others need the pointer) and may differ from the glass
   view; thin and thick (the menu bar, menus, Search) are still ours;
   another app's blur gets regular's Light saturation whatever the
   appearance. An older effect still in a running KWin (tenet's, until
   the next login) is told what it knows and the shell lays the tints
   over it as before. **Matched to live macOS 27.2.1 Dock, ⌘Tab and active
   key-window glass (2026-12-12, `glass/MEASURE.md`):** `clear` / `clear_dark`
   uses the live Dock & ⌘Tab optical law (`blur: 4.5`, `0.30×` shallower
   ~12 pt lip bevel, `saturate: 1.50, gain: 0.84, knee: 0.20, lift: 0.05`,
   0.53/255 RMS across black, white, orange, green, purple and gold; no drop
   shadow on Dock or ⌘Tab); `onscreen.frag` uses pure blurred Snell
   refraction (no unblurred ring, no dispersion), continuous superellipse
   corners (`expn = 2.12`, `1.28 r` turn-in, `< 1 pt` accuracy), and macOS 27's
   measured symmetric vertical specular rim (`out2.y²`, 1 pt crisp edge +
   6 pt bevel tail, color-preserving saturation & low-luminance lift fitting
   1.48/255 RMS, plus 0.5 pt vertical cut-glass edge); `noise` is `0.003`;
   protocol v3 adds `thin_dark` and `thick_dark` laws; `BlurBehind` gains
   `whole: true`. Pixel-aligned diff against live macOS 27.2.1 on tenet's
   NVIDIA GPU measures **0 px box error** and **6.75 / 255 MAE** across the
   full 1500 pt glass strip.

### Every few minutes: windows and motion

6. **How windows open, close and minimize: ours, seen on KWin.**
   Since round 15 a window minimizes into its app's Dock tile with the
   Genie effect by default, as on a Mac (KWin's Magic Lamp, switched on in
   the session's `kwinrc`; the Dock has told KWin where each tile is all
   along, so the old line here, that it didn't land there, was wrong).
   Settings still switches to Scale (KWin's Squash). Seen on tenet
   (2026-11-18), slowed down to photograph: Konsole pours into its own
   tile. Its 400 ms is by eye, with no recording of a Mac to measure
   against. A session already running keeps its effects until the next
   login. Since round 16 a window swells open from 90% while it fades in,
   on the snappy spring's time (290 ms), and a closed one is simply gone,
   as on a Mac: a KWin effect of ours (`session/kwin-effects/
   ambrosia_windows`) in place of KWin's Scale, which shrank a closing
   window away. Seen on tenet slowed down, Konsole part-way open. The 90%
   is by eye, the curve is Qt's nearest to the spring and not the spring
   itself, and a dialog opens like any window where a Mac's alert pops.
   Seen since (round 18): a dialog opening the same way, and the Genie
   with the Dock on the left, which had poured the window downwards until
   KWin was told the Dock is a panel (its layer namespace is "dock").
   Not seen: the Genie with the Dock hidden; an Xwayland window opening;
   zooming with the green button (KWin's own Maximize effect).
   Since round 74 a window of ours opens where it was last left and as
   large, as a Mac's does: Files' windows, Settings, Notes, Calculator,
   Activity Monitor, Font Book and Disk Utility (`kit/placing.h`). Wayland
   tells an app neither where its window is nor lets it say, so the place
   is KWin's to keep: the app names itself and each window by the
   session-management protocol (`xdg_session_manager_v1`, in KWin since
   6.5 and Qt since 6.10) and KWin puts a window of that name back where
   the last one stood, maximized or full screen if it was. Seen in the
   test VM: Calculator, moved and quit, opened where it had been; Files'
   two windows came back to their places after a log out. Since round 75
   a TextEdit document and a PDF in Preview open where that document's
   window last was, as large (the window is named for the document, one
   of 256 names), and the documents open when the session ends are open
   again at the next login, as a Mac's are when it logs back in with
   "Reopen windows" on: Plasma starts the apps that were open again, and
   TextEdit and Preview, asked to close while the session manager says it
   is on its way out (`kit/resume.h`), write down what each window showed
   and open it at their next start. Short of a Mac's: a picture's window
   in Preview is fitted to the picture each time and left to KWin's
   placing, as are a new TextEdit document, every app's Settings window
   and About panel and every app that isn't ours; a second window of an
   app opens where the second one last was, not stepped down from the
   first. Since round 79 a window of ours that closes while full screen
   leaves full screen first (`KitPlacer::leaveFull`, on the Quick
   window's `closing` once it is accepted): KWin keeps the size a window
   has as it goes, and one kept at the screen's size came back as large
   as the screen for good. Closed by the session's end, its name is
   kept (`~/.local/state/ambrosia/<app id>-full`) and the window is full
   screen again, on a Space of its own, as it opens at the next login,
   and returns to its old place when it leaves. Seen in the test VM
   with a TextEdit document. Still short: a document never saved isn't brought back (it asks to be saved
   at log out, as before); what was selected or scrolled to isn't kept
   (a PDF's page is, since round 59); the places are in KWin's cache
   (`~/.cache/kwinsession.kcache`) and go with it, and a computer turned
   off without a log out (`systemctl reboot`, the power cut) brings the
   windows back without their places. Naming a window is a
   private part of Qt, used only by the Qt it was built with: after a Qt
   update windows open by KWin's placing until the packages are rebuilt.
7. **⌘Tab: ours, seen on KWin.** Since round 6 KWin's switcher walks apps,
   one window each, on a glass strip of large icons with the chosen app's
   name under it (the look-and-feel's `windowswitcher`); ← → move and Q
   closes the chosen window while it's up. Seen on tenet (2026-11-18): hold,
   Tab on, arrows, let go to switch, with ⌘ and with Alt; the pointer
   choosing, Q, and dark. Since that look it
   has KWin's blur behind the glass and the app's own name ("System
   Settings", not the window's title), both from a small module of ours
   inside KWin (`decoration/qml`, org.ambrosia.kwin). Since round 142 an
   app chosen there comes forward whole: every window of it that is out
   on this desktop, in the order they lay, the chosen one on top (the
   session's `ambrosia_windows` effect, which hears the switcher close);
   Q quits the chosen app (every window of it is asked to close, and one
   with changes asks as it would); and an icon wears what the Dock's
   does, the app's count on a red badge and how far along something is
   (the shell keeps what shows in `$XDG_RUNTIME_DIR/ambrosia-badges.json`
   and the strip reads it as it opens). Seen in the test VM
   (2026-12-11): Reminders' count on its icon in the strip, TextEdit's
   two windows forward over Reminders and Calculator, Q closing both.
   Matched directly to live macOS 27.2.1 ⌘Tab (2026-12-12): 1516 × 176 pt
   (11 apps, 28 pt margins) `clear` / `clear_dark` Liquid Glass strip
   (`BlurBehind.whole: true`, no drop shadow) with 46-pt continuous
   superellipse corners, 104-pt visible app tiles (`256/208` canvas scaling)
   dead-centered vertically on 134-pt pitch, tight 120-pt frosted selection
   squircle, and bold label tucked cleanly at the foot; pixel-aligned diff
   verified against live macOS 27.2.1 on tenet's NVIDIA GPU (0 px box error,
   6.75/255 glass MAE).
   Short of a Mac's: H while it's up does nothing (nothing in KWin's
   switcher reaches the effect that hides); a badge is as it was when
   the strip opened; ⌘Tab let go on the app already in front brings
   nothing forward; windows on other desktops stay where they are (a
   Mac's don't come either, but its Space may change); Q closes windows,
   so an app that lives on without one (Notes) stays running.
8. **Mission Control and Spaces: ours, seen on KWin.** Since round 26 a
   KWin effect of ours (`session/kwin-effects/ambrosia_mission`, in place
   of KWin's Overview, which is off) spreads this desktop's windows over
   the wallpaper with the menu bar and the Dock left in place. Under the
   menu bar is a strip of the desktops: their names, and once the pointer
   has been on it a small picture of each; a click goes to one, + adds
   one, the button on a picture removes it, and a window dragged onto a
   picture moves there. The window the pointer is on gets a ring in the
   accent color and its name under it; a click, or the arrows and Return,
   goes to it; Esc, the key again or a click beside the windows leaves.
   ⌃↓ is the same with the front app's windows only, minimized ones too,
   over a darkened desktop (the Dock's menu has it as Show All Windows).
   ⌃← and ⌃→ go to the desktop beside this one (KWin's own, with its
   slide). Seen on tenet (2026-11-23), light and dark; the keys through
   keyd. Since round 78 a full-screen window has a Space of its own in
   the strip (gap 12). Short of a Mac's:
   no desktop per display (KWin's desktops span the screens); the strip's
   pictures can't be dragged into another order; a window can't be
   dragged to the strip's + for a new desktop, or onto another window for
   Split View; the Dock and the menu bar are pictures while it is up (a
   click on either only leaves); no F3 or Launchpad key; windows are laid
   out by KWin's rows, which keep less of where they were than a Mac
   does; sizes, the ring and the timing are by eye. The four-finger
   swipes are written but no trackpad has been tried (gap 15). A KWin
   still running from before the upgrade draws it only after the next
   login (it holds the old tokens); as packaged it was seen in the test
   VM after a fresh login (round 27).
9. **Volume and brightness keys: ours, seen on KWin.** Since round 5 they
   show a glass capsule under the menu bar's right end, where the control
   center opens: a glyph and a level, or the name of the output sound moved
   to (`shell/Hud.qml`). Seen on tenet (2026-11-18): the volume keys bring
   it up with the level they set (the bus monitor does hear Plasma's calls
   to a name nobody owns). Brightness was only shown by hand: tenet's
   display has no brightness keys. It takes no clicks, where a Mac's can be
   dragged.
10. **⌘H and ⌘Q: hiding is ours, seen on KWin; ⌘Q is still the app's.**
    Since round 24 ⌘H hides the app in front and ⌥⌘H every other, and the
    app menu has Hide, Hide Others and Show All: every window of the app is
    put away at once, with no motion, and they are all back at once when
    the app is next brought forward from the Dock or ⌘Tab. It is the
    session's KWin effect (`session/kwin-effects/ambrosia_windows`): the
    windows are minimized, and the effect takes the whole screen for that
    instant, which is the one thing that keeps KWin's Genie from playing.
    Seen on tenet (2026-11-23) with the Genie slowed to tell: Konsole's
    two windows hidden and back from the Dock and from the switcher, Hide
    Others, Show All, the menu's rows, and a plain minimize still pouring
    into the Dock. Short of a Mac's: a hidden app looks no different in
    the Dock and ⌘Tab; the Dock brings back every window of an app that
    has them all put away, minimized one by one or hidden; an app that
    brings itself forward (a notification's click) gets one window out of
    the Dock before the rest appear. ⌘Q is the app's own Ctrl+Q, as
    before; an app without one can be named in `~/.config/ambrosia/
    keys.json` (`"quit"`) to have the shell close its windows instead
    (`ambrosia quit`, seen closing Kate). The shell can't tell which apps
    those are by itself (`docs/keyboard.md`). Since round 42 our own
    menus name their chords beside the rows as a Mac's do (Hide ⌘H, Hide
    Others ⌥⌘H, Quit ⌘Q, Force Quit… ⌥⌘⎋, Lock Screen ⌃⌘Q, Minimize ⌘M,
    Enter Full Screen ⌃⌘F, and since round 45 Log Out ⇧⌘Q, which asks
    first as the menu's row does): only chords that do the row's thing;
    the Go menu's rows have none. Since round 53 the menu named for the
    app is a Mac's for any app that has the rows: About (the app's name),
    Settings… with ⌘, and Quit are the app's own, found in its menus by
    what they say (KDE's "Configure Kate…", "About Kate", "Quit";
    "Preferences", "Options…"), shown there by a Mac's names and left out
    where the app had them; Help is the last title, after Window; ⌘, opens
    a KDE app's settings. Seen in the test VM (2026-11-27) on Kate and
    Konsole: the three rows, each doing the app's own thing, the key, and
    Files' menus as they were. Short of a Mac's: no Services; an app that names
    the rows some other way keeps them where they are; only the rows right
    under a title are looked at. Since round 55 our own six apps each
    publish a menu under their own name, which the bar shows as the app
    menu's rows: About (a Mac's About panel: the icon, the name, the
    version, two lines, measured from macOS 27's), and in Files Empty
    Trash… on ⇧⌘⌫, which asks first and is grey while the Trash is empty.
    A window with no menus of its own (the panel, an alert) keeps its
    app's menus in the bar. Seen in the test VM (2026-11-27). Short of a
    Mac's: the panel opens centered, not a Mac's third of the way down; the
    menus shown for a panel are its app's other window's, so File > Close
    there closes that window. The panel's yellow light is dim since
    round 65, as a Mac's: Wayland gives a window no way to say it can't
    be minimized, so a KWin rule says it for any window with the
    panel's zero-width title (`session/xdg/kwinrulesrc`; a user's own
    rules file replaces ours). Since round 56 Files has Settings… on ⌘,
    (gap 26), in a Settings window every app of ours can fill in
    (`kit/PreferencesWindow.qml`); TextEdit has its own since round 57
    (gap 25) and Preview since round 59 (a Mac's Calculator and Activity
    Monitor have none). Settings… chosen again from the menu
    brings a Settings window that is behind forward (a KWin script of
    ours, `ambrosia_forward`: KWin refuses an app that has no key press
    to show for it). And a window
    of ours stays lit under anything of the shell's own (the app menu,
    Window, a status item's menu, the control center), as a Mac's front
    window does: the bar holds the app's own-name menu open meanwhile, and
    the app takes that as a yes or no. Since round 86 every app has Help
    as its last title, with a Mac's Search field at its top: what is
    typed finds the rows of the bar's menus (the app's own, as far as it
    has sent them, and ours: the menu named for it, Window, Go) under a
    Menu Items heading, each with the menu it is in beside it, and Return
    or a click chooses the row itself; an app's own Help rows are under
    the field until something is typed. Every Edit menu ends with Emoji &
    Symbols (⌃⌘Space, the picker). Short of a Mac's: a Mac opens the menu
    a found row is in and points at it, ours names the menu beside it; no
    Help Topics (our apps have no help book, so their Help menu is the
    field alone); a menu an app fills only as it opens isn't searched; no
    AutoFill or Start Dictation in Edit; the field's look is from memory
    of macOS 26, not measured.
11. **The Dock's right side: Downloads opens as a stack, seen on KWin.**
    Since round 7 clicking Downloads opens its newest things as a grid on
    glass over the Dock (pictures as themselves, the rest by kind), with a
    button for the folder (`shell/Stack.qml`, `StackGrid.qml`). Seen on
    tenet (2026-11-18): the folder read newest first, a picture as itself,
    long names cut, Open in Files, with the Dock at the bottom, left and
    right. Since round 134 an app's icon wears what the app says of
    itself: a count on a red badge at its corner and a bar across its
    foot for how far along something is (`shell/Badges.qml` hears the
    Unity launcher's signal, which Chromium, Electron apps, Telegram,
    Thunderbird and KDE's apps send; Reminders says what is due
    today); both go when the app leaves. (Since round 142 ⌘Tab's strip
    shows the badges too, gap 7.) Since round 143 the Dock has a Mac's
    recent apps: after the kept apps a line, then the apps open or
    used lately that aren't kept, three at most unless more are open
    (an app newly opened takes the place of the one closed first; one
    that isn't open shows without its dot, opens at a click, and
    leaves by Remove from Dock in its menu or by being pulled out;
    dragged among the kept apps it is kept). Settings ▸ Desktop & Dock
    has the switch, Show suggested and recent apps in Dock, on by
    default; off, the Dock is as it was (no line, an open app at the
    end until it closes). Seen in the test VM (2026-12-11): the line
    and two recent apps at the bottom and at the left, magnification
    under the pointer past the line, a closed one staying, the fourth
    pushing the closed one out, the menu's row, both drags, the switch
    both ways. Still missing: a fan, sorting and the stack's own menu,
    dragging out of it, minimized windows in the Dock (KWin gives the
    shell no picture of a window: no capture protocol a Wayland client
    of its may use); no suggested apps (a Mac's come from Siri and
    Handoff); recent apps can't be put in an order of one's own;
    Firefox says no count of its own.
12. **Tiling: the preview, the margins and the green light's menu are ours, seen on KWin.**
    Since round 17 a window dragged to a screen's edge shows where it will
    land as a rounded pane of glass a little inside the place, as a Mac
    previews a tile (`session/kwin-outline/outline.qml`, named by the
    session's `kwinrc`), not KWin's outline. Seen on tenet (2026-11-18):
    Konsole held at the left edge, the pane over the left half between the
    menu bar and the Dock, blurring what is behind. It is drawn over the
    dragged window, where a Mac's is under it. A corner and dark were seen
    in round 18, the top edge (the whole screen's pane) in round 22.
    Since round 22 a tiled window keeps a margin of 8 from the screen's
    edges and from the tile beside it, landing where the preview was (a
    KWin script of ours, `session/kwin-scripts/ambrosia_tiles`, gives
    KWin's halves and quarters a padding); the pointer resting on a
    window's green light brings up where it can go (halves, quarters,
    Center, Enter Full Screen) as a menu under the light, and the menu
    bar's Window menu has Center and Move & Resize. Since round 85 an
    app's own Window menu has them too (after its Zoom), and every
    Window menu ends as a Mac's: Bring All to Front, then the app's
    windows by name, the one in front checked, one in the Dock with a
    diamond (a Mac's also has Full Screen Tile and Remove Window
    from Set, which nothing here is behind). Since round 86 Fill is
    after Zoom (the window takes the desktop and stays so when asked
    again; Zoom goes back and forth) and Move & Resize's rows are under
    a Mac's Halves and Quarters headings. Seen on tenet
    (2026-11-23): Konsole sent right and to the top right from the menu,
    8 from the edges and 4 from the middle; the green light's menu from a
    test copy of the frame (a running KWin keeps the frame it loaded:
    the installed one shows at the next login), closed with Escape, not
    back until the pointer left and returned, and Right chosen from it.
    Short of a Mac's: the menu is words, where a Mac's is a row of small
    pictures; a window filling the screen (the top edge, Zoom) has no
    margin; no Arrange or Return to Previous Size. Since round 73
    a click on the green light makes the window full screen, as a Mac's
    (KWin's frame and our own apps' lights alike; with ⌥ held it zooms,
    which a double click on the title bar still does), and over a
    full-screen window the menu bar and the Dock are away and come back
    when the pointer reaches the top or the bottom of the screen; the way
    out is ⌃⌘F, Exit Full Screen in the View menu (our apps', since
    round 85, as a Mac's; the bar's own Window menu for other apps), or the green light
    where the app draws its own. Since round 78 a full-screen window is
    on a Space of its own, as on a Mac: a KWin script of ours
    (`session/kwin-scripts/ambrosia_spaces`) makes a desktop named for
    the app at the end of the row, moves the window onto it and shows it
    (KWin's slide), and takes it away, the window back where it came
    from, when the window leaves full screen or closes; ⌃← and ⌃→ and
    Mission Control's strip reach it like any desktop, and a window of
    another app opened from there goes to the desktop the Space was
    made from. Short of a Mac's there: the window grows to full screen
    before the slide, not during it; a Space can't be dragged into
    another place in the strip; with two screens both change desktop
    (gap 8); the bar comes down over
    the window's top instead of pushing its title bar down, and a framed
    window (Terminal, Firefox) shows no lights while full; a GTK app's
    own green light still zooms; System Settings zooms, as a Mac's. (Until
    round 24 a menu opened by a command, this one or Force Quit, didn't
    come up before the shell had had a click: Qt refuses a popup that
    takes the keyboard until then. Our Quickshell build now carries a
    patch for it, `packaging/quickshell/popup-grab.patch`.)
13. **Screenshots: to the Desktop with a thumbnail in the corner, seen on
    KWin; the tool is Spectacle's.** Since round 23 ⇧⌘3 and ⇧⌘4 (`ambrosia
    screenshot screen|region`) save "Screenshot 2026-11-23 at 10.31.22.png"
    to the Desktop with no window and no notification, and the picture
    floats in the screen's bottom right corner inside a white edge for
    five seconds, longer while the pointer is on it; a click opens it
    (`shell/Screenshot.qml`, `ScreenshotThumb.qml`). Seen on tenet
    (2026-11-23), run by the command: the whole screen and a dragged-out
    part saved, the thumbnail in and out again, a click opening the
    picture in Gwenview. Not seen: the keys themselves (keyd is off on
    tenet). Short of a Mac's: the crosshair for a part is Spectacle's own
    (its dimmed screen and handles, Return to take it), ⇧⌘5 is
    Spectacle's window where a Mac has a floating toolbar, the thumbnail
    can't be dragged into an app or swiped away, a click opens the
    viewer where a Mac opens Markup, there is no shutter sound,
    ⇧⌘4 then Space (one window) isn't there, and the picture is taken a
    second or two after the key, the time Spectacle takes to start (KWin's
    own ScreenShot2 interface, asked by the shell, would be at once).
14. **The desktop itself: its icons and its menu, seen on KWin.** Since
    round 9 the right button on the desktop opens a menu
    (`shell/Wallpaper.qml`): New Folder, Change Wallpaper…. Since round 25
    what is in ~/Desktop lies on the first screen's picture as icons
    (`shell/DesktopIcons.qml`): in columns from the top right corner,
    clear of the menu bar and the Dock, by name unless the menu's Sort By
    says Kind or Date Modified; a picture as itself inside a white edge,
    anything else by its kind's icon; the name in white on two lines. A
    click chooses one (⌘ or Shift adds), a drag over the picture draws a
    rectangle and chooses what it crosses, a double click opens, the
    right button gives Open, Move to Trash and Show in Files, a chosen
    icon drags into a window or onto the Trash, and a file dropped on the
    picture moves into the folder. The folder is watched, so a screenshot
    or a new folder (chosen as it arrives) appears by itself. Seen on
    tenet (2026-11-23) with a text file, a PDF, a picture and folders:
    all of that but ⌘-click and a drop from a window. Short of a Mac's:
    icons can't be put where you like (they are always in order), no
    renaming in place (Return), no keys at all (the desktop never has the
    keyboard: no arrows, ⌘⌫, Space for a look), no Get Info, Copy or
    Duplicate, no stacks or widgets, names cut at the end where a Mac
    cuts the middle, sizes by eye, and drives don't show.
15. **Trackpad gestures: a Mac's four, seen in the test VM by a made-up
    trackpad.** Since round 34: three or four fingers sideways go to the
    next desktop (KWin's own, following the fingers); three or four up
    open Mission Control and down the front app's windows, the other way
    out of either (four were ours since round 26, three is a Mac's
    setting as it comes); the thumb and three fingers pinched open Search,
    which is where apps are found, and spread show the desktop: every
    window slides off past the edge nearest it and is put away, and the
    same pinch, the shortcut again or any window coming forward slides
    them back (`Ambrosia Show Desktop` in the windows effect, on
    Super+Ctrl+Alt+D, which is what F11 sends through keyd since round
    35; KWin's own Show Desktop is not used: it puts the shell's
    wallpaper and menu bar away too and leaves a black screen with the
    Dock. Since round 35 whoever asks for KWin's, its Super+D with the
    Linux-first keyboard or an app, gets ours: the `ambrosia_desktop`
    script switches KWin's off the moment it comes on and presses ours;
    seen in the test VM by KWin's shortcut, its DBus call and F11, and
    fourteen in a row with KWin up; whether a frame of KWin's black
    screen can show in between wasn't measured, and none was seen).
    Seen in the test VM
    (2026-11-25) with `tools/fake-touchpad.py`, a trackpad made of
    uinput: each of those, read off KWin's state and the screen, and
    twenty Show Desktops in a row, six of them 150 ms apart, a window
    closed mid-slide and Mission Control over a shown desktop, KWin up
    through all of it. No real trackpad has been tried: how the motion
    feels under fingers (none of ours follows the fingers but KWin's
    desktop switch), thresholds and accidental triggers are unjudged.
    Short of a Mac's: no two-finger swipe from the right edge for
    Notification Center (KWin is given no edge swipes of a trackpad),
    no swipe between pages or smart zoom (an app's own), no three-finger
    drag, no pinch to Launchpad's grid (there is none; Search stands in),
    Show Desktop leaves no slivers of the windows at the edges, and
    Settings' Trackpad pane has no tab to choose or switch these off.
16. **Menu bar extras from apps: there, seen on KWin.** Since round 12 an
    app's own status item (the tray) sits in the menu bar, left of ours
    (`shell/MenuBar.qml`, `StatusIcon.qml`). A press opens the app's menu on
    our glass, as a Mac's status items are menus; an item with no menu does
    what its app does on a click, and the middle button always does. An
    icon that is mostly gray is drawn as its shape in the bar's own text
    color, light or dark, the way a Mac draws a template image; one in
    color is left alone. An item its app marks passive stays out. Seen on
    tenet (2026-11-18) with Discover's update notifier: the glyph in light
    and dark, its menu (read ahead of the first press: fetched at the
    press, it came up a second or two late after the shell started). Since round 19 Settings' Menu Bar
    pane lists the items the shell has seen under Allow in the Menu Bar,
    with a switch each, and an app's own pale icon used as a status item
    is left as a picture (it came out a solid dark square: a glyph is now
    one gray and mostly empty). Seen on tenet (2026-11-23) with a test
    item in color: there, hidden by its switch, back again. Not seen: an
    item without a menu, an Xembed-only tray icon (those need a proxy we
    don't run). Still missing: reordering by ⌘-drag, and an input source
    item.

### System surfaces

17. **The lock screen: ours, seen on KDE's locker.** Since round 27 it is
    the login screen's own picture (`packaging/sddm-theme/Main.qml`, shared
    by a link): the date and time, the account's picture and name, a
    password field that shakes at a wrong one. KDE's locker takes it from a
    Plasma shell package of ours (`session/plasma-shell/org.ambrosia.
    desktop`, named by the session's `plasmashellrc`; `LockScreen.qml`
    stands in for what SDDM hands the login screen and talks to PAM as
    Plasma's own lock screen does) and draws the user's desktop picture
    behind it, which the shell keeps in step in `kscreenlockerrc`. Seen in
    the test VM (2026-11-23) on a real lock: a wrong password refused, the
    right one letting in, twice; on tenet in the locker's testing mode. A
    file that doesn't load falls back to KDE's built-in screen, and
    `loginctl unlock-session` always lets in. Short of a Mac's: the text is
    dark in the light appearance and light in the dark one, whatever the
    picture (a Mac's is always light, with the picture dimmed under it), so
    a dark picture chosen in the light appearance leaves it hard to read;
    no Touch ID line, no Switch User, no sleep on Esc, no media controls or
    notifications on it, no blur of the desktop as it comes down; an
    account without a password is let in on Return. Not seen: dark, Caps
    Lock's mark, two screens, a fingerprint reader, a custom picture or a
    color.
18. **Starting up and shutting down: a picture of ours, seen in the test
    VM.** Since round 29 the computer starts behind a black screen with the
    mark in white in its middle and a thin bar under it that fills, and
    shuts down behind the mark alone, with none of the kernel's text: a
    Plymouth theme (`tools/gen/targets/plymouth.ts`, its sizes in
    `size.boot`, a drawing of it in `dist/plymouth/sheet.png`). The
    installer switches it on for a new system and the live image starts
    behind it too (`/usr/lib/ambrosia/boot-picture`: the theme, Plymouth's
    hook in the initramfs, `splash` on the kernel's command line); a disk's
    password, where one is asked, goes in a field where the bar is. Seen
    in the test VM (2026-11-23): the mark alone on the way down, the mark
    and the bar filling on the way up, the login screen after; the field
    taking a typed password. Short of a Mac's: about a second of black
    between the bar finishing and the login screen (the login screen's
    compositor starting; Plymouth leaves its last frame up, but KWin
    clears the screen before it has anything to draw); the firmware's own
    logo comes first, where a Mac shows nothing but its mark; the bar goes
    by how long the last start took, and in the VM's two seconds is
    three-quarters full when first seen; sizes are by eye; logging out
    shows no mark. A system installed before this (tenet) shows it once
    `plymouth` is installed and `/usr/lib/ambrosia/boot-picture` has been
    run as root: not done on tenet, since it rebuilds the initramfs of a
    machine that can't be restarted to check. From a built image
    (2026-11-24, in a VM): the live image starts behind the mark and the
    bar, and a system it installed starts and shuts down behind them. The
    live image then shows some seconds of black while its desktop starts.
    That install's very first start showed Plymouth's own text screen
    (gray, three squares) for eight seconds instead, once, while the host
    was busy building: Plymouth gives a graphics driver eight seconds
    before it settles for text. Not seen: a BIOS computer, a real disk
    password, a screen at twice the scale.
    Since round 76 the questions before Log Out, Restart and Shut Down
    are a Mac's (`shell/Session.qml`, `shell/ConfirmDialog.qml`): its
    words ("Are you sure you want to quit all applications and log out
    now?"), a line that counts a minute down and then goes ahead by
    itself, and the checkbox "Reopen windows when logging back in". The
    checkbox is Plasma's setting (ksmserverrc's `loginMode`, written as
    it stands on the way out): off, Plasma starts none of the apps that
    were open, and Files, TextEdit and Preview keep none of their
    windows for the next login (`kit/resume.h`'s `kitReopens`). Seen in
    the test VM. The question's layout is ours, not measured from a
    Mac's (asking this Mac to log out to look at it was not done).
    An app that won't close (a document asking about unsaved changes)
    no longer loses its work to the log out: KWin, ten seconds in, says
    which apps are still open and that it will log out anyway in two
    minutes, and did; the shell now lets that notification go a hundred
    seconds after it came, which KWin takes as Cancel Logout, and the
    notification says so ("Log out is waiting… called off in 2 minutes
    if they stay open"), as a Mac's log out times out. Its Cancel Logout
    and Log Out Anyway buttons work as before. Since round 79 the shell
    then says so in a Mac's words, on the confirm card with OK alone
    (`Session.timedOut`): "Logout has timed out because the application
    “TextEdit” failed to quit. To continue logging out, quit the
    application “TextEdit”, and try logging out again." (Restart and
    Shut down by their names; the app is the first KWin listed.) Seen in
    the test VM. Short of a Mac's: the apps that did close stay closed.
    The image's UEFI menu is still text (Needs Justin in `CONTEXT.md`).
19. **Password prompts: polkit's is ours, seen on KWin.** Since round 28
    the shell is the session's polkit agent (`shell/Authorization.qml`, on
    Quickshell's; Plasma's own is kept from starting): a program that needs
    the password gets our confirmation with a lock, what polkit says it is
    for, the account's name and a password field. A wrong password shakes
    it and asks again; Cancel, Escape or a click beside it refuses. Seen on
    tenet (2026-11-23) for `pkexec` up to the refusal, and in the test VM
    with the password. Short of a Mac's: the wording is polkit's
    ("Authentication is needed to run …"), not "X wants to make changes";
    the lock is a line drawing with no app icon on it; one account only
    (the first polkit offers: no User Name field); no Touch ID; KWallet's
    prompt and `sudo` in a terminal are still their own.
20. **Open and Save: Files' own panels, seen on KWin.** Since round 30 an
    app that asks the desktop portal for a file gets a Files window as a
    panel (`files/src/portal.cpp` answers the portal's file chooser;
    `session/xdg/xdg-desktop-portal/portals.conf` names Files for it): the
    sidebar, the four views, search and the path bar as in Files, with
    Cancel and Open or Save under the folder, the kinds of file the app
    takes as a pop-up, and what can't be chosen dimmed. Saving adds a Save
    As field over the folder (the name selected up to its extension; a
    file clicked lends its name), New Folder, and a question before
    anything is written over. It opens over the window that asked, where
    the app says or where the last panel chose. The session tells Qt and
    KDE apps, GTK apps and Firefox to ask the portal
    (`session/startambrosia`). Seen on tenet (2026-11-24), asked over the
    bus: a picture opened through an Images filter with a text file
    dimmed and refused, a save under a name that exists (asked, cancelled,
    renamed; asked, replaced), a folder chosen, Escape and the app's own
    Close cancelling. Since round 67 our own apps ask on a Mac's small
    Save sheet instead (`kit/SavePanel.qml`: Save As and Where over the
    middle of the window, an app's own pop-ups (and since round 83 a
    slider, a checkbox, a number or a line of words, their names ending
    at one line) between two rules, Cancel
    and Save; a name already taken is asked about on the sheet; ⌘D is
    the Desktop; where each app last saved is kept): TextEdit's Save
    (with its File Format, or a plain document's encoding) and Export as
    PDF, Notes' Export as PDF. Its arrow button and "Other…" under Where
    hand over to Files' panel, whose answer is the answer. In the test VM, from the packages and through the
    portal itself: `kdialog`'s open and save (a Qt app) brought the panel
    up, and got back the file whose name was typed and chosen with
    Return, and the name typed to save under. Not seen: Firefox or a GTK
    app asking, several files at once, a Save over the app's own window
    (the requests had no window behind them). Short of a Mac's: it is a window of Files
    beside the app's, not a sheet on it (the menu bar says Files while it
    has the keyboard, the app's window can still be used); the small
    Save sheet is our own apps' only (any other app gets the whole
    panel), has no Tags, opens out into a second window rather than
    growing, and TextEdit's File Format there offers one format; the Save As row sits right of the
    sidebar where a Mac's is above it; no Tags field, and what an app
    adds to its panel (a format, an encoding: the portal's "choices") is
    left out; a path bar where a Mac has a location pop-up; only folders
    on this computer can be saved into; the panel's size isn't kept. An
    app that brings its own dialog never asks: Kate's Open and Save
    (KDE's own, for its encoding box) and anything else built on KDE's
    file widget stay KDE's, in our controls.
21. **Print, colors, fonts, emoji: the emoji picker, the Colors and Fonts panels and the Print panel are ours, seen on KWin.**
    Since round 31 ⌃⌘Space opens a picker of ours on glass
    (`shell/EmojiPicker.qml`): a field to search by, the emoji in a Mac's
    eight groups under the ones used lately, a strip of the groups along
    the bottom; the arrows move, Return or a click chooses, Escape empties
    the field and then closes. The choice is typed into the app in front at
    its insertion point and nothing touches the clipboard: the session has
    an input method of ours (`input/`, `ambrosia-input`), which KWin starts
    and the shell hands the emoji to. Where nothing in front takes text,
    the choice is copied instead. Seen on tenet (2026-11-24), the helper
    started in the running KWin: opened by its command over a text field,
    in light and in dark; "fire" typed and Return putting 🔥 in the field;
    the Flags tab pressed and a flag clicked; a choice into KWrite (saved,
    and read back from the file) and into a shell's prompt in Konsole; one
    made with nothing in front copied, and pasted after. In the test VM
    from the packages, logged in afresh: KWin starting the helper from the
    session's settings, ⌃⌘Space through keyd opening the picker, and
    choices by search and by the arrows arriving; and Firefox there
    taking one into a page's text box (its window's title, set from the
    box, read 🚀ok; the page itself drew a blank where the emoji is, which
    is that Firefox's fonts and not looked into). Not seen: a GTK app,
    Firefox on tenet, two screens.
    Short of a Mac's: it opens in the middle of the screen, not at the
    insertion point (KWin doesn't tell an input method where that is unless
    it draws its own panel there); no skin tones (a long press on a Mac),
    no name under the pointer, no window of every character (a Mac's
    Character Viewer: arrows, letters, the rest of Unicode); the words it
    finds by are English only; an app's own Edit menu has no Emoji &
    Symbols row; the emoji are Noto's, where a Mac's are Apple's (not ours
    to match); an Xwayland app gets the copy, not the typing; KDE's own
    picker still answers Super+. without keyd.
    Since round 69 Settings' Wallpaper pane asks for a custom color in
    that Colors panel too (it was the last Qt dialog in our apps).
    Since round 63 our apps show a Colors panel and a Fonts panel of our
    own (`kit/ColorPanel.qml`, `kit/FontPanel.qml`), measured from macOS
    27's: Colors with the wheel, the sliders (gray, RGB, CMYK, HSB, with
    figures and the hex), lists of named colors, the pencils, the well,
    thirty places to keep colors in (kept for every app) and an
    eyedropper that takes a color off the screen (KWin's picker); Fonts
    with the families under their letters, each after a tile saying Aa in
    it, the family's typefaces each written as it looks, the size, and a
    search. TextEdit has Show Fonts (⌘T) and Show Colors (⇧⌘C) for the
    selection, and the panels follow the selection; its Settings'
    Change… and Preview's background color use them. Each choice applies
    at once, as on a Mac. Short of a Mac's: no colors from a picture, no
    opacity, no color spaces, no pencil names, no dragging of a color to
    a swatch (a click keeps one, the other button empties it); Fonts has
    no collections, text effects or preview; both sit in the session's
    frame (a Mac's panels have smaller lights; its Fonts panel has no bar
    of its own); the look in front and in Light is ours, not measured
    (the Mac's were measured behind other windows, in Dark).
    Since round 64 our apps print: File ▸ Print… (⌘P) in TextEdit,
    Notes and Preview raises a Print panel of ours over the window, as a
    Mac's sheet (`kit/PrintPanel.qml`): the pages as they will print
    down its left, the printer, copies, all pages or a range, the paper
    and which way up, and PDF (the app's Export as PDF, and Open in
    Preview), Cancel and Print. The printers and each one's papers are
    CUPS's, and the job goes to it as a PDF the app makes for the paper
    chosen (`kit/printing.cpp`); a PDF open in Preview goes as it is,
    fitted to the paper. The printer and paper chosen are kept for next
    time. What CUPS says when it refuses a job shows in the panel.
    Since round 87 a printer that has the choice gets a Mac's Print in
    Color (a switch, starting as the printer's own default) and
    Double-sided (Off, On, On (Short Edge); kept for next time) between
    the pages and the paper, the panel a row taller for each: CUPS is
    asked what the printer can do with its papers and told with the
    job (`sides`, `print-color-mode`). The two rows are set as the rows
    around them: the Mac had no such printer to measure them on.
    Short of a Mac's: no presets, no pages picked one by one, no
    scaling or layout choices, no header and footer, no ink levels; the
    panel grows downward from where it stood as a printer with more
    rows is chosen, where a Mac's stays about its middle; a PDF opened
    with a password doesn't print; a printer found on the network and
    never added prints only where CUPS can make its queue for the while
    (it could not in the test VM, where `lp` failed the same way); the
    light look is ours, not measured. A KDE or GTK app's print dialog is
    still its toolkit's, in our controls.
22. **Force Quit: a list of ours, seen on KWin, on ⌥⌘Esc.**
    Since round 20 the Ambrosia menu's Force Quit… opens Force Quit
    Applications on glass (`shell/ForceQuit.qml`): the apps with a window,
    one chosen, a button that asks once and then kills the app's
    processes; arrows, Return and Escape work, and `ambrosia force-quit`
    opens it too. Seen on tenet (2026-11-23): Konsole listed, asked about,
    gone. Since round 24 ⌥⌘Esc opens it (Super+Ctrl+Alt+Esc, a desktop
    file of ours that keyd's ⌥⌘Esc sends; KWin's skull pointer keeps its
    own Super+Ctrl+Esc), and it opens by command before the shell has had
    a click (seen on tenet straight after a shell restart, the arrows
    moving the choice). It closes on a click outside, where a Mac's is a
    window that stays, and has no Relaunch for Files.
23. **Sounds: a theme of our own, played where a Mac plays them; nobody
    has heard it.** Since round 36 the session's sound theme is ours
    (`ambrosia`, `/usr/share/sounds/ambrosia`): seven short sounds
    synthesized by the generator from recipes of tones and filtered noise
    (`design/sounds.ts`, `tools/gen/targets/sounds.ts`). The alert, one
    soft wooden note, is KWin's bell and every app's warning, error and
    question; a shutter when a screenshot is taken; a thump when
    something lands in the Trash and paper crumpled when the Dock empties
    it; a small pop at each step of the volume keys, off as on a Mac
    until Settings' Sound switches it on; two notes for a notification
    that asks for a sound, one long note for the power adapter. KDE and
    GTK find them by name in the theme; the shell and Files play theirs
    through `/usr/lib/ambrosia/sound`, in the alert's role, so Settings'
    alert volume and device hold. A sound we have none of is Ocean's.
    **I can't hear, and nobody has listened**: they are held to numbers
    (`tools/gen/sounds.test.ts`: pitch, peak, no click at either end, no
    offset, the shutter's two clicks, the crumple thinning out) and, in
    the test VM (2026-11-25), to what the sound server was given and gave
    out: the alert recorded from its output measured as its recipe (peak
    -6.0 dB, loudest at 660 Hz, 255 ms); KWin's bell rung by a GTK
    window, libcanberra, the volume keys and the shell each opened our
    files. Whether they are pleasant, alike in loudness to the ear, or
    anything like a Mac's is unjudged: the recipes are a few lines each
    to tune by ear. Short of a Mac's: one alert where a Mac offers
    fourteen, no startup chime, no sound for a sent mail or a finished
    copy, none of the sounds apps bring; the pop plays at each step, a
    Mac's only when the key is let go.
24. **The first minutes: a new account is welcomed and the installer is
    an assistant of ours, both seen on KWin.** Since round 33 an account's first
    login ends as a Mac's setup does (`shell/Welcome.qml`): over the whole
    first screen, the desktop blurred behind it, a panel of glass says
    Welcome to Ambrosia under the mark, then Choose Your Look: Light,
    Dark and Auto, each a small picture of the desktop (Auto half of each),
    the chosen one ringed in the accent color and taken at once, behind
    the panel too. Return or Continue goes on, the arrows choose, Escape
    or Back returns a page; nothing under it takes a click. An account
    sees it once: the shell sets `welcome` in the settings when it finds
    none at all, and clears it at the end. `ambrosia welcome` shows it
    again. The live image's user is given settings, so the installer isn't
    covered. Seen on tenet (2026-11-25), opened by command: both pages,
    Return, the arrows turning the whole desktop and GTK 3's files dark
    and back, the end written to the settings. In the test VM
    (2026-11-25), as an account made a minute before and logged into for
    the first time: it came up by itself, and by the mouse alone Continue,
    the Dark picture (the desktop, KDE's scheme and GTK 3's files dark),
    Continue again, and the desktop. Short of a Mac's: one
    choice where a Mac asks a dozen (language, region, accessibility,
    an account online, Siri, the screen's time); no "hello" in many
    languages before it, no sound; the pictures are drawn, not the
    desktop itself in each look. An app that opens while it is up used to
    take the keyboard from it for good (seen in round 35); since round
    37 it and the installer take it back at once. The installer is the other half. Since
    round 37 it is an assistant of the shell's (`shell/Installer.qml`,
    opened by `ambrosia install`, which the live image's
    `ambrosia-install` runs), on the welcome's panel over the blurred
    desktop: Install Ambrosia; Connect to the Internet, only when there
    is none (the Wi-Fi networks in reach, a password, or a cable; it
    moves on by itself once connected); Choose a Disk (each as a tile);
    Create Your Account (name, account name following it, password
    twice); Select Your Time Zone (guessed, searchable); Ready to Install,
    which says what will be erased; a bar that fills with what it is
    doing under it; Ambrosia Is Installed and Restart, or what went wrong
    and Show Log. Return continues, Escape goes back, Tab moves between
    fields, the arrows choose. The computer is named after the account
    (`minas-ambrosia`), as a Mac names itself, and no longer asked for.
    The script does the asking of the system and all of the work
    (`ambrosia-install disks|online|wifi|join|timezone|timezones|run`);
    its old dialogs remain as `ambrosia-install --dialogs`, which it
    falls back to when the shell can't be asked. Seen from an image built that day
    (2026-11-25): the live image opened it by itself, and by the VM's
    keyboard alone it installed for real onto an empty disk in about
    three and a half minutes; the disk then started at our login screen
    as Mina Park, on Seoul's time, the new account was welcomed, and a
    terminal's prompt read `mina@minas-ambrosia`. Wi-Fi was not: no VM
    has any, so the list and joining were run against a stand-in
    `nmcli` only, and the page was seen on the Mac's sheets. Short of a
    Mac's: no language or keyboard to choose (English, US), no choice of
    part of a disk or of keeping what is on it, no disk password, no
    time left to say while it installs (the bar follows pacman's count
    of packages), the time zones are a list and not a map, and it
    installs in one pass where a Mac restarts into its setup.

### Apps

25. **The apps a Mac comes with.** Ours: Files, Settings, Calculator
    (round 48), Preview (round 49: `preview-app/`, ambrosia-preview, in
    Gwenview's and Okular's place and the default for pictures and PDFs)
    since round 50 TextEdit (`textedit/`, ambrosia-textedit, in
    Kate's place and the default for plain text and RTF) and, since round
    51, Activity Monitor (`activity-monitor/`, ambrosia-activity-monitor),
    since round 58 Font Book (`fontbook/`, ambrosia-fontbook, the default
    for font files) and, since round 60, Disk Utility (`disk-utility/`,
    ambrosia-disk-utility, the default for disk images).
    Calculator is a Mac's basic one by measure, dark
    in either appearance, 230 by 408 with round keys 47 across, the
    operators orange, the sum shown as it is typed with × and ÷ before +
    and −, the result under the sum that gave it, a percentage a share of
    what it is added to; every key on the keyboard too, ⌘C and ⌘V, its
    menus in the menu bar. Since round 98 View has Basic (⌘1) and
    Scientific (⌘2), kept: the scientific one is a Mac's by measure, 674
    by 408 with every key 60 by 48, six columns of functions beside the
    basic four (brackets, the memory, 2nd, squares, cubes, powers and
    roots, e and 10 to a power, 1/x, ln and log₁₀, x!, sin cos tan and
    their hyperbolic kin, e, EE, Rand, π, Rad/Deg; with 2nd the inverses,
    yˣ, 2ˣ, logᵧ and log₂), the sum shown as typed ("sin(30", "5²",
    "2×π") with brackets closed for it at =. Since round 102 View has
    Programmer (⌘3) too, a Mac's by measure and by the sums typed into
    it: 488 by 582, seven columns of keys 61 by 48 (the hex digits, FF
    and 00, AND OR XOR NOR, the shifts and rotations, NOT, NEG, mod and
    the byte and word flips), whole numbers of 64 bits without a sign
    shown in base 8, 10 or 16 with the base written small after each,
    the value's bits in two rows that a click turns over (Hide Binary
    puts them away, the window 505 tall), the character a value is on a
    chip (ASCII or Unicode), the digits a base hasn't dimmed; × ÷ mod
    bind before AND, AND before + −, those before the shifts, then XOR,
    then OR and NOR, as a Mac's was found to. In every view the clear
    key says C while a number can be taken away and AC after, as a
    Mac's. Since round 103 View ▸ Show History (and the round button
    beside the lights) opens a Mac's sidebar by measure, 220 wide: the
    sums = has worked out under the day they were made on, newest
    first, what was asked small over what it came to; a click shows
    one again to be carried on from, the trash (or Edit ▸ Delete)
    deletes the chosen one after a Mac's sheet asks, they are kept
    from one launch to the next, and with none it says No History;
    the round button at the right opens the views' menu. Since round
    104 a result has eight figures after the point at most, as a
    Mac's (2 ÷ 3 is 0.66666667, where ours wrote fifteen figures),
    View ▸ Decimal Places sets that from 0 to 15, what would be
    rounded away is written with a power of ten (1 ÷ 3,000 to two
    places is 3.33e−4), View ▸ Hide Thousands Separator runs the
    thousands together, the History writes what a sum came to to
    three places as a Mac's does, and ⌃⌘S shows and hides it. Since
    round 105 View ▸ Convert (⌥⌘C, and in the round button's menu)
    is a Mac's by measure: the window 53 taller, two lines of figures
    with a rule between, the line typed into white and the other gray
    saying the sum in its own unit as it stands, each line's unit small
    under it with a chip that opens the units in a popover of its own
    (330 by 444 with an arrow on the figures: a search field, the
    Mac's fifteen kinds of measure in a row, its units under each, the
    one in use orange with a tick), two orange arrows that move the
    typing to the other line; a unit of another kind brings its
    partner (pounds for kilograms); money goes by the European
    Central Bank's daily rates, fetched when a currency is being
    converted and kept six hours; a converted sum stands in the
    History with both units. Since round 106 View ▸ RPN Mode (⌘R)
    is a Mac's by measure and by the keys pressed on it: the Basic
    window 498 tall and the Scientific 470, the stack's rows in the
    display's place with a hairline over each, four keys for the
    stack (x↔y, R↓, R↑, drop; under the rows in Basic, down their
    right in Scientific), enter where = was; enter puts a copy on the
    stack that the next digit takes the place of, an operator works
    on the last two (and does nothing with one), % is a share of the
    number before, C takes the last number and AC all, delete takes a
    typed figure or a whole number, a division by nought says
    Undefined. Short of a
    Mac's: no
    Math Notes, RPN Mode not in the Programmer view and not with
    Convert (a Mac's has both; neither was measured), its m+ leaves
    the stack be (a Mac's was seen to empty it), yˣ and logᵧ on the
    stack are our reading, Convert knows the thirty currencies the bank
    quotes where a Mac's has some 160 from Yahoo, keeps no recent
    units, its popover slides down where there is no room above (a
    Mac's goes to the side) and its Light is unmeasured (the window
    is dark in either), a year is 365.25 days and the cup the US
    customary one by our reckoning, the scientific keys' color in
    the front window is taken from the window behind, yˣ and logᵧ and
    the yth root show as signs of ours between their two numbers, a
    function pressed after a result starts a new sum; the history's
    rows are chosen several at once since round 109 (with ⌘ or ⇧, or
    Edit ▸ Select All), ↑ and ↓ go from one to the next, a right click
    offers Copy and Delete, and the sheet asks about "2 calculations"
    or "all calculations" (Clear History) in a Mac's words, but ↑ and
    ↓ work only once a row is chosen (no keyboard focus of the list's
    own), what Copy puts on the clipboard for several rows (each
    result on a line) is our guess, and its glyphs and the sheet's
    glass are ours, and what the Programmer
    view works out is not kept (a Mac's hides its sidebar there too);
    in the Programmer view a number takes no more digits than 64
    bits hold (a Mac's lets them be typed), a long sum shrinks where a
    Mac's scrolls, a bracket left open shows no pale closing one, and
    the colors of its front window are the other views' (a Mac's was
    seen only behind other windows). Preview is measured from macOS 27's (a picture and a PDF, in
    Dark): the toolbar 52 tall with its capsules 36, the sidebar 205 wide
    and flush with thumbnails 159 across, a picture opened at its own size
    with 26 of ground above and below, a PDF's pages 10 apart at actual
    size. It opens pictures (several of one launch together, down the
    sidebar) and PDFs (a window each; one with a password asks for it);
    zooms by the toolbar, ⌘+ ⌘− ⌘0 ⌘9 or a pinch, a
    picture that was fitted following the window; turns a page or picture
    (⌘L, ⌘R); shows a PDF's table of contents; searches a PDF's text as it
    is typed, with Return and ⌘G through what it found; selects text by a
    drag and copies it, or a picture, with ⌘C; and asks with Files' Open
    panel when started with nothing (⌘O too). Since round 68 File >
    Export… writes what is shown as another kind of file on the Save
    sheet (Format: JPEG, PDF, PNG, TIFF where Qt can write it; a picture
    as it is turned, a PDF's page in front) and
    Export as PDF… as a PDF. Since round 83 each kind has its own
    choices under Format, laid out as a Mac's (ImageKit's export options,
    measured): a JPEG's Quality on a slider from Least to Best, Alpha for
    a PNG or TIFF of a picture with something see-through, a TIFF's
    Compression (None or LZW), Resolution in pixels to the inch for a
    PDF's page (150 to begin with), and File Size, worked out again as
    the choices change. Since round 93 a picture is changed and
    saved: a drag over it selects a part (a Mac's rectangular selection:
    a dashed line that crawls, eight handles that reshape it, a drag
    inside that moves it, its size by the pointer while it is drawn; ⌘A
    takes the whole, Escape lets go), which ⌘C copies alone and Tools ▸
    Crop (⌘K) keeps; Tools has Adjust Size… (a card: width and height in
    pixels, held together by Scale proportionally), Flip Horizontal and
    Flip Vertical; the title says Edited, File ▸ Save (⌘S) writes the
    picture over its file in the file's own kind (a JPEG that was only
    turned is turned by `jpegtran`, nothing lost), Revert to Saved lets
    the changes go, and a window closed or the app quit with changes
    asks first (Save, Revert Changes, Cancel), where a Mac's saves by
    itself and keeps versions. Short of a Mac's: a PDF is
    never written (a page's turn isn't saved); a changed JPEG is written
    again at quality 92 without its camera's notes; a kind Qt can't
    write (HEIC, GIF) is saved only by Export; since round 94 ⌘Z takes
    back a turn or a change, the last six of a picture (no Redo, and
    none past a Save); no Delete or Invert Selection, no lasso or Instant
    Alpha; the Adjust Size card is from memory, not measured, and has no
    units, resolution or Fit into; Export has no HEIC, JPEG-2000 or
    OpenEXR, no Quartz filter or permissions for a PDF, no pixels/cm,
    and takes one page of a PDF as a Mac's does; since round 100 a
    picture has Markup: the toolbar's pen button or View ▸ Show Markup
    Toolbar (⇧⌘A) puts a bar of tools under the toolbar (the selection,
    Sketch, Shapes: Line, Arrow, Rectangle, Rounded Rectangle, Oval;
    Text; then the line's weight, its color, the fill, the size of
    words), Tools ▸ Annotate puts a shape or words on the picture; a
    mark is chosen by a click, moved by a drag, reshaped by its handles,
    nudged by the arrows, deleted by Delete, and words are typed in
    after two clicks; marks stay marks until the picture is saved,
    copied, exported, printed, turned or cropped, when they become part
    of it, and ⌘Z makes them marks again. Short of a Mac's Markup: a
    picture's only (a PDF's highlighting, notes and shapes need a PDF
    written, which nothing here does); no Draw, no shapes recognized
    from a sketch, no star, polygon, speech bubble, mask or loupe, no
    signatures, no Adjust Color; a line has no curve handle, dashes or
    choice of ends; words have one face, no bold or alignment, and take
    the line's color; the palette is twelve colors with no Show
    Colors; Annotate's rows have no keys (a Mac's ⌃⌘R and ⌃⌘A are the
    desktop's here: Spectacle's Record Window, KWin's window wanting
    attention); the bar and its pictures are ours, from memory, not
    measured (a Mac's can't be opened from behind); no Share; since
    round 96 Tools ▸ Show Inspector
    (⌘I) opens the inspector, a small panel over the document's window
    that opens where it was last put: General Info (a picture's name,
    kind, size on disk, dates, size in pixels, pixels to the inch, color
    model and color profile; a PDF's version, page count, the page in
    view's size and what it says of itself: title, author, subject,
    producer, creator, dates), its rows placed as a Mac's own layout
    files place them, and for a picture More Info (General, and what a
    JPEG's camera wrote: Exif, GPS, TIFF); short of a Mac's inspector:
    there is one to a window where a Mac has one that follows the window
    in front, it first opens over the middle of its window, its bar and
    tabs are from memory, a PDF's has the one tab (no Keywords,
    Encryption, Crop or Annotations), More Info reads only a JPEG's
    notes (not a HEIC's, TIFF's or PNG's), nothing in it can be
    selected or changed, and a picture that states no profile shows
    none; what a search found is
    marked on the pages and counted in the field, not listed in the
    sidebar; a selection stays on one page; since round 94 a PDF's
    links are followed (the pointer a hand over one: a click goes to its
    place in the document, or hands a web address to what opens it), Go
    has Go to Page… (⌥⌘G, a card asking which of how many) and Back and
    Forward (⌘[ and ⌘]) through the places links, the table of contents
    and Go to Page were followed from; since round 97 View has a PDF's
    three layouts, as a Mac's: Continuous Scroll (⌘1), Single Page (⌘2)
    and Two Pages (⌘3), the last two showing a page or two side by side
    whole and turning to the next when scrolled past the end (two
    fingers once a swipe, a wheel's notch, the arrows, Space, Page
    Down), the toolbar saying "Pages 1–2 of 3"; short of a Mac's: the
    layout isn't kept with the document or as a default, a page turns
    at once with no slide, the sidebar marks one page of the two, Two
    Pages has no cover-page (book) order, and no Contact Sheet; a
    link's place is its page and height, not its zoom;
    the Go to Page card isn't a Mac's sheet; a page zoomed past about five times goes soft; an
    animated GIF shows its first frame; its light colors aren't measured
    (that Mac stays in Dark). Since round 59 Preview has its Settings
    (Preview > Settings…, ⌘,), a Mac's window by measure, 500 wide, with
    what ours can do: the window's background color, pictures opened
    together in one window or each in its own, a PDF's 100% as a point
    for a pixel or the size of its printout, and a PDF opening on the
    page it was left at. Short of a Mac's there: no annotations' name,
    no scale for pictures, no page layouts, no logical page numbers, no
    3D. TextEdit is measured from macOS 27's (a
    plain and a rich document, in Dark): a title bar 32.5 tall with the
    document's icon and name ("Edited" after it once it is), plain text
    right under it in the fixed-width font, rich text under the format bar
    (bold, italic, underline, strikethrough; text color and highlight;
    family, style and size; alignment; lists; line spacing; each control
    where a Mac has it) and the ruler (a mark a centimetre or half inch,
    the paragraph's indents and tab stops as markers that drag, a click
    for a new stop, a stop dragged off to remove it). It reads and writes
    RTF as Cocoa does (`textedit/qml/rtf.mjs`: fonts by family or
    PostScript name, sizes, the styles, colors, alignment, indents,
    spacing, tab stops, lists in levels, Windows and Mac code pages and
    the East Asian ones through ICU, the window's size), so a document
    goes to a Mac and back; plain text as UTF-8. ⌘N, ⌘O, ⌘S with Files'
    Save panel for a new document, a sheet before changes are lost (on
    close and on ⌘Q, each document in turn), ⌘B ⌘I ⌘U, ⌘+ ⌘−, ⌘{ ⌘| ⌘},
    ⇧⌘T between plain and rich, ⌘F with a Find bar that counts and
    replaces, Return, Tab and ⇧Tab in a list as on a Mac, a format chosen
    with nothing selected held for what is typed next, Export as PDF,
    undo throughout, a point a pixel so 12-point text is a Mac's size. In
    Dark a document's colors show with their lightness turned over and
    their hue kept, as a Mac's TextEdit shows them (black text white, a
    pale highlight a deep one under white text), the file keeping the
    true ones; a switch of appearance re-colors an open document.
    Since round 110 a rich document holds pictures and other files, as
    a Mac's does: pasted (a picture, or files copied in Files), dragged
    onto the text, or chosen by Edit ▸ Attach Files… (⇧⌘A). Measured on
    macOS 27's TextEdit with documents made for it: a picture is as
    large as its file says (a point to a pixel, half that for a file
    that says 144 to the inch; the size written in the RTF is not what
    a Mac goes by), stands on its line's baseline and is cut off where
    its paragraph's text ends (nothing scrolls sideways); a PDF shows
    as its first page; any other file is its kind's icon, 32 across,
    with no name; one whose file is gone shows nothing. Such a document
    is an .rtfd, a folder of its text (TXT.rtf, Cocoa's `\NeXTGraphic`
    for each file) and the files, written whole and put in place at
    once; a Mac's opens here and ours on a Mac (Cocoa's textutil reads
    every attachment of ours). Saving an .rtf that now holds files asks
    "Convert this document to RTFD format?", a Mac's words, and the .rtf
    goes to the Trash; a new one's Save sheet says Rich Text Document
    with Attachments. Copy and paste keep attachments between TextEdit's
    windows, and one picture copied alone is a picture to other apps.
    They print and export. In Files an .rtfd is a document, not a
    folder: its Kind is Rich Text Document with Attachments, its size
    what it holds, two clicks open it in TextEdit, an Open panel lets
    it be chosen, and the shortcut menu has Show Package Contents.
    Since round 113 two clicks on a picture or file in the text open it
    in the app for its kind (a copy of it, kept while TextEdit runs: a
    Mac opens the file inside the .rtfd itself).
    Short of a Mac's here: a picture can't be marked up or resized from
    the text; a copy keeps
    its attachments only into TextEdit (another app gets the words, or
    the one picture); a drawing (SVG) is an icon; Files' search still
    finds what is inside an .rtfd; no Quick Look of one.
    Since round 111 text can be a link, as a Mac's: Edit ▸ Link… (⌘K)
    opens AppKit's Link Destination sheet (measured from macOS 27's by a
    small AppKit program of ours showing it behind everything: 350 by
    135, the field three lines tall, Remove Link, Cancel and OK as small
    controls) for the selection, or with nothing selected for the link
    the insertion point is in. A link shows in a Mac's link color,
    underlined, whatever its characters' own color and underline are
    (those are kept and saved); the pointer over one is a hand, a click
    opens it and a click with the other button offers Open Link, Copy
    Link, Edit Link… and Remove Link; what is typed just after a link
    or before its first letter is not part of it. Links are RTF's
    HYPERLINK fields, read from Cocoa's and Word's files and written as
    Cocoa writes them (textutil reads ours back). An exported or printed
    PDF keeps them as links, and paper gets a document's true colors
    now when the window is Dark. Short of a Mac's here: an address typed
    without its kind gets https:// or mailto: by our guess; with
    nothing selected and no link there the address goes in as its own
    text (not seen on a Mac); Copy Link copies the address as words
    only; no link to a place in the same document. (A selected link is
    drawn in the selection's text color, not blue, and so is any colored
    text: AppKit's own selection does the same.)
    Since round 112 a selection in TextEdit and in a note has a Mac's
    shape (measured from AppKit's text view drawn by a small program of
    ours): it starts at its first letter and stops at its last, and every
    line between is filled from the text's left edge to its right,
    whatever the paragraph's alignment or indent, the room between two
    paragraphs with it; Qt colors only behind the letters. The gap
    between two pages (Wrap to Page) stays clear, and a note's table
    keeps Qt's own.
    Since round 114 a rich document has tables, as a Mac's: Format ▸
    Table… puts one in (two rows of three, the selection's paragraphs
    the first cell's text) and opens the Table panel, measured from
    AppKit's own (shown behind everything by a small program of ours,
    macOS 27, Dark): Rows and Columns as a field and a stepper each
    (more are added at the end, fewer taken from it; none of either and
    the table goes, its cells' text staying as paragraphs), Merge Cells
    and Split Cells, the cells' alignment across and upright, Cell
    Border (its width and color) and Cell Background (None or Color
    Fill, and its color). A cell is drawn as AppKit draws one (new: a
    hairline of 75% gray, no fill, 5 of padding left and right, its text
    upright in the middle; borders and fills keep the file's colors in
    Dark too), Tab goes to the next cell and out of the last to the
    paragraph under the table, ⇧Tab to the end of the cell before, and
    the line right of a column drags to make the column that wide (the
    others share the rest; one step to undo). Copied cells are pasted as
    a table of their own with their looks, and a table pasted from a
    web page gets a new table's lines. Tables are RTF's own, read from
    Cocoa's files (and by their `\cellx` from others') and written as
    Cocoa writes them: textutil reads ours back with fills, borders,
    padding, merged cells and a list in a cell. They export and print
    with fills, borders and upright alignment, the columns shared for
    the paper's width. Found on the way: Qt Quick's TextEdit draws text
    in and beside a table a second time whenever anything is drawn
    again (a word selected was enough; it looked bold), in Notes since
    round 108 too; both apps now have everything from the first table
    to the paragraph after the last drawn again each time
    (`kit/tableredraw.h`). The insertion point follows text a table
    moves under it.
    Short of a Mac's here: no Nest Table (a table in a cell reads as
    text, and cells pasted into a cell go in as their words); baseline
    alignment shows as top; a cell of several rows isn't moved upright;
    a row's height can't be dragged; a width in percent isn't kept;
    columns that share the rest are shared anew only when the table
    changes (a wider window leaves a table with a dragged column short
    of the edge until then); the panel is one to a document's window and
    in the session's frame, not a Mac's small one; copied cells keep
    their looks only into TextEdit while it runs; the insertion point
    can stand in an empty paragraph Qt keeps beside a table (before one
    that begins the text, after one that another follows); Make Plain
    Text leaves each cell's text as a line.
    Since round 115 it opens and saves Word documents (.docx). Read as
    Word shows one, which is more than a Mac's TextEdit makes of it
    (Cocoa's reader, asked through textutil, leaves out a document's
    styles, so every heading comes out as body text, its links'
    addresses, its lists' numbers, its tab stops and its pictures):
    the styles are worked out (the document's defaults and its theme's
    fonts, a table's style, a paragraph's with those it is based on, a
    run's, then what the paragraph and run say themselves), lists get
    their bullets and numbers from the numbering part (and a list that
    goes on from another's count begins at its number: lists have a
    first number now, in RTF too), links their addresses (Word's own
    element and both kinds of HYPERLINK field), tables their cells'
    widths, borders, fills, upright alignment and merging, pictures
    come as attachments, and what a text box or a shape says comes
    after the paragraph it hangs on. Text marked deleted or hidden is
    left out, inserted text kept; symbol fonts' characters become
    Unicode's. On 92 public test documents (pandoc's) the words are
    Cocoa's own in 85, and in the other seven ours is the nearer (line
    ends kept, a text box read once, not twice, a file Cocoa can't
    open). Written for Word: paragraphs and runs that say all of their
    look, real lists, links, tables and pictures; the parts are valid
    by the standard's own schema, and textutil reads them back. As on
    a Mac, the first change to a Word document asks "Are you sure you
    want to modify the document in place?" (Duplicate, Overwrite,
    Cancel: a Mac's words), since saving keeps only what the window
    shows; Duplicate is also File ▸ Duplicate (⇧⌘S), for any document:
    a new one named "… copy" with the text, pictures and files of this
    one. The Save sheet's File Format offers Rich Text Document (or
    with Attachments) and Word 2007 (.docx) Document; a Word document
    saves in place as one, and one that got a file that is no picture
    asks to become an .rtfd beside it (the .docx stays). Files calls
    one "Word 2007 (.docx) Document", as a Mac without Word does, and
    opens it in TextEdit unless another app is set for it. Found on
    the way: a document opened with an empty paragraph beside a table
    (before, between two, after) lost that line until the first edit
    (round 114's; RTF too), now kept.
    Since round 116 it opens and saves OpenDocument texts (.odt), what
    LibreOffice writes, the same way: read as LibreOffice shows one
    (a paragraph's style with those it comes from and its own
    automatic one, sizes said as a share of another's, spans inside
    spans, lists' markers and first numbers from their list styles, a
    list that goes on from an earlier one, links, tables with their
    columns' widths, merged cells, fills and borders, where a line
    between two cells is said by either of them, as LibreOffice gives
    it to one; pictures by their names in the zip, a floating one
    with its caption under it, a text box's words after its
    paragraph), written for LibreOffice and a Mac's TextEdit to read:
    valid by the format's own schema (OASIS's, ODF 1.2), its kind
    said first in the zip as `file` and Spotlight look for it, and
    LibreOffice itself (in the test VM) shows a file TextEdit wrote
    as TextEdit does. The first change asks as for a Word document;
    the Save sheet's File Format offers OpenDocument Text (.odt)
    Document between the two others, a Mac's name and place for it.
    A table from margin to margin with columns all alike shares the
    window's width, any other keeps its widths. And for both formats
    now: a footnote's or an endnote's mark stays in the text, raised,
    and the notes come at the document's end, each after its mark
    (they were left out); paragraphs of one style that leave out the
    space between them (Word's list paragraphs, so every Word list)
    stand close as they do in Word. On LibreOffice's own conversions
    of the 92 test documents the reading is the Word reading's, and
    on pandoc's 53 .odt samples the words are Cocoa's but where ours
    is nearer (hidden text hidden, a paragraph's line ends).
    Since round 117 a cell's four sides are each their own where they
    aren't alike (a rule under a heading row, lines above and below
    only: a cell had one border all round, so such tables showed no
    lines at all): read from and written to RTF as Cocoa does
    (`\clbrdrt` and the others), Word documents (a cell's own borders,
    else the table's outer and inner lines) and OpenDocument texts,
    drawn in the window and on paper each where it is; the Table
    panel's border sets all four, as a Mac's does, and its color keeps
    their widths. No line is thinner than a pixel on the screen or a
    quarter of a point on paper: LibreOffice's hairlines (a twentieth
    of a point) didn't show, and a border that thin drew a see-through
    strip across the window. And Files draws the first page of an
    OpenDocument text that carries no picture of itself (TextEdit's
    and a Mac's don't; LibreOffice's do) as it does a Word document's,
    for its icon: the page and margins the file says, paragraphs by
    their styles, lists with their bullets and numbers, tables with
    their columns, fills and lines, pictures, up to the page's end
    where the file marks one. And Quick Look (Space) shows an office
    document's first page, as tall as the screen takes (a Word or
    OpenDocument text, a sheet, slides: it showed the kind's icon
    beside the name, as it still does for what has no page); a Mac
    shows every page and scrolls.
    Since round 118 rich text is a page in Files too: an .rtf's icon
    and Quick Look were its RTF source (`{\rtf1\ansi…`) and an .rtfd
    had no picture at all. Files reads RTF as TextEdit does and draws
    the first page as a Mac's thumbnail has it (measured from
    QLThumbnailGenerator on macOS 27: a page of the paper's shape, the
    text as wide as the window it was saved in, 780 points where none
    is said, 50 of 1024 px around it): faces, bold, italic, underlines,
    strike-throughs, highlights, raised and lowered letters, links in
    their blue, lists' marks as the file spells them, tab stops, first
    lines' indents, tables as TextEdit draws them (a Mac's thumbnail
    drops their lines and fills), and an .rtfd's pictures standing in
    their lines at their files' sizes, any other file as a small
    sheet. A Word document's page goes the same way now: its tables
    are grids (cells over columns and rows, fills, lines from the
    cell, the table or the table's style) where they were a column of
    words, runs have their faces, slants and underlines, paragraphs
    their indents, and the page ends where Word last ended it. Short
    of a Mac here: Japanese, Chinese and Korean show as empty boxes
    until a font for them is installed (gap 29); a picture inside an
    .rtf (`\pict`) isn't shown, as on a Mac.
    Since round 119 Quick Look shows a document of words whole, to
    scroll through, as a Mac's does (measured on macOS 27 with the
    Mac's own panel on test documents): rich text (.rtf, .rtfd) and an
    OpenDocument text in a text view on the panel's page, as wide as
    the window the document was saved in plus 16 points (806 where it
    says none) and 800 tall (806), the words 8 points in and 3 down,
    wrapped to the panel, white in Dark where they name no color; a
    Word document on a white sheet whatever the appearance, its page's
    width plus 25 points by its page's height, the words inside the
    page's margins, one page running into the next. The name stands in
    the bar, the arrows move to the next item and the panel takes its
    size, full screen puts the page in the middle. A sheet and slides
    still show their first page. Since round 120 a Word document's
    page (its icon and Quick Look) has its lists' bullets and numbers
    (the numbering part: 1. a. i., bullets by depth, a list that
    begins at another number, a paragraph style that puts its
    paragraphs in a list) and the pictures in its lines at the size
    the document says. Short of a Mac here: the fonts are the
    system's (Helvetica is Inter here, wider and taller, so lines wrap
    elsewhere); a Word document's headers, footers, floating pictures'
    places and text boxes aren't shown; an old `.doc` shows its icon;
    text can't be selected or copied in Quick Look.
    Since round 121 it opens a web page (.html, .htm) as formatted
    text and saves one, as a Mac's does: File Format on the Save sheet
    has "Web Page (.html)" where a Mac's has it, and Settings ▸ Open
    and Save has "Display HTML files as HTML code instead of formatted
    text" and HTML Saving Options (Document type: HTML 4.01 or XHTML
    1.0, Strict or Transitional; Styling: Embedded CSS, Inline CSS or
    No CSS; Encoding; Preserve white space). Read as Cocoa reads a
    page (measured with textutil on pages of ours: Times 12 where the
    page says nothing, a pixel a point, headings' sizes and the space
    after them to the twentieth of a point, a paragraph's bottom
    margin its space after, lists with their markers and first
    numbers, tables with their lines, fills, widths and merged cells,
    links from the page's own place), however loosely the page is
    written (paragraphs, items and cells left open) and with the CSS a
    tag, a class or an id names. Written as Cocoa's HTML writer does:
    the same classes, tags and white space, equal line for line to
    what NSAttributedString writes of the same document under each
    Styling and for XHTML (but for the generator's name, exact colors
    where Cocoa's drift, and a right indent, a line height and a
    list's first number, which Cocoa drops and we keep). The first
    change to a page asks whether to duplicate it, as for a Word
    document. Since round 122 a page's pictures show, as a Mac's
    TextEdit shows them: each at its file's own size whatever the
    page says (Cocoa's way; a picture at twice the dots at half), from
    a file beside the page or written into it; such a document is
    saved as rich text with attachments, as on a Mac (which offers no
    web page for one either). HTML 4.01 and XHTML 1.0 Transitional are
    written as Cocoa writes them (a font element with face, size and
    color around each stretch of one font, u and s, align on a
    paragraph), equal line for line. Since round 123 its menus have
    more of a Mac's: Edit ▸ Insert (Line Break, Paragraph Break, Page
    Break: a page break starts a page in Wrap to Page and on paper,
    and is RTF's \page), Find ▸ Select Line… (⌘L: TextEdit's own
    panel; "12", "3-5", "+2"), Format ▸ Font ▸ Kern (Use Default, Use
    None, Tighten ⌥⌘[, Loosen ⌥⌘], stepping as AppKit steps),
    Ligatures, Baseline (Use Default, Superscript, Subscript), Copy
    Style ⌥⌘C and Paste Style ⌥⌘V, Format ▸ Text ▸ Writing Direction
    (a paragraph's and a selection's), Hide Ruler ⌘R (the ruler alone:
    round 127 put right that the format bar went with it), Copy Ruler ⌃⌘C and Paste Ruler ⌃⌘V; each kept in RTF,
    Word, OpenDocument and web pages as Cocoa keeps it, and Wrap to
    Page in the RTF itself. Not there, because Qt Quick can't draw
    them in a window: Raise and Lower, Outline (a file's are kept).
    Since round 125 the document's own rows are there: View ▸ Actual
    Size ⌘0, Zoom In ⇧⌘. and Zoom Out ⇧⌘, (twice or half at a step,
    a quarter to sixteen times, as a Mac's TextEdit steps; the text
    wraps at what the window then holds, the ruler's marks follow,
    pages grow and shrink in Wrap to Page), View ▸ Use Dark Background
    for Windows (in Dark only, as on a Mac: off, the text is on white
    with its true colors while the bars stay dark; for every window,
    and kept), Format ▸ Prevent Editing and Allow Editing (the text
    read, selected and copied, nothing changed: the bar and the
    ruler's markers dim, the rows that change text gray out), File ▸
    Revert To ▸ Last Saved (asked first when there are changes).
    Read-only and the zoom are kept in RTF as Cocoa keeps them
    (\readonlydoc1, \viewscale; Cocoa reads ours as ReadOnly 1,
    ViewZoom 200), and a read-only document opens without its ruler,
    as a Mac's. Short of a Mac: Prevent Editing isn't undone by Undo;
    no pinch to zoom; Revert To has no earlier versions (a Mac keeps
    them); a white page's colors in Dark are ours, unmeasured.
    Since round 140 the Format menu has a Mac's Highlight, Spacing…
    and List…. Format ▸ Font ▸ Highlight puts a highlighter on the
    selection (or on what is typed next) and takes it off again, as
    AppKit's does: the words in the scheme's ink over a pale rounded
    box the line's whole height, 1.7 points past the words each side,
    its corners a fifth of its height, in the accent color (ours) or,
    from a file, purple, pink, orange, mint or blue, each in the
    colors AppKit draws it in Light and in Dark (measured from its
    own drawing, in sRGB); written as Cocoa writes one
    (`\AppleHighlight-1`, `\AppleHilightClrSch-2`), on paper too.
    Format ▸ Text ▸ Spacing… is AppKit's Spacing sheet, laid out by
    its own views' frames: a line's height so many times its own, in
    points exactly (=) or at least (≥) and at most (≤), the room
    between lines, and before and after the paragraph, each with its
    stepper; Format ▸ List… its List Options sheet: what is written
    before and after the marker, the marker, the number a list starts
    at, and "Prepend enclosing list marker" (2.1, 2.2 under 2., kept
    right as items come and go). All of it is read and written as
    Cocoa does in RTF (`\sl-400`, `\slminimum`, `\slmaximum`,
    `\slleading`, `{\*\levelmarker (\{decimal\})}`,
    `\levelprepend`), and where the format has it in Word's and
    OpenDocument's (an exact or least line height, the room between
    lines in .odt, a number's prefix and suffix, the levels over it);
    a page (.html) keeps a line's height; a highlight goes into those
    three as its colors. Short of a Mac: no color scheme but the
    accent's can be chosen here (a Mac's menu has only that one too;
    the others come from files and stay); Return ends a highlight (a
    Mac carries it on to the next paragraph); a paragraph with
    several line settings at once draws one of them (the exact
    height, else the multiple, else the least, else the room between
    lines; "at most" alone draws nothing) and keeps the rest for the
    file; the List pop-up has the marks and numbers Qt draws (a Mac's
    has ▫ ⁃ ✓ ◆, numbers with a zero before, and other scripts'
    numbers: a file's are kept, ▫ and ◆ drawn as ▪, ⁃ and ✓ as •);
    what is round a bullet is kept and not drawn; the sheets' colors
    are the Link sheet's (theirs weren't seen: AppKit's hosted
    controls don't draw off screen). Still
    not there: Outline (Qt Quick draws none),
    Allow Hyphenation (Qt has none), Make Vertical Layout, Rename…,
    Move To…, Show Spelling and Grammar's window, Substitutions'
    panel, Speech.
    Since round 141 a document has its paper, and the Font menu its
    Styles…. File ▸ Page Setup… (⇧⌘P) opens the system's Page Setup
    panel, laid out by the frames of macOS 27's own (663 by 261: the
    paper at the left, the way up it is, with the edge a printer
    leaves bare in dashes and a figure that grows and shrinks with
    the scale, ours the bowl where a Mac has its dogcow; Format For,
    Paper Size, Orientation and Scaling in a box at the right; Cancel
    and OK). The paper is the document's: Wrap to Page shows its
    pages, Export as PDF writes them, the Print panel starts on it,
    and it is kept as Cocoa keeps one (RTF's `\paperw\paperh`, none
    for US Letter, wider than tall on its side; Word's `w:pgSz`,
    OpenDocument's page layout); a file that names none is on US
    Letter, as Cocoa reads it, and a new document on A4 or US Letter
    by the system's measures. Scaling lays the page out on a paper
    that much larger or smaller, margins and all, and prints it down
    or up onto the real one; no file keeps it (a Mac's neither).
    Format ▸ Font ▸ Styles… is AppKit's Styles sheet by its own
    views' frames: Document Styles steps through the styles the
    document has (first, back, the one where the selection is, on,
    last), each shown as a word in it over what it is ("Helvetica
    Bold 18.0"); Favorite Styles has Default, Bold, Italic, Struck
    through and Underlined and the user's own, made by Add to
    Favorites on AppKit's Add Style sheet (a name, and whether the
    font and the ruler are part of it) and kept for every document;
    Apply puts the one shown on the selection (one step for Undo),
    Select chooses the next stretch in it, Done or Escape closes.
    Short of a Mac: Format For has only Any Printer (the paper is
    the document's, not a printer's) and no help button; the papers
    are the nine we name (no custom sizes; a file's other paper is
    kept and shown as Other); Scaling goes from 25 to 400 (a Mac's
    from 1 to 1000), and what a Mac's Wrap to Page does with it
    wasn't seen (Page Setup is off in a TextEdit that isn't in
    front); a file's own margins aren't used (an inch all round, as
    before); a paper changed isn't taken back by Undo; the panel's
    colors are the Print panel's. Styles: no Outlined or Shadowed
    favorite (Qt Quick draws neither); Select chooses one stretch at
    a time and only among the document's styles (a Mac chooses them
    all at once, by family, font, style or ruler on a sheet of its
    own: Qt's text has one selection); a favorite's name that is
    taken by one of the user's replaces it unasked, and the five
    that come with it can't be removed or renamed; Remove from
    Favorites removes the one shown (a Mac asks which); what a Mac's
    Default holds wasn't seen (ours: the font Settings name and a
    plain left-aligned ruler); the box a style is shown in is drawn
    as the document's paper.
    Since round 122 a document has
    its properties: File ▸ Show Properties (⌥⌘P) opens TextEdit's own
    Document Properties panel, laid out by the frames in its nib
    (Author, Organization, Copyright, Title, Subject, Keywords as
    tokens, Comment, and for plain text the line saying they aren't
    saved); they are read from and written to RTF's info group as
    Cocoa writes it, a Word document's and an OpenDocument text's
    properties and a page's title and meta elements (each checked
    both ways against Cocoa), and Settings ▸ New Document ▸
    Properties names a new document's author, organization and
    copyright. File ▸ Open Recent lists the ten documents last opened
    or saved, with Clear Menu (in Preview too). TextEdit's Settings
    now stand as its own nib has them on both tabs: what is in the box
    is small controls in 11 (it was 13), the second tab's rows and
    pop-ups where a Mac's are (they had been measured from a picture
    shown smaller than it was). Short of a Mac here: a picture that
    isn't there is left out (a Mac shows a broken-picture mark); one
    on the network isn't fetched (a Mac's fetches it); where a link
    runs through several fonts Transitional has the link inside each
    font (Cocoa the fonts inside the link); a property changed isn't
    undone by Undo; the Properties panel is one to a window, in the
    session's frame, its tokens' color ours; Open Recent's rows have
    no icons (the shell's menus draw none) and other apps don't see
    what was opened; Web
    Archive isn't there; the page's scripts, forms and whatever its
    CSS says by more than a tag, a class or an id are left out.
    Short of Word's and LibreOffice's here: no headers, footers, comments,
    columns or page breaks (a page's end is a paragraph's); notes sit
    at the end, not at the foot of their pages; headings' numbers
    (an outline's) aren't shown; a style's
    name isn't kept, only its look, so saving writes plain paragraphs;
    a table style's banding and the lines it gives a heading row
    aren't drawn (a cell's own lines and the table's are), and a
    double line is a single one; exact line heights are single; tab stops are left
    ones; small capitals are plain; a picture shows at its file's own
    size, not the document's; a table in a cell comes as a line per
    row; a link to a place in the document looks like a link and goes
    nowhere; fonts the system lacks (Calibri, Cambria) show in the
    nearest it has.
    Short of a Mac's: no
    styles (an RTF's are passed over on reading); only RTF, Word (.docx), OpenDocument (.odt), web pages and plain text (no
    .doc); a document is
    saved when asked, not by itself, and has no versions; it prints
    since round 64 (gap 21) but has no page setup or header and footer;
    no font panel, kerning, baseline or outline, no
    Other… for line spacing, no ✓, ⁃ or custom list markers (they read as
    the nearest we have), tab stops are all left ones, no title-bar menu
    to rename or move a document, no tabs; selected text takes the
    text's own color, losing its colors while selected; the mapping of
    colors in Dark is a plain turn of lightness, not Apple's own curve,
    which wasn't measured; the Find bar is from memory, not
    measured (opening a Mac's would have taken the keyboard); the light
    colors aren't measured. Since round 57 it has its Settings
    (TextEdit > Settings…, ⌘,), a Mac's window by measure with what ours
    does: a new document's format, window size and fonts, the ruler, RTF
    shown as code, ".txt" added on saving, and the encoding of plain
    text (Change… opens our Fonts
    panel since round 63; a Mac's HTML options since round 121 and
    its properties since round 122). Since round 91 TextEdit and Notes check
    spelling as it is typed, as a Mac does: red dots under a word the
    system's dictionaries don't have (not while it is still being typed),
    the shortcut menu on one starting with up to five guesses, Ignore
    Spelling and Learn Spelling; Edit ▸ Spelling and Grammar ▸ Check
    Spelling While Typing and TextEdit's Settings switch it. The words
    are judged by KDE's Sonnet over hunspell (`kit/spelling.h`; English
    comes with the packages, other languages' dictionaries are the
    system's to add) and only words in Latin letters are asked about.
    Short of a Mac's: no grammar, no Correct Spelling Automatically, no
    Show Spelling and Grammar window, one language
    at a time (the system's, else English), nothing for Hangul, kana or
    Chinese. Since round 92 the Edit menu of both has more of a Mac's:
    Spelling and Grammar ▸ Check Document Now (⌘;) selects the next
    wrong word, going round to the top; Substitutions ▸ Smart Quotes
    and Smart Dashes curl " and ' as they are typed and make a long dash
    of two hyphens (TextEdit: for the window, starting as Settings' three
    new boxes say, rich text alone to begin with, as a Mac's; Notes:
    kept, and never in monostyled text); Transformations ▸ Make Upper
    Case, Make Lower Case and Capitalize change the selection, or the
    word the insertion point is in, each letter keeping its look; and
    TextEdit has Paste and Match Style (⌥⇧⌘V) and its Find rows in a
    Find submenu with Find and Replace… (⌥⌘F), Use Selection for Find
    (⌘E) and Jump to Selection (⌘J) (`kit/typing.h`). Short of a Mac's
    there: no Smart Links, Data Detectors, Text Replacement or Smart
    Copy/Paste, no Show Substitutions window, no Speech, no Insert,
    three hyphens are a long dash and a hyphen, Undo after a
    transformation leaves nothing selected, and Settings' second column
    is placed by eye. Since round 82 Format has Wrap to Page (⇧⌘W,
    then Wrap to Window), and Settings "Wrap to page" for new documents:
    the text is laid out in pages of the paper's size (A4 where the
    system measures in centimetres, US Letter otherwise) with an inch
    of margin, from the window's left edge, 5 apart, a hairline box one
    out from each page's text and nothing else to mark a page in Dark,
    as measured from macOS 27's TextEdit; the ruler starts at the text.
    Short of a Mac's: switching forgets Undo's history (the page's
    margins are part of Qt's document, and are set with Undo off so
    that Undo can't take them back); the paper is the locale's, not the
    printer's or the document's; a document doesn't keep that it was in
    pages (a Mac's RTF does, `\viewkind1`); Light's colors are ours.
    Activity Monitor is measured from macOS 27's
    (each tab, a chosen row, a process's inspector and the quit alert, in
    Dark): the toolbar 52 tall with Quit and Inspect in one capsule, the
    views' pop-down, the five tabs 74 each and the search; the processes
    in rows 24 tall, every other one a shade lighter, under headings that
    sort and whose rules drag; and under them the box in three panes. It
    reads the kernel every five seconds (one, two or five by the View
    menu): each process's share of a processor, processor time, threads,
    wake-ups, its own memory, what it read and wrote, what its TCP
    connections sent and received, whether it holds the computer awake,
    and an energy impact made of its processor share and wake-ups as a
    Mac makes one; the kernel's own threads are one row, kernel_task; a
    process running an app's file has the app's name and icon. The panes
    show the processor's shares with its load drawn, memory (used, cached,
    swap, and apps', wired and compressed) with its pressure drawn, the
    energy all take, the disks' and the network's traffic with a graph of
    counts or of bytes. A view lists all processes, mine, the system's,
    other users', active, inactive or the selected ones; the search keeps
    those whose names hold what is typed. Quit (⌥⌘Q) asks in a Mac's
    words, Quit or Force Quit, and for another user's process an
    administrator's password; Inspect (⌘I, Return, two clicks) opens a
    window on the process: the file it runs (shown in Files by the
    arrow), its parent (a link to the parent's inspector), group and
    user, its memory, its counts and its open files. Short of a Mac's:
    no Kind, % GPU or GPU Time, Ports, 12 hr Power or App Nap columns
    (nothing here counts them; a GPU's per-process time could be read
    from DRM's fdinfo and isn't yet); since round 90 View ▸ Columns
    shows or hides each of the tab's columns, kept for next time, and
    since round 95 a right click on the headings has the same list; the
    network columns count TCP only (UDP, so most of
    HTTP/3, isn't credited to a process: the kernel says only what each
    TCP connection carried) and only for the user's own processes, and
    what a connection carried between two readings before closing is
    lost; other users' processes say nothing of their disk bytes; the
    energy tab lists processes, not apps with their helpers folded in,
    and has no battery pane on a laptop; memory pressure is drawn as the
    share of memory in use, not Apple's own measure; no All Processes,
    Hierarchically, Windowed or GPU Processes or Applications in Last 12
    Hours; no Sample, spindump or diagnostics, no Send Signal, no CPU
    Usage, CPU History or GPU History windows, no graph in the Dock;
    one process chosen at a time; the inspector leaves out Sample,
    hangs, ports, Mach messages and system calls, and grows from its
    middle on its files tab, not downward; the password prompt names
    the command (`kill`), not Activity Monitor; closing the window ends
    the app (a Mac's stays in the Dock); the light colors and the
    front window's look aren't measured. Terminal is Konsole dressed as
    one since round 52: it goes by the name Terminal in the Dock, the menu
    bar and Search; its windows open 120 by 30 in macOS 27 Terminal's own
    default profiles, Clear Dark in Dark and Clear Light in Light (their
    stored colors, all sixteen and the text's, the background letting a
    little through), in the fixed-width font at a Mac's 12 points with a
    gray block that doesn't blink; no toolbar; the title a Mac's has (the
    user, then the program), without Konsole's name after it; its menus
    Shell, Edit and View as Terminal names and orders them; tabs once
    there are two, sharing the window's width. Short of a Mac's: it is
    still Konsole (its Settings menu and dialogs, split views, plugins
    and bookmarks are KDE's, in our widget style; since round 53 its
    chords read as a Mac's, ⌘N and ⌘T, and its settings are the app
    menu's Settings… on ⌘,); ⌘Q closes one window, as Konsole has it; bold
    colored text takes the bright color as well as the bold face; no
    selection color of the profile's; the font is JetBrains Mono, not SF
    Mono, and its lines stand a point taller; no title's folder icon and
    no size in the title; no Clear's glass (a plain blur at 95%); no marks,
    no inspector, no window groups; a user's Konsole settings from before
    keep their own profile if they named one. Archive Utility is Files
    since round 54: opening an archive, in Files or from any app, expands
    it beside itself (the one item it holds, or a folder named for the
    archive; a taken name gets a number), with no window but the progress
    window when it is long, where it can be stopped; zip, tar and its
    compressed kinds, 7z, rar, cpio, a lone gzipped file. Since round 66
    a zip closed with a password (AES or the classic kind) is asked
    about (since round 68 by an alert of ours with a password field),
    asked again when the password is wrong, and expanded. Short
    of a Mac's: a 7z or rar with a password is refused (libarchive opens
    neither); a
    zip's names in an old non-UTF-8 encoding come out wrong; no settings
    (where to put things, what to do with the archive after). Font Book
    is measured from macOS 27's (the three views, a typeface's page, the
    info pane and a font file's preview, in Dark): 1000 by 650 with the
    sidebar 150 wide down its side (All Fonts, My Fonts, the languages
    the user reads, collections, Fixed Width), the toolbar's view switch,
    size slider with the info button, and search; typefaces as cards 115
    square with the letters that stand for each in its own face (Aa, or
    its own script's), as samples one under another, or as a list under
    Typeface, Styles and Format that opens to a typeface's styles; a
    typeface's page with its styles' pop-up, its alphabet and every
    character it draws in boxes, or a sample of each style; the info pane
    with what it can write, its names, copyright, license, embedding,
    format, glyph count, file and version, read from the files. A font
    file opens in a preview 500 by 432 with Install, which copies it into
    the user's fonts; File > Add Fonts to Current User… and a drop on the
    window do the same; a user's typeface is removed to the Trash after
    asking, the system's are locked. Collections are made, named, filled
    from a typeface's menu, and deleted; search takes every word in
    names and styles; letters typed choose a typeface; the views, sizes,
    place, info pane and collections are kept. Short of a Mac's: no
    Activate and Deactivate, no downloadable fonts, no duplicates or
    validation, no Export or Print, no custom sample text, no filter bar,
    no smart collections of one's own (Fixed Width is the only one), no
    tabs or second window; "Designed For" isn't told apart from "Also
    Supported" (one list, fontconfig's); the repertoire lists characters,
    not glyphs without one; fixed-size bitmap fonts aren't listed; a
    typeface is dragged nowhere (collections fill from the menu); the
    sizes at the slider's ends, the chosen card's look, the front
    window's colors and all the light ones are ours, not measured;
    closing the window ends the app. Disk Utility is measured from macOS
    27's (a volume's page and a disk's, both listings, the Erase and First
    Aid sheets and the Info window, in Dark): 1099 by 518 with the sidebar
    256 wide (Internal, External, Disk Images; only volumes, or every
    device with its volumes under it, by the View button or ⌘1 and ⌘2), a
    toolbar 66 tall of round buttons over their names, and the page: the
    disk's picture, its name and kind, its capacity in a box, a bar of
    what is on it (used and free for a volume, its partitions in colors
    for a disk) with a legend, and the table of two columns. It reads
    UDisks2 and does everything through it: Mount and Unmount, Eject (the
    mark in the sidebar, ⌘E: an image is detached, a drive powered off),
    First Aid (asks, unmounts, checks, repairs if it must, mounts again,
    with what it did under Show Details), Erase (a name and a format, and
    for a whole disk a scheme, GUID or Master Boot Record; the new volume
    is mounted), Get Info (⌘I: a window of rows as a Mac's), File > Open
    Disk Image… (⌥⌘O, or opening an ISO or raw image from Files: its
    volumes are mounted), and an encrypted (LUKS) volume asks for its
    password on Mount and is locked again on Unmount. Since round 66 a
    volume is renamed where it stands in the sidebar (Return, a click on
    the name of the one chosen, or Rename in File and the shortcut menu:
    it is unmounted, named and mounted again, so it is found under its
    new name; a name is cut to what its file system carries, FAT's in
    capitals) and File > New Image > Blank Image… (⌘N) makes a disk
    image on a Mac's small Save sheet (Save As and Where, with any other
    folder from Files' panel, over the volume's name, the size as typed
    ("100 MB", "1.5 GB"), the format and the partition map): a file of
    that size whose blocks are taken as they are written, opened, given
    its volume and mounted; a file of that name is asked about first, one
    that is open is refused, and a prompt dismissed leaves no file. What the system
    runs from can be looked at and nothing else, and so a disk that LVM,
    a RAID, a ZFS pool or a mounted Btrfs set stands on. Short of a Mac's: no
    Volume (+ and −), Partition or Restore, and their buttons are left
    out rather than drawn dead; no image from a folder or from a disk, no
    converting or resizing one, no RAID; a new image is a raw file named
    `.img` (no encryption, no sparse bundle), its Save sheet is 60 wider
    than a Mac's small one and has no Tags; Erase has no Security Options
    and makes no encrypted volume;
    First Aid checks volumes only (not a disk's partition map) and not the
    volume the system runs from, which a Mac checks live; opening a disk
    image asks for an administrator's password (UDisks2's rule for loop
    devices since 2025, left as it is) and shows Disk Utility's window,
    where a Mac mounts it silently; a volume's name is its label
    ("Untitled" without one), APFS's containers and snapshots have no
    like here (a Btrfs volume's subvolumes aren't shown), LVM's volumes
    stand alone among the internal ones; S.M.A.R.T. says Verified,
    Failing or Not Supported from UDisks2's flag alone; the disks'
    pictures are ours, three kinds (inside, plugged in, image); the front
    window's colors and all the light ones are ours, not measured;
    closing the window ends the app, as a Mac's does. **Notes**
    (round 61, `notes/`) is ours: the folders, the list of a folder's
    notes under Pinned and the dates, and the note, with a title, headings,
    monostyled text, bulleted, dashed and numbered lists, checklists,
    block quotes and bold, italic, underlined and struck text; each note
    is a Markdown file under `~/.local/share/ambrosia/notes`, written as
    it is typed; Recently Deleted keeps a note thirty days. Since round
    62 ⌘F finds in the note (a bar over it, with Replace), a note is
    dragged onto a folder, a note made, changed or removed by another
    program shows at once, and monostyled text keeps its bold. Since
    round 99 a note holds links and pictures: a web address typed and
    left becomes a link, Edit ▸ Add Link… (⌘K) makes one of the
    selection or changes the one the cursor is in, a click opens it and
    a right click offers Open, Copy, Edit and Remove; a picture is
    pasted, dragged in from Files or chosen by Edit ▸ Attach File…
    (⇧⌘A), shown as wide as it is or as its paragraph, opened by two
    clicks, and its first shows small in the list's row; pictures are
    files in the store's `.attachments`, a link is `[words](where)` in
    the Markdown. Since round 101 a note opens in a window of its own
    (two clicks on it in the list, Window ▸ Open Note in New Window, or
    the list's right click): the note under a bar with the lights, the
    Format group and a More button, the window named for the note; what
    is typed in it shows in the main window as it is written and the
    other way round; deleted, the note takes its window with it, and
    moved, pinned or recovered it keeps it; the main window can be
    closed with such windows open and comes back by Window ▸ Notes
    (⌘0) or a click in the Dock; the windows open when the session ends
    are open again at the next login. Since round 108 a note holds
    tables: Format ▸ Table (⌥⌘T) or the bar's button puts one of two
    rows and two columns where the cursor is; Tab goes to the next cell
    and ⇧Tab back, Return to the one below, each making a row past the
    last (Return in an empty last row takes it away and leaves the
    table), ⌥Return is a new line in the cell; the cell being typed in
    has Notes' yellow round it, and cells dragged over are selected as a
    rectangle of them; a handle over the cursor's column and one beside
    its row select it and then open a menu (Add Column Before, Add
    Column After, Delete Column; Add Row Above, Add Row Below, Delete
    Row), as ⌥⌘ with the arrows add and a right click offers; Format ▸
    Convert to Text makes its rows paragraphs with tabs between the
    cells; cells copied are pasted elsewhere as a table, and are rows of
    tabbed text to other apps; it is Markdown's table in the note's
    file, and lines on paper. Short of a Mac's: a table's columns are
    alike and as wide as the note allows (no dragging a column's edge, no
    scrolling a wide table sideways: twelve columns at most), rows and
    columns aren't moved by their handles, cells pasted over cells go
    into the first as text, a cell holds no lists and no headings, Undo
    after a row or column is taken away leaves the cursor at the note's
    top, no Table Direction; the table's look (lines, corners, handles,
    the room in a cell) is from memory, not measured; no scans or drawings, and
    of attachments only pictures (no PDFs, no files of other kinds, no
    link previews, no links to other notes); a picture has no small
    size, no name of its own (Preview's title is its file's) and no
    rounded corners, and stands hard against the lines around it; the
    Add Link card is our card, not a Mac's popover at the selection;
    no highlight colors; no gallery view, tags, smart folders, folders
    inside folders, locked or shared notes; a note's own window has
    our size and bar (a Mac's were not measured: its Notes isn't ours
    to open), no Float on Top (a Wayland window can't ask to stay
    above), and what is typed shows in the other window half a second
    after the typing stops, not letter by letter; nothing is synced; a file another program changes in place
    (not by way of a new file, as editors save) is seen when the window
    next comes forward; a paste from another app comes in as text alone;
    the Find bar is TextEdit's, not measured (a Mac's can't be opened
    from behind); the front window's colors and all the light ones are
    ours, and Notes' Settings window was not measured; closing the
    last window ends the app, where a Mac's stays in the Dock. Stand-ins,
    in Breeze's dress, under a Mac's name since round 54 where it has
    one for them (`session/mac-names`): Spectacle as Screenshot, Info
    Center as System Information; Ark keeps its name, for looking inside
    an archive; Discover (App Store) and Firefox (Safari) keep theirs.
    Reminders is ours since round 130 (`reminders/`): the smart lists
    as tiles (Today, Scheduled, All, Flagged, Completed) over My Lists,
    a list's reminders under its name, each with its notes, the day and
    time it is due, a flag, a priority; a list is an iCalendar file of
    VTODOs. Since round 131 a banner says when one falls due (the
    same program run with `--watch` from login: Complete, In an Hour,
    a click opens Reminders; a day's reminders at the hour the Settings
    name). Since round 134 a reminder with a day comes round again
    (Daily, Weekdays, Weekends, Weekly, Biweekly, Monthly, Every 3 or
    6 Months, Yearly, as a Mac names them; an RRULE in the file):
    ticked, it is due the next time that hasn't passed and leaves a
    done one behind; its row says how ("Today, ↻ Daily"); and
    Reminders' icon in the Dock wears the count of what Today holds.
    Since round 139 several are chosen at once (a click with ⌘ or
    ⇧, ⇧ with the arrows, ⌘A) and ticked, flagged, dated, moved or
    deleted together; rows drag: between two (a line says where; the
    list's order is its file's), onto one (under it), onto a list in
    the sidebar, from one list to another in All; a reminder has
    **subtasks** (Edit ▸ Indent Reminder ⌘], Outdent ⌘[; RELATED-TO
    in the file; one level, as a Mac's): they stand in under it, a
    button at its row's end puts them away (View ▸ Show and Hide All
    Subtasks ⌘E ⇧⌘E), ticked it takes them with it, deleted it asks
    first as a Mac words it; and **tags** (the file's CATEGORIES):
    typed in a title with a # before them or on the card, shown after
    the day under the title, Edit ▸ Tags, and "Tags" in the sidebar
    with a button for each that shows what has it. Reminders are cut,
    copied and pasted as their titles, a line each.
    Short of a Mac's: no hourly or custom repeat, no
    early reminders, places, sections, pictures or links; one tag's
    view at a time (a Mac's takes several, any or all) and a tag isn't
    renamed; in the smart lists a subtask stands by itself, and a
    parent that repeats leaves its subtasks as they are; rows don't
    drag onto a smart list (for its day or flag) or out of the window,
    and a copied reminder is its title alone; no shared
    lists, groups, templates, Urgent, columns or printing; a date isn't
    read out of the words typed; the lists are this computer's (a
    CalDAV account could hold the same files' VTODOs). Its sizes are a
    Mac's, read from its window; its colors are not measured (a sheet
    stood over that window and faded it): the grounds are near what
    was read, the tiles the faded ones as seen, Light ours; the info
    card, the list sheet and the Settings window are ours in a Mac's
    manner.
    **Calendar is ours since round 132** (`calendar/`, ambrosia-calendar):
    the window as macOS 27's by its frames and pictures: a bar with the
    calendar list's button, Add Event, the four views on a sliding pill
    and Search; the title (the month bold, the year light) with ‹ Today ›;
    by Month (six weeks, today on a red disc, whole-day events as bars
    across their days, timed ones as a dot, title and time, "2 more…"),
    by Week and by Day (the days' names, an all-day row, the hours
    scrolling under a thick rule, events as blocks side by side where
    they overlap, a red line at now; by Day a panel with a small month
    and what is chosen), by Year (twelve small months, their names red);
    the calendar list slides in at the left (a box in each calendar's
    color to show or hide it, names changed in place, a small month).
    An event has a title, a place, notes, whole days or times, a repeat
    (every day, week, two weeks, month, year; until a day), an alert
    (since round 133: a Mac's choices, from "At time of event" to two
    days before; for whole days at nine that morning, or days before)
    and a calendar, on a card beside it; it is made by two clicks on a day or
    an hour, by dragging down the hours, by ⌘N or +; dragged to another
    day or time, lengthened by its foot; a change to one that repeats
    asks "Only This Event" or "All Future Events" as a Mac does, and so
    does Delete; ⌘D duplicates; every change is written at once and can
    be undone. Search lists what is found down the right side. Each
    calendar is an iCalendar file of VEVENTs in
    `~/.local/share/ambrosia/calendars/` (what a file holds that isn't
    understood is kept; a .ics opened with Calendar, or File ▸ Import…,
    becomes a calendar of its own). Since round 133: an alert comes as
    a banner that stays until answered (the same program run with
    `--watch` from login: Snooze brings it back in a quarter of an
    hour, a click opens Calendar on the event's day), new events take
    the alert the Settings' Alerts page names; ⌘X, ⌘C and ⌘V take the
    chosen event up and put it down on the day clicked on (which
    tints); by Year a day with events is shaded, the more the deeper;
    and Calendar's tile says today's date in the Dock, in Search, in
    Force Quit and on its banners (the day's number drawn as strokes,
    a tile for each day of a month in the icon theme). Since round
    138: reminders with a day show among the events (the calendar
    list's Other ▸ Scheduled Reminders, while Reminders has lists): a
    line with a circle in its list's color, at its time or among what
    lasts the day; a click on the circle ticks it in Reminders' own
    file (Edit ▸ Mark as Completed, ⇧⌘C; one that repeats comes due
    again), two clicks open Reminders, View ▸ Show Completed Reminders
    keeps the done ones in sight; a time written for another time
    zone is shown as it is here, by the system's zones (an event that
    repeats keeps its hour where it was written when only that place
    changes its clocks; Windows' zone names are known), and a time
    made here is written for this computer's zone; File ▸ Export
    writes the chosen event, or the calendar chosen in the list, as
    an .ics on a Save panel; Settings ▸ Advanced has a Mac's "Show
    week numbers" (by month at each week's left, by week over the
    hours' gutter; ISO 8601's where weeks start on a Monday) and "Show
    events in year view"; by Year a click on a day lists what it
    holds on a card beside it (a click on one shows it in its day);
    and View ▸ Go to Next and Previous Occurrence (⌘] and ⌘[) step
    through the times an event that repeats comes round. Short of a
    Mac: one alert is set from the card (more in a file are told of
    but not shown), no Custom… alert, no sound with it, Snooze has
    one length, no "time to leave"; no invitations (no Inbox), no
    travel time, attachments or video calls; no accounts (CalDAV,
    iCloud, Google) nor subscribed calendars, birthdays or holidays of
    its own; a reminder isn't made, changed or dragged from Calendar
    (two clicks open Reminders, not on that reminder), and one that
    repeats shows at its next time only; no "Turn on time zone
    support" (no zone to view the calendar in, none of its own on an
    event's card: an event from elsewhere, once changed, is written
    for here), no VTIMEZONE is written with a zone's name, and a zone
    the system doesn't know is taken as said there; of
    repeat rules only those above are made (a file's weekdays, "second
    Tuesday" and counts are followed; stranger ones show by their
    plain part and say Custom); no Quick Event from typed words, no
    week numbers in the small months, no printing, no Calendar
    Archive; an event cut or copied is
    Calendar's own (not on the clipboard other programs read); one is
    chosen at a time; where
    an icon is asked of the theme by the app's name alone (another
    launcher, an Open With list) the tile says 17 (the ⌘Tab strip
    shows today's while Calendar runs: its window's own icon). An
    event's look (bars, lines, blocks) and its card are ours in a
    Mac's manner (the Mac's were not looked at); Dark's grounds, lines
    and inks are a Mac's from a window not in front; Light is ours.
    **Photos** (round 135, `photos/`, `ambrosia-photos`): the
    pictures under the Pictures folder (or the folder its Settings
    name), where they lie: nothing is copied into a library. One
    window in the frame Calendar's was measured to: the sidebar
    (Library; Favorites, Recently Saved, Screenshots and Hidden while
    each holds something; the albums; the folders the pictures lie
    in), and beside it the row's pictures as a grid a hair apart that
    runs to the window's top under the bar, oldest first and opened at
    its end, the days in view said over its top; the library also by
    Months and by Years, on cards (a click on a year shows its months,
    on a month its days). The bar's slider sets how many go across
    (⌘+ ⌘−); View ▸ Aspect Ratio Grid (⌥T) shows them whole, not
    square. A click chooses (⌘ one more, ⇧ a run; the arrows move it),
    two clicks, Space or Return open a picture large (the arrows the
    one before and after; the slider, a pinch, ⌘ and the wheel, or Z
    zoom; Esc back). Favorite (a period, the heart), Rotate (⌘R, ⌥⌘R:
    a JPEG's turning note changed, or its blocks turned by jpegtran,
    nothing decoded where that can be), Hide (⌘L), Delete (to the
    Trash, asked first), albums (⌘N makes one of what is chosen; Add
    to; Delete takes a picture out of the album shown), Copy, Import…
    (⇧⌘I, a drop on the window, or files given to the program:
    copies in Pictures/Imports), Export… (⇧⌘E: copies in a folder),
    Show in Files, Search (a name, a title, a folder, a month, a
    year), and Info (⌘I): a title to give it, its name and day, what
    took it and how (camera, lens, megapixels, size, ISO, focal
    length, exposure) as its file says. Since round 136 the chosen
    pictures are dragged out of the window (from the grid, or the one
    open large): under the pointer the one the drag began on, two
    more askew behind it and how many on a red disc; Files, the
    desktop or another app gets copies (the drag offers nothing
    else: Files and the Dock's Trash now go by what a drag offers,
    so a picture is never moved away or thrown out by a drop), and
    an album's row in the sidebar, ringed while they are over it,
    takes them in. A drag begun on the ground between pictures draws
    a rectangle that chooses what it crosses (⇧ adds to the choice,
    ⌘ turns it over), the pictures moving under it at the top and
    the foot. File ▸ Play Slideshow plays the chosen pictures, or
    the row's from the one chosen, over the whole screen on black,
    each some four seconds, dissolving into the next while it drifts
    (a Mac's Ken Burns), round and round: Space holds it, the arrows
    step, Esc ends it, the pointer moved brings controls up at the
    foot; the screen neither dims nor locks meanwhile. Thumbnails
    kept for pictures gone or changed are swept out. Since round 137
    the films in the folder are there too (MP4, MOV, M4V, MKV, WebM,
    AVI and others FFmpeg knows): in the grid a still of each with
    its length in the corner, a Videos row in the sidebar while there
    are any, "64 Photos, 3 Videos" at the foot; opened large a film
    plays over its still (Space, ⌥Space or the bar at its foot: play
    and pause, how far in, a track to drag along, what is left, its
    sound on or off; the bar goes while it plays and the pointer
    rests); menus and questions say Video, or Item for both; Info
    says its length and size; a film held on its side is shown
    upright. What is said of
    pictures
    (favorites, hidden, titles, albums) is one file,
    `~/.local/share/ambrosia/photos/library.json`; thumbnails are
    made once and kept. Short of a Mac: no Live Photos, a film can't
    be trimmed, turned, slowed or looped and has no volume slider or
    picture-in-picture, a slideshow shows a film's still, no
    editing (crop, adjust, filters, auto enhance: Preview has crop
    and resize), no faces, places or map, no Memories, no duplicates,
    no shared albums or iCloud, no Recently Deleted (the Trash is the
    system's), no smart albums or folders of albums, no keywords or
    captions, no Share menu, no printing, a slideshow has one manner
    and no music and can't be exported, pictures can't be dragged
    into an order within an album or onto a folder, no
    thumbnails strip under an open picture, an import from a camera
    or phone only once it shows as a folder; Export copies the file
    as it is (no size, format or quality to choose); what is kept
    about a picture goes by its path, so one moved or renamed outside
    Photos is no longer a favorite or in its albums; a picture with no
    camera's date is placed by its file's; a GIF doesn't move. The window's
    look is ours in a Mac's manner (a Mac's Photos shows its owner's
    pictures: its window was not looked at; its menus and Settings
    were read from its files).
    Nothing yet for Music or Mail: whether to build or to dress an
    existing program for each is Justin's to say.
26. **Files.** Since round 68 what Files says or asks with no window
    to say it on (a name that can't be used, an archive that couldn't be
    expanded, a zip's password, Empty Trash's question, a disk that
    couldn't be ejected) is a Mac's alert (`kit/AlertWindow.qml`: a card
    260 wide, the app's icon, the words, one wide button or two side by
    side), not Qt's message box with its warning sign; since round 69 it
    stands on the middle of Files' window in front and holds it still
    (the middle of the screen with no window), where a Mac's is a sheet
    on the very window it is about.
    Since round 43 the shortcut menu has Open With (the apps
    for the kind, with their icons), Compress, Make Alias and, on empty
    space, Sort By, which the View menu has too. Since round 80 pictures have
    Quick Actions there (Rotate Left and Create PDF: `FileOps.rotateLeft`
    turns a JPEG by `jpegtran` without decoding it where its size allows,
    any other by reading and writing it again, tags kept;
    `FileOps.createPdf` makes one PDF beside the first picture, a page a
    picture), and the buttons under a preview do them: Rotate Left, and
    More… for both (Markup has nothing behind it and stays dim). Since
    round 88 Convert Image is the third: the window dims and a card asks
    the format (JPEG, PNG) and the size (Small, Medium, Large: 320, 640,
    1280 on the longer side; or Actual Size), and "Convert to JPEG"
    writes the copy beside the picture ("Photo.jpeg", then "Photo
    2.jpeg") and selects it (`FileOps.convertImages`,
    `files/qml/ConvertCard.qml`). Short of Finder's: no HEIF, no
    Preserve Metadata (what a camera wrote is not carried over), a card
    on the window where Finder's is a small window of its own, and set
    from memory, not measured. Since round 89 the toolbar's Share button
    and the shortcut menu's Share list the ways the chosen items can be
    sent on from here: Mail (the system's mail program is handed them),
    Bluetooth (a window asks which device) and whatever else KDE's
    Purpose plugins offer for the kind (Nextcloud, a paired phone, a
    messenger that is installed); what would publish a file to everyone
    at a click (Imgur, YouTube) and what isn't sending (the clipboard,
    Save As, a code to scan) are left out. Short of Finder's: a menu of
    names where macOS 26 has a panel of icons and people; no AirDrop,
    Messages or Notes; the plugin's own window (which device, which
    account) is KDE's, in our frame and controls. Left
    (`docs/finder/PLAN.md`, "Still short of Finder"): Quick
    Actions for anything but pictures (Markup, Remove
    Background, Customize…). Since round 72 a zip being made (Compress) is in
    the progress window as an expansion is, "Compressing “Big”" with how
    much is done and how long is left, and can be stopped, which leaves
    nothing behind; and the View menu has Finder's Hide Sidebar (⌃⌘S: the
    lights then stand at the toolbar's start), Show Path Bar (⌥⌘P) and
    Show Status Bar (⌘/: "120 items, 30.63 GB available", or "1 of 120
    selected"), each for every window and kept. The path bar no longer
    shows until asked for, as on a Mac (a search shows it all the same);
    the status bar is not measured from Finder's (the Mac at hand shows
    none) and has no size slider in icon view. Since round 65 a window has tabs, as Finder's:
    File ▸ New Tab (⌘T), ⌘W for the tab in front and ⇧⌘W for the window,
    ⌃Tab and ⇧⌃Tab (or ⇧⌘] and ⇧⌘[) to step through them, a folder
    opened with ⌘ held or by Open in New Tab, a sidebar place clicked
    with ⌘; the bar under the toolbar (measured from macOS 27's) with a
    close button under the pointer, a plus at its end, tabs dragged
    along it, a tab's own menu (Close Other Tabs, Move Tab to New
    Window), and files held over a tab or dropped on it. Each tab keeps
    its folder, view, history, selection and search. Since round 80
    Window ▸ Merge All Windows brings every window's tabs into the one
    in front, and a tab dragged off its bar goes to the window whose
    toolbar or tab bar it is let go over, or, let go anywhere else, into
    a window of its own. Short of Finder's: no Show All Tabs; the window
    a dragged-off tab gets opens where KWin puts it, not under the
    pointer; a tab moved to another window starts its history again.
    Since round 74 the windows open when
    the session ends are there again at the next login, each with its
    tabs, the tab in front, every tab's view, and where it stood (gap 6),
    as Finder's are: Files writes them down as they change
    (`~/.local/state/ambrosia/files-windows.json`) and opens them when
    it starts. A window the user closes is forgotten; a tab whose
    folder is gone (a disk taken out) is left out, a search comes back
    as the folder it was begun in, and where each tab had been (Back,
    the selection) isn't kept. Plasma, which starts the apps that were
    open again at login, is told to leave Files out
    (`session/xdg/ksmserverrc`). Seen in the test VM. Quick Look's full screen is black with its bar away
    until the pointer moves since round 46. Since round 84 a PDF's page
    is on white paper wherever Files shows it (Quick Look, Get Info, a
    thumbnail), and a page's thumbnail keeps an edge on a white window. Folders are spring-loaded
    since round 47: a drag held over one opens it, and the window is back
    where it was once the drag ends. A sidebar tag's menu
    renames and deletes it since round 44. Opening an archive expands it
    since round 54 (gap 25). Files no longer leaves when a job ends with
    no window open (it did after a drop on the Dock's Trash, taking that
    drop's Undo with it). Empty Trash… is in the app menu since round 55
    (gap 10). Since round 56 Files has its Settings (Files > Settings…,
    ⌘,), laid out as macOS 27's Finder Settings by measure: General (what
    a new window shows, which ⌘N now follows), Sidebar (which items show:
    Movies, Music and Pictures can be added, any other taken out; the
    open windows follow at once) and Advanced (the warning before an
    extension changes, with Finder's Keep and Use buttons; the warning
    before the Trash is emptied; items leaving the Trash after 30 days;
    folders on top when sorting by name; where a search looks first).
    Only what Files does is there. Since round 80 it has Finder's Tags
    tab, laid out by measure: the tags in a box (a click on a chosen
    one's name, or a double click, renames it; its dot opens the colors;
    its checkbox says whether the sidebar lists it; a row is dragged to
    another place, which is the sidebar's order), + for a new tag and −
    to delete the chosen one (asked first), the well of favorite tags
    (the dots a shortcut menu offers: a tag is dragged in from the list,
    and out to take it away; seven fit), and "Tint folders based on
    tags". Short of Finder's: no
    desktop items, no "show all filename extensions" (Files always shows
    them); the 30 days are counted when Files starts and every six
    hours; a tag's checkbox has two states where Finder's has a third
    (a dash, whose meaning wasn't looked into); the new tag's name
    ("Untitled Tag") is a guess at Finder's.
27. **Settings.** What each pane leaves out is in `docs/settings/PLAN.md`
    and `CONTEXT.md` (Next, 7): the trackpad's gesture tabs, scanners,
    VoiceOver, and the sheets still of our own design.

### Feel

28. **Scrolling: a trackpad's momentum and rubber band in every Qt app
    and the shell, seen in the test VM by a made-up trackpad.** Since round 70 a list in
    Files (its Open and Save panels too), Settings, TextEdit, Notes,
    Preview, Font Book, Disk Utility and Activity Monitor follows two
    fingers, glides on when they lift (its speed falling to 0.998 of itself
    each millisecond), gives like rubber when pulled past an end (a pull of
    x in a view d long shows as `(1 − 1 / (x·0.55 / d + 1)) · d`) and
    springs home, and a glide that reaches an end runs over it and comes
    back: DESIGN's numbers (Input). `kit/scrolling.h` does it, one filter
    in each app: Qt Quick on Wayland follows a trackpad and stops dead with
    the fingers (the compositor sends no momentum and Qt makes none), and
    our lists all stopped at their ends. The list under the pointer that
    can scroll the way the fingers went keeps the gesture to its end; the
    scroll bar shows for as long as the list moves. A mouse's wheel is as it
    was. Since round 71 the same reaches what isn't ours: the widget style
    installs it in every Qt app that draws with it (a KDE settings module's
    list, Discover's), and the shell has it by a QML module
    (`org.ambrosia.scrolling`: the emoji picker, Notification Center, a
    stack's grid). A Qt Widgets view scrolls by its scroll bar and can't be
    pulled past its end, but it glides: Terminal's scrollback runs on after
    a flick with the same fading speed. Firefox gives and glides by itself
    (seen: a page pulled down at its top). Left: GTK apps glide their own
    way and glow at an end where a Mac gives; a list that fits its view
    doesn't give at all. Since round 77 fingers put down on the pad stop
    a glide where it is, as on a Mac (a list on its way home from past
    an end goes on home): Qt hears nothing of fingers that don't move,
    so `kit/hold.h` listens for the pointer-gestures protocol's hold
    gesture itself, on Qt's connection, in every app that has the
    scrolling. No real
    trackpad has been tried: the glide and the rubber are DESIGN's and the
    spring home is by eye (home in about half a second), none of it
    measured against a Mac's.
29. **Text.** Inter stands in for San Francisco by decision; how it sets
    (weight at small sizes, emoji, the system's CJK faces) has only been
    compared in Settings and Files. No Chinese, Japanese or Korean font
    comes with ambrosia-desktop: their text shows as boxes anywhere (seen
    in TextEdit, round 50) until noto-fonts-cjk or the like is installed.
    A Mac's fonts by name (Helvetica, Times, Menlo) are fontconfig's
    nearest: Inter, Noto Serif, JetBrains Mono.

## Closed

- **Spotlight / Search (macOS 26 pixel-match, 2026-12-16)**: matched live on `tenet` against `charizard` (macOS 26 @ 2× Retina) across Dark (over Nectar Night) and Light (over Nectar Day) modes for both compact pill and expanded results views. Changes (`shell/Search.qml`): switched from opaque `thick`/`regular` glass to crystal-clear macOS 26 Liquid Glass (`material: "clear"`, `tint: rgba(1,1,1,0.06)` Dark / `rgba(1,1,1,0.34)` Light, bright top/bottom specular meniscus `rimColor` `0.56`/`0.82`, crisp hairline `edgeColor` `0.56`/`0.24`, removed duplicate outer border); exact `640×57 pt` full-pill compact geometry (`radius = 28.5 pt`) and `24 pt` expanded panel corners with `12 pt` `#246EF7` result highlight pill; `26 pt` magnifier at `x = 22 pt`, `26 pt` Regular input text (`leftMargin: 14`). Compact SBS: `out/ref/spotlight/sbs-spot-dark.png`, `out/ref/spotlight/sbs-spot-light.png`; Expanded live renders: `out/ref/spotlight/amb-spot-expanded-dark.png`, `out/ref/spotlight/amb-spot-expanded-light.png`. Deployed live to `tenet`.
- **Control Center (macOS 26 pixel-match, 2026-12-16)**: matched live on `tenet` against `charizard` (macOS 26 @ 2× Retina) across Dark (over Nectar Night) and Light (over Nectar Day) modes. Changes (`design/tokens.ts`, `shell/ControlCenter.qml`, `shell/Glass.qml`, `shell/Overlay.qml`, `shell/icons.js`): resized grid from `60 → 64 pt` cells (`module` radius `30 → 32 pt`, `controlCenter` `44 → 46 pt`, `gap: 12 pt`, exact `14 pt` right margin & `12 pt` top margin below the 30pt bar = `y 42 pt`); replaced giant bounding-box blur region with per-module `blurAreas` so zero ghost blur rectangle surrounds the floating capsules; switched all modules from muddy dark / milky opaque `thin` to crystal-clear macOS 26 Liquid Glass (`material: "clear"`, `tint: rgba(1,1,1,0.06)` Dark / `rgba(0.06,0.08,0.14,0.15)` Light, bright luminous top/bottom specular meniscus via `rimColor` `0.60`/`0.85` & `edgeColor` on `Glass.qml`); crisp white typography & pure white toggle circles with `#246EF7` accent glyphs in BOTH Dark and Light; Now Playing (`140×140 pt`, `radius: 28`) with translucent `44×44` `radius: 12` idle album art placeholder & bold wide `24/28/24 pt` transport triangles; exact macOS 26 Dark Mode `contrast` opposing-crescent symbol (`28 pt`), solid `21 pt` Focus crescent moon (`moonSolid`), `Display` & `Sound` bars with white slider fill, `speakerLow`/`speakerHigh` icons, and translucent circular Display/Audio end buttons. Verified live MAE drop: Dark `29.36 → 24.00/255`, Light `38.15 → 27.82/255`. SBS: `out/ref/control-center/sbs-cc-dark.png`, `out/ref/control-center/sbs-cc-light.png`; diffs: `out/ref/control-center/diff-cc-dark.png`, `out/ref/control-center/diff-cc-light.png`. Deployed live to `tenet`.
- **Menu Bar Dropdown Menus (macOS 26 pixel-match, 2026-12-16)**: matched live on `tenet` against `charizard` (macOS 26 @ 2× Retina) across Dark (over Nectar Night) and Light (over Nectar Day) modes. Changes (`design/tokens.ts`, `shell/MenuView.qml`, `shell/MenuBar.qml`, `shell/MenuBarItem.qml`, `shell/Overlay.qml`): switched menu glass from opaque muddy `regular` to crystal-clear macOS 26 Liquid Glass (`material: "clear"`, `tint: rgba(1,1,1,0.03)` Dark / `rgba(1,1,1,0.24)` Light); exact concentric geometry (`radius: 12 pt` outer corner & blur region, `padding: 5 pt`, `radius: 7 pt` highlight pill = `12 − 5`); exact macOS 26 royal highlight blue `#246EF7` (`oklch(0.577 0.218 261.4)`) for both Light and Dark accents; panel position `x = Math.max(5, itemX − 4)`, `y = 1 pt` (`31 pt` from screen top); icon `x = 11.5 pt` (`16.5 pt` from panel edge), icon-row text `x = 34 pt` (`39 pt` from panel edge), plain-row text `x = 12 pt`, separator `x = 11 pt` (`16 pt` from panel edge, `0.14` white / `0.10` black), shortcut & chevron `rightMargin: 14 pt`, Medium white highlighted text, softer `0.16`/`0.11` active menu bar pill. SBS: `out/ref/menus/sbs-menu-dark.png`, `out/ref/menus/sbs-menu-light.png`; 3× diffs: `out/ref/menus/diff-menu-dark.png`, `out/ref/menus/diff-menu-light.png`. Deployed live to `tenet` (`/usr/lib/qt6/qml/Ambrosia/Theme.qml`, `/usr/share/ambrosia/shell/`).
- **Window Frame / KDecoration3 (macOS 26 pixel-match, 2026-12-15)**: matched at native 2× Retina (`2400×944 px`, `460×312 pt` Active + Inactive windows side-by-side over neutral backdrops) on `tenet`'s GPU KWin against live macOS 26 `NSWindow`s on `charizard` in both Dark and Light modes. Changes (`design/tokens.ts`, `decoration/src/decoration.cpp`, `decoration/src/button.cpp`): fitted exact 2-layer macOS 26 Gaussian shadows across bottom + left + top edges (`window.light` `[[0,18,40,0,0.39],[0,1,4,0,0.03]]`, `window.dark` `[[0,18,40,0,0.69],[0,2,8,0,0.03]]`, `windowInactive.light` `[[0,8,16,0,0.18],[0,2,8,0,0.06]]`, `windowInactive.dark` `[[0,8,16,0,0.39],[0,2,8,0,0.09]]`, RMS < `0.005` alpha); left-aligned Bold `13 pt` window title at `x = 85.5 pt` (`16.5 pt` past zoom light) in macOS 26's muted charcoal/silver active & soft gray inactive colors; elevated Dark titlebar (`#292828` active / `#272626` inactive) and pure white Light titlebar (`#FFFFFF` both active and inactive) with `0.5 pt` bottom divider, top specular rim, and crisp outer hairline; Liquid Glass top/bottom specular meniscus arcs + lower caustic dome glow on lit traffic lights (mode-tuned Light pastel jewel tones matching `rgb(130,209,103)` green within 2/255, Dark `rgb(58,181,50)` within 4/255) and specular rims on Dark inactive lights. Verified native 2× MAE: Dark full-frame `0.77/255` (active shadow `0.42/255`, inactive shadow `0.09/255`), Light full-frame `0.57/255` (active shadow `2.25/255`, inactive shadow `0.48/255`, inactive titlebar `4.39/255`). SBS: `out/ref/window/sbs-window-dark.png`, `out/ref/window/sbs-window-light.png`; 3× diffs: `out/ref/window/diff-window-dark.png`, `out/ref/window/diff-window-light.png`; 2× titlebar zoom: `out/ref/window/sbs-titlebar-zoom2x.png`. Installed to `/usr/lib/qt6/plugins/org.kde.kdecoration3/org.ambrosia.decoration.so` on `tenet` (loads on next login; live KWin untouched).
- **The Dock (macOS 26 pixel-match + full-Dock leftovers closed, 2026-12-15)**: matched live on `tenet` against `charizard` (macOS 26 @ 2× Retina) across Dark, Light, and Magnified states — including exact 1:1 scale (`29.0 pt` tile = `58 px @ 2×`) full-Dock comparisons over identical Nectar Night & Nectar Day wallpapers showing both rounded ends, glass, specular meniscus rim, and Downloads stack. Changes: `4 pt` bottom margin, snug horizontal `endPad` (`14 * proportion`, matching macOS's `8.0/29.0 = 0.276` endPad/tile ratio) & `22 * proportion` corners, symmetric vertical centering of icons & separator (`anchors.centerIn: parent`), zero hover jump when magnification is off, exact raised-cosine magnification curve across ±3 slots (`3.25 * step`), vibrant `4×4 pt` running dots (`#fff @ 0.80` Dark / `#000 @ 0.68` Light, `4.5 pt` inset), `75%`-height crisp separator with `20 pt` symmetric breathing room, unified seamless speech-bubble tooltip (`26 pt` pill + continuous `18×6.5 pt` S-curve caret, `3.0 pt` gap, silhouette MAE `13.78/255`), live Downloads stack tile (`FolderListModel` newest-first showing newest file icon/thumbnail + fanned back layers or `folder-download` when empty), and crystal-clear Light-mode Dock glass fallback (`rgba(1,1,1,0.14)` + symmetric vertical top/bottom specular meniscus rim in `Glass.qml`). Full 1:1 SBS (both ends over Nectar): `out/ref/dock/sbs-dock-full-dark.png`, `out/ref/dock/sbs-dock-full-light.png`; 2× ends zoom: `out/ref/dock/diff-dock-ends.png`; default 52pt: `out/ref/dock/sbs-dock-default52.png`; Tooltip & Magnified: `out/ref/dock/sbs-dock-mag.png`, `out/ref/dock/diff-dock-tooltip.png`. Remaining: `tenet` live KWin awaits next login to load updated `ambrosia-glass` shader (giving full GPU Snell refraction & chromatic saturation boost); Downloads stack fan-out popover, stack sorting/dragging out, and minimized window thumbnails remain tracked under Gap 11.
- **Menu Bar (macOS 26 pixel-match + leftovers closed, 2026-12-15)**: matched live on `tenet` against `charizard` (macOS 26 @ 2× Retina) across Dark and Light modes — exact `30.0 pt` height, `Font.Medium`/`Font.Bold` typography with Inter per-size tracking (`-0.32` menu titles / `-0.15` bold app name & clock, cutting `"File Edit View Tabs History"` cumulative width error >50% and matching `"History"` & `"Helium"` to `0.0 pt`), `y = 18.5 pt` baseline, left logo (`x = 20.0 pt`), app name (`x = 54.0 pt`, `0.0 pt` error), menu gaps (`21.5–22.5 pt`), 4×-matched Wi-Fi (2 bold arcs + wedge dot, `16×12 pt`), Search (`12.5×12.5 pt`, `fromRight = 206.5 pt`), Control Center (2×-verified hollow top pill w/ `0.97 pt` stroke & crisp `0.8 pt` clearance around left solid knob + solid bottom pill w/ wide `OddEvenFill` right cutout, `fromRight = 169.5 pt`), solid `22×16 pt` `radius: 5.5` `"A"` Input Source pill positioned before Wi-Fi in `menuBarOrder`, and hair-space clock (`fromRight = 21.5 pt`, date `w = 68.0 pt`, `0.0 pt` error). Left-of-Wi-Fi round glyph on `tenet` identified as KDE's `xdg-desktop-portal-kde` Remote Control tray icon (not Input Source). 4-row Dark+Light SBS: `out/ref/menubar/sbs-menubar.png`; right diff: `out/ref/menubar/diff-menubar-right.png`; Light diff: `out/ref/menubar/diff-menubar-light.png`; 4× icons: `out/ref/menubar/sbs-icons-zoom4x.png`; native 2× A-pill & Control Center: `out/ref/menubar/sbs-controls-2x.png`. Remaining intentional/hardware differences: Ambrosia bowl vs Apple glyph, Inter vs SF Pro glyph shapes, `tenet` 1× display vs `charizard` 2× Retina.

What was built before this list began (Search, the Dock, the control center, Notification Center, the window frame, the login screen, the keyboard, Files, Settings) is in `CONTEXT.md`.

## Rounds

| Round | Gap | What was built | Checked how |
|---|---|---|---|
| 149 (Midna R6), 2026-12-16 | Spotlight / Search (macOS 26 pixel-match) | `shell/Search.qml`: replaced opaque `thick`/`regular` glass with crystal-clear macOS 26 Liquid Glass (`material: "clear"`, `tint: 0.06` Dark / `0.34` Light, luminous specular `rimColor: 0.56/0.82`, crisp `edgeColor: 0.56/0.24`, removed double border); `24 pt` expanded corner radius, `12 pt` `#246EF7` result highlight pill; `26 pt` magnifier at `x = 22 pt`, `26 pt` Regular search text (`leftMargin: 14`). | `bun test` (475/475 pass, 10,998 assertions), `bun run build` green. Deployed live to `tenet`, photographed compact & expanded (`calc`) Spotlight in Dark & Light over Nectar Night & Nectar Day against live macOS 26 captures on `charizard`. Verified warm orange-to-violet Dark glass, golden-to-lavender Light glass, crisp specular rim & hairline, exact `640×57 pt` pill & `24 pt` expanded corners, `26 pt` icon & typography. SBS: `out/ref/spotlight/sbs-spot-dark.png`, `out/ref/spotlight/sbs-spot-light.png`; Expanded: `out/ref/spotlight/amb-spot-expanded-dark.png`, `out/ref/spotlight/amb-spot-expanded-light.png`. `tenet` settings restored, locked (`LockedHint=yes`). |
| 148 (Midna R5), 2026-12-16 | Control Center (macOS 26 pixel-match) | `design/tokens.ts`: `controlCenter.unit` `60 → 64 pt`, `radius.module` `30 → 32 pt`, `radius.controlCenter` `44 → 46 pt`. `shell/Glass.qml`: added optional `rimColor` & `edgeColor` overrides. `shell/icons.js`: added `moonSolid`, `speakerLow`, `speakerHigh`, `display`, widened `play`/`back`/`forward`, and matched macOS 26's opposing-crescent `contrast` appearance glyph. `shell/ControlCenter.qml`, `shell/Overlay.qml`: per-module `blurAreas` (eliminating ghost container blur), crystal-clear Liquid Glass capsules in Dark & Light with bright specular meniscus rims, crisp white typography & white active toggle discs with `#246EF7` glyphs in both modes, Now Playing translucent `44×44` idle album art placeholder, Display & Sound white slider fills + flanking icons + circular end buttons, exact `14 pt` right / `12 pt` top screen margins. | `bun test` (475/475 pass, 10,998 assertions), `bun run build` green. Deployed live to `tenet`, photographed Dark & Light Control Center over Nectar Night & Nectar Day against live macOS 26 captures on `charizard` (3 iterations). MAE dropped Dark `29.36 → 24.00/255`, Light `38.15 → 27.82/255`. SBS: `out/ref/control-center/sbs-cc-dark.png`, `out/ref/control-center/sbs-cc-light.png`; diffs: `out/ref/control-center/diff-cc-dark.png`, `out/ref/control-center/diff-cc-light.png`. `tenet` settings restored, locked (`LockedHint=yes`). |
| 147 (Midna R4), 2026-12-16 | Menu Bar Dropdown Menus (macOS 26 pixel-match) | `design/tokens.ts`: updated `accent.options.blue` to macOS 26's exact `#246EF7` (`oklch(0.577 0.218 261.4)`) in Light & Dark. `shell/MenuView.qml`, `shell/Overlay.qml`: crystal-clear Liquid Glass (`material: "clear"`, `tint` `0.03` Dark / `0.24` Light), concentric `radius: 12 pt` panel + `radius: 7 pt` highlight pill (`padding: 5`), icon `x = 11.5 pt`, icon-row `textLeft = 34 pt`, separator `x = 11 pt`, `14 pt` shortcut/chevron right margins, crisp Medium white active text. `shell/MenuBar.qml`, `shell/MenuBarItem.qml`: open menus at `x = Math.max(5, itemX − 4)`, `y = 1 pt` (`31 pt` screen y); softer active bar pill (`0.16`/`0.11`). | `bun test` (475/475 pass, 10,998 assertions), `bun run build` green. Deployed live to `tenet`, photographed Dark & Light Apple menus hovered on `System Settings…` against live macOS 26 captures over identical Nectar Night & Nectar Day wallpapers on `charizard` (2 iterations). Verified warm amber Dark glass, glowing golden Light glass, exact `#246EF7` blue, exact `x = 5 / y = 31 pt`, exact `12/7 pt` concentric radii, icon/text/separator insets. SBS: `out/ref/menus/sbs-menu-dark.png`, `out/ref/menus/sbs-menu-light.png`; diffs: `out/ref/menus/diff-menu-dark.png`, `out/ref/menus/diff-menu-light.png`. `tenet` settings restored, locked (`LockedHint=yes`). |
| 146 (Midna R3), 2026-12-15 | Window Frame / KDecoration3 (macOS 26 pixel-match) | `design/tokens.ts`: refit `shadow.window` & `shadow.windowInactive` (Light & Dark) directly to macOS 26 active & inactive `NSWindow` bottom+left+top falloff curves (`RMS < 0.005` alpha). `decoration/src/decoration.cpp`: elevated Dark titlebar (`#292828`/`#272626`) & crisp white Light titlebar (`#FFFFFF`/`#FBFBFB`) with `0.5 pt` bottom divider (`#313030`/`#E5E5E5`), crisp top rim & outer border outline; left-aligned Bold `13 pt` title at `x = 85.5 pt` (`16.5 pt` right of zoom button) with exact macOS 26 active/inactive colors (`#9E9D9D`/`#605F5F` Dark, `#595959`/`#B8B8B8` Light). `decoration/src/button.cpp`: Liquid Glass top/bottom specular meniscus arcs & lower-half caustic dome glow on lit traffic lights, plus specular glass rims on Dark inactive lights (`#4B4A4A`) and crisp hairline rings on Light inactive lights (`#EBEBEF`). | `bun test` (475/475 pass, 10,998 assertions), `bun run build` green. Compiled `org.ambrosia.decoration.so` on `tenet` and rendered native 2× Retina (`2400×944 px`, `460×312 pt` Active + Inactive windows) in isolated GPU `kwin_wayland` (`kscreen-doctor output.Virtual-0.scale.2`) directly against live macOS 26 `NSWindow` references on `charizard`. Verified 2× pixel-on-pixel MAE: Dark full-frame `0.72/255` (active shadow `0.42`, inactive shadow `0.09`, titlebar `5.32`/`3.96`), Light full-frame `0.60/255` (active shadow `2.25`, inactive shadow `0.48`, titlebar `8.16`/`7.27`). SBS: `out/ref/window/sbs-window-dark.png`, `out/ref/window/sbs-window-light.png`; 3× diffs: `out/ref/window/diff-window-dark.png`, `out/ref/window/diff-window-light.png`; 2× titlebar zoom: `out/ref/window/sbs-titlebar-zoom2x.png`. Installed updated `.so` on `tenet` (takes effect on next login; live KWin untouched, screen locked `LockedHint=yes`). |
| 145 (Midna R2), 2026-12-15 | The Dock (macOS 26 pixel-match) | `design/tokens.ts`: `dock.margin` `6 → 4 pt`. `shell/Dock.qml`: centered `apps` `Grid` via `anchors.centerIn: parent` (eliminating `6 pt` downward drift from the taller separator so top/bottom padding is symmetric `16 pt` and running dots sit cleanly `4.5 pt` above the bottom rim); removed `6 pt` hover jump when magnification is off; replaced narrow half-cosine magnification with macOS 26's measured raised cosine across ±3 slots (`3.25 * dock.step`); brightened running dots to `rgba(1,1,1,0.92)` Dark / `rgba(0,0,0,0.62)` Light; set separator height to `thickness - 20` (`75%`), color `rgba(1,1,1,0.44)` Dark / `rgba(0,0,0,0.28)` Light, inside a `9 pt` `dividerSlot` (`20 pt` symmetric breathing room, updated `restLength`/`restMiddle`); replaced detached pill+triangle tooltip with a unified single-path SVG speech bubble (`26 pt` capsule + smooth C1 `18×6.5 pt` S-curve caret, zero seam line, soft shadow inside unclipped `-16` FBO margin, exact `reach` for rest & magnified states). | `bun test` (475/475 pass, 10,998 assertions), `bun run build` green. Captured 5 macOS 26 references on `charizard` (Dark rest/tip/mag, Light rest/tip @ 2×) and 5 live states on `tenet` (with TextEdit open so running dots render) across 2 iterations. Final verified metrics: tooltip `w = 83.0 vs 83.0 pt`, caret-to-Dock gap `3.0 vs 3.0 pt`, tooltip silhouette MAE `13.78/255`; 5-icon magnification wave matches macOS `slot 0/±1/±2/±3` (`1.00 / 0.78 / 0.32 / 0.02` vs `1.00 / 0.78 / 0.34 / 0.02`); running dot centered `4.5 pt` above Dock bottom in Dark & Light; zero hover jump. SBS: `out/ref/dock/sbs-dock-dark.png`, `out/ref/dock/sbs-dock-light.png`, `out/ref/dock/sbs-dock-mag.png`; tooltip diff: `out/ref/dock/diff-dock-tooltip.png`. `tenet` settings restored, temp TextEdit closed, screen locked (`LockedHint=yes`). |
| 144 (Midna R1), 2026-12-15 | Menu Bar (macOS 26 pixel-match) | `design/tokens.ts`: `menubar.height` `28 → 30 pt` (matching macOS 26's 60 px @ 2×), `itemPadding: 10`, `icon: 16`. `shell/Icon.qml`: added `evenOddFill` (`ShapePath.OddEvenFill`) so vector icons can punch true transparent cutouts. `shell/icons.js`: 4×-matched macOS 26 `wifi` (2 bold arcs + wedge dot), `controls` (19.5×19.5 grid: top hollow outline pill w/ solid left knob + bottom solid pill w/ `evenOddFill` right cutout), and `search` (crisp medium-bold ring + handle). `shell/MenuBarItem.qml`: `Font.Medium`/`Font.Bold`, `verticalCenterOffset` (`-1` text, `-0.5` icons), left-anchored icons respecting asymmetric `leftPadding`/`padding`, clock tracking `-0.15`, solid `22×16 pt` `radius: 4.5` Input Source pill with inverted bold glyph. `shell/MenuBar.qml`: exact macOS 26 left/right margins and per-item paddings, hair-space `\u200A` before AM/PM, softened `0.5 pt` hairline only when `menuBarBackground` is on. | `bun test` (475/475 pass, 10,998 assertions), `bun run build` green. Deployed live to `tenet`, photographed in Light and Dark (`tools/live.sh shot`), compared at 2× against live `charizard` macOS 26 capture (`out/ref/menubar/mac-bar-raw.png`) across 4 iterations. Final verified metrics: bar height `30.0 vs 30.0 pt`, app name `x = 54.0 vs 54.0 pt`, menu gaps `21.5–22.5 vs 21.0–22.0 pt`, clock time `fromRight = 21.5 vs 21.5 pt`, date `w = 68.0 vs 68.0 pt`, Control Center `fromRight = 169.5 vs 169.0 pt` (`gap = 23.5 vs 23.5 pt`), Search `fromRight = 206.5 vs 206.5 pt`, Wi-Fi `y = 8.0..19.5 vs 8.0..19.5 pt` (`h = 12.0 vs 12.0 pt`), tray `fromRight = 277.5 vs 277.5 pt`; icon-strip ink MAE `13.07/255`. SBS: `out/ref/menubar/sbs-menubar.png`; diff: `out/ref/menubar/diff-menubar-right.png`; 4× icons: `out/ref/menubar/sbs-icons-zoom4x.png`. `tenet` settings restored and screen locked (`LockedHint=yes`). |
| 143, 2026-12-11 | 11, the Dock's recent apps | `shell/Apps.qml`: `recentApps` (ids, oldest first, kept in the shell's state as `dock-recents.json`), `pinned` and `recents` (the installed ones; `recents` empty with the setting off), `launcherList` = the kept apps then the recent ones (a launcher each, so a closed one still has its row and an open one's windows take its place); `noteRecents()` (400 ms after the task model changes: an open app not kept joins; past three the first closed one in the list leaves), `forget(id)`, `arrange()` (the task model leaves an open app's row where it was when it stopped being kept or became recent again: rows are moved with `tasksModel.move` into kept, then recent, order; `keptRows` says how many of the first rows are kept; with the setting off nothing is moved). `shell/Dock.qml`: each row is a small Grid of the line and the icon (`lineSlot` = `Apps.keptRows` when there are rows past it; the line only in that row; one column when there is no line, since a Grid of two keeps the gap for an empty second), `restLength` and `restMiddle` count the line, `removable` also for a recent app that isn't open, `dropApp` forgets such a one pulled out, the menu's Remove from Dock, the minimize target follows the row's place. `shell/Settings.qml`: `dockRecents` (true; last in the adapter). `settings/qml/DockPage.qml`: the switch (`Preferences.all.dockRecents`, `Preferences.set`). `WindowSwitcher.qml`: the icon's binding no longer reads a row's entry once it is gone (round 142's warning). | In the test VM with the changed shell files in place and a dev build of Settings: Reminders and Calculator (not kept) after a line at login; Calculator closed stayed without a dot; Notes opened made three, Calendar pushed the closed Calculator out, Photos made four open; Notes and Photos closed left three (Photos without a dot); Remove from Dock in Photos' menu; the closed Calendar pulled out of the Dock; Reminders dragged among the kept apps was kept there (and unpinned again came back after the line, the rows put in order); the Dock at the left (the line across); magnification 0.6 with the pointer over a recent app; the switch off (no line, open apps at the end) and on again from Settings; journal clean. From the r799 packages (test VM, rebooted): the recent list was there after the reboot (Reminders, closed, without a dot and wearing its count); Calculator and Photos opened joined it after the line; the packaged Settings' switch took the line away and brought it back; ⌘Tab's strip opens and closes with no warning now; journal clean, no crash. Not checked: the Dock at the right, Light, 2x, a hiding Dock, an app whose window names no desktop file (it shows after the recent ones, never kept in the list), the Genie's target after rows are put in order, more than one screen, tenet's live session (its shell is the one from his last login). |
| 142, 2026-12-11 | 7 and 11, ⌘Tab's leftovers: the whole app forward, Q quits, badges in the strip | `shell/Badge.qml` and `shell/IconProgress.qml` (new: the count on red and the bar across an icon's foot, laid over an icon's canvas by whoever shows it; only QtQuick, linked into the switcher's folder as AppTile.qml is); `shell/Dock.qml` draws with them (as before to the eye). `shell/Badges.qml`: `shown()` (by app id, `{ count, progress }`, only apps with something to show) kept in `$XDG_RUNTIME_DIR/ambrosia-badges.json` whenever it changes and once at the start (`{}`: a file left by a shell that ended badly says nothing). `decoration/qml/apps.cpp`: `Apps.badges()` reads that file (KWin's QML has no D-Bus, and a listener made at the first ⌘Tab would have missed what was said before). `SwitcherStrip.qml`: `badgeOf`, `progressOf`, `currentEntry`; `WindowSwitcher.qml`: `badges()` (guarded, as `ask` is, against an older module in a running KWin), read once as the strip opens, by the window's desktop file; `quit()` closes every normal window or dialog of the chosen window's class (KWin's own close shuts only the one in its list). `session/kwin-effects/ambrosia_windows`: `forward(front)` after the switcher closes on an app (`tabBoxClosed` then `windowActivated` within 200 ms; not after ⌘` , KWin's modes 2 and 3, told by `tabBoxAdded`): the app's other windows that are out on this desktop are brought forward in the order they lay, then the chosen one (nothing in an effect raises without giving the keyboard, so each is activated in turn, as the Dock does). `tools/qmlshot/sheets/switcher.qml` wears two counts and a bar. | `make shell-shots`' switcher sheet, Light and Dark (3 and 128 on red past the icon's corner, the bar on Preview, at both strip sizes). In the test VM with the changed files and a dev build of the module put in place (its KWin needs `KWIN_EFFECTS_FORCE_ANIMATIONS=1` for the account to load a scripted effect at all): the shell's file said Reminders 5 at login and Files 128, Firefox 3 and 0.4 while a test program said so; the strip showed Reminders' 5; with TextEdit's two windows under Reminders and Calculator, ⌘Tab to TextEdit left both on top, the chosen one first; ⌘Tab, ←, Q closed both TextEdit windows and the strip stayed up; the Dock's badges and bar as before. From the r796 packages (test VM, rebooted): the effect loaded, the shell's file said Reminders 5; ⌘Tab to TextEdit brought both its windows over Reminders and Calculator, the strip showing Reminders' 5 on red; ⌘Tab, ←, Q closed both TextEdit windows; no crash. The journal has one warning as the strip's rows go (`parent.entry` null in the icon's binding), harmless, put right in round 143. Not checked: the strip with a progress bar or in Light from packages (the sheet shows both), ⌘` leaving the other windows be, a window with unsaved changes asked to close by Q, 2x, tenet's live session (its KWin keeps the old switcher and effect until the next login). |
| 141, 2026-12-11 | 25, TextEdit's Page Setup… and Styles… | `kit/PageSetupPanel.qml` (new: the system's Page Setup panel as a window over the document's, as `PrintPanel.qml` is; `ask` = { paper, scale, done }; the papers are `Cups.papers()`; the bowl from `shell/icons.js` as the figure). `kit/PrintPanel.qml`: a job's `paper` (the panel starts on the document's own, the way up it is). `textedit/qml/EditorWindow.qml`: `paperSize` (the document's, a size in points, on its side when wider than tall), `pageScale`, `paper` (what the pages are laid out on: the paper over the scale), `pageMargin` (an inch, less on a small paper), `paperOf`, `pageSetup` (⇧⌘P; a changed paper marks a rich document edited), `whole()` gives the model its paper, `load` takes a file's; `showStyles`. `Main.qml`: Duplicate keeps paper and scale. `qml/rtf.mjs`: `paper` (`\paperw`, `\paperh` read; written unless US Letter, then `\margl1440\margr1440` as before); `docx.mjs`: `w:pgSz` read and written (`w:orient` when on its side); `odt.mjs`: the page layout's `fo:page-width`/`fo:page-height` read (any measure) and written in inches with `style:print-orientation`. `src/editor.cpp`: `exportPdf(file, title, paper, scale)` (margins and layout over the scale; the painter's own fitting draws it down or up); `styleOf`, `styles`, `styleHere`, `applyStyle(style, whole, ruler)` (one edit block), `nextInStyle`, `shownName`, `rulerHere`, `applyRuler`. `qml/StylesSheet.qml`, `AddStyleSheet.qml` (new, on `Sheet.qml`); `Prefs.favoriteStyles` (JSON); `glyphs.js`: stepFirst, stepBack, stepHere, stepOn, stepLast; `MenuBar.qml`: File ▸ Page Setup…, Font ▸ Styles…. | Measured headless, nothing of his shown: AppKit's Page Setup panel asked of `NSPageLayout` on a window never ordered in (`pagesetup.swift`: every view's frame, the paper list, the radio titles' pictures, the paper box for portrait and landscape, the well's color in Dark), what `NSPrintInfo` and a page format say about scale (the paper stays, the adjusted paper is the paper over the scale), Cocoa's RTF for a paper (none for Letter, no `\landscape`, margins only when not the usual), the Styles panel in both modes (`panels2.swift`: which controls hide, which button answers Return: none). A Mac's TextEdit was opened once in the background on a test file to try Page Setup there: the row is off for an app that isn't in front, so it was quit by its menu, nothing changed. `bun test`: 3 new, 472 (a paper in RTF as Cocoa keeps it, in Word's and OpenDocument's with the way up and a word processor's centimetres). Dev build in the test VM: ⇧⌘P and the File menu's row open the panel over the window; Landscape turned the paper box and the dashes, 50 typed in Scaling shrank the bowl; OK marked the document Edited and Wrap to Page showed a page 1684 by 1190 with an inch round the text; Export as PDF gave one page of 842 by 595 with the first word at 36,36 and half as wide as before; the Print panel opened on A4, Landscape with the page at half size; ⌘S wrote `\paperw16840\paperh11900\margl1440\margr1440`, and the file opened again on its landscape page with Page Setup saying so. Styles… on a document with three styles: each stepped to and shown (Helvetica Regular 12.0, Helvetica Bold 18.0 in its red, Times Italic 14.0 underlined), the steps dimming at the ends; Select chose "bold red ones" and then the next stretch in it; Favorite Styles' pop-up, Underlined applied over a bold red selection (still bold and red), sheet closed, Edited; Add to Favorites with a name, font and ruler (kept in textedit.conf with the file's color and the paragraph's centering), applied to a word in another paragraph (its look and its paragraph centered), one Undo took both back; Remove from Favorites. Both in Light too. From the r793 packages: Styles… from the menu on a chosen bold word (the sheet opening on its style), the Italic favorite applied and one ⌘Z through keyd taking it back with the word still chosen; ⇧⌘P through keyd opening Page Setup, its Paper Size pop-up listing the nine papers with their sizes, A5 chosen (the paper box and dashes following), Return, ⌘S: `\paperw8400\paperh11900\margl1440` in the file; the journal clean. Files written by our writer for A4 on its side, A5 and US Letter were read back by Cocoa itself (headless on the Mac: PaperSize 842 by 595, 420 by 595, 612 by 792, margins 72). Not checked: 2x; Page Setup on a plain text document and on a Word or OpenDocument file through the window (their readers and writers are tested); a file with a paper we have no name for ("Other"); printing on paper (the PDF and the Print panel's page were looked at); a style applied across a table's cells, an attachment or a link; a favorite holding a highlight; the Add Style sheet in Light; Word's and LibreOffice's own reading of the paper we write. |
| 140, 2026-12-11 | 25, TextEdit's Highlight, Spacing… and List… | `textedit/qml/rtf.mjs`: a run's `highlight` (`schemes`; `\AppleHighlight`, `\AppleHilightClrSch` read and written as Cocoa's), `highlightColors` (each scheme's ink and fill, Light and Dark), `unmarked` (a model with highlights as colors, for .docx, .odt, .html); a paragraph's `lineMin`, `lineMax`, `leading` (`\sl` by itself, `\slminimum`, `\slmaximum`, `\slleading`); a list's `prefix`, `suffix`, `prepend` (`\levelmarker`'s surroundings, `\leveltext` with its length and number's place, `\levelprepend`), markers hyphen, check, diamond, box kept by name; `itemText`, `numbered`, `roundOf`. `docx.mjs`, `odt.mjs`, `html.mjs`: line rules (exact, atLeast; `fo:line-height` as a measure, `style:line-height-at-least`, `style:line-spacing`; `line-height: Npx`), `w:lvlText` and `style:num-prefix`/`num-suffix`/`text:display-levels`. `src/editor.cpp`: `Type::Mark` and `Type::marker`; the ink through `Links::own`/`made` (one dressing with links), `recolor`, `truly` (paper: ink and fill as the words' own); `Editor::marks(top, bottom)`, `mark`, `setMark`, `accent`; `Para` (`linesOf`, `setLines`: all four kept, one drawn), `lineOptions`, `setLineOptions`; `Lists` (name, prefix, suffix, prepend on the list's format), `dressList`, `listOptions`, `setListOptions`, `numberLists` (the item over a list as its numbers' prefix; in `settle`, so Undo takes it back). `qml/Sheet.qml`, `SheetField.qml`, `SheetStepper.qml`, `SpacingSheet.qml`, `ListSheet.qml`; `EditorWindow.qml`: `asking`, `showSpacing`, `showList`, `highlight`, the `marks` layer under the selection; `MenuBar.qml`: Font ▸ Highlight, Text ▸ Spacing…, List…; `glyphs.js`: equal, atLeast, atMost. | Measured headless, nothing of his opened, no window on a screen: AppKit's `NSTextRulerOptions` and `NSFontOptionsPanel` nibs (frames), the panels as a text view fills them (`panels.swift`: pop-up rows, steppers' ranges, what starts chosen), the Spacing sheet's three signs (`nibimg`), Cocoa's RTF, HTML and Word for every setting (`para.swift`, `other.swift`), the highlight's box at 12, 24 and 48 points and each scheme's colors turned to sRGB (`hl.swift`, `hl2.swift`); notes in `~/.cache/amb-measure/textedit/NOTES.md`. `bun test`: 7 new, 469 (highlight words and colors, each line setting as Cocoa writes it and back, a list's surroundings, start and prepending, the three other formats). Dev build in the test VM on a document with all of it: every scheme drawn with its ink and rounded fill, Dark and Light (`--appearance light --grab`), in Wrap to Page at 200% too; exact 40, 1.5 times with 12 before and after, 10 between lines; a nested list reading (5)a) (5)b) under (5); List… made a paragraph item "3." (pop-up, the period coming with a number, Start at); Spacing… read the paragraph's exact 40 and wrote "at least 40, at most 60, 3 before" (`\sl800\slmaximum1200\sb60` in the saved file, whose highlight words, list markers and start numbers are Cocoa's own forms); Highlight from the menu on and off a word, Undo, and with nothing selected on what is typed next; Return in the nested list gave (5)c), a new item over it turned the nest to (6)a)… and the next to (7), Undo put both back; Duplicate kept everything; Export as PDF has each scheme's ink and fill as measured. From the r790 packages: Highlight from the menu on a word, Spacing… stepped to 1.5 times and saved with ⌘S through keyd (`\\pard\\sl360\\slmult1` and `A \\AppleHighlight-1 plain\\AppleHighlight0` in the file), List… on a nested item showing its own marker, suffix and the Prepend tick, Escape closing each sheet, the journal clean; the saved file read back by Cocoa itself (headless on the Mac: minimum 40, maximum 60, 3 before; 1.5 times with 12 and 12; 10 between lines; lists `({decimal})` from 5 and `{lower-alpha})` with its prepend option; every highlight with its scheme). Not checked: 2x; a highlight across a table's cells or right-to-left text; a highlighted link; the sheets in Light (the document was); printing on paper (the PDF was read); Word's and LibreOffice's own reading of what we write for these (our own reader's only). |
| 139, 2026-12-11 | 25, Reminders: several chosen, rows dragged, subtasks, tags | `reminders/qml/reminders.mjs`: a reminder's `parent` (the first RELATED-TO of no kind or PARENT; others kept) and `tags` (CATEGORIES, split at unescaped commas; `cleanTags`, `readTags`, `takeTags` for a title's #words, `tagText`, `allTags`, `dropTag`); `sections` nests in a list and in All (`nested`: subtasks under their topmost shown parent, `parent`, `depth`, `kids`, `folded`; a row's `tags`), views `tag:NAME` and `tags`; `complete` ticks what is under a reminder (not under one that repeats); `subtasks`, `removeWith`, `arrange` (the file in the order shown), `place(lists, keys, { list, parent, before })` (one level; never under itself), `outdent`. `RemindersWindow.qml`: `picked`, `anchor`, `targets`, `pick`, `selectAll`; `alterAll`, `markDone`, `flagPicked`, `priorityPicked`, `moveKeys`; `dropRows`, `indent`, `outdent`, `folded` (kept), `foldAll`; `tags`, `tagShown`, `setTags`, `tagPicked`, `addTag`, `deleteTag`; `copyPicked`, `cutPicked`, `pasteRows`; `change` keeps nothing for Undo where nothing changed; no reading of the files while rows are carried. `ListPane.qml`: the rows' indent, fold button and tags, the clicks with ⌘ and ⇧, the drag (`startDrag`, `dragTo`, `dropAt`, `endDrag`: all in the pane, the pressed row is made again by the drop), the line and the rows' menu. `Sidebar.qml`: Tags, `listAt`, a ring on the list rows are over. `InfoCard.qml`: the tags' line. `MenuBar.qml`, `Shortcuts.qml`: Edit's Cut, Copy, Paste and Select All for rows, Indent and Outdent, Tags; View's Show and Hide All Subtasks. `src/app.cpp`: `copyText`, `clipboardText`. keyd: `profiles/reminders` (⌘[ ⌘]) and `shell/KeyLayer.qml`. | 13 new tests (462; the Reminders and Calendar ones also under four zones). Dev build in the test VM, each change read back from the list's file: a file with RELATED-TO and CATEGORIES written from a shell showed as a tree with its tags; folded by the button, by ← →, by ⇧⌘E and ⌘E; ⌘] and ⌘[ and their Undo; two rows chosen with ⇧ and dragged before another (the line, the count on what is carried); a drop onto a row; a parent dragged onto a list in the sidebar went with its subtasks, undone; a row dragged from one list's part of All into another's; a parent ticked took its subtasks; deleting it asked and took them; two lines pasted (their #words became tags, "- [ ]" left out); ⌘A and ⌘C gave nine titles; a click with Ctrl took one out; ⇧↓; a tag's view; ⇧⌘T and a tag typed on the card; Delete Tag; the Edit menu and its Tags; one look in Light. **Not checked**: 2x; a drag that scrolls the list; hundreds of rows chosen; the pointer's own ⌘ click through keyd (the VM's test pointer isn't keyd's: Ctrl was pressed instead); a title typed with a # (the VM's typing leaves # out: pasted instead). From the r787 packages (the VM after a restart; installed on tenet, nothing restarted there): ⌘] and ⌘[ through keyd's `reminders` layer put a reminder under the one above and took it out again, ⌘E and ⇧⌘E, a row dropped onto another, two chosen with ⇧ and flagged with ⇧⌘F, Undo; Calendar shows a subtask with a day among its events; the journal clean (r786 had one binding error in the List menu's tick, fixed). |
| 138, 2026-12-11 | 25, Calendar: reminders among the events, time zones, Export, week numbers, a year's day | `kit/ical.mjs`: named zones (`useZones({ here, offset(name, ms) })`, `zoneOf(line)`, `momentIn`): the script engine knows this computer's zone alone, so Qt's are given from outside (`kit/zones.h`, new: `kitZoneOffset`, IANA and Windows names, each looked up once). `calendar/qml/calendar.mjs`: `pointOf(value, line)` turns a TZID's time to here; an event keeps `kept.zone`; `turned` and `spanOn` give a repeating event from elsewhere its hour there on each day; `written` writes `TZID=<here>` on what is made here and UNTIL in UTC; **a rule's UTC UNTIL is fitted to the event's start (`readRule(value, start)`): east of UTC it was read a day late and showed one time round too many**; `weekNumber`, `occurrenceBeside`, `exportText`; reminders: `readReminders`, `shownReminders`, `withReminders`, `reminderTicked` over `reminders/qml/reminders.mjs` (in the resources at `:/qt/qml/reminders/qml`), keys `@reminders/list/uid`; `weekLayout` never makes a reminder a bar. `src/app.cpp`: `zoneOffset`, `zoneHere`, `reminderFiles`, `writeReminders`, `remindersChanged` (Reminders' directory watched), `openReminders`, `exportTo` (a QFileDialog: Qt's QML dialog loses a name given before it first opens), `--reminders DIR`; `src/watch.cpp` gives its engine the zones (`Zones`). QML: `Tick.qml` (the circle), `DayCard.qml` (a year's day), `CalendarWindow` (`reminderLists`, `tickReminder`, `listDay`, `showListed`, `goOccurrence`, `exportWhat`), `MonthView` (`lead`: the weeks' numbers), `WeekView` (W50; reminders as lines and thin blocks, not dragged), `Sidebar` (Other ▸ Scheduled Reminders), `MenuBar` (File ▸ Export, Edit ▸ Mark as Completed, View ▸ Go to Next/Previous Occurrence, Show Completed Reminders), `SettingsWindow` (Advanced), `Prefs` (`weekNumbers`, `yearEvents`, `doneReminders`); keyd `profiles/calendar` gives ⌘[ and ⌘] as Ctrl. | `bun test` (449: zones under an Intl hook, a New York weekly across its clocks' change, the file written for here and read again, week numbers, the time round before and after, reminders shown, laid out and ticked, export; the calendar and reminders tests also run under six zones from Pago Pago to Kiritimati), `bun run build`, qmllint. Dev build in the test VM, Dark, Asia/Seoul: a calendar file with London 10:00 (shown 19:00), New York 09:00 weekly (23:00) and "Pacific Standard Time" 08:00 (01:00 the next day); a new event written `DTSTART;TZID=Asia/Seoul`; by month the weeks' numbers 49 to 53 and 1, reminders with circles; a click on a circle wrote STATUS:COMPLETED to the list's file and the line went; Show Completed Reminders brought the done ones back ticked; Go to Next Occurrence chose the event a week on; by Year a click on a day opened its list (reminders and events with their times) and a click on a row showed the day with it chosen; File ▸ Export ▸ Export Event… brought Files' Save panel on "Lunch.ics" in Documents and Return wrote the event; the calendar list's Scheduled Reminders box hid and showed them; Settings ▸ Advanced's two boxes; by week W50 and W51; ⇧⌘C ticked the chosen reminder and took the tick away; two clicks on one opened Reminders; a reminder written to a list's file from a shell showed by itself; one look in Light. From the r783 packages (the VM logged in afresh, weeks from Sunday and twelve-hour times by its locale): the watch told of an event written for London at its true moment here ("Today at 5:01 AM") and a click on the banner opened Calendar; by month the weeks numbered 49 to 52, 1, 2; ⌘] and ⌘[ through keyd's profile chose the event a week on and back; Export Event… came up on "NY call.ics" the first time and wrote the event with its RRULE and its New York lines as they came; by Year a day with nothing said "No Events" and one with nine listed them; the journal clean, no crash. Not checked: 2x; a zone the system doesn't know beyond the test's; a daylight-time change seen in the window (in tests); a reminder ticked while Reminders has it open (its window reads the file again: not looked at); thousands of reminders; Light beyond the one look. |
| 137, 2026-12-11 | 25, Photos: films | `photos/src/video.cpp` (new: `Video::probe` runs ffprobe for a film's size as shown, its length and when it was made; `Video::frame` runs ffmpeg for a still a second in, scaled there; nothing of FFmpeg's is linked, and without the two programs Photos shows pictures only). `src/library.cpp`: films are among the kinds; `Photo.duration` (ms; 0: a picture), kept as an eighth value of an index row; the row "videos"; `Shelf` `duration` role, `videos`, `videosAmong`. `src/thumbs.cpp`: a film's thumbnail is its still. `qml/Viewer.qml`: a `MediaPlayer` and `VideoOutput` (Qt Multimedia, a Loader's while a film is open) over the still, and the bar; `PhotoGrid.qml`: the length on a cell; `Sidebar.qml`: Videos; `photos.mjs` `clock`, `countText(count, videos)`; `PhotosWindow.targetNoun` and `named` (Photo, Video or Item in rows and questions); Image ▸ Start/Stop Playback (⌥Space). Also `PhotoGrid`: a grid that rested at its end stays there when its cells are laid out again or the pane's size changes (a window opening at a kept size began at the top). `ambrosia-photos` depends on qt6-multimedia and ffmpeg (both were on tenet and in the image already). | 440 tests (1 new). Dev build in the test VM, Dark, on three films made with ffmpeg (an MP4 with sound and a date, a MOV with a quarter turn, a VP9 WebM): the index (1280×720 6 s dated May 1; 360×640 75 s; 640×480 3 s), the Videos row with lengths and "3 Videos", the MP4 opened and played by Space (0:04 of 0:06), the MOV upright, a click on the track (1:00 of 1:15), → to the WebM, its end (the last frame, the play glyph), the bar gone after a rest while playing and back on a move, Info (1:15, 360 × 640, 67 KB, QuickTime), Rotate on a film (the alert), the Image menu (Favorite Video, Hide Video, Delete Video), a slideshow over the three stills, the grid at its end at launch at a kept size. From the r780 packages after a fresh login: the Videos row, the MP4 opened and played to its end by Space, the journal clean. Not checked: sound by ear (the VM's goes nowhere; none was played on tenet), 2x, Light, HEVC or a phone's own films, a film of hours, a film that can't be decoded, a machine without ffmpeg, the scrubber dragged (clicked only), the speaker button by ear. |
| 136, 2026-12-11 | 25 and 26, Photos: drag out, a rubber band, a slideshow | `photos/qml/PhotoGrid.qml`: the presses (a picture chosen among others narrows the choice only when let go; moved, `PhotosWindow.startDrag`; from the ground, a rectangle: `photos.mjs` `banded` and `bandChoice`, the grid scrolling under it at the top and the foot), and **rows are now measured from the grid's `originY`** (`scrolled`, `scrollTo`: after the cells were laid out again, by a zoom, a click chose another picture: wrong since round 135). `PhotosWindow.qml`: `startDrag` (the chosen as `text/uri-list` from `Library.addresses`, offered as copies only; `Carried.qml` drawn to a picture first), `dropOnAlbum`, `playSlideshow`; the window's import drop is off while its own pictures are dragged. `Sidebar.qml`: an album's row takes the drag. `Viewer.qml`: the open picture drags out while not zoomed. `Slideshow.qml` (new: a full-screen window, two leaves, one reading the next while the other shows; `App.stayAwake` asks org.freedesktop.ScreenSaver). `MenuBar.qml`: File ▸ Play Slideshow. `src/library.cpp`: `sweep` (after a walk that found changes, and once a session: thumbnails whose name isn't a present picture's go; `Thumbs::nameOf`). Files (`FinderWindow.dropOn(urls, dir, offered)`, the panes' `drag.accept`) and the Dock's Trash go by what a drag offers: one that offers no move is copied, and the Trash doesn't take it. | 439 tests (3 new: the rectangle, the choice, the round). Dev build in the test VM, Dark: a rectangle from the ground (three ringed, gone when let go, the rings kept), from the foot to the top edge (the grid scrolled under it); one picture dragged onto the album's row (ringed; the album one more); three dragged to the desktop (the picture with a red 3; three copies there, Pictures as it was); the open picture dragged out; a click after a zoom change on the picture under it; Play Slideshow from the menu (full screen, bar and Dock gone, the next picture by itself, the inhibition listed by PowerDevil and gone after), Space (held: the same picture seven seconds on), →, the controls on a pointer's move, Esc (the window back in front); a rotate and back with the kept thumbnails at 65 each time. From the r777 packages after a fresh login: a picture dragged from Photos onto a Files window (a copy in that folder, Pictures as it was), onto the Dock's Trash (not taken: no name shown, nothing trashed); a file from Files onto the Trash (trashed) and from one Files window to another (moved), as before; Play Slideshow and Esc; the journal clean. Not checked: 2x; ⇧ and ⌘ with a rectangle by hand (tested in `photos.test.ts`); a drop on another program (a browser, Notes); a slideshow of several chosen, of thousands, on two screens, the screen's lock held off for longer than its time; Light. |
| 135, 2026-12-11 | 25, Photos | `photos/` (ambrosia-photos, `org.ambrosia.photos`, a package of its own; pinned in a new user's Dock): `src/library.cpp` (`Library`: a walk of the pictures folder on another thread, what each file says read once and cached in `~/.cache/ambrosia/photos/index.json`, the folders watched; what is kept, `library.json`: favorites, hidden, titles, albums; trash, rotate, copy, import, export; `Shelf`, the model one view shows: a sidebar row's pictures that a search's words fit, with `months()` and `years()`), `src/shot.cpp` (libexif: when a JPEG was taken, the camera's values; `turn` changes the orientation note in place), `src/thumbs.cpp` (`image://photo/SIZE/TIME/PATH`: thumbnails of 256, 512 and 1024 made once on a pool of threads, newest asking first; 0 is the picture itself), `qml/photos.mjs` (how days, times and stretches of days are written, the grid's whole-pixel cells, where the arrows lead, how a picture fits: `photos/photos.test.ts`, 10 tests), `qml/PhotosWindow.qml` (what is shown, the choice, every deed), `Toolbar.qml` (the slider, the three views, Info/Favorite/Rotate, Search), `Sidebar.qml`, `PhotoGrid.qml`, `Cards.qml` (months and years), `Viewer.qml`, `InfoWindow.qml`, `MenuBar.qml` (a Mac's Photos' rows, read from its nib, those with something behind them), `SettingsWindow.qml` (Library Location). `design/icons.ts`: Photos' tile, a camera's iris of six colored blades. | 436 tests. Dev build in the test VM on 65 pictures (50 made for it with camera notes, in folders three deep; Dark, and Light for the cards and a grid): the grid at its end with the days in view over it, a click, a Shift run, two clicks to the viewer and Back, Favorite (the heart on the picture, the row in the sidebar, the file), Rotate (a JPEG's note changed from 1 to 8, two bytes; the index and thumbnail follow), Info with a camera's values, Months and Years and the way down from a year to its days, ⌘N with three chosen and the name typed (the file), Delete (the alert, the file in the Trash), ⌘L (Hidden appears), a second launch with a file (copied to Imports, the folder shown), Search by a folder's name, the arrows, Space and Z in the viewer. A library of 2,940 pictures: found and indexed in about four seconds, the grid at its end at once (392 MB, where our other apps take 324 in that VM). From the r774 packages after a fresh login (Dark): the window on mina's library, its menus in the bar (Photos, File, Edit, Image, View, Window; Image's rows with a Mac's key glyphs), its tile in the Dock, ⇧⌘E through Files' folder panel (the copy written), the journal clean. Installed on tenet (nothing restarted there). Not checked: 2x; a new user's Dock pin; HEIF, AVIF and raw files; a pinch; ⌘ with the wheel; the Settings window and Choose…; a drop on the window; the shortcut menus by eye; an album's rename by two clicks and its deletion; Aspect Ratio Grid by eye; a picture that can't be turned or trashed; the Info window's title typed; Light beyond the cards and a grid; a library on a slow disk or of tens of thousands. |
| 134, 2026-12-11 | 11 and 25, Dock badges; Reminders repeats | `shell/Badges.qml` (new, a singleton): `busctl --user monitor --json=short` on `com.canonical.Unity.LauncherEntry.Update` and on names leaving the bus; by app id a count, whether it shows, a progress and whether it shows; what a sender said goes when it leaves. `shell/Dock.qml`: `DockItem.badge` (white on `palette.red`, 0.36 of the icon tall, a pill for more digits, past the top right corner, inside what magnifies) and `progress` (a bar across the icon's foot). `reminders/qml/reminders.mjs`: `repeat` and `rule` on a reminder (RRULE read to one of a Mac's ways or "custom", written back as it came until changed; only with a due date), `repeats`, `repeatOf`, `repeatName`, `setRepeat`, `dueAgain` (the first time round not yet passed; a month without the date gives its last day), `complete(list, reminder, now)` (a done copy left behind, the reminder due again); the row's info says "↻ Daily"; `InfoCard.qml`: the repeat row under the day and time; `RemindersWindow.toggleDone`/`setDue`/`setRepeat`; the watch (`src/watch.cpp`, `qml/watch.mjs`): `badge` (Today's count) said at each look and when the day turns, Complete on a banner goes through `complete`. 4 tests more (426 in all). Seen in the test VM (Dark), the shell's two files put into the installed shell and the dev Reminders with its watch: a 6 on Reminders' icon; a daily reminder written into a file read "Today, ↻ Daily", ticked it left a done copy and was due tomorrow in the file, the badge dropping to 6 from 7 at once; the card's repeat row and Weekly chosen there written as `FREQ=WEEKLY`; a program saying 128 for Files and 3 with 40% for Firefox showed a pill, a badge and a bar, all gone when it left the bus. From the r769 packages the badge was missing after login (the watch had said its count before the shell listened): the watch now says it again 3 and 15 seconds after it starts and after the shell's notification name comes onto the bus (`badgeAgain`). From the r770 packages in the test VM: the 6 on Reminders' icon by itself after login, and back within seconds of the shell being started again (the dev build); the journal clean. Installed on tenet (r770): the new shell and the watch start at the next login there. Not checked: Light; 2x; the Dock at the left or right; the badge under magnification by eye; a real Electron or KDE app's count; a count past 9999; Weekdays, Weekends and the month-end cases beyond the tests; Complete on the banner of a reminder that repeats. |
| 133, 2026-12-10 | 25, Calendar: alerts, cut and paste, busy days, today on the tile | `calendar/qml/calendar.mjs`: `event.alert` (minutes from the start; whole days from the first day's midnight), read from the first VALARM that tells (`alarmOffset`: a duration, RELATED=END, a moment for an event that doesn't repeat; ACTION:NONE is none) and written back as it came until changed, then as `ACTION:DISPLAY` with a `TRIGGER` duration; `alerts`, `dayAlerts`, `alertChoices`, `alertText`; `alertsDue`, `nextAlert` (every calendar, shown or not; a changed copy stands for its time), `alertBody`; `lifted`, `dropped`; `busyDays`. `src/watch.cpp`, `qml/watch.mjs`, `ambrosia-calendar-watch.service` (installed enabled, as Reminders'): Calendar with `--watch`, a banner per alert that stays, Snooze kept in `~/.local/state/ambrosia/calendar-watch.conf` and told again 15 minutes on, a click runs `ambrosia-calendar --day D` (a running Calendar takes the day over D-Bus: `Go`). `EventCard.qml`: the alert row (turning an event to whole days or back gives it the other kind's usual alert); `SettingsWindow.qml`: two pages now, General and Alerts (Events, All Day Events), `Prefs.alert`/`dayAlert`; `CalendarWindow.qml`: `picked` (the day clicked on, tinted by `Look.cellPicked`), `clip`, `copyEvent`, `cutEvent`, `pasteEvent`, keys in `Shortcuts.qml`, the Edit menu's Cut, Copy, Paste for events; `YearView`/`MiniMonth`: `busy`, `Look.busy`. `design/icons.ts`: the ten digits as strokes, `calendarDay(n)`; `tools/gen/targets/icons.ts` puts `org.ambrosia.calendar-1` to `-31` in the theme; `shell/Apps.qml` `iconName` (today's, by a `SystemClock`), used by the Dock, Search, Force Quit and `NotificationStore`. Reminders' banner body is now escaped too (the shell reads a body as markup). 8 tests more (422 in all). Seen in the test VM from the dev build (Dark): the alert pop-up on a card and "15 minutes before" in the file as a VALARM; an event written into a file with an alert two minutes on brought its banner on time (title, "Today at 23:18", the place under it, Snooze); Snooze kept it and it came back; the Settings' Alerts page, and ⌘N then made an event with that alert; whole days turned it to nine that morning; December's busy days shaded by Year; Dentist copied to the 15th, cut from there and pasted on the 9th, each read from the file, the clicked day tinted. From the r766 packages in the test VM: both watches up by themselves after login; an alert written into a file came as a banner on time, Calendar's tile on it saying the 10th ("Tomorrow at 12:01 AM" over the place: the session's clock is twelve-hour; the dev runs had no locale); a click on it brought Calendar forward, and `ambrosia-calendar --day 2027-03-05` moved the running one to March 2027; the Dock's tile and the ⌘Tab strip said 10, and 11 once the VM's midnight passed; the card with its alert row (the library's picture); by Year in Light; the journal clean. Installed on tenet (r766): the watch and the shell that picks the dated tile start at the next login there. Not checked: 2x; Light beyond the Year view; an alert on an event that repeats, several alerts on one event, or a real program's VALARMs beyond the tests'; the banner with the notification center open; the Dock at the left or right; Cut on an event that repeats (it asks as Delete does); a paste by Week or Day by eye. |
| 132, 2026-12-10 | 25, Calendar | `calendar/` (ambrosia-calendar, `org.ambrosia.calendar`, a package of its own, pinned to a new user's Dock before Reminders; its tile drawn in `design/icons.ts`: a red bar over a 17 in strokes). `qml/calendar.mjs` is the model over the kit's iCalendar reader (`kit/ical.mjs`, moved from Reminders; `kit/days.mjs` is the day arithmetic both use, each app loading them from `:/qt/qml/kit`): a calendar's file of VEVENTs read and written with what it doesn't know kept (zone lines, alarms, other components); an event's days by its RRULE (daily, weekly with weekdays and WKST, monthly by date or nth weekday, yearly; INTERVAL, COUNT, UNTIL; EXDATE; a RECURRENCE-ID copy standing for its time); a month as six weeks, a week's bars and lines in slots with "more", a day's blocks in lanes; detach (only this), splitAt (all future), removeOne, removeFuture, duplicate, shift, stretch, search. `CalendarWindow.qml` keeps the calendars and undo as Reminders does (what each changed file said before); `MonthView`, `WeekView` (week and day, with the day's panel), `YearView`, `MiniMonth`, `Sidebar` (the calendar list), `EventCard`, `CalendarSheet`, `Toolbar`, `MenuBar` (a Mac's rows that have something behind them; Import… by a file dialog), `Shortcuts`, `SettingsWindow` (Start week on, Day starts at, Default event duration, Default Calendar). The app takes .ics files on its command line (text/calendar in its desktop file); a second launch hands them to the first over D-Bus. Measured on the Mac in the background (it had never been opened there: its What's New screen was passed by accessibility, its preferences put back byte for byte, twice): the bar, title, Month, Week, Day, Year and the calendar list, by frames and by pictures with event rows and names painted over first. Also: Return in a card's field now keeps the words (a focus scope gave the keys straight back; Reminders' card had the same fault), and a rename field going away no longer logs an error (both apps). 25 tests (414 in all). Seen in the test VM from the dev build, Dark and Light: all four views against the Mac's pictures; two clicks on a day made a whole-day event and its card took the title; ⌘N a timed one at the coming hour; the all-day box, the repeat pop-up and a time stepped by the arrow key, each read back from the file; an event dragged to another day (Month) and another day and hour (Week), lengthened by its foot; a weekly event written by hand into a file came up at once, and "Only This Event" wrote a RECURRENCE-ID copy, "All Future Events" an UNTIL and a new event, Undo put both back, Delete Only This Event an EXDATE; a new calendar by ⌥⌘N named in place, a calendar hidden and shown; a .ics given to a second launch became a calendar in the next free color; Search listed the series and its changed copy; an event drawn down the hours; Go to Date's sheet; "2 more…" on a full day and Tab from one event to the next; Duplicate, Delete, and an event put in another calendar from its card, each in the files; a calendar's Get Info sheet and the Settings window; nothing in the journal. After a first build: nothing stays chosen once the view steps to other days (Delete had removed an event out of sight), and keyd has a layer for Calendar (`packaging/keyd/profiles/calendar`, named in `shell/KeyLayer.qml`) so ⌘← and ⌘→ reach it as Ctrl with the arrows instead of going to text as Home and End. From the r762 packages in the VM (Dark): the window and its Week view as the dev build's, ⌘→ through keyd stepped to January 2027 and ⌘T came back, an event's card, the tile in the Dock with its dot, Reminders' watch up by itself after login on the shared modules, the journal clean; installed on tenet (r762). Not checked: 2x, Light from the packages, the context menu's rows in the calendar list, deleting a calendar, the end-repeat row, an event across midnight by eye, a file with a named time zone from a real program, a .ics opened from Files by two clicks, a very full calendar. |
| 131, 2026-12-10 | 25, Reminders: a banner when one falls due | `reminders/src/watch.cpp` (`Watcher`): Reminders run with `--watch` has no window; `reminders/ambrosia-reminders-watch.service` starts it from login in an Ambrosia session (wanted by Plasma's workspace target, as Files'; one to a session by its bus name). It asks the window's own model, run in a plain script engine (`qml/watch.mjs` over `reminders.mjs`: `fallingDue`, `nextDue`), what fell due since the moment it last told of (kept in `~/.local/state/ambrosia/reminders-watch.conf`; the first time nothing is old news; after a long rest only the last week's), and sends each as a notification that stays until answered, with the app's tile: the title, the notes' first line or the list's name, and Complete (the reminder is done), In an Hour (its due time is an hour from now), a click (Reminders opens). It looks again when a list's file changes, when the next reminder is due, and every ten minutes at least. A reminder for a day with no time is told of at the Today Notification hour (Settings, new row: a checkbox and a time, 9:00 by default; off, never). 4 tests (389 in all). Seen in the test VM from the dev build: two reminders due the same minute came up as two banners at that minute, In an Hour moved one's DUE an hour on and Complete marked the other done, both in the file; nothing in either log. From the r758 packages in the VM: after a restart and login the watch was running by itself (`ambrosia-reminders-watch.service` active, 38 MB), a reminder written to a list's file two minutes ahead came up as a banner at its minute, and a click on the banner opened Reminders; nothing in the journal. Not checked: the Today Notification hour for a day's reminder (the model's tests only), the Settings row by eye, a reminder falling due while the computer sleeps, a clock set back, two sessions at once. On tenet the watch starts at the next login. |
| 130, 2026-12-10 | 25, Reminders | `reminders/` (ambrosia-reminders, `org.ambrosia.reminders`, a package of its own, pinned to a new user's Dock before Notes; its tile drawn in `design/icons.ts`: three rings with their dots and lines on white). Measured on the Mac while it was idle: Reminders opened in the background (it had never been used there: its What's New screen, then its window under a sheet I did not press), only frames read (`axframes`: roles and sizes, no words) and one picture with the rows painted over before it was looked at; its menu bar read from its nib; its preferences put back as they were. `qml/ical.mjs` reads and writes iCalendar (components with their properties in order, folding at 75 octets, text escapes, parameters), keeping what it doesn't know; `qml/reminders.mjs` is the model: a list is one `.ics` file of VTODOs (`X-WR-CALNAME`, `X-APPLE-CALENDAR-COLOR`; SUMMARY, DESCRIPTION, DUE as a day or a floating time, STATUS and COMPLETED, PRIORITY, `X-AMBROSIA-FLAGGED`; another program's alarms, zones, events and properties stay, a DUE line is written back as it came while the date is unchanged), the smart lists and their headings (Today under Morning, Afternoon, Tonight with what is late or has no time first; Scheduled by day for a week, then by month; All by list; Completed by how long ago), counts, sorting, search, Mark Due Date As. `src/store.cpp` reads, writes and watches `~/.local/share/ambrosia/reminders`. The window (`RemindersWindow.qml`, 52 bar, sidebar of 163-by-60-proportioned tiles 14 in and 6 apart, My Lists rows 36, the list's name 32 bold in its color, rows 32 and 17 a line, headings 29): a click on the round box ticks a reminder (it stays a moment, then goes), a click on its title types there (one field over the rows, the notes under it; Return goes on to a new one, an empty one goes), a click on nothing starts one at the end, ⌘N after the chosen one; `InfoCard.qml` (title, notes, flag, On a Day and At a Time with `StepField.qml`, a Mac-style stepper field: parts chosen by click or arrows, stepped or typed; priority, list); `ListSheet.qml` (a list's name and color; Add List, Show List Info); lists renamed in place and deleted after an alert; every change written at once and undone as one (the changed lists' files as they were, 60 deep); another program's change to a file shows at once. Menus as the nib has them where something is behind them (File: New Reminder, New List, Show Info; Edit: Mark as Completed, Mark Due Date As with its six rows and keys, Flag, Priority, List, Search; View: Sort By, Show Smart List, Group by Time, Show Completed, the sidebar). keyd's ⌃⌘ layer names T. 28 tests (385 in all). Seen in the test VM from the dev build, Dark and Light: the window against the measured frame, adding by ⌘N, Return and a click on nothing, ticking, the card (its date stepped by keys, written each time), a new list on the sheet, flag and due date by keys, Undo and Redo walking the file back and forth, Completed with a row's shortcut menu, a search across lists, a list deleted after its alert and brought back by Undo, the sidebar hidden and its width dragged, a list renamed in place (the name over the rows follows), the Settings window; nothing in its log. From the r755 packages in the VM, Dark: the window (tiles `#485d74` and `#744a4a`, grounds `#1e1e1e` and `#221f1e`), its tile in the Dock, a reminder made by ⌘N, flagged by ⇧⌘F, put on next Monday by ⌥⌘K and an overdue one on today by ⌃⌘T (through keyd), each in the file; nothing in the journal. Not checked: 2x, Light from the packages, a file written by another program while the window is up (the code path is Notes'), a list file from a real CalDAV program, the pointer's shapes, a very long list. |
| 129, 2026-12-10 | 25, the colors read off a Mac given as sRGB | Found in round 128: a picture of the Mac's screen (`screencapture`) holds its display's own values and carries the display's profile ("LG ULTRAFINE"), so every color read off one was in that display's space, not sRGB: grays up to 11 of 255 too dark in the middle, strong colors less pure. The proof is in the values themselves: TextEdit's page read `#1c1c1c` and converts to `#1e1e1e` (AppKit's text background), Activity Monitor's green read `#3ec95a` and converts to `#2fd157` (system green is `#30d158`), Disk Utility's orange `#f98d2b` to `#ff9500`. tenet's screen is another make, and ours is drawn as sRGB, so sRGB is what to hold. `tools/tosrgb.py` (new; on the Mac: a small picture of the colors tagged with the display's profile, matched to sRGB by ColorSync through `sips`; `--back`, `--table`) converted everything measured that way: both arms of every `dark ? … : …` in the apps' Look files, `files/qml/Finder.qml` and the QML beside them (Settings, Files, TextEdit, Notes, Font Book, Activity Monitor, Disk Utility, Preview; the light ones that were never measured are Files' and Settings', so they moved with them), every color of Calculator, the kit's Save, Print, Colors and Fonts panels and its alert, Files' tag colors (`Finder.qml`, `files/src/main.cpp`) and the folder tints (`design/icons.ts`), Settings' pane-icon tints and wallpaper colors, TextEdit's link in Dark (`#4691f8` to `#429cff`, `textedit/src/editor.cpp`), and the measured tokens (`design/tokens.ts`: the window's three lights and their rims, a menu, its rim and rule, a slider's knob, a row chosen without the focus). A white laid over a ground was measured as what the two show together, so its strength was worked out again from the converted pair: a control's face in Dark 7.5% to 9.3% (`#13ffffff` to `#18ffffff`), pressed 15% to 17.2%, a track 20% to 23%, a field 10% to 11.8%, its hairline 14% to 16.2%, a box 4% to 5.2%, and the light ones a little the other way. Left as they are, on purpose: colors that equal Apple's documented ones (`#ff453a`, `#ffd60a`, `#ff6961`, Activity Monitor's link `#419cff`: already nominal), palettes (TextEdit's crayons, the Colors panel's), colors of file formats, art, Terminal's profiles (stored values), light colors of ours that are strong (Notes' yellow, Activity Monitor's blue), and the glass's laws (arithmetic on the display's values, `glass/MEASURE.md`). 357 tests. **Seen**: the earlier capture of a Mac's TextEdit (round 125), converted whole by `sips`, reads `#312e2d` on its bar, `#4f4c4b` on a control, `#1e1e1e` on its page, `#6f6d6c` on its title: the new Look values to the digit. From the r752 packages in the test VM, read in pixels: TextEdit's bar `#312e2d` and page `#1e1e1e`, Settings' ground `#2c2c28` and sidebar `#1a1a16`, Calculator's keys `#514f4f` on `#242323`, a window's minimize light `#f7d02c`, Activity Monitor's ground `#242323`, Notes' page, Font Book, Disk Utility's ground and table, Files' rows `#2d2d28` and `#393934`, each as the file says; in Light TextEdit's bar `#f5f5f5` and Settings' sidebar `#f9f9f9`; nothing in the journal. **Not checked**: a KDE or GTK app's controls after the token changes (generated, tests only), 2x, every panel of the kit by eye. **Short of a Mac**: the conversion is this Mac's display profile as ColorSync applies it, to the nearest of 255; values measured through a window behind others carry its wallpaper's warmth as before; the base palette, the accent colors and the labels are the design's own and were not measured. |
| 127, 2026-12-10 | 25, TextEdit: the format bar stays without the ruler | Seen on the Mac while it was idle (a read-only test document of mine opened in TextEdit in the background, its window photographed by number, TextEdit quit by its menu, its preferences unchanged): a read-only document has no ruler and has its format bar, the font's name, style and size blank, no segment lit. So the bar is not the ruler's: round 123 had Hide Ruler ⌘R take the bar too, and round 125 opened a read-only document without it. `textedit/qml/EditorWindow.qml`: `barred` is the bar (every rich document), `lined` the ruler; `FormatBar.qml`: `held` (blank pop-ups, nothing lit, nothing taken); `SizeField.qml`: no size, no figure. From the r745 packages in the VM, Dark: a read-only document opens with its bar (font, style and size blank) and no ruler; in an editable one ⌘R takes the ruler and leaves the bar; nothing in the journal. |
| 128, 2026-12-10 | 5, the glass by its law: a color keeps its strength, regular in Dark by the pane's size | The Mac was idle: ten more runs of two seconds of our hidden window (`glassprobe2`, `3`, `4` in `~/.cache/amb-measure/glass`, with `samp.py`, `tab.py`, `fit.py`): sixteen grays and sixteen colors behind panes 60, 90 and 120 high, six grays behind panes 40 to 240 high and boxes of ten sizes, black and white behind one pane in five proportions, each in Dark and Light, regular and clear (`glass/MEASURE.md`). Found: the glass works on the display's own values (clear is a straight line there within 0.4, bent when the capture is read as sRGB); each style is one law (saturate, gain, knee, lift) with nothing clipped; regular in Dark's knee goes by the pane's smaller side (64 to 104) and not by what else is behind; clear's blur goes by the pane's size. `design/tokens.ts`: `Material.law` (light and dark) for regular and clear, `glass.tone` (small 64, large 104), regular's blur 13; `dark` is gone. `tools/gen/targets/glass.ts`: `glassMaterial` gives each row two laws (`whole`, and `tinted`: the same under the owner's tint), `kneeFor`, `glassShows` (the shader's arithmetic); a seventh material `clear_dark`; `qml.ts` writes `Theme.material.*.whole`. The protocol is at version 2 (`clear_dark`; a client bound at 2 lays no tint over a material with a law); `glass/qml/pane.cpp` binds what the compositor has, `GlassPane.whole` says so, a name a version 1 compositor doesn't know is sent as the plain one; `glass/effect`: `Pane.whole` from the resource's version, `tone` is three numbers (gain, the knee for this pane's size, lift), the shader adds the lift after the tone; `shell/Glass.qml` names a law's material by its dark name in Dark and hides its tint where the pane is whole. `tools/glass-try.sh`: the checkout's Theme (it had the installed one), a home of its own (the shell reads `~/.config/ambrosia/settings.json` whatever `XDG_CONFIG_HOME` says: the test shell had been reading tenet's own settings, so `GLASS_DARK` never took, and a test banner left a "Probe" entry in its list of notifying apps, taken out again), `GLASS_RUN`. `glass.test.ts`: the tokens against the measured grays (within 3), colors (within 10), sizes, the tinted law, the stand-in tints. Seen in a KWin of its own on tenet's card over sixteen flat bands, read in pixels: the Dock and a banner within 3 of 255 of the Mac's, Dark and Light (the figures are in `glass/MEASURE.md`). From the r748 packages in the VM over the same bands: in Dark the Dock shows white as 207, black as 25, red as 238/39/34 and a banner 68 high white as 171, gray 125 as 122; in Light the Dock 244, 71, 255/84/80 and the banner 240, 187, green as 94/255/97 (a Mac's: 207, 25, 238/39/32; 244, 71, 255/85/78; 241, 187, 94/255/98); a taller banner is dimmer over white; a menu (thick) as before; `ambrosia_glass` loaded and KWin's blur not; nothing in the journal. Not looked at: the window strip and the outline (KWin's own panes, drawn by the law under their tint: arithmetic only), Control Center, Search, the notification center, 2x, an older effect with the new shell (tenet's live session: the shell is up there, the screen locked). |
| 126, 2026-12-10 | 5, the glass set to a Mac's, measured | The Mac was idle; its Dock hides, so the measure is of AppKit's glass itself: `glassprobe.swift` (ours, in `~/.cache/amb-measure/glass`) opens a borderless window that is never active and is ordered behind every other, lays `NSGlassEffectView` (regular, clear) over test patches and photographs the window by its number; seven runs of two seconds (Dark, Light, radii 10/20/40, pane heights 40/60/100/120). What it showed is `glass/MEASURE.md`. `design/tokens.ts`: `material.regular` (blur 15, saturate 2.15, Light #e5e5e5 at 58%, Dark #424242 at 30% with `dark: { saturate 1.3, gain 1.53, knee 0.71 }`), `material.clear` (blur 15, saturate 1.33, #dcdcdc at 32% / #575757 at 29%), `glass.refraction` (bevel 88, depth 67, index 1.5, `whole` 43, specular 0.25; no dispersion). `tools/gen/lens.ts`: the bevel's profile is the eighth power (it was the fourth), `lensFor` goes by the pane's half-side and not its corner; `lens.test.ts` holds the model to the measured table within 2.5 px. `tools/gen/targets/glass.ts`: a sixth material `regular_dark` and each material's `gain` and `knee`; the protocol's enum and `glass/qml/pane.cpp` name it; `shell/Glass.qml` asks for it in Dark. `glass/effect/shaders/onscreen.frag`: the new profile and fit, one read instead of three, `tone` after the saturation; `glass.cpp` sets it. Seen in a KWin of its own on tenet's card over the grid and a picture: our effect up, the Dock softer with the rim pulling the picture in. From the r742 packages in the VM, Dark, over the grid: the Dock on clear glass (dim, soft, the picture pulled in at its ends), a banner on `regular_dark` with its words readable over white tiles; `ambrosia_glass` loaded and KWin's blur not; no coredumps. Not looked at: Light from the packages, 2x, a menu, Search, the control center, the notification center, the heads-up displays, a pane mid-animation; our effect's lens against the measured table in pixels (the arithmetic is tested, the picture judged by eye). On tenet the new shell asks his running KWin's older effect for `regular_dark`, which it takes as regular: banners there are lighter than meant until the next login. |
| 125, 2026-12-10 | 25, TextEdit: View's zoom and dark background, Prevent Editing, Revert To | Measured headless (the Mac was in use): the `Edit` nib's File, Format and View menus (`nibdump.swift … Edit --bool IsLightAppearanceValueTransformer`: "Use Dark Background for Windows" is bound hidden in Light), TextEdit's binary for its zoom (in ×2, out ÷2, back to 1 from near a half or near double, 0.25 to 16) and the default `AlwaysLightBackground`, `docattr.swift` for what Cocoa keeps (`\readonlydoc1` and `\viewscale` in RTF only). `textedit/qml/EditorWindow.qml`: `zoom` (shown, animated by `zooming`) and `zoomTo`, `setZoom`/`zoomIn`/`zoomOut`; all that scrolls is on one Item `sheet` scaled from its top left, the text as wide as `flick.width / zoom`, `reveal`, the selection's and the spelling's view and the shortcut menu's place in zoomed measure, `hair` (no line under a screen pixel when small); `readOnly`/`styled`/`toggleReadOnly` (Qt's TextEdit puts its cursor at the end when read-only changes: selection and scroll put back), guards on cut, paste, attach, link, transform, smart typing, drops, spelling guesses; `revert` (the file read again, the window's size kept); `load` takes read-only and zoom from RTF, `write` gives them. `textedit/src/editor.cpp`, `attachments.cpp`, `tables.cpp`: `Editor.readOnly`, refused first thing in each of the 41 methods that change the document. `Look.qml`: `paperDark` = Dark and `Prefs.darkBackground`, for the page, desk, text, selection; `Editor.dark` follows it, so colors are true on white. `Ruler.qml`: `zoom` (marks and markers apart by it, a number every 1, 2, 4 or 8 marks). `MenuBar.qml`: the rows, `styled` for those that change text. **A fault cured on the way: a document longer than its window opened scrolled some lines down** (the text was filled before the window had a size, and showing the cursor in a view of negative height pushed it down 120 px; since round 123 at the latest): `reveal` waits for a view. Dev build in the VM: a read-only 200% document opens so, without its ruler; ⇧⌘. and ⇧⌘, step with the ruler following down to 50% (a number every 4 cm), in Wrap to Page (page and its hairline box) and in plain text; a table's lines hold at 50% and 200%; the dark background off and on again (kept in textedit.conf), the row absent in Light; Prevent Editing keeps the selection and the place, refuses typing and Cut, marks the document Edited; saved, the file says `\readonlydoc1` and `\viewscale200` and Cocoa reads both; Revert asks and brings the saved state back; nothing in the journal. From the r739 packages: a read-only document saved at 200% opens so, at its top and without its ruler; ⇧⌘, brings it to actual size; Format says Allow Editing with Make Plain Text and Table… gray; a 200% document with its ruler (the library's picture); no coredumps, nothing in the journal. Not looked at: 2x, the pointer over a zoomed link or table line, a zoomed picture, Revert of a Word document or a plain text, the panels (Table, Properties) beside a read-only document, zoom beyond 200% or under 50%. |
| 124, 2026-12-10 | 5, liquid glass: a pane is a lens, and the materials clear up | Justin asked for real liquid glass, with a list of open-source shaders to study (kube.io's write-up, Prismal's, liquid-glass-studio's; read for the optics, none of their code taken). `glass/effect/shaders/onscreen.frag`: a rounded pane is a slab of glass with a convex squircle bevel; `lensShift` gives how far in the picture is read at a place in the bevel (the surface's slope there, Snell's law, the ray carried down through the glass's height: height × tan(i − r)), once per color with the index `dispersion` lower and higher; `lensShine` is Schlick's Fresnel over the flat top's, mixed toward white by how the bevel faces the light (`light`, from the tokens' angle). The lens fits the pane in the shader (bevel ≤ corner radius, ≤ half the pane; depth in proportion; none for a square pane) and never reads past the pane's middle. It replaces round 39's outward bend, so no margin is wanted. `tools/gen/lens.ts` is the same arithmetic with tests (`lens.test.ts`, which also holds the shader to the same lines); `tools/gen/targets/glass.ts` writes `Tokens::lens` and `Tokens::light`. `design/tokens.ts`: `glass.refraction` is `{ bevel 20, depth 36, index 1.5, dispersion 0.04 }`; materials thin 8, regular 12 (tint 50%/46%), thick 20 (68%/64%), clear 5 (white 14%/10%); the Dock is clear. `tools/glass-try.sh` takes `GLASS_WALLPAPER`. | 350 tests. On tenet's card in a KWin of its own (`glass-try.sh`) over a grid and a detailed picture: the picture shows through the Dock, softened, and bends round its rim and corner; the rim is lit. A reserved word (`half`) had the shader fail without a word for three runs: KWin's blur drew instead (now in CONTEXT.md). From the r734 packages in the test VM (Dark): our effect up and KWin's blur retired; the Dock clear over both pictures; a menu, a banner and the menu bar readable over the grid; the control center's capsules clear with lit rims over its backdrop; nothing in the journal, no crash. Not checked: Light in the VM (seen in the nested KWin only), 2x, Search, the emoji picker, the ⌘Tab strip, notification center, a pane while it animates. Not measured against a Mac's Liquid Glass (the Mac was in use): every number here is the design's. |
| 123, 2026-12-10 | 25, TextEdit's menus toward a Mac's: Insert, Select Line, Kern, Ligatures, Baseline, Copy/Paste Style and Ruler, Writing Direction, Show Ruler | Measured headless (the Mac was in use): `~/.cache/amb-measure/tvact.swift`, an NSTextView of our own in no window, runs AppKit's actions on a selection and prints what they leave (Kern's Tighten and Loosen step a 72nd of the size to the hundredth of a point and leave the selection's last letter; Use None is `NSKern` 0; Superscript and Subscript count levels and leave the size alone; Raise and Lower a point; Outline a stroke of 3; a line break is U+2028, a page break U+000C inside the paragraph; right to left turns a paragraph's alignment to the right; a selection's direction is the Unicode embedding marks in RTF) and Cocoa's RTF, HTML, .docx and .odt for each; `docattr.swift` the document's own (`\readonlydoc1`, `\viewkind1`, `\viewscale`). `textedit/qml/rtf.mjs`: a run's `level`, `rise`, `kern` (0: none at all), `ligature`, `outline`, a paragraph's `page` (it begins a page: Cocoa's `\page` ends the one before) and `direction`, the model's `paged`, `zoom`, `readOnly`, only where they say something, read and written as Cocoa does (`\super2`, `\up`/`\dn` in half points, `\kerning1\expnd\expndtw` rounded down, `\expnd0\expndtw0\kerning0`, `\CocoaLigature`, `\outl\strokewidth60`, `\rtlpar`, `\pardirnatural`); `docx.mjs` (`w:spacing`, `w:position`, `w:outline`, `w:br w:type="page"` and `w:pageBreakBefore`, `w:bidi` with left and right as the line's start and end), `odt.mjs` (`fo:letter-spacing`, `style:letter-kerning`, a baseline moved as a share of the size where Cocoa writes a measure, `style:text-outline`, `fo:break-before`, `style:writing-mode`), `html.mjs` (as Cocoa writes: `vertical-align` in px, `letter-spacing`, `font-kerning: none`, `font-variant-ligatures`, an outline as a stroke round letters of no color, `dir="rtl"`; read as Cocoa reads a page: no kerning where the page says none). `textedit/src/editor.cpp`: `Type` (the properties and `lay`, what Qt draws for them), `script`, `kern`, `ligatures`, `copyStyle`/`pasteStyle`, `copyRuler`/`pasteRuler` (kept while the program runs), `insertBreak` (a page break is the next paragraph's `PageBreak_AlwaysBefore`, which Qt's own paging obeys in Wrap to Page and on paper; Return in such a paragraph doesn't make another: `settle`, only where text was added), `direction`/`setDirection`, `textDirection`/`setTextDirection`, `lineRange`. `textedit/qml/SelectLinePanel.qml` (new: TextEdit's own panel by its nib, 253 by 62), `EditorWindow.qml` (`showSelectLine`, `selectLine`, `insertBreak`, `ruled`: Hide Ruler takes the format bar with it; Wrap to Page read from and written to the file as `\viewkind`), `MenuBar.qml` (Edit ▸ Insert, Find ▸ Select Line… ⌘L, Format ▸ Font ▸ Kern, Ligatures, Baseline, Copy Style ⌥⌘C, Paste Style ⌥⌘V, Format ▸ Text ▸ Writing Direction, Hide/Show Ruler ⌘R, Copy Ruler ⌃⌘C, Paste Ruler ⌃⌘V; **a menu three deep is made after the bar is whole (`nest`): written in place, Qt.labs.platform completes it before its parent has a handle, makes it a widget menu, and the D-Bus menu export falls over on it**). `packaging/keyd/command-option` and `command-control`: ⌥⌘[ and ⌥⌘] reach the app (they were ⌘'s Back and Forward), and ⌃⌘C and ⌃⌘V (they were ⌘C and ⌘V). | `textedit/type.test.ts` (7 tests on Cocoa's own samples `cocoa-type`, `cocoa-direction`, `cocoa-view`: read, written, read back, in all four formats); `bun test` 343 pass. A .docx and an .odt written from the sample are valid by the OOXML and ODF schemas and read by Cocoa; our RTF read back by `textutil` word for word. Dev build in the test VM on a document of every kind of thing: it draws kerning tightened, loosened and none, super- and subscripts, a right-to-left paragraph; Select Line (⌘L, "3", Return) selects the third paragraph and gives the keys back; Loosen from the menu and by ⌥⌘] (once keyd lets it through) widens the line; ⌘R hides and shows the ruler with the format bar; Insert ▸ Page Break and a file's own page break start a page in Wrap to Page and are saved as `\page`; Copy Style in tightened text and Paste Style on another line, Writing Direction ▸ Right to Left on it: saved as `\kerning1\expnd-4\expndtw-20` and `\rtlpar\qr`; Copy Ruler there (⌃⌘C) and Paste Ruler (⌃⌘V) on another line: saved right to left too; the three menus (Font, Text, Insert) and Kern's and Writing Direction's own rows seen in the bar. Not checked: the selection's direction, ligatures by eye (Inter has none to turn off), Insert in plain text, 2x, Light; the Select Line panel against the real one, and whether a Mac's Hide Ruler takes the format bar too (the Mac was in use). **Short of a Mac**: Qt Quick draws a document's text its own way, so super- and subscript are Qt's (smaller letters) and one level, a baseline raised or lowered by points is kept and drawn on paper but not in a window (no Raise and Lower rows), an outline is kept and not drawn (no Outline row); a page break is a paragraph's, so one can't stand in the middle of a paragraph, and Undo of a deleted one brings its paragraph back without it; no Styles…, Spacing…, List…, Highlight, Character Shape, Show Substitutions, Speech, Page Setup…; the Select Line panel is one to a window. From the r730 packages: in the test VM the packaged TextEdit opens the test document with nothing in the journal, its Format ▸ Font ▸ Kern menu shows in the bar, ⌘L "3" Return selects the third paragraph, ⌥⌘] twice loosens it (keyd's new lines came with the package), ⌥⌘C there and ⌥⌘V on the fourth gives it that look, and the saved RTF has the kerning and the file's page break; tenet has them too (locked, keyd off). |
| 122, 2026-12-10 | 25, TextEdit: document properties, Open Recent, a page's pictures, Transitional as Cocoa's; its Settings by the nib | Measured headless (the Mac was in use): `~/.cache/amb-measure/nibdump.swift` reads a nib of an app's without showing a window (the views' frames, fonts and control sizes, and the menus with their keys: TextEdit's whole menu bar, its Preferences and DocumentProperties nibs), `props.swift` writes and reads Cocoa's document properties in each format, `htmlout --transitional` and `textutil -baseurl` for pages. `textedit/qml/rtf.mjs`: a model's `info` ({ title, author, company, copyright, subject, comment, keywords[] }, only what says something), read from `\info`'s groups and written as Cocoa writes them (`infoWords`: Windows Latin bytes, `\uc0\uN ` for the rest, a line's end as a backslash before one), `properties()` (the one shape for every format). `docx.mjs`: `docProps/core.xml` and `app.xml` (`src/docx.cpp` lets `docProps` through); `odt.mjs`: `meta.xml` (a company and a copyright as `meta:user-defined`); `html.mjs`: the title and meta elements, `parse(source, base, { pictures })` (an `img` a run with `picture`, its address), `write` for the Transitional kinds (`fonted`: `<font face size color class>` around runs of one font, `<u>`, `<s>`, `align`). `src/app.cpp`: `pictures(sources)` (files and data: addresses into a folder under names of their own; nothing from the network), `recents`, `noteRecent`, `clearRecents` over `kit/recents.h` (new: `~/.local/state/ambrosia/<app>-recents.json`, ten, `kitRecentRows` with the folder after a name two share). `qml/PropertiesPanel.qml` (new), `EditorWindow.qml` (`info`, `setInfo`, `whole()`, `showProperties`, a page's pictures made attachments), `MenuBar.qml` (Open Recent, Show/Hide Properties), `Prefs.qml` (author, company, copyright, `newInfo`), `SettingsWindow.qml` (rows at the nib's y + 32 on both tabs, 11-point small controls, Properties' three fields; the window 595 tall), `kit/PrefCheck.qml` (`size`), `kit/PrefPopup.qml` (`small`). Preview: `App.recents`/`noteRecent`/`clearRecents`, File ▸ Open Recent. Tests: 72 in `textedit/` (properties in RTF, Word, OpenDocument and pages; Cocoa's six Transitional outputs line for line; pictures). Seen in the test VM, dev builds: a page with pictures (beside it, in a folder, written into it, one at twice the dots), the panel showing a page's and an RTF's properties, a field typed into and a keyword added, saved and read back in the file, Open Recent in both apps, both Settings tabs. From the r727 packages: the page's pictures drawn, the panel shown and hidden by ⌥⌘P, Settings at its new size, nothing in the journal; installed on tenet. |
| 121, 2026-12-04 | 25, TextEdit: web pages (.html) opened as formatted text and saved | Measured first, headless (the Mac was in use): `textutil -convert rtf` for how Cocoa reads pages, and `~/.cache/amb-measure/htmlout.swift` (NSAttributedString's HTML writer with the excluded elements TextEdit's HTML Saving Options stand for) for how it writes them; TextEdit's own strings for the words. `textedit/qml/html.mjs`: `tree` (a lenient HTML reader: implied ends of p, li, td, tr, dt/dd; entities; raw text elements), `declarations` and `sheet` (CSS with its shorthands spelled out; rules by tag, class and id, in order of weight), `parse` (looks inherited down the tree; blocks into paragraphs with their margins; lists, tables with spans and each cell's four sides, a table in a cell as tabbed lines; links resolved from the page's address; Cocoa's kept spaces read back) and `write` (classes numbered by look as Cocoa numbers them, a link around spans around b/i/sup/sub, lists beside their items, tables, runs of spaces as Cocoa alternates them; `type`, `styling`, `charset`, `preserve`). `App::read` says `html` by the name and decodes by `QStringDecoder::decoderForHtml`. `EditorWindow.qml`: format "html" (open, the lossy question, `isWord`, `write`, the Save sheet's item; with files in it the document becomes an .rtfd beside the page). `Prefs.qml` and `SettingsWindow.qml`: `htmlAsCode`, `htmlType`, `htmlStyling`, `htmlEncoding`, `htmlPreserve`. `kit/PrefCheck.qml`: `room`, a label too long for it tightened as AppKit tightens one. | `bun test` (`textedit/html.test.ts`, 8 tests on `samples/html`): two pages read as Cocoa's own reading of them says, paragraph by paragraph; our page of three probe documents equal to Cocoa's under Embedded CSS, Inline CSS, No CSS, XHTML and Preserve white space; nine documents written and read back unchanged in three modes; Cocoa's pages read back as the documents they came from. Dev build in the test VM: a page opened (headings, bold, a link, a quote, lists), a letter typed (the question; Overwrite), ⌘S (the file is a page of our writer's), a new document saved by File Format ▸ Web Page (.html), Settings' new rows. From the r724 packages: a page Cocoa wrote opened in the test VM with its faces, slants, colors, alignments and lists; a browser is still what opens a page by default (`xdg-mime query default text/html`). |
| 120, 2026-12-04 | 25, Files: a Word document's list marks and pictures | `files/src/previews.cpp`: `wordLists` reads the numbering part (each `w:abstractNum`'s levels: `numFmt`, `lvlText`, `start`, `ind`; each `w:num`'s `lvlOverride`/`startOverride` over them), `wordNumber` and `wordBullet` write a marker (decimal, letters, roman, `%1.%2.` from the levels above; Symbol's and Wingdings' bullets as •, ◦, ▪), `finish` counts each list level by level and puts the marker where the first line would begin; a paragraph style's `ind` and `numPr` count where the paragraph says none (`WordStyle.left/first/list/level`). `w:drawing` and `w:pict` become a picture in the line (`a:blip r:embed` or `v:imagedata r:id` through the part's relationships, `wp:extent` in EMU or the shape's points; 8 on a first page, 48 in a whole document). | Dev build, bench on tenet (`flow-run.sh`): pandoc's list samples (numbers, letters, nested bullets, a list in a table's cell) and our own Word sample (bullets •/◦/▪, 1./a./i., its picture 72 by 36 points by pixel count) drawn whole and looked at. From the r721 packages: Quick Look of our Word sample in the test VM shows its bullets by depth, 1./a./i., a second list beginning at 1 again, the table and the picture. |
| 119, 2026-12-04 | 25, Files: Quick Look shows a document of words whole | Measured first: a Mac's own Quick Look panel on test documents, behind everything (`~/.cache/amb-measure/qlpanel.swift`: `QLPreviewPanel`, its views' frames, a picture by window number). `files/src/previews.cpp`: each reader split into reading (`wordText`, `odfText`, `richText` → `Text`: blocks, page, margins, the saved window's width) and drawing (`firstPage`, `rich`), with `whole` (no stop at a page's end, 40,000 paragraphs, 48 pictures, 64 MB of RTF); `drawBlock` out of `drawBlocks`; `Previews::Flow` reads a document whole, lays it a point a pixel (each block's top kept), and draws any strip of it on nothing. `files/src/flow.{h,cpp}`: the QML element `DocumentFlow` (reads on the thread pool from the item's thumbnail source; `wide`, `tall`, `pageTall`, `sheet`, `strips`, `source`) and the provider `image://flow/ID/N` (512-point strips at the screen's scale). `QuickLook.qml`: `flowed`, a `ListView` of strips on the page (white for a Word document), the panel sized `wide + 10` by `pageTall + 43`. `Thumbnailer::openDocument`. `--bench-thumbs` with `AMBROSIA_FLOW_OUT=DIR` reads each whole and keeps its strips. | Dev build in the test VM, Dark and Light: panels of 602×843 (.rtf and .rtfd saved 576 wide), 816×849 (.odt), 630×885 (an A4 .docx), 647×835 (a Letter .docx): the Mac's own to the point; words at 8, 3 (text view) and at the page's margins (sheet) as on the Mac; scrolled to the end; arrows from one document to the next; full screen; a sheet still its first page. Bench: 32 samples, 99 OpenDocument texts and 69 of macOS's own RTF files all read whole; 5,000 paragraphs with a 300-row table read in 0.35 s, 2 ms a strip. From the r721 packages: the long Word document on its white sheet at 630×885 in the test VM, scrolled, the arrows through eleven documents to the last; no errors logged. |
| 118, 2026-12-04 | 25, Files: rich text (.rtf, .rtfd) as its first page; Word tables as grids | `files/src/previews.cpp`: one set of blocks for every reader (`Block`, `Grid`, `GridCell`, `CellLook`, `drawBlocks`, `drawGrid`, `joinDown`, `paper`), runs with `family`/`hint` (the font named, as fontconfig gives it; `hintOf` for a face of its kind), `italic`, `underline`, `strike`, `script`, `back`, and a picture in the line (`size`, `picture`: an unseen letter as wide as it, the line made as tall); paragraphs with `first`, `tabs`, `tabEvery`. `Rtf` reads RTF by `textedit/qml/rtf.mjs`'s rules (groups and destinations, fonts with PostScript names, colors with Cocoa's expanded table, code pages through `QStringDecoder`, `\u`, `\listtext` as the mark, HYPERLINK fields, `\NeXTGraphic` from the package's folder, `\trowd`…`\row` into a `Grid`, `\page` and `\pagebb` as the page's end) and `rich()` lays it on the Mac's page (`vieww` + 10 points across the page's width, at most twice its size; 50/1024 margins; 5 points of line padding). `word()` reads `w:tbl` into grids (gridSpan, vMerge, shd, tcBorders over tblBorders over the table style's; `tblStylePr` skipped), `w:i`, `w:u`, `w:strike`, `w:rFonts`, `w:highlight`, `w:vertAlign`, `w:ind`, and stops at `w:lastRenderedPageBreak` or a page break. `thumbnailer.cpp`: `.rtf` and `.rtfd` are `Kind::Office` before the text check; `readFrom()` gives a package's `TXT.rtf` to the pool and to `make`. `iteminfo.cpp`: `preview` "page" for both (before text/plain; in the package branch). `thumbbench.cpp` lists `.rtfd` folders among `Kinds` | The Mac's thumbnails of my own test files through `QLThumbnailGenerator` (`~/.cache/amb-measure/qlt.swift`), measured by ink bands (`ink.py`): ours within 2 px of a Mac's in where the text begins, ends and wraps for three calibration files (the lines a pixel or two apart further down: Inter for Helvetica). Dev build on tenet over 26 documents (Cocoa's RTF samples, two .rtfd, Word files with tables, two .odt: all made, 0.4 ms median for RTF) and over 69 of macOS's own RTF resource files in twelve languages (all made, 92 ms the longest, a Korean license). Test VM, dev build: the list shows pages for .rtf and .rtfd, Quick Look shows an .rtfd's page with its pictures and goes on to an .rtf by the arrows. From the r716 packages: the packaged Files in the test VM lists .rtf and .rtfd with their pages and Quick Look shows an .rtfd's page with its pictures, the same as the dev build's by its colors' counts; no errors in the journal, nothing crashed; installed on tenet. Not checked: 2x, Light; the icon view and the gallery; RTF written by Word or LibreOffice themselves; right-to-left text beyond one Arabic file |
| 117, 2026-12-04 | 25, TextEdit: a cell's four sides; Files: an OpenDocument text's first page | A cell in rtf.mjs's model may have `edges` ([{ w, color }] for top, left, bottom, right), there only where the four aren't alike; `border` is then the widest. `rtf.mjs` reads each `\clbrdr` side (a merged cell's right and bottom from its last pieces) and writes them (a merged cell's on its outer pieces); `xml.mjs`: `sided(cell, sides)` and `sideOf(cell, i)`, used by `docx.mjs` (`w:tcBorders`, else `w:tblBorders`' outer and inner lines; a cell merged down takes its bottom from its last piece) and `odt.mjs` (`fo:border-top` and the others; a file TextEdit wrote says each cell's own sides, anyone else's line between two cells is either's). `textedit/src/tables.{h,cpp}`: the `Edges` property on a cell's format (text: four sides with \| between), `edgesText`, `edgesList`, `edgesOf`, `Box::edged`, `edges` and `line(i)`; `tableCells` gains `edged` and `lines`; `setCellBorder` clears the sides, `setCellBorderColor` recolors them. `EditorWindow.qml`: `tables.lines` drawn as rectangles after the borders all round; a drawn line is at least a pixel (`1 / ratio`); `Editor::exportPdf`: sides as filled rectangles, no line under 0.25 pt. `files/src/previews.cpp`: `opendocument()` beside `word()` (styles of `styles.xml` and the content's automatic ones with their parents and sizes in percent, the first master page's layout, paragraphs, spans, hidden text left out, lists with markers from their list styles, tables as grids with column widths, spans, fills and each side's line, pictures from the zip, the page ended at `text:soft-page-break` or a paragraph that breaks the page); `Previews::office` calls it for an .odt with no `Thumbnails/thumbnail.png`. `thumbbench.cpp`: `AMBROSIA_THUMBS_OUT=DIR` keeps each kind's thumbnail at 1024 to look at. Quick Look: `ItemInfo::preview` says "page" for an office document (`Thumbnailer::isDocument`), `QuickLook.qml` shows its thumbnail asked at 1024 (`sheet`, `firstPage`), sized by the page; the panel first appears once the page is there and keeps its size while the next one is made (`waiting`, `settle`, `opened`). Tests: docx (sides read, written, read back, through RTF too), odt (rules above and below read, written with each side, read back). | `bun test` (323 pass). Cocoa reads our RTF's sides exactly (`textutil -convert html`: `border-width: 1.0px 0.0px 0.5px 0.0px`) and writes the same shape back. Both readers over the real files again (53 + 92 .odt, 92 .docx): none fails; 115 of 669 cells now have sides of their own; through RTF and back they differ only by a twip's rounding. In the test VM (dev build, Dark): the sample's ruled table shows its heavier rule above and hairline below and no sides, in the window and in an exported PDF; the Table panel reads 1 px there and a step up boxes the cell on all four sides; saved in place, the .odt validates against OASIS's schema and holds `fo:border-top`… for the ruled cell and `fo:border` for the boxed one; pandoc's LibreOffice tables (lines of 0.002 cm) show their lines and no see-through strip. Files' page drawing on tenet (dev build, no window: `--bench-thumbs` with `AMBROSIA_THUMBS_OUT`): 99 .odt (ours, Cocoa's, 53 of pandoc's and 30 of LibreOffice's conversions with their saved thumbnails taken out) each made in about 1.3 ms; looked at: the sample (title, runs, lists from 4 and 9, the merged and filled table, the ruled one, the picture), one TextEdit saved, pandoc's captioned picture, mixed numbered lists, merged cells, headings. Quick Look in the test VM (dev build): Space on an .odt TextEdit saved shows its page in a panel 765 by 1020, the arrows go to an A4 one (701 wide) and back. A Word document with the same tables (our writer's, valid by wml.xsd) shows its rules in the window. From the r712 packages (test VM): Files gives every .odt in the test folder a page for its icon (those TextEdit wrote had the kind's icon); Space on one TextEdit saved shows its page (the boxed cell, the ruled one, the merged table) in Quick Look, on Word documents too, the arrows going from one to the next; the packaged TextEdit shows the saved .odt's boxed and ruled cells, LibreOffice's hairline table with its lines and no see-through strip, and the Word document's rules. Not checked: 2x, Light; a sheet or slides in Quick Look (the same drawing as their icons). |
| 116, 2026-12-04 | 25, TextEdit: OpenDocument texts (.odt); notes and close-set paragraphs in Word documents too | `textedit/qml/xml.mjs` (new): the XML reader moved out of docx.mjs (`xml(source, namespaces, mixed)`: `mixed` keeps text where it stands among the elements, as elements named "#", which an .odt's paragraphs need; `child`, `children`, `find`, `escaped`, and `closeUp`, which takes the space between paragraphs of one style that say so). `textedit/qml/odt.mjs` (new): `parse(parts)` → rtf.mjs's model from `content.xml`, `styles.xml`, `meta.xml` and `settings.xml` (styles by family with their parents, default styles, fonts by their declared names, list styles, spans, links, notes, lists with `text:continue-list`/`continue-numbering` and items' own first numbers, tables with covered cells and edges said by either neighbor, frames with pictures and text boxes, sections and indexes read through, white space counted as a reader counts it, tab stops from the indent unless the settings or Cocoa's writer say otherwise) and `write(model)` → `{ parts, media }` (`mimetype`, content with automatic styles written once each, styles, meta, settings with `TabsRelativeToIndent` false, the manifest). `docx.mjs`: footnotes and endnotes (their parts, each with its own links), `w:contextualSpacing`. `textedit/src/docx.cpp`: `read` tells a Word document from an OpenDocument text (its `mimetype`) and takes an .odt's pictures from wherever it keeps them; `write` puts `mimetype` first, stored, with no extra field. `App::read` answers `{ odt, parts, media }`; `EditorWindow.qml`: `format` "odt", `isWord` says which, the Save sheet's third format. The desktop file takes the type. 18 tests (`textedit/odt.test.ts`) on `samples/odt/` (a document in LibreOffice's shapes made by `make-office.py`, three of Cocoa's own), 2 more in `docx.test.ts`. | `bun test` (323 pass). What `write` makes validates against OASIS's ODF 1.2 schema (xmllint, RELAX NG; the manifest against its own), from bun and as the app zipped it in the VM (`mimetype` first and stored: `file` and Spotlight say OpenDocument Text; a picture's bytes came back the same); textutil reads our files. **LibreOffice 26.8 installed in the test VM for this** (removed again after): its picture of an .odt TextEdit saved shows what TextEdit's window does (heading, runs, link, lists from 4 and 9, nested bullets, merged and filled cells, tab stops), and its picture of a .docx TextEdit saved in round 115 (not checkable then) differs from the original only in what this round then cured (list paragraphs stood apart). Readers compared: pandoc's 53 public .odt samples against Cocoa (`textutil -convert txt`): the same words but for hidden text Cocoa shows and line ends; the 92 Word test documents converted by LibreOffice to .odt: no file fails, and the reading is the Word reading's. In the test VM (dev build, Dark): the LibreOffice-shaped sample opened (styles, lists, table, picture, note); the first-change alert, Overwrite and ⌘S wrote a valid .odt in place; a new document saved as .odt from the File Format pop-up (three rows); a LibreOffice document with a picture and a caption opened, changed and saved with the picture intact. From the r708 packages (test VM, LibreOffice gone again): an .odt's default app is TextEdit and `xdg-open` opens the sample in the packaged one; the first-change alert, Overwrite and ⌘S wrote an .odt in place that validates; the picture sample shows its caption under the picture; the Word sample's lists stand close. r708 is on tenet (locked; no new dependencies). Not checked: Files' Kind and Quick Look for an .odt (Files draws no page for one that carries no thumbnail, as ours don't); Light, 2x; LibreOffice on a file with every feature at once beyond the sample; Word itself. |
| 115, 2026-12-04 | 25, TextEdit: Word documents (.docx) | `textedit/qml/docx.mjs` (new): `xml` (a small XML reader: elements, attributes, text, namespaces brought under the usual prefixes whatever a file calls them), `parse(parts)` → rtf.mjs's model (styles and theme fonts resolved, numbering, links, tables, pictures, text boxes, symbol fonts) and `write(model)` → `{ parts, media }` (document, styles, numbering, relationships, content types). `textedit/src/docx.h`, `.cpp` (new): the zip opened and closed with KArchive's KZip (parts as text, the media folder's files put in a temporary folder the Editor reads as it does an .rtfd's; written whole in memory, then put in place). `App::read` answers `{ docx, parts, media }` for a zip, `Editor::writeDocx` zips what docx.mjs wrote with the pictures it names. `EditorWindow.qml`: `format` and `lossy`, `load` for Word, `isWord`, `write`, the Save sheet's two formats, `askLossy` (the alert at the first change), `Main.duplicate` and File ▸ Duplicate (⇧⌘S); a model's attachment runs say what they are kept under (`kept`), so a duplicate needs no folder. Lists' first numbers: `list.start` in the model, RTF's `\levelstartat`, Word's `w:start`/`w:startOverride`, Qt's `QTextListFormat::start`. `Editor::setModel` tidies tables after its edit block (empty paragraphs beside a table kept their line only after an edit). `files/src/format.cpp`: Finder's names for .docx, .doc and .odt. The desktop file takes Word's type; PKGBUILD: ambrosia-textedit depends on karchive. 16 tests (`textedit/docx.test.ts`) on `samples/docx/` (a document in Word's shapes made by `make-word.py`, two of Cocoa's own). | `bun test` (303 pass). The writer's parts validate against the standard's schema (xmllint, ISO 29500-4 wml.xsd) both from bun and as the app zipped them in the VM, where the picture's bytes came back the same; textutil reads our files. Our reading beside Cocoa's (`textutil -convert txt`) on pandoc's 92 public test documents: the same words in 85, ours nearer in 7. In the test VM (dev build, Dark, one look in Light): the Word sample (headings, runs, links, three kinds of list, a merged table, a picture), six of pandoc's (numbered headings that go on from 1 to 6, tables, a picture, merged heading cells, text in shapes); the first-change alert's three answers (Duplicate: the copy has the change, the original none; Overwrite then ⌘S: a .docx in place; Cancel: the change gone, not Edited); a new document saved as Word from the File Format pop-up; a Word document with a pasted file asked to become an .rtfd and the .docx stayed; ⇧⌘S on a document with a picture and a file; a zip that is no Word document says so; empty paragraphs before, between and after tables in RTF and .docx. From the r705 packages (test VM): a .docx's default app is TextEdit and `xdg-open` opens the sample in the packaged one; the first-change alert, Overwrite and ⌘S wrote a .docx in place (a zip of nine parts); Files lists the test folder with Kind "Word 2007 (.docx) Document". r705 is on tenet (locked; karchive was there already). A document of 2,960 paragraphs and 80 tables opens in about three seconds. Not checked: Word itself reading our files (none here: the schema and Cocoa stand in), 2x. |
| 114, 2026-12-04 | 25, TextEdit: tables | `textedit/qml/rtf.mjs`: a paragraph in a table has `cell` ({ table, row, column, rows, columns, width, border, borderColor, fill, valign }), read from `\trowd` … `\cell` … `\row` (Cocoa's cell words; another writer's widths by `\cellx`; merged cells by `\clmgf`/`\clmrg`/`\clvmgf`/`\clvmrg`; a table inside a cell as text) and written as Cocoa writes it (`writeTable`); 7 tests added on AppKit's own `samples/cocoa-table*.rtf`. `textedit/src/tables.h`, `.cpp` (new): a table is the document's `QTextTable`, of which Qt draws nothing; a cell's looks are properties of ours in its format (`Tables::Border`, `BorderColor`, `Fill`, `Valign`, `Width`), `shape` gives the table its column widths (a cell's own width fixed, the others sharing the rest), `lay` says where every cell is after a layout and moves each cell's lines to where its upright alignment puts them (the layout's positions only: nothing in the document changes), and the Editor's `insertTable`, `setTableSize`, `mergeCells`, `splitCells`, `setCellAlignment`/`Upright`/`Border`/`BorderColor`/`Fill`, `tableKey`, `setColumnWidth`, `tidyTables` (an empty paragraph beside a table keeps its line; a table from elsewhere is dressed as a new one). `editor.cpp`: `tableCells`, `table`, `model()`/`setModel` with cells, `exportPdf` pages the copy itself and draws fills under and borders over Qt's text, the columns shared for the paper. `attachments.cpp`: a copy of cells stays in the program as a fragment, pasted as a table (as words inside one). `kit/tableredraw.h` (new; TextEdit and Notes): everything from the first table to the paragraph after the last is marked to be drawn again whenever the TextEdit draws anything again. `kit/selection.h`: `cells` (a cell's lines fill to its text's edges; a selection across cells fills each whole). `TablePanel.qml` (new), `EditorWindow.qml` (fills under the selection, borders under the text, Tab and ⇧Tab, the column drag, the caret re-placed after a layout), `MenuBar.qml` (Format ▸ Table…), `glyphs.js`. | On the Mac, in the background: AppKit's Table panel shown by a helper of ours (`tablepanel.swift`: frames, colors, the default table and its RTF, what Tab, the steppers, Merge and Split do), and `textutil -convert html` on files TextEdit wrote in the VM (a filled cell with a 3 px blue border: `background-color`, `border-width: 3.0px`, `padding: 0.0px 5.0px`; a list in a cell; a table ending the text). Dev builds in the test VM: Cocoa's four samples open drawn as on the Mac; Format ▸ Table… in a new document, typing over, in and under the table, Tab through the cells and out; the panel's steppers, Rows 0 and Undo back; Merge (each cell's paragraphs kept) and Split and two Undos; Cell Background's pop-up and both color wells through the Colors panel; a column's line dragged and undone in one step; a pasted picture, a misspelled word and a numbered list in cells, the others centering upright beside them; cells copied and pasted under the table and into a cell; an HTML table from the clipboard; Wrap to Page; Light; Make Plain Text; Export as PDF rendered by pdftoppm (fill, thick and thin borders, upright middle, columns 189/215/218 after a drag). Bright pixels counted in each text's place after every selection and keystroke: none drawn twice in TextEdit or Notes now (the r697 Notes drew a cell's text two and three times). From the r702 packages: TextEdit's sample through three selections with nothing drawn twice, Format ▸ Table… and Merge Cells; a note's table through two selections, the same. Not checked: Print's panel itself (it takes the same PDF), a table across two pages, a right-to-left cell, 2x. |
| 113, 2026-12-04 | 25, TextEdit: an attachment opened by two clicks | `Editor::openAttachment(at)` in `textedit/src/attachments.cpp` (the file's bytes written under its name into a `QTemporaryDir` of the program's, once, and `xdg-open`); `EditorWindow.openAttachmentAt` finds the attachment under a place from what the overlay draws; a `TapHandler` in the rich TextEdit. | Dev build in the test VM: two clicks on the red picture of `m2.rtfd` opened `red.png` in Preview from `/tmp/ambrosia-textedit-…`; the folder was gone after TextEdit closed. From the r697 packages: the same two clicks opened `red.png` in Preview. Not checked: an icon's file, a PDF, a document never saved, two attachments of one name. |
| 112, 2026-12-04 | 25, the selection's shape in TextEdit and Notes | `kit/selection.h` (a header alone; the `SelectionShape` QML element): from a text document, the selection's two ends, the part in view and a counter of layouts, the rectangles a Mac would color (`rects`): on each line from the first selected letter (or the text's left edge when the selection came in from the line before) to the last (or the text's right edge when it runs on), the next line's top taken as this one's bottom when the selection runs on and the room is a paragraph's spacing or a line's (not a page's gap), equal neighbors joined; lines in a table left out. `EditorWindow.qml` and `NotePane.qml` draw them under the TextEdit in the color it selects with, now opaque (`Look.selection` in TextEdit, `Look.noteSelection` in Notes: the old color over the page's), so the two colorings show as one; TextEdit's plain documents count layouts too (`laid`); the patch left of a selected attachment that begins a centered line takes the selection's color when the selection came from the line before. | On the Mac, in the background: a text view of ours (`seltest.swift`) with wrapped, centered, indented, empty and right-aligned paragraphs and a selection across them, drawn to a picture: edges at the text's (5 in from the view's), the paragraph spacing filled, selected red text and a selected link drawn in the selection's text color. Dev builds in the test VM: the same document in TextEdit selected by a shift-click gives the same shape in Dark and Light (one color in the picture, no seam); Wrap to Page with everything selected leaves the gap between two pages clear; a note selected whole fills its title and last line across and leaves its table's cells as they were. From the r697 packages: TextEdit's shift-click selection in the same shape, one color in the picture; a note selected whole filled across. Not checked: a list, a picture's line, a note's own window, an inactive window, 2x. |
| 111, 2026-12-04 | 25, TextEdit: links | `textedit/qml/rtf.mjs`: a run may have a `link` (only where it has one), read from a field's instruction (`linkOf`: HYPERLINK "address", Word's switches passed over, `\l` alone none; `fldinst` is no longer skipped, the group state carries `field` and `link`) and written as Cocoa writes one, a link's runs in one `{\field{\*\fldinst{HYPERLINK "…"}}{\fldrslt …}}` with the writer's character state put back after the group and the address in plain ASCII (`address`: percent codes for what isn't, Cocoa reads no `\u` there); 3 tests added, one on Cocoa's own `samples/cocoa-links.rtf`. `textedit/src/editor.cpp`: `Links` (an anchor format dressed in the link color and an underline, the characters' own color and underline kept in properties beside; `own`, `made`, `color`: #0068da, in Dark #4691f8 as captured from the Mac's TextEdit), `model()` and `setModel` give and take `link`, `recolor` gives links the other appearance's color, `changeChars` changes a link's characters under its look, `underline()` and `color()` say the characters' own, `leaveLink` (from `moved`: at a link's end or before its first character the format to type in is the characters' own, `m_pendingLink`) and `settle` (what took the link from its neighbor lets go of it, what came with a format of its own keeps it; a paragraph's own format is never a link; an anchor pasted from elsewhere is dressed), `linkAt`, `linkHere`, `setLink`, `truly` (a copy for paper gets true colors when the window is Dark). `app.cpp`: `openLink` (xdg-open), `copyText`. `LinkSheet.qml` (new): the sheet; `PushButton.qml`: `small`. `EditorWindow.qml`: `link`, `addressOf`, `removeLink`, `linkUnder`, ⌘K, the pointer's MouseArea (a hand over a link, a plain click opens it, any other press is the text's), the shortcut menu's four rows. `MenuBar.qml`: Edit ▸ Link…. PKGBUILD: ambrosia-textedit depends on xdg-utils. | bun test: 280 pass. On the Mac, in the background: its TextEdit showing a document of ours with three links (blue and underlined over a red run's own color; the color read from the capture), and AppKit's sheet from our own program (frames, fonts, a capture). Dev build in the test VM (Dark): the same document shows the same; a letter typed after a link, inside one and before one that begins a paragraph came out unlinked, linked and unlinked in the saved file; ⌘K on a selection (the sheet as drawn; `example.org` typed became `https://example.org`); the shortcut menu on a link, Edit Link… (the sheet holding the address, a new one saved), Remove Link, Copy Link (pasted back as words); a click opened the VM's Firefox on the address; ⌘K with nothing selected put the address in as a link and what was typed after it was plain; Return inside a link and typing at the new paragraph's start; ⌘Z; ⌘A ⌘I kept every link; Light and back (links #0068da, then Dark's again); two clicks on a word still select it; Export as PDF holds a `/URI` for each link; printed from Dark, the job's PDF holds #0068da and pure red; a link pasted from a web page's HTML is a link, saved as one. From the r693 packages: the document opens with its links, ⌘K shows the sheet with the selection's address, and a click on a link opened the VM's Firefox on it. Not checked: the pointer's hand (the VM's pictures have no pointer), a link across two paragraphs, a link on an attachment, Word's own files beyond the test's, 2x. |
| 110, 2026-12-04 | 25, TextEdit: pictures and attachments (.rtfd) | `textedit/qml/rtf.mjs`: a run may be an `attachment` (a file's name; its text `attachmentChar`), read from Cocoa's `{{\NeXTGraphic name \width \height …}¬}` (the mark after it, byte 0xac, is no text; a name with a slash is none) and written the same; `attachments(model)`; `plain` leaves them out (2 tests added on a sample of Cocoa's own, `samples/cocoa-attachments.rtf`). `textedit/src/attachments.h`, `.cpp` (new): the store of attached files' bytes for the program's life, each under what it is made of (`keep`, `read`, `kept`, `image`: a picture's size in points by its file's dots to the inch, a PDF as its first page through Qt Pdf, anything else an icon by its kind); the text object (`Attachments::Object`, its format's `Id` and `Name`); the Editor's `intrinsicSize` (as large as the file says, no wider than its paragraph's room), `drawObject` (on paper only), `attachmentsIn` (where each is, for the window), `names` (each one's name in the folder, numbered when taken), `writePackage` (the folder made beside its place under a dotted name, then swapped in), `attach`, `copy` and `paste` (a copy with attachments stays in the program as a `QTextDocumentFragment`, marked on the clipboard), `pasteable`; `AttachmentImages` (`image://attachment/ID`). `editor.cpp`: `setModel(model, package)`, `model()` with a run for each attachment, `charFormat()` without what makes one, the print copy's own handler (sizes in the paper's dots). `app.cpp`: `read` takes a folder (its TXT.rtf, `package`), `isPackage`, `packageFor`, `discard`, `chooseAttachments`, the title's icon. `EditorWindow.qml`: `laid`, the overlay that draws each attachment where the Editor says (and covers what Qt colors left of a selected one that begins a centered line), `copy`/`cut`/`paste`/`canPaste` (the rich TextEdit's ⌘C ⌘X ⌘V go through them), `attach`, `attachFiles`, a DropArea, `save` with the convert alert and the sheet's format, `write` by `writePackage`. `MenuBar.qml`: Edit ▸ Attach Files…. `kit/SavePanel.qml`: a job's `package`. Files: `Format::isPackage`, the kind, `foldermodel.cpp` lists one as a file with its size (`packageSize`), `App::openFile` starts TextEdit, `App::accepts` passes one where rich text passes, `ItemInfo` (`m_package`), Show Package Contents; `.rtf`'s Kind is now Rich Text Document. | bun test: 277 pass. Dev builds of TextEdit and Files in the test VM (Dark): three documents made by hand and seen first in the Mac's TextEdit open the same here (icons, the 144-dot picture at half size, the too-wide one cut off, the missing file as nothing; the pictures side by side); a centered picture and a right-aligned file are drawn where their lines put them, selected ones tinted; ⌘A ⌘C, ⌘V at the end doubles the document, and ⌘S writes the folder whole (8 `\NeXTGraphic`, the four files once); a picture copied in Preview pasted into a new document, its Save sheet saying Rich Text Document with Attachments, saved as `Pasted one.rtfd`; the same into an .rtf: the convert alert, Convert, `Conv.rtfd` there and `Conv.rtf` in the Trash; ⇧⌘A and a PDF chosen in the panel; a file dragged from Files onto the text; Export as PDF (pdfimages: the picture 120 by 80 at 72 to the inch, the icon 32 points, the 144-dot one at 144; the page looked at); Files lists them as documents with sizes, two clicks open one, TextEdit's Open panel lets one be chosen; our three packages read by Cocoa's textutil on the Mac, every attachment named. In Light with Wrap to Page on: the pictures in the page, each where its line puts it; ⌘Z takes a paste back. From the r690 packages: Files lists the .rtfd documents, two clicks on one open it in the packaged TextEdit with its icons and pictures, and ⇧⌘A brings Files' own panel. Not checked: 2x, Print to a printer, a very large picture, a picture in a list, the Trash or a drive's listing of an .rtfd, Get Info of one, a PDF taller than a page in Wrap to Page. |
| 109, 2026-12-03 | 25, Calculator: the History's rows | `calculator/qml/history.mjs`: `picked` (a click alone, "toggle", "range"), `stepped` (an arrow, with Shift a run from the anchor), `without`, `deleteWords`, `none` (3 tests added). `CalculatorWindow.qml`: `chosen` (the places chosen, in order), `anchorEntry`, `leadEntry`, `chosenEntry` now the first of them (the one the display shows, as a Mac's does with two chosen); `chooseOnly`, `chooseEntry(index, how)`, `takeChosen`, `stepEntry`, `chooseAll`; ↑ and ↓ in `keyPressed`; ⌘A; `copy` writes each chosen result on a line; the sheet's words from `deleteWords`. `HistorySidebar.qml`: ⌘ and ⇧ clicks, neighbors' fills run together, the right click's Copy and Delete, the row an arrow reached kept in sight. `MenuBar.qml`: Edit ▸ Select All. Measured on a Mac's Calculator in the background (`/tmp/amb-measure/axrows`: rows chosen by accessibility): with two chosen the display shows the upper one; a row's own actions are Copy and Delete; the toolbar's Delete is there only with a row chosen and its sheet says "this calculation", "2 calculations", or "all calculations" with Clear History; its three test sums were cleared after and its preferences are as they were. | `bun test calculator` (78). Dev build in the test VM, Dark: a click and a ⇧click two rows down chose three as one fill, the display showing the first; ↓ then ⇧↑ twice chose the three under the first; the right click's Copy and Delete; Delete asked about 3 calculations; ⌘A and the trash asked about all calculations with Clear History; Escape left both; no QML errors. Not checked: a ⌘ click by the pointer, Copy's text for several rows, a list longer than the window followed by the arrows, 2x. From the r686 packages in the test VM: a click and a ⇧click chose two rows, ⇧↓ a third, and the right click offered Copy and Delete; no errors in the journal. |
| 108, 2026-12-03 | 25, Notes: tables | `notes/qml/notes.mjs`: a cell is a paragraph with `table`, `row`, `column`; `serialize` writes a run of them as Markdown's table (`tableOut`, `cellOut`: bars behind backslashes), `parse` reads a row of cells over a rule back (`rowCells`, `isRule`), a paragraph that begins with a bar is written behind a backslash (6 tests added). `notes/src/editor.cpp`: a table is a `QTextTable` (`tableShape`: the note's width, columns alike, no border of Qt's); `taken` and `put` carry tables whole, a rectangle of cells, or a cell's text (`runsOf`, `cellOf`, `runsIn`); `tables` (each cell's first and last place) and `cells` (the cursor's cell or the selected rectangle, by `chosen`); `insertTable`, `tableKey` (tab, backtab, return), `addRow`, `addColumn`, `deleteRows`, `deleteColumns`, `tableToText`, `removeTable`, `lineBreak`; paragraph kinds leave cells alone, marks keep to the rectangle; copy writes rows of tabbed text; the PDF has a table with hairlines. `NotePane.qml`: `gridOf` (lines from `positionToRectangle`), the grid, the yellow round the chosen cells, the two `Handle`s and their menus, `go` and `redraw`, the keys, the right click's rows. `Editing.table`, the bar's Table button in both windows (`glyphs.js` `table`), Format ▸ Table and Convert to Text, `Shortcuts.qml` (⌥⌘T, ⌥⌘arrows). Session: `startambrosia` drops a Ctrl+Alt launch key from the renamed entries and copies them for kglobalaccel too (Konsole held Ctrl+Alt+T); keyd's ⌥⌘ layer passes the arrows as Ctrl+Alt. The words are a Mac's (its Notes' resource files: Add Row Above, Add Column Before, Delete Row, Convert to Text); its look could not be measured (Notes isn't ours to open). | `bun test notes` (38). Dev build in the test VM, Dark: the bar's button made a table under a line of text; Tab through the cells and past the last made a third row; a long cell wrapped; the file held `\| Soup \| 3 dollars \|` rows over the rule and read back the same after a relaunch; a click on the column's handle selected the column in yellow, a second opened Add Column Before/After, Delete Column, and Add Column After made three alike; Return went down, made a row, and from the empty one left the table; ⌥Return a line; a drag over four cells selected the rectangle and ⌘B made only those bold; ⌘C then ⌘V under the table made a second table of the four (the clipboard's text rows with tabs); the row's handle and Delete Row, ⌘Z bringing it back; the right click's rows, Convert Table To Text (first try joined the paragraph under the table to the last row: `removeTable`); the note in a window of its own with the table and the button; Light; Export as PDF with lines round the cells (none at half a dot: a whole one). With the new `startambrosia` and keyd file put in the VM and a new login: ⌥⌘T made a table (before, Terminal opened), ⌥⌘↓ → ↑ ← a row under, a column after, a row over, a column before. Selected cells' text looked bold with the TextEdit's highlight hidden (drawn twice): its selected-text color is transparent then. Not checked: a table in a file written by other hands, a table first or last in a note, pictures and links in cells, Find and spelling in cells, Print, twelve columns, 2x, the handles in Light; `keyd reload` in the VM crashed keyd once, seconds later as a test pointer came and went (restarted; not seen again). Later, in the dev build: a file written by hand with a table first, a rule with colons and uneven rows showed three columns under an empty line, a web address in a cell was a link, ⌘F found a word in two cells, and the file was written back even at the next keystroke (for one frame after Find's first hit the first row's words looked bold; gone at the next repaint). From the r686 packages in the test VM, after its restart: the session's copies of Konsole's entries (applications and kglobalaccel) had no Ctrl+Alt key and keyd's ⌥⌘ file the four arrows; in Notes ⌥⌘T made a table under the title, Tab filled cells, ⌥⌘→ and ⌥⌘↓ added a column and a row, Return twice from the last row left the table; no errors in the journal, keyd up. |
| 107, 2026-12-03 | 25: rounds 92 to 103 looked at in Light | Nothing built: the test VM switched to Light (`appearance` and `dark` in the shell's settings file) and what those rounds added opened from the r672 packages. | Notes: a note with links (gold, underlined) and a picture, the list's thumbnails, the Add Link card, the note in a window of its own. Preview: the Markup bar under the toolbar, an oval with its handles on a picture, Tools' menu and Annotate's, the Adjust Size card, the inspector's General Info, the alert on closing with a mark (Revert Changes took it away). TextEdit: the red dots under four misspelled words. No fault found. Calculator is dark in either. Not seen in Light: Preview's page layouts and Go to Page card with a PDF, the inspector's other tabs, Notes' Find in a note's window, 2x. |
| 106, 2026-12-03 | 25, Calculator: RPN Mode | `calculator/qml/rpn.mjs` (tested by `calculator/rpn.test.ts`, every sequence in it pressed on a Mac's first): a state is `{ rows, fresh, cleared, memory, radians }`, the stack's rows numbers put there or the one being typed; `press` (digits, enter, the operators on the last two, %, the sign, delete, C and AC, swap, down, up, drop, the scientific keys on the last number, π and e by name, the memory), `rows(state, look)`, `clearLabel`, `copied`, `pasted`. It imports `tidy`, `applied`, `factorial`, `rootOf`, `format` and `expression` from `./calc.mjs` (now exported). `CalculatorWindow.qml`: `reverse` (kept, the last key) and `rpn`, `setReverse` and `fresh` (a new sum of the right kind, the memory kept), `stackRows`, the stack as a `ListView` laid from the foot up (rows 34.5), the four stack keys, "enter" on the = key, `extra` 90 or 62; no sidebar and no Convert while it is on. `Key.qml`: a word on an operator's key. `MenuBar.qml`: RPN Mode ⌘R. Measured on a Mac's Calculator in the background: the windows' elements with frames in both views, the rows and keys in a picture, some sixty key sequences read back (`/tmp/amb-measure/mrpn.sh`). | `bun test calculator` (74). Dev build in the test VM, Dark: ⌘R made the Basic window 230 by 498 with no sidebar button; 12 enter 34 enter 5 as three rows over the four keys and "enter" in orange; + and x↔y by the pointer; ⌘2 made it 674 by 470 with the stack keys down the right and a new stack, 7 on its last row; no QML errors (so `rpn.mjs` importing `./calc.mjs` holds in Qt's engine). Not checked: more rows than fit, every scientific key, the stack keys' color against a Mac in front, Copy and Paste, 2x. From the r679 packages in the test VM: 12 enter 34 enter 5 + as 12 over 39; four more enters and a 7, the display showing the stack's last four rows; ⌘R back to the usual sum with the sidebar. The journal named a TypeError at that switch (`calc.mjs` asked to show a stack for a moment): fixed after the packages (`setReverse` changes the sum before the mode, and an empty sum of either kind is one the other can show), seen gone in a dev build. |
| 105, 2026-12-03 | 25, Calculator: Convert | `calculator/qml/units.mjs` (tested by `calculator/units.test.ts`): the Mac's fifteen kinds and their units in its order, each with its sign and how it stands to the kind's base (`factor`; `per` for fuel's turned-over units; `shift` and `offset` for temperatures), `converted(value, from, to, rates)`, `partnerOf`, `chosen` (a line's unit changed: both lines' units after), `opening` (the locale's money into euros), `found` (search, the exact name first), `updated`. `calc.mjs`: `money` (two places), `valueNow` (what the sum comes to as it stands). `ConvertDisplay.qml`: the two lines, their unit buttons, the rule and the swap arrows, by the Mac's frames and runs of color. `UnitPicker.qml`: a `Window` with `Qt.Popup` (an xdg popup placed over its parent, shadow drawn inside a 24 margin), search field, kinds in a sideways `ListView`, units 46 tall, the foot under the currencies. `src/app.cpp`: `rates`, `ratesAt`, `currency`, `wantRates()` (Qt Network: the bank's `eurofxref-daily.xml`, read by `QXmlStreamReader`, kept in `~/.cache/ambrosia/calculator-rates.json`; `AMBROSIA_RATES=file` gives rates without the network). `CalculatorWindow.qml`: `converting`, `unitTop`, `unitBottom`, `inputBelow` (kept, the last keys), `setConverting`, `setUnit`, `pickUnit`, `extra` (53) under the keys, a converted sum's History entry (`unit`, `other`, `otherUnit`, `money`). `MenuBar.qml` and the round button's menu: Convert. Measured on a Mac's Calculator in the background: the window's elements with frames (`axtree`), the display's runs of color, every kind's units from the picker, typing 1,234.5 + 1 = in kilograms and the arrows. | `bun test calculator` (63). Dev build in the test VM, Dark: ⌥⌘C made the window 461 tall and fetched the rates (30 currencies in the cache file), 1,234.5 in dollars said 1,137.16 in euros; the picker over the top line with its arrow on the figures (and slid down under the menu bar when the window stood high), the search finding Kilogram and Kilogram-Force, Return taking Kilogram and the lower line turning to lb; 1,234.5 + 1 saying 2,723.81124929 (the Mac's figures), = putting "1,235.5 kg" over "2,723.811 lb" in the History, the arrows moving 1,235.5 to the lb line with 560.41337314 kg above, then 7 giving 3.17514659 (all the Mac's); the Scientific view with the two lines across its width; no QML errors. Not checked: a kind chosen from the row by the pointer, the result line's unit changed, no network (the "—"), a temperature and fuel in the window, 2x, a second screen. From the r679 packages: the picker opened at Weight with Kilogram ticked; Temperature chosen from the row and Celsius from the list by the pointer, the other line turning to °F; 100 on the °F line saying 37.77777778 °C. |
| 104, 2026-12-03 | 25, Calculator: Decimal Places, the thousands switch, History to three places | `calculator/qml/calc.mjs`: `format(x, places = 8)` (no more than `places` figures after the point and fifteen in all, a half rounded up, the noughts at the end left off, a power of ten for what would be rounded to nothing or has more than sixteen figures before the point), `display(state, look)` with `look` = `{ places, grouped }` (the sum over a result is written again from its tokens, so it follows both), `ungrouped`, `plain` (Copy) with every figure. `CalculatorWindow.qml`: `places` and `grouped`, kept (the last keys in `calculator.conf`), ⌃⌘S. `MenuBar.qml`: View ▸ Hide/Show Thousands Separator, Decimal Places ▸ 0 to 15 (an `Instantiator` in a `Platform.Menu`), Show History with ⌃⌘S. `HistorySidebar.qml`: what a sum came to by `format(value, 3)`. Measured on a Mac's Calculator in the background (`/tmp/amb-measure/axtree` and `axpress`, small Swift programs that read an app's accessibility tree with frames and press an element by its identifier, in a second where AppleScript took minutes): 2 ÷ 3 at 8, 2, 15 and 0 places, 1 ÷ 3,000 and 1 ÷ 3,000,000,000 at each, the History's rows. | `bun test calculator` (53: the Mac's answers at each setting). Dev build in the test VM, Dark: 2 ÷ 3 = and 1,234,567 × 1,000 =, the list saying 0.667; View's menu from the bar with its rows and the submenu's sixteen, 8 ticked; 2 chosen and the separator hidden, `calculator.conf` saying `places=2` and `grouped=false` with the view and history kept; 12345 × 3 = written 37035 in the display and the list; ⌃⌘S hiding and showing the sidebar (230 and 450 wide). Not checked: the Scientific view's results, Copy, Light (the window is dark in either), 2x. From the r679 packages: 2 ÷ 3 = written 0.66666667, 0.667 in the History. |
| 103, 2026-12-03 | 25, Calculator: History and the round buttons | `calculator/qml/history.mjs` (tested by `calculator/history.test.ts`): `added` (newest first, 300 at most), `removed`, `heading` (Today, Yesterday, Previous 7 Days, Previous 30 Days, the month, the year), `rows` (headings and sums as the list shows them), `restored` (a kept sum as a state of `calc.mjs`: its result under what gave it), `written`/`read`. `HistorySidebar.qml`: the list (a heading 36 tall with a hairline, a sum 64, the chosen one on a rounded fill), the clock and No History. `RoundButton.qml`: the 36 round buttons with glyphs of ours (sidebar, a calculator, trash). `CalculatorWindow.qml`: `history`, `chosenEntry`, `historyShown` (kept in `calculator.conf` with the sums), `sidebar`/`side`/`across` (the window as wide as its view and the sidebar), `press` keeps a sum = worked out and chooses it, `chooseEntry`, `askDelete`/`deleteEntry` and the sheet; the display and keys moved into `pane`, beside the sidebar; the buttons at the top (the sidebar's at 96, or 176 on the open sidebar with the trash at 132; the view's menu 44 from the right); the sum above the result now 21 high, as a Mac's is (it was 13). `MenuBar.qml`: Edit ▸ Delete, View ▸ Show History. New settings keys go last in `Settings` (see CONTEXT) | A Mac's Calculator opened behind everything: View ▸ Show History (450 by 408, No History), two sums worked out on its keys, the sidebar captured and its rows listed (heading 36, rows 64, texts at 16), the toolbar's Delete pressed (the sheet: 260 by 138, its two buttons 112 by 30), both sums deleted again and the sidebar hidden; answering the sheet brought Calculator to the front, where it was captured once more (active colors) and quit. `bun test calculator`: 51 pass. Dev build in the VM, Dark: 2+3 and 7×6 worked out, the round button opened the sidebar (window 450 by 408) with Today, 7×6 over 42 chosen and 2+3 over 5 under it; a click on 2+3 showed it in the display; the trash raised the sheet, Cancel left it, Delete took the sum from the list and from `calculator.conf` with the display unchanged; quit and started again the sidebar and the remaining sum were back; the last one deleted left the clock and No History; the right button's menu listed Basic (ticked), Scientific, Programmer; Scientific with the sidebar was 894 wide, Programmer 488 without it, Basic 450 again; a settings file written before this round kept its view, base and bits; no QML warnings. From the r672 packages: 9×9 and 100÷8 worked out with the sidebar open stood under Today with its hairline, 100÷8 over 12.5 chosen and the trash showing, both in `calculator.conf`. Not checked: a sum from another day (its heading), a list longer than the window, a very long sum in a row, Edit ▸ Delete from the bar, the window behind another, 2x |
| 102, 2026-12-03 | 25, Calculator: Programmer; C and AC | `calculator/qml/prog.mjs` (tested by `calculator/prog.test.ts`, every sum in it typed into a Mac's first): numbers of 64 bits as two halves of 32 (`[high, low]`: Qt's JavaScript has no BigInt) with `add`, `multiply` in limbs of 16, `divide` (by 0: 0 and the number), shifts, `rotateLeft`, `flipped` (bytes or words end for end over as many as the value takes); a state as `calc.mjs`'s plus `base` and `cleared`; tokens `{ n, typed }`, `{ op }`, `{ pre }` (NOT, NEG: put before the value that stands, or before a 0), `{ open }` ("", flip8, flip16: around the value that stands), `{ close }`; `levels` (what binds tighter, as found on the Mac); `<<`, `>>`, `RoL`, `RoR` type their 1; `format` (base 10 with commas, the others with ₈ or ₁₆ after), `expression` (the four signs close, the worded apart), `bits`, `toggled`, `character`, `allowed`, `clearLabel`, `withBase`, `copied`, `pasted`. `calc.mjs`: `clearLabel` and C (the number being typed goes, the key is AC after) for Basic and Scientific. `CalculatorWindow.qml`: `mode` "programmer" (`setMode` starts a sum of the view's kind), `base`, `charMode`, `binaryShown` kept in `calculator.conf`; `fit` sizes the window both ways (`wide`, `tall`); `programmerKeys`; the display's rule, the chip, the larger sum line; keys on the keyboard (a to f, & | ^ ~ < > %). `ProgrammerPanel.qml`: ASCII | Unicode, Hide Binary, 8 | 10 | 16, the bits and their place numbers. `Key.qml`: `usable`, `textSize`. `MenuBar.qml`: View ▸ Programmer (⌘3) | A Mac's Calculator opened behind everything (2026-12-03), switched to Programmer by its View menu, its window captured and its elements listed (488 by 582; 505 with the bits hidden); 90 sums pressed on its keys through accessibility and its display read back (flips, NEG and NOT, shifts and rotations, each pair of operators for which binds tighter, ÷ and mod by 0, FF and 00, the base changed mid-number, C); then put back to Basic and quit. `bun test calculator`: 46 pass. Dev build in the VM, Dark: ⌘3 made the window 488 by 582 with the keys, bases and bits where the Mac's are; 1234 flip₈ = showed 3412₁₆ under flip₈(1234₁₆) with the bits 0011 0100 0001 0010; base 10 dimmed A to F and FF; 65 with ASCII on showed the chip A, a click on bit 1 made it 67 and C; Hide Binary made the window 505 tall and said Show Binary; quit and started again it came back in Programmer, base 10, ASCII, bits hidden; 6 \| 3 & 1c Return from the keyboard gave 6₁₆ under 6₁₆ OR 3₁₆ AND 1C₁₆; in Basic 12+3 showed C, which left 12+ and AC; no QML warnings. From the r671 packages: ⌘3 opened the view as kept (base 10, ASCII, bits hidden, 488 by 505), base 16 then FF, NOT and Return showed FFFFFFFFFFFFFF00₁₆ under NOT FF₁₆, the figures made smaller to fit. Not checked: every key by the pointer, Unicode's chip, a paste, base 8, a very long sum, the window behind another, 2x |
| 101, 2026-12-03 | 25, Notes: a note in a window of its own | `notes/qml/NoteWindow.qml`: a frameless window (520 by 480, ours) on one note of the main window's (`main`, `key`), with its own `Editor`, `NotePane`, Format menu, link card, alert and `MenuBar`; `reread` (the note from disk into the editor), `save` (through `main.keepFrom`), `gone` (closes, writing nothing); what it can't do itself (New Note, New Folder, search, the folders, pin, recover, delete, quit) it asks of the main window. `NotesWindow.qml`: `windows`, `windowOf`, `openWindow` (the chosen note written first, an unsaved one too), `keepFrom` (lists the note anew and puts it back in the main editor when it is the one chosen: `putBack`), `echo` (after a save, a pin, or a change on disk the note's window reads it again unless it is being typed in), `rekey` (moved, recovered, its folder renamed), `closed` (an empty note goes with its window unless chosen here; the last window gone ends Notes), `showMain`, `quit`; `leave` keeps an empty note a window holds, `sync` keeps a row a window is typing in, `drop` closes the note's window first. `Editing.qml`: what is done to the note in a pane (format, clipboard, find, links, pictures, PDF, print, `act`), once for both windows, which forward to it; `Shortcuts.qml`: the keys, once for both. `MenuBar.qml`: Window ▸ Open Note in New Window, and Notes (⌘0) while the main window is closed. `NoteList.qml`: two clicks, and the right click's first row. `Main.qml`: the main window closing ends Notes only with no note windows left. `App` (`notes/src/app.cpp`): `choosePictures(asker)` and `picturesChosen(files, asker)` (the window that asked gets them), `frameFor(key)` (a note's window opens where it was left), `leaving`/`keep`/`takeKept` (`~/.local/state/ambrosia/notes-windows.json`: the notes in windows as the session ends, opened again by `NotesWindow` at the next start) | Dev build in the VM, Dark: two clicks on a note opened it in a window named for it; a sentence typed there was in the file and in the main window's note 2 s later, and one typed in the main window in the other; the Format menu opened under Aa; the bar showed Notes' menus, Window listing both windows with Open Note in New Window grayed; ⌘W on the main window left the note's window and the app, Window then had Notes ⌘0, and ⌘0 brought the main window back; More ▸ Pin Note pinned it (the file, the list's Pinned heading, the row then Unpin Note); More ▸ Delete closed the window and moved the note to Recently Deleted; opened from there in a window, More ▸ Recover put it back in Notes with the window kept, and typing went to its new file; a new empty note in a window stayed when another was chosen in the list and went when its window closed; with the main window closed, closing the last window ended the process; no QML warnings in the journal. From the r671 packages: two clicks opened the note's window; both notes' files rewritten from a shell showed "FROM OUTSIDE" in the window at once; ⌘F there found it (1 found); ⇧⌘A there raised the chooser and the picture chosen went into that note's file, not the main window's; logged out (org.kde.Shutdown) with the window open, `notes-windows.json` held its key, and after login the main window and the note's window were back where they had been, the file taken. Not checked: Print from a note's window, two note windows at once typed in turn, a folder renamed or deleted with its note in a window, Light, 2x |
| 100, 2026-12-03 | 25, Preview: Markup on a picture | `preview-app/qml/markup.mjs` (tested by `preview-app/markup.test.ts`): what a mark is (line, arrow, rect, round, oval, sketch, text), `made`, `on` and `hit` (what a press lands on: a line within its width, a box by its edge or anywhere when filled, words in their box), `handles`, `moved`, `resized` (a sketch stretched with its box, words by their sides), `thinned`, `styled`, and the SVG paths it is drawn by (`outline`, `headPath`). `MarkupLayer.qml` draws the marks in the picture's pixels, scaled with it (Shape's curve renderer, text by curve rendering), the stroke being sketched and the TextEdit words are typed in. `ImageView.qml`: `marksBy` (each picture's), `chosen`, `editing`, `tool`, `style` (weight and size in the screen's pixels, taken into the picture's by `unit`), `addMark`, `setStyle`, `deleteMark`, `nudge`, `editMark`/`endEdit`, `markKey`; the one MouseArea tests marks and handles before the selection; `burn(at)` has `App::draw` draw a picture's marks into it (`preview-app/src/app.cpp`, the same shapes with QPainter) and records a `burn` step that Undo turns back into marks; `rotate`, `crop`, `flip`, `resize`, `copy`, and the window's `save`, `exportAs` and `printOut` burn first. `MarkupBar.qml` (tools in capsules, a palette, the weights, the sizes), `Toolbar.qml` (the pen button, lit while the bar shows), `MenuBar.qml` (View ▸ Show Markup Toolbar, Tools ▸ Annotate), `glyphs.js` (six pictures of ours) | Dev build in the test VM, Dark, a 2400 by 3840 PNG: ⇧⌘A showed the bar under the toolbar and lit the pen button; Shapes ▸ Rectangle put a red rectangle in the middle, chosen, with eight handles, and the title said Edited; a drag on its edge moved it, a drag on a corner made it larger; Fill Color's palette filled it blue; with Sketch a line was drawn that followed the pointer as it went and stayed, smoothed; Text put words in the middle ready to type, and "Hello" typed replaced them; ⌘S wrote the file, and the window looked the same before and after (the marks drawn into the picture where they had lain); an arrow added, ⌘C put the picture on the clipboard with it, ⌘Z made the arrow a mark again (its two end handles on a click), Delete removed it and the title lost Edited; the weights' menu showed five lines with the third checked. `bun test` 213 pass. From the r666 packages: Tools ▸ Annotate listed Rectangle, Oval, Line, Arrow and Text in the bar's menu, and Oval showed the Markup bar and put an oval with its eight handles on the saved picture; ⌘W then asked whether to save, and Revert Changes closed the window with the file untouched. Not checked: a mark on a turned picture, on a JPEG, on a picture with a palette or of grays, text that wraps, a mark dragged past the picture's edge, Export and Print with marks, closing with marks unsaved, Revert, several pictures in one window, the arrows and Return on a chosen mark, Light, 2x |
| 99, 2026-12-03 | 25, Notes: links and pictures | `notes/qml/notes.mjs`: a run may have `link` (where it goes) or be a picture (`pictureChar` with `picture`, a file's name); a link is written `[words](where)`, or bare when its words are its address and Markdown would take them for one, or between `<>` when only the first holds; text that looks like an address but is no link gets `\:`; a bare address read from a file is a link (`addressAt`); a picture is `![](../.attachments/name)`; marks are shut at a link's ends; `addressOf` (what is typed in the card, as an address), `picturesOf`, and an entry's `pictures`; tested in `notes/notes.test.ts`. `notes/src/editor.cpp`: `Marks` (now outside the class) carry `link`; `dress` gives a link its color (`linkColor`), line and anchor, and underline by choice is a property of its own; `settle` makes a link of an address typed and then left (a space or Return) and takes the link off what is typed after a link's last letter, both only for keys (`keyed()`, from the TextEdit's `Keys.onPressed`: what Undo brings back is left alone); `linkAt`, `setLink`, `link`; a picture is a text object of our own kind (`PictureObject`, registered on the document's layout: `intrinsicSize` fits it to its paragraph, `drawObject` draws it at the screen's dots from a copy never larger than 2400), put in by `insertPictures`, `paste` (picture files, a picture on the clipboard, or text with its addresses made links: `putText`) and `put`; `adopt`/`keep` name a file by its SHA-1 in `Store.attachments`; `exportPdf` prints links and pictures (a picture never taller than the page). `Store::prune` removes, at launch, pictures no note shows that are older than a day. `LinkCard.qml` (Link To, Name; Remove Link), `NotePane.qml` (`charAt`, the DropArea, the shortcut menu's rows, two clicks open a picture by `App.openFile`: xdg-open, a freshly shown note stays at its top), `NoteList.qml` (the thumbnail), `MenuBar.qml` (Attach File…, Add/Edit Link…), `App::choosePictures` | Dev build in the test VM, Dark: a note written by hand with `[the site](…)`, a bare address, `<…>` and two pictures loaded with links gold and underlined and the pictures as wide as the text, the row showing the first small; `www.kde.org ` typed became `[www.kde.org](https://www.kde.org)` in the file, `https://x.io/a. ` became `<https://x.io/a>.` with the full stop left out, what was typed after stayed plain; ⌘K on a selected word raised the card and Return wrote `[then](https://kde.org/then)`; a right click on a link showed Open Link, Copy Link, Edit Link…, Remove Link, and Remove Link left plain words; a JPEG put on the clipboard by `wl-copy` and pasted was kept as a PNG named by its hash and shown at its own size, the insertion point as tall beside it; a right click on it showed Open Attachment and Save Attachment…, two clicks opened it in Preview; ⇧⌘A raised the chooser and the camera JPEG chosen came in; ⌘Z took it out and ⇧⌘Z put it back; the window made 180 narrower, every picture narrowed with it, the one in a checklist item too; ⌘A ⌘C, ⌘N, ⌘V made a second note with the same links and pictures; ⌘P's preview showed the pictures and links on paper; a PNG dragged from Files landed where it was let go; a click on a link opened Firefox at the address; in Light the links are the darker gold. `bun test` 198 pass. From the r666 packages: the note opened at its top with its links and pictures, the list's rows with their thumbnails, and ⇧⌘A raised the chooser. Not checked: the chooser when Notes is started from the Dock (started from a shell it is KDE's own, where Preview's Open is Files'), Save Attachment…, a link in a deleted note, a mailto or file link, a GIF, an SVG or a HEIC, a picture too large to keep (over 64 MB), a missing picture's gray card, pictures from a browser's Copy Image, the appearance changing with a note open, 2x |
| 98, 2026-12-03 | 25, Calculator: Scientific | `calculator/qml/calc.mjs`: tokens gain an opening bracket with its function (`open`), a closing one, what follows a value (`post`: ², ³, !, ⁻¹), a typed power of ten (`exp`, after EE) and named values (π, e); `evaluate(tokens, radians)` is a descent through sums, products, powers (from the right: `^`, the yth root, yˣ, logᵧ) and values, a percentage's share kept as before; `completed` drops what hangs at the end and closes brackets; `applied` (degrees exact at the quarter turns), `factorial` (gamma between whole numbers), `rootOf`; `press` takes the new keys, puts × before a value begun after another, and keeps `memory` and `radians` through AC; m+ and m- work the sum out first. `CalculatorWindow.qml`: `mode` kept by a `Settings` in `~/.config/ambrosia/calculator.conf`, `fit()` for the width (limits moved first; KWin's kept width undone), the basic keys as pills in columns 7 to 10, `functionKeys` (each with what it is under 2nd), the Rad word, `(`, `)`, `^`, `!` on the keyboard, ⌘1 and ⌘2. `Key.qml`: a pill when wider than tall, the `science` face, rich labels (`<sup>`, `<sub>`), `held`. `MenuBar.qml`: View with Basic and Scientific, checked. Measured from macOS 27's Calculator in the background (View ▸ Scientific by System Events, the keys' frames by accessibility, colors from a capture of the window; put back to Basic and quit). | `bun test calculator/calc.test.ts` (22 tests: brackets, implied ×, powers and roots, logs, angles in both measures, EE, the memory, delete). Test VM, a dev build over r654: ⌘2 (674 by 408, the keys as the Mac's capture), sin 30 = 0.5 with "sin(30)" above, 2nd held with the inverses, yˣ, 2ˣ, logᵧ, log₂ showing, Rad said at the display's foot and the key reading Deg, "8logᵧ2", "27ʸ√3", "log₁₀(5²" in the display; ⌘1 back to 230 wide; quit and opened again: Scientific, 674 wide; set to Basic by hand where KWin had kept 674: 230. Not seen: the View menu's checks, every key by the mouse, a very long sum in the display, Light (it is dark in both), 2x. From the r660 packages: ⌘2, 2 xʸ 10 = 1,024 under "2^10"; View in the bar with Scientific checked. |
| 97, 2026-12-03 | 25, Preview: Continuous Scroll, Single Page, Two Pages | `preview-app/qml/view.mjs`: `layout(sizes, turns, zoom, gap, across, only)` lays pages `across` to a row (each page's `lefts` beside its `tops`; a last page alone keeps the left place; a row centered under a wider one) and, with `only`, one row by itself; `rowCount`, `rowSize` (what Zoom to Fit fits); tested in `preview-app/view.test.ts`. `PdfView.qml`: `mode` ("continuous", "single", "two"), `paged`, `across`, `row`, `setMode` (the page in view kept; a paged layout fits the row whole, the continuous one the width), pages outside the row hidden, `currentPage` the row's first while paged, `shownPages`; `turn(direction)` to the next row's top or the one before's foot, from `scroll` (the keys) at a row's end, from `wheeled` (a `WheelHandler` that doesn't block: a mouse's notch at an end, or two fingers on a row that fits, counted to 60 and once a swipe) and from `pulled` (the row drawn 36 past an end by the kit's rubber band); places to go Back to are a row and a height. `kit/scrolling.h`: a Flickable's own `letGo` property set true has the kit drop the gesture and any glide where the list put itself (`dropped`), so a turned page isn't dragged on. `PreviewWindow.qml`: the subtitle's "Pages 1–2 of 3"; ⌘1 ⌘2 ⌘3; `MenuBar.qml`: the three rows in View, checked by the mode, for a PDF. | Test VM, dev builds over r654 with `tools/fake-touchpad.py`: Two Pages on a three-page PDF (two pages side by side fitted, "Pages 1–2 of 3"), ↓ to "Page 3 of 3", two fingers down back to pages 1–2 (one turn a swipe); Single Page zoomed in twice and pulled past its foot: `scrolling: let go of by the list itself at 354, 0`, page 2 at its top (run with `-style fusion`: see CONTEXT); ⌘1 back to every page down the view at page 2. Not seen: the menu's checks, a mouse's wheel, pages of different sizes, a turned page, Back after a turn, search across rows, Light, 2x. From the dev build as well: View's three rows with Two Pages checked; a search in Two Pages turns to the row with the match; a link followed from pages 1–2 to page 3 and Back to pages 1–2. From the r660 packages (the installed style's scrolling): the zoomed single page pulled past its foot, `let go of by the list itself at 354, 0`, page 2; a flick in Continuous Scroll glides to rest as before. |
| 96, 2026-12-03 | 25, Preview: the inspector | `preview-app/src/info.h`, `info.cpp`: `Info::file`, `picture` (rows of [label, value], an empty one for a rule: the file's name, kind by its MIME type's comment, size counted in thousands, dates in the place's long form less the weekday; the picture as it stands from `Edits::read`: pixels, pixels to the inch with Qt's unsaid 96 called 72, color model, the color space's name) and `pictureMore` (groups: General, then a JPEG's Exif, GPS and TIFF tags by libexif, only those written: `EXIF_DATA_OPTION_FOLLOW_SPECIFICATION` unset before loading through an `ExifLoader`; no maker notes). `App::info`, `moreInfo`; `Document::info(page)` (the file's rows, the version from `%PDF-`, pages, the page's size in inches or cm by the locale, `QPdfDocument::metaData`). `preview-app/qml/InspectorWindow.qml`: a frameless panel 320 wide, a child of its document's window (`transientParent`: KWin keeps it above), named `inspector` for KWin to keep its place, as tall as its tab (`fit()` moves the size limits out of the way first: Qt holds a new height to them; KWin gives back the height it kept once, and `onHeightChanged` fits again), the tabs in a capsule, General Info's rows by the measures in a Mac Preview's `PVInspectorImageFileInfo.nib` and `PVInspectorPDFFileInfo.nib` (read with `strings`: labels 99 wide ending at 119, values from 123, 22 apart, a rule 9), More Info a table 17 to the row. The window has `inspecting`, `inspect()`, a `Loader` for the panel, and looks lit while its panel has the keys; Tools ▸ Show/Hide Inspector (⌘I). CMake finds libexif by pkg-config (optional: `PREVIEW_EXIF`); `ambrosia-preview` depends on `libexif`. | Test VM, a dev build over r654: a JPEG with camera notes of my making (General Info: 17 KB, "3 December 2026 at 16:43", 640 × 400 pixels, 72 pixels/inch, RGB; More Info: General, Exif with six rows, TIFF), the panel dragged aside and found there again after a quit, 276 tall on General Info and 379 on More Info; a three-page PDF (version 1.4, 3 pages, 21.59 × 27.94 cm, the rest "-"); ⌘I hides it; the document's lights stay lit under it; closing the document closes it. Not seen: a picture with a color profile, a PDF with a title and author, the page size following the page, an edited picture's rows changing, two windows' panels at once, Light, 2x. From the r660 packages, after a reboot: the panel opens where it was left, 276 tall; More Info's Exif group on the camera JPEG, 379 tall. From the dev build as well: the View and Tools rows in the bar; a crop with the panel open changes Image size (2400 × 3840 to 1113 × 1591). |
| 95, 2026-12-03 | 25, Activity Monitor: the columns on a right click of the headings | `activity-monitor/qml/Table.qml`: a `MouseArea` for the right button over the headings opens a `PopupMenu` at the pointer, a row per column of the tab, checked while it shows, each choosing `MonitorWindow.toggleColumn`. `PopupMenu.qml`: `openAt(item, x, y)`, and an item's own `checked` shows the check (a menu of switches, where it had one current choice). | Test VM, a dev build over r649: a right click on the CPU tab's headings (six rows, all checked); Threads chosen: the column gone, `hidden=cpu/threads`, the row unchecked when opened again; chosen again: back. Not seen: other tabs, a right click at the window's right edge, Light. From the r654 packages: the menu on the headings, Idle Wake Ups chosen (`hidden=cpu/wakeups`) and chosen again. On tenet with r654. |
| 94, 2026-12-03 | 25, Preview: a PDF's links, Go to Page, Back and Forward, Undo | `Document::linksOn(page)` (`preview-app/src/document.cpp`): a `QPdfLinkModel` read for the page and kept: each link's rectangle in points, the page and height it goes to, or its address. `PdfView.qml`: the page's `MouseArea` knows the links (`linkAt`), is a hand over one and follows it on a click that didn't drag (`follow`: `jump`, or `Qt.openUrlExternally`); `jump` remembers where it left from (`cameFrom`, `wentTo`), `back` and `forward` return; the sidebar's table of contents jumps too. `GoCard.qml` (Go to Page…) and `PreviewWindow.goTo`. Go ▸ Go to Page… (⌥⌘G), Back (⌘[), Forward (⌘]; Alt+← and Alt+→ too, which is what the session's keys make of them). Undo: `Edits` keeps what a picture was before each of its last six changes (`Edits::undo`, `App::undo`); `ImageView.steps` lists, by picture, each turn or change with the turns it showed by before, `undo` takes the last back, Save and Revert forget them; Edit ▸ Undo (⌘Z). | Test VM, a dev build over r649: a three-page PDF made for it with two links (`/tmp/amb-measure/mklinks.py`): the first clicked, "Page 3 of 3"; ⌘[, "Page 1 of 3"; ⌥⌘G, the card, 2 and Return, "Page 2 of 3"; the second link started the browser on its address. A picture turned (⌘R), a part cropped (⌘K), ⌘Z: the whole picture again, still turned and Edited; ⌘Z: upright, the title plain. Not seen: Forward, a link over a turned page, a link to a place part way down a page, the hand itself (the VM's picture has no pointer), Go to Page in a window of several pictures, Undo past six changes, Light. From the r654 packages: the link ("Page 3 of 3"), ⌘[, ⌥⌘G and 2 ("Page 2 of 3"). On tenet with r654. |
| 93, 2026-12-03 | 25, Preview changes pictures and saves them | `preview-app/src/edits.h`, `edits.cpp`: `Edits`, the pictures changed and not yet saved, by path, with a count of each one's changes (mutex-kept: Export measures on another thread), and `EditProvider` (`image://edit/<count>/<path in base64>`); `Edits::shownAs` is the file's own URL until the picture first changes. Everything that read a picture's file reads `Edits::read` (the view, the clipboard, Export and its measuring, printing, `imageSize`, `hasAlpha`). `App::crop`, `resize`, `flip` (each makes the view's quarter turns part of the picture: `ImageView.changed` then shows it unturned), `edited`, `shownAs`, `revert`, `save` (a JPEG only turned and not marked mirrored by its camera: `jpegtran -rotate -copy all -perfect` into a hidden file renamed over it; otherwise `QImageWriter` in the file's own format through `QSaveFile`, a JPEG at 92; an alert when the kind can't be written), `revision` (what shows a picture puts it to use in its binding). `ImageView.qml`: `selection` in the picture's pixels as shown, the marquee (two `ShapePath`s, the dashes' offset animated; nine-point handles) and one `MouseArea` over the ground that begins, moves or reshapes it (`hit`, `drag`), the size tag, `crop`, `flip`, `resize`, Copy of the part. `SizeCard.qml` (Adjust Size), `Alert.qml` and `PushButton.qml` (TextEdit's). `PreviewWindow`: `edited`, `changedOnes`, `save`, `revert`, `askClose`, `onClosing`, `quit` through `Main.quit` (each window with changes asks in turn); the title's "— Edited"; the sidebar's thumbnails show the changed picture. File ▸ Save and Revert to Saved; Tools ▸ Adjust Size…, Flip Horizontal, Flip Vertical, Crop. Found on the way: a property read and left unused in a binding (`{ App.revision; return … }`) is dropped by the QML compiler where it compiles the binding, which then never hears of a change. | Test VM, a dev build over r643, on copies of the test pictures: a drag on a 2400 by 3840 PNG (the line, the handles, the tag "1351 × 1591" while held), ⌘K (the picture cropped and fitted again, "Day.png — Edited", the sidebar's thumbnail cropped too); Adjust Size… (the card; 600 typed, the height following; the first build left it a keystroke behind, fixed), Flip Horizontal, ⌘S: the file 600 pixels wide and flipped, the title plain again; a selection moved by a drag inside and reshaped by its corner, ⌘C: 1152 by 1392 on the clipboard; Revert to Saved; a 160 by 96 JPEG turned and the window closed: the question, Save: 96 by 160 on disk and, turned back by `jpegtran`, byte for byte the file it was; a 96 by 67 one (no whole blocks): written again, 67 by 96; ⌘Q with a flip unsaved: the question, Escape (still open), again and Revert Changes: quit, the file as it was. Not seen: a kind that can't be written, a picture with an EXIF turn, a see-through PNG, Export and Print of a changed picture, a log out with changes, a very large picture's speed, 2x, Light. From the r649 packages: a drag, ⌘K ("Day.png — Edited"), ⌘S: the file 1351 by 1591. On tenet with r649. |
| 92, 2026-12-03 | 25, TextEdit's and Notes' Edit menu: substitutions, transformations, Check Document Now | `kit/typing.h` (a header alone; the `Typing` QML element): `typed(edit, text, quotes, dashes)`, called from the TextEdit's `Keys.onPressed`, answers a `"`, `'` or second `-` by sending the TextEdit a key of its own making with the curly quote or long dash as its text (the hyphen before selected first), so it lands as typing does: the TextEdit's own cursor, the format being typed in, the insertion point told to everyone; a quote opens after nothing, a space or an opening bracket and closes elsewhere. `transform(edit, document, how)` rewrites the selection (or the word under the insertion point) piece by piece of one look, last first, in one edit block, and selects it again. `pastePlain` puts the clipboard's text in with the look of the letter before, then steps the TextEdit's cursor back and forth: a cursor of ours moves the TextEdit's without a word. `Spelling::next(from)` (`kit/spelling.cpp`): the first wrong word at or after a place, going round; and "ok" passes (hunspell's English has OK and okay alone). TextEdit: `EditorWindow.smartQuotes`/`smartDashes` (a window's own, from `Prefs.smartQuotes`, `smartDashes`, `smartRichOnly`), `smartKey`, `transform`, `pastePlain`, `checkSpelling`, `useSelection`, `find(replacing)`; `MenuBar.qml`'s Edit: Paste and Match Style, the Find, Spelling and Grammar, Substitutions and Transformations submenus; Settings' Options has Smart quotes, Smart dashes and "Smart quotes and dashes in rich text documents only" (the box and window a row taller). Notes: the same three submenus' new rows (`NotePane.changeCase`, `checkSpelling`; `Prefs.smartQuotes`, `smartDashes`). A function named `transform` on an Item is never reached: Item has a property of that name. | Test VM, dev builds over r643: TextEdit, a new rich document: `She said "hi" it's ok--yes 'q'` typed came out with curly quotes, the apostrophe and a long dash; the Edit menu read; all selected, Capitalize then Make Upper Case (the selection kept), ⌘Z back one step; "teh wrold" typed and ⌘; twice (round to the first wrong word, then the next); a bold word copied, ⌥⇧⌘V at the end put it in plain and typing went on after it, ⌘V bold; ⌥⌘F opened the Find bar with its Replace row; Settings' three boxes; a plain text: quotes and hyphens left as typed and both Substitutions rows unchecked, Smart Quotes chosen, then curly. Notes: the same sentence in a note, ⌘; (the first wrong word selected), Make Upper Case on it, and the note's file read (`WROLD`, the curly quotes, the dash). Not seen: Notes' monostyled text left alone, a transformation across differently styled runs or of ß, Paste and Match Style over a selection or of several paragraphs, Use Selection for Find, a quote typed with an input method, Light. From the r649 packages: TextEdit (`"hi"--it's teh` typed: curly quotes, the dash, the apostrophe; ⌘; selected "teh"), Notes (⌘; twice, Make Lower Case on the word selected, the file read). On tenet with r649. |
| 91, 2026-12-03 | 25, TextEdit and Notes: spelling as you type | `kit/spelling.h`, `spelling.cpp`: `Spelling` (a QML element; `document`, `active`, `cursorPosition`, the view's top and bottom, `across`) reads the document's blocks a quarter second after a change, asks Sonnet's `Speller` about each word in Latin letters (answers kept by word; nothing that reads as an address, nor a word against a figure), leaves out the word the insertion point is typing, and gives `marks`: where each wrong word lies on its line's baseline, for what is in view. A change moves the marks after it at once. `wordAt`, `replace` (the letters keep their look; one Undo), `ignore`, `learn`. The windows draw each mark as a row of 2-point red dots over the text (`EditorWindow.qml`, `NotePane.qml`) and put the guesses first in the shortcut menu. `Prefs.spelling` in both; TextEdit's Settings has "Check spelling as you type" (the box a row taller). Both apps link `KF6::SonnetCore` and depend on `sonnet`, `hunspell` and `hunspell-en_us`. Tried first and dropped: Sonnet's own QML highlighter (Qt Quick draws a highlighter's underline in plain text but not over a rich text's runs, which carry an underline property of their own, and the highlighter paints the word under the insertion point red). | Test VM, dev builds, `hunspell-en_us` installed there: TextEdit, a plain text with four wrong words (dots under each; the menu on "mispelled": five guesses, the first put in its place and the title said Edited; Ignore Spelling took "teh"'s dots away; the Edit menu's switch off: no dots, `spelling=false` kept; Settings' checkbox on again), a rich text (dots under a finished word, none under the one being typed, in pages too); Notes (the same; "wrold": world, wold). The app idles between blinks of the insertion point (its fade is what the VM's processor shows). Not seen: Learn Spelling, a long document's speed, Light, a text in Korean, a system whose language has no dictionary. From the r643 packages: the plain test text's dots and the shortcut menu's five guesses in TextEdit, a note's dots in Notes. On tenet with r643, which brought `hunspell-en_us` in from Arch's repositories. |
| 90, 2026-12-03 | 25, Activity Monitor: View ▸ Columns | `MonitorWindow.qml`: `hiddenColumns` ("tab/column" names, kept as `hidden` in the app's settings), `columns` (the tab's that show: the table and Copy go by it), `toggleColumn`; `MenuBar.qml`: a Columns submenu first in View, a checked row per column of the tab in view (an `Instantiator`, remade as the tab changes). The name column always shows. | Test VM, a dev build: the submenu on the CPU tab (six rows, all checked); Idle Wake Ups chosen: the column gone from the table, the row unchecked, `hidden=cpu/wakeups` in the settings file; quit and opened again: still gone. Not seen: other tabs' lists, every column hidden, Light. From the r643 packages: the submenu, Threads chosen (gone from the table, `hidden=cpu/threads`) and chosen again. On tenet with r643. |
| 89, 2026-12-03 | 26, Files: Share | `App::shareWays(urls)` and `App::share(id)` (`files/src/app.cpp`): a `Purpose::Menu` (KF6 Purpose's widgets library, never shown) is given the urls and their kind and reloaded; its actions are the ways, less a fixed list (clipboard, Save As, barcode, Phabricator, ReviewBoard, Imgur, YouTube), the mail and Bluetooth ones renamed Mail and Bluetooth and put first; `share` triggers the action, and Purpose starts the job or raises its own window for what it must ask; a failure that isn't a cancel is one of Files' alerts. `FinderWindow.shareItems`/`shareMenu`: the toolbar's Share button (dead until now) opens them as a menu under it, the shortcut menu has Share with them as a submenu after Copy. `ambrosia-files` depends on `purpose`. | Test VM, a dev build of Files: a picture chosen, the toolbar's button: Mail, Bluetooth, Upload to Nextcloud… (Imgur was there before it was left out); Bluetooth raised "Send File" (no devices: the VM has no adapter), Cancel; the shortcut menu's Share ▸ Mail started the system's mail handler (Firefox there) with `mailto:?attach=` the file. Not seen: a real send over Bluetooth or to Nextcloud, several items of different kinds, a folder, Light. From the r643 packages: the toolbar's menu on a picture (Mail, Bluetooth, Upload to Nextcloud…). On tenet with r643. |
| 88, 2026-12-03 | 26, Files: Quick Actions ▸ Convert Image | `FileOps::convertImages(urls, format, longest)` (`files/src/fileops.cpp`): on the thread pool each picture is read the right way up, made no longer than `longest` on its longer side (smooth), laid on white for a JPEG where it was see-through, and written under a hidden name, then renamed beside the original (`.jpeg` at quality 85, or `.png`; "Name 2.jpeg" when taken); `finished` carries the new files, which the window selects. `files/qml/ConvertCard.qml`: the card over the dimmed window (as `PanelAlert`), Format and Image Size as `PopupButton`s, Cancel and "Convert to JPEG" (Return), Escape. In the shortcut menu's Quick Actions and the preview's More…. | Test VM, a dev build of Files: the shortcut menu of "Nectar Day.png" (2400 by 3840, 2.1 MB), Quick Actions ▸ Convert Image, the card, Image Size's menu, Medium, Return: "Nectar Day.jpeg" 400 by 640, 12 KB, selected in the list. Not seen: PNG as the target, several pictures at once, a see-through PNG to JPEG, a failure's alert, the preview pane's More…, Light. From the r636 packages: the card again from the shortcut menu, Format's menu, PNG, Return: "Even.jpg" as "Even.png", 160 by 96. On tenet with r636. |
| 87, 2026-12-03 | 21: printing on both sides, and without color | `kit/printing.cpp`: `Cups::ask` also reads what the printer can do (`cupsCheckDestSupported` for `sides` two-sided and for `print-color-mode` both color and monochrome; its default mode by `cupsFindDestDefault`) and `told` carries it (`can`: duplex, color, colorOn); `send` takes `sides` and `color`. `kit/PrintPanel.qml`: `can`, `colored`, `sides` (kept), two rows between Pages and Paper Size shown by what the printer can do (Print in Color: Settings' switch, 36 by 16; Double-sided: a chooser of Off, On, On (Short Edge)), the box, the foot and the window taller by 44.5 a row (`grown`). The window's own `color` is why the property is `colored`. | Test VM, a dev build of TextEdit: with the PDF printer (color, one side) one row and a panel 417.5 tall; with a test queue that has both (`lpadmin -p Duplexer -v ipp://localhost:9/none -m drv:///sample.drv/generic.ppd`, `-o Option1=True`) both rows and 462; Double-sided's menu; On and the switch off, Print: CUPS held the job with `sides = two-sided-long-edge` and `print-color-mode = monochrome` (read by `ipptool`), and `printing.conf` kept the sides. Not seen: Light, Notes and Preview (the same panel), a real printer, a printer with neither (no rows: as before). From the r636 packages: TextEdit's panel with the test queue, both rows, 462 tall, Double-sided On as left. |
| 86, 2026-12-03 | 10: a Help menu for every app, Emoji & Symbols in Edit | `shell/Popups.qml`: a menu's source said the long way (`{ build }` or `{ handle, compose }`) may have `search`, and `query` holds what is typed (emptied as a menu opens). `shell/MenuView.qml`: with `search` a capsule field (24 tall, the magnifier, "Search") tops the rows and holds the keyboard, handing keys first to `keysTo` (the Overlay's key handler: a space and, with something typed, ← → stay in the field); a row may be a `heading`. `MenuBar.helpMenu`: the app's own Help rows with nothing typed, else `findRows` over `menuRows()` (every row that does something in the app-name menu, the app's titles by `loadedChildren` four deep, Window as composed, Go), every word found, names that start with it first, twelve at most, the menu path in the shortcut's place; an app's row is chosen by its own `triggered`. The Help title is always there. `MenuBar.appEditMenu` ends an app's Edit with Emoji & Symbols (`Popups.toggleEmoji`). `shell/MenuBarItem.qml` lights by a `HoverHandler`: a title pressed with the pointer at rest (after a key closed its menu) stayed lit until hovered again, an old fault. The Window menu has Fill after Zoom (`Apps.fillWindow`: maximized, never back) and Move & Resize's submenu a Mac's Halves and Quarters headings. | Test VM, the shell's files moved in and the shell restarted: TextEdit (the field alone; "full" found Enter Full Screen in View; "bol" Bold in Format ▸ Font; ↓ ↑ and Return chose Wrap to Page, a click chose it back; ← with nothing typed went to Window and its arrows worked; Edit's last row opened the picker and the emoji landed in the document), Terminal (its own six Help rows under the field; "tab" found ten rows through Shell, Edit ▸ Copy Input To and View ▸ Split View, disabled ones dim), in Light too. The title light: the sequence that left Window lit no longer does; hover and moving along the titles as before. Fill: TextEdit's window took 0,28 1920 by 1082, the same when asked again, and Zoom put it back; the submenu's headings read. With every window in the Dock (nothing in front): "down" found Downloads in Go, "se" Settings… in Files and Close Window, dim, in Window. From the r636 packages: TextEdit's Help found Zoom in Window; the Window menu with Fill. Not seen: a GTK app, 2x. |
| 85, 2026-12-03 | 10 and 12: the Window menu's rows and the app's windows | `shell/Popups.qml`: a menu's source may be `{ handle, compose }`, an app's own menu whose rows `compose` makes the menu's (rows of ours among the app's); `shell/MenuView.qml` takes `compose` (its model is then a list of the app's entries and ours, a row of ours opening its own submenu) and draws a row's `mark` where the check goes. `MenuBar.appWindowMenu` puts Center, a rule, Move & Resize and a rule after the app's Zoom, and `windowsEnd()` (the shell's own Window menu has it too) ends the menu with `Apps.windowEntries()`: Bring All to Front (the app's windows not in the Dock, raised in the order they were used, the front one left in front) and a row per window, named by its title without the app's name at its end (as the bar calls the app or as its id does: Terminal's end in Konsole), checked when active, a diamond when minimized, activating it. In our seven apps that have it, Enter Full Screen moved from Window to the foot of View, where a Mac has it (TextEdit gained a View menu holding only that). | Test VM, the shell's files moved in and the shell restarted: TextEdit with two documents (the menu read; Long.rtf chosen came forward; minimized, it had the diamond and came back when chosen; Move & Resize's submenu, Left tiled the window), Files with four windows (the tab rows between, Bring All to Front), Konsole (the shell's own menu: "mina — bash"). From the r629 packages: TextEdit's bar (File, Edit, Format, View, Window), View's Enter Full Screen ⌃⌘F, its Window menu with the rows around the app's and its window checked. Not seen: Light; an app whose Window menu has submenus of its own; GTK apps. Tenet is on r629 (2026-12-02 its time), locked, nothing looked at there. |
| 84, 2026-12-03 | 25 and 26: our apps looked at in Light | The test VM switched to Light (the shell's settings file, as Settings writes it) and each app of ours opened: Files (list, icons, gallery, Quick Look, Get Info, Settings' Tags tab, the alert), Settings, TextEdit (in pages too), Notes, Preview (a PDF, a picture, the Export sheet), Font Book, Disk Utility, Activity Monitor, Calculator (dark by design, as a Mac's), the Print, Fonts and Colors panels, the Log Out card. Three faults, the first in Dark too. A PDF's page had no paper: Qt's PDF plugin draws the page alone, see-through where nothing is printed, so Quick Look and Get Info's preview showed its ink on the window's ground (dark ink on dark in Dark) and a thumbnail's frame took it for art with clear corners; `Pool::deliver` (`files/src/thumbnailer.cpp`) now puts white under a PDF's thumbnail as it is handed over (so one kept from before is right too) and `QuickLook.qml` a white sheet under the page it shows. A white page had no edge on a white window: `framed()` draws a faint dark line round a tile's shape under its lighter inner one, and `lined()` a gray hairline on a list's small thumbnail (`…/row`, asked by `FileIcon.qml`) and on any page shown plain (the gallery, Get Info); art with clear corners is left alone. TextEdit's title showed the theme's large document art made small, whose edge is too pale for a light title bar: its icon provider now takes the size asked in points and draws the theme's art for that size at the screen's scale (`Icons::requestPixmap`, `sourceSize` 16). | Test VM, dev builds of Files and TextEdit, Light and Dark: the three PDFs with white pages in the list (a page with a line), as icons (a rounded page with its edge), in the gallery and Get Info; Quick Look on a PDF (paper); TextEdit's title icon (the page with its lines). From the r629 packages, in Light: the list's pages, Quick Look's paper, the title icon. Not seen: 2x; an SVG's thumbnail; the shell's own pieces again (menus, Control Center, Spotlight, Mission Control), seen in Light in their own rounds. |
| 83, 2026-12-03 | 25, 20 and 10: Preview's Export choices; menu shortcuts that read wrong | `kit/SavePanel.qml`: a row has a `kind` (a pop-up, or `slider`, `check`, `field`, `words`), may ask whether it shows (`shown(values)`), and the job hears each choice (`changed(values, set)`) and can put a value in a row; names end at one line, what they name starts 6 after, pop-ups as wide as the widest thing, the group in the middle; the slider is ImageKit's by measure (track 180 by 6, a white knob 20 by 15, its ends named in 11 under it, 31 in all; `/tmp` program of our own: an `NSSavePanel` with `IKSaveOptions`' accessory behind everything, its views listed and photographed by window number). Preview (`PreviewWindow.exportAs`): Quality (0.85 to begin with, as ImageKit's), Alpha (only for a picture `App.hasAlpha` says has it), Compression, Resolution, File Size; `App::exportAs` takes the choices (`exportPicture` reads or draws, `writePicture` writes); `App::measureExport` writes into memory on the thread pool (the picture read once and kept while only the choices change; an asking overtaken does nothing) and answers with `exportMeasured`. Menus: Files' Show Previous Tab and Show Next Tab are named `Meta+Shift+Tab` and `Meta+Tab` (the bar shows an app's Meta as ⌃: ⌃⇧⇥ and ⌃⇥, as Finder's; the keys themselves were always the window's), its Minimize `Ctrl+M`, and Enter Full Screen in seven apps `Meta+Ctrl+F` (⌃⌘F; the session's shortcut takes the key first). | Test VM, dev builds: JPEG (the slider dragged: 2 KB to 1 KB), TIFF with LZW saved (43,920 bytes for "44 KB", `file` says LZW), PNG with Alpha on and off (7 KB, 6 KB), a PDF's page as JPEG at 300 to the inch (2550 by 3300, 144,751 bytes for "145 KB"); Files' Window menu read (⌘M, ⌃⌘F, ⌃⇧⇥, ⌃⇥), ⌃Tab and ⌃⇧Tab stepping; TextEdit's ⌃⌘F in and out once each. From the r621 packages: a 2400 by 3840 PNG's Export (2.1 MB, the file's own size, there within two seconds; as JPEG with the slider near Least, 147 KB), Files' Window menu read again after a login. The sheet was seen in Light too (the dev build). Not seen: the full panel (the arrow) from an export. Tenet is on r621 (2026-12-02 its time), locked, nothing looked at there. |
| 82, 2026-12-03 | 25, TextEdit's Wrap to Page | `Editor::setPaging(height, top, bottom)` (`textedit/src/editor.cpp`): the live document's `pageSize` gets a height and its root frame a top and bottom margin, so Qt's layout places the lines page by page while the TextEdit goes on showing one tall item; the page's height is the paper's and the 5 between pages, the bottom margin the inch and the 5. Qt Quick's TextEdit sets the text width again only when it changes, so the page survives typing; after text is set anew (the root frame is made again) and after any layout, `page()` looks and puts it right (queued, from `documentSizeChanged`). The margins are set with Undo off, the modified mark kept. `exportPdf` takes them off its copy. `EditorWindow.qml`: `paged`, `paper`, `turnPages()`; in pages the TextEdit is the text's width (the paper less two inches, plus its own inset) at the margin, the Flickable as tall as `hands.pages` steps, a sheet and a hairline box per page under it (`Look.pageGap`, `pageMargin`, `desk`, `pageLine`); `Ruler.origin` follows. Format ▸ Wrap to Page / Wrap to Window (⇧⌘W); `Prefs.wrapToPage` and its checkbox in Settings. Measured on the Mac from a document of our own opened behind everything with `\viewkind1` in its RTF (the menu can't be pressed in an app that isn't in front): the box at 66 to 546 across and 71 below the ruler, 480 by 650, on the page's own ground. | Test VM, dev build: a 59-paragraph RTF in pages (the box, page two starting 149 under page one's text), typed into (the pages moved on with the text), Undo (the text back, the document unedited), back to Wrap to Window. From the r619 packages the text ran through the gap between two pages about one time in four (the document was paged, the TextEdit drew the lines where they had been: a frame had fallen between its change of width and the page's height being put back); `Editor::page()` now emits the document's `contentsChange` over the whole text whenever it turns the page size or the margins, and the fixed dev build paged right eight times of eight (the gap photographed and sized each time). Also seen with a dev build: a plain text document in pages, ⌘P from a paged window (the printout's pages break where the screen's do, an inch of margin), the Settings checkbox making a new document open in pages; and in Light (a white page on a gray desk). From the r621 packages, in the session: the same document in pages eight times of eight. Not seen: a document longer than a few pages; a window narrower than the paper. |
| 81, 2026-12-03 | 10 and 26, an app brought back at login had no menus in the bar | `kit/menubar.h`: `kitAwaitMenuBar()`, called in the `main()` of our nine apps after the application object, waits (three seconds at most, only where `XDG_SESSION_DESKTOP` is `ambrosia`) for `com.canonical.AppMenu.Registrar` to be on the session bus. Qt's KDE platform theme asks for that name once, when a process makes its first menu bar, and keeps the answer; the name comes a moment after the shell starts (Plasma's appmenu module registers it once the shell holds `org.kde.kappmenuview`), and since round 74 Files makes its kept windows as it starts, 0.4 s after the shell in the test VM: its windows then showed only the shell's own Files and Window menus for as long as it ran. Calculator links Qt's D-Bus module for it. | Test VM: after a login on r617 Files' windows had no File, Edit, View or Go (seen while checking round 80; a restart of Files brought them); with the dev build of Files and TextEdit, logged out and in with windows of both open: each had its menus in the bar. Seen once each way: the race is the machine's to win or lose. From the r619 and r621 packages: Files' menus after a restart's login, and Files' and TextEdit's after a log out and in. |
| 80, 2026-11-28 | 26, Files: the Tags tab, Quick Actions, tabs between windows | `Tags` (`files/src/tags.cpp`) keeps `hidden` per tag and a list of `favorites` (the first seven colored ones for a store from before), with `create`, `setShown`, `move`, `setFavorites`, `askRemove` (the alert, then `removeTag`); `Places::sections` leaves hidden tags out; `ContextMenu`'s dots are `Tags.favorites` (one with no color is a ring); `Prefs.tintFolders` (read in `FileIcon.qml`). The tab is the `tags` Component in `files/qml/SettingsWindow.qml`, by the Mac's numbers (377 by 591: the box at 20.5,38.5 336 by 249.5 with 20-tall rows, the + and − control 47 by 24, the well 254 by 68.5 with 14-point dots 32 apart, the switch 54 by 22 in a 335 by 35 box): one MouseArea a row does choosing, the second click that renames, the dot's colors and the drag (a ghost under the pointer, a line where it would land, the well lit while over it). `FileOps.pictures`, `rotateLeft` and `createPdf` (on a thread; `jpegtran -rotate 270 -copy all -perfect`, else `QImageReader`/`QImageWriter`; `QPdfWriter` with a page the picture's own size; each made under a hidden name and renamed into place); `FinderWindow.rotateLeft`, `createPdf`, `quickActionsMenu`; `QuickActions.qml`'s buttons work for a picture; the previews read a changed item again (`shownRevision`, and `PreviewColumn.revision` in `ColumnPane.qml`, on the folder model's `dataChanged`). `App.windowCount` and `otherWindows`, `FinderWindow.tabAsText`, `addTab`, `mergeAllWindows`; `TabBar.qml`'s `carrier` starts the system's drag once the pointer is 24 off the strip (the tab as text under `application/x-ambrosia-files-tab`, its picture grabbed from the bar) and a `DropArea` over each window's toolbar and tab bar takes it (Move: the source closes its tab; Copy for the window it came from; anything else: `tabToWindow`). | Test VM, dev build: the tab against the Mac's picture; a tag added and named Work, made green, moved to second place, dragged into the well (seven kept, the last dropped), Red dragged out, Purple unchecked (gone from the sidebar), Work deleted through the alert, the switch off (`tintFolders=false`), all read back from `tags.json` and `files.conf`. Rotate Left on a 3840 by 2400 PNG (2400 by 3840 after), on a 160 by 96 JPEG (96 by 160, its tag kept) and a 67 by 96 one (96 by 67, whole, written again); Create PDF on three pictures (three pages, each its picture's size); the preview column's Rotate Left and More…, the preview redrawn after. Merge All Windows on two windows (one, two tabs); a tab dragged off (a window of its own), onto the other window's toolbar (a tab there), and back onto its own bar (nothing changed). From the r619 packages: Merge All Windows on four windows (one, five tabs), the second tab dragged off into a window of its own, a tab dragged onto another window's toolbar (a tab there); the Tags tab in Light. Not seen: 2x; a picture with a camera's notes (EXIF) turned; a tinted folder with the switch off; the gallery's preview pane buttons. |
| 79, 2026-11-28 | 6, 12 and 18: what the session's end left wrong | `KitPlacer` (`kit/placing.h`) connects to a named Quick window's `closing` after the window's own handlers and, when the close is accepted and the window is full screen, asks to leave full screen and flushes the Wayland connection (`wl_display_flush`, resolved from the libwayland Qt loaded) before Qt hides the window, so KWin's kept size is the window's own; with the session ending and windows to be reopened (`kitKeeping`, only where Qt's D-Bus module is linked) the window's name goes into `~/.local/state/ambrosia/<app id>-full`, taken at the app's next start, and the window of that name is made full screen at its `Show` event (Qt Quick sets a window's state itself just before showing, over anything set at `SurfaceCreated`). `NotificationStore.callOff` reads the apps KWin listed before letting its notification go and calls `Session.timedOut`, which raises the confirm card with `alone: true` (one button across, no Cancel; `ConfirmDialog.qml`); `Session.leavingBy` remembers which of the three was asked for. `Notifications.qml`: the banners' window is up while there are banners and for the exit's length after (a Timer): it had read `running` of the view's remove Transition, which stayed true, and an empty 384 by 32 window stayed mapped on the Overlay layer after the first banner of a session. | Test VM, dev builds: a TextEdit document made full screen and closed (⌘W) opened again at 1200,100 673 by 439, where it had been (before: full screen again, then the screen's size); made full screen and logged out, it was full screen on a Space "TextEdit" after the login and back at 1200,100 673 by 439 after ⌃⌘F. A log out with an unsaved document: KWin's notification after ten seconds, gone at a hundred, then the alert, put away by Return. A banner shown and gone: no shell window left at the top right. Not seen: Restart's and Shut Down's words; two apps holding the log out up; a window hidden without being closed while full screen. |
| 78, 2026-11-28 | 12 and 8, a full-screen window on a Space of its own | `session/kwin-scripts/ambrosia_spaces` (switched on in the session's `kwinrc`): on a normal window's `fullScreenChanged`, a tick later, `workspace.createDesktop` at the end, named the caption's last part ("TextEdit") with a zero-width space after it as our mark, `window.desktops = [it]`, `workspace.currentDesktop = it`; on leaving full screen or `windowRemoved` everything on the Space goes back to the desktop it was made from, that desktop is shown and the Space removed. A window of another app (pid and class both differ) added while a Space is shown is moved to the desktop the Space came from, which is shown. A full-screen window that isn't the screen's size and place is put back (`frameGeometryChanged`: showing the Space left it 28 down, KWin moving it out from under the menu bar, back for the moment nothing was in front). Marked desktops with no full-screen window are removed as the script starts (KWin keeps its desktops in kwinrc), and one with such a window is taken as that window's | In the test VM, the script loaded into KWin over r608 (`Scripting.loadScript`): TextEdit made full screen had a desktop "TextEdit" at the end, shown, the window at (0, 0) the screen's size (28 down before its place was held); out again, one desktop and the window where it had been; Calculator started from the Space opened on Desktop 1, which was shown, the menu bar and Dock there; a PDF in Preview made full screen had a third desktop, ⌃← went back to TextEdit's, and closing Preview's window took its Space away; started again with a full-screen window up, the script took that Space as the window's and removed it after; TextEdit's own green light made the Space, Mission Control's strip named "Desktop 1" and "TextEdit", and ⌃⌘F unmade it. From the packages (r612): the script loaded by the session's `kwinrc`; the green light and ⌃⌘F again; logged out with the document full screen, it was open again after the login, full screen on a Space of its own, two desktops in all, and leaving full screen took the Space away but left the window the screen's size a menu bar down (KWin had kept the full-screen size as the window's own). `bun test`, `bun run build` |
| 77, 2026-11-28 | 28, fingers at rest stop a glide | `kit/hold.h` (a header alone, nothing generated or linked): `KitHold::listen(held)` makes a `wl_registry` on Qt's `wl_display` (`QNativeInterface::QWaylandApplication`), binds `zwp_pointer_gestures_v1` at version 3 when it is announced and takes a `zwp_pointer_gesture_hold_v1` for Qt's `wl_pointer` (`KitHold::look()`, again whenever Qt's pointer has changed: called as a scroll begins); the two interfaces are written out by hand as libwayland's `wl_interface` tables and libwayland-client's `wl_proxy_marshal_flags`, `wl_proxy_add_listener`, `wl_proxy_get_version` and `wl_registry_interface` are resolved from the library Qt has loaded (`QLibrary`). `kitScrolling` listens once and tells `KitScrolling::held` (a glide inside its ends is settled where it is; one past an end is left to spring home) and `KitWidgetScrolling::held`. `tools/fake-touchpad.py` gained `rest N MS` | In the test VM, dev builds of Files and of the style plugin over r608 (Files gets its scrolling from the style plugin, which asks first: with the packaged plugin nothing changed until the plugin was built too), `AMBROSIA_SCROLLING=trace`: `WAYLAND_DEBUG=1` showed the bind at version 3, `get_hold_gesture` and `begin(…, 2)` as the made-up pad's two fingers came down; a flick of 120 files glided 2.4 s left alone and stopped 0.75 s in when `rest 2 600` followed it, where it was; Terminal's scrollback glided 2.7 s left alone and stopped 0.75 s in the same way. The style built on the Mac (the Wayland part compiled out). From the packages (r612): the same flick glided 2.4 s left alone and stopped 0.8 s in under `rest 2 600`. Not tried: a real trackpad, one finger, a list past its end when the fingers come down, a pointing device plugged in afterwards. `bun test`, `bun run build` |
| 76, 2026-11-28 | 18, the questions before logging out, restarting and shutting down | `Session.askLogOut`, `askRestart`, `askShutDown` (the Ambrosia menu's three rows and ⇧⌘Q) raise the confirm card with `countdown: { seconds: 60, text(left) }` and `check: { text, of, property }` (the boolean it shows and sets, read live: `Session` is made when first used, and its reading of the setting lands after the question is up), two new things `ConfirmDialog.qml` knows: a `Timer` counts `secondsLeft` down while the card shows and presses the button at 0; a 14 box with our check, centered under the words. `Session.reopen` is read from `kreadconfig6 --file ksmserverrc --group General --key loginMode` as the shell starts and written by `shutdownCall` in the same `sh` as the call to `org.kde.Shutdown`, before it. `kitReopens()` and `kitKeeping()` in `kit/resume.h` (the same key, read by `QSettings`); TextEdit's and Preview's `App::leaving` use `kitKeeping`; Files' `App::left` keeps a window the session closes only if windows are to reopen, and writes the file at once then. `NotificationStore.stillOpen` knows KWin's "did not close" notification (the hint `x-kde-eventId` = `cancellogout`, or its Cancel Logout action), `summaryOf` and `bodyOf` give the banner and the center our words for it, and the `callOff` timer dismisses it after 100 s | In the test VM, shell files and dev builds over r605: the question as drawn, the box showing the setting as the shell starts (off after an unchecked log out) and following a click; unchecked, after ⇧⌘Q and a login no app, no Files window and no document came back and `loginMode` read `emptySession`; checked again, Files' window, `long.txt` and `Pages.pdf` came back in place; left alone, the question logged out by itself after its minute. A TextEdit document with a letter typed and not saved held the log out up: the notification with our words came 12 s in, Cancel Logout (pointer rested on it, then pressed) called it off, and left alone it was called off by itself between 100 and 110 s, the session still there at 135 s (before this change the same case logged out at two minutes and the letter was gone). From the packages (r608): the question with its box, unchecked by a click; after ⇧⌘Q and a login neither Files' window nor the PDF open before came back, and `loginMode` read `emptySession`. `bun test`, `bun run build` |
| 75, 2026-11-28 | 6, documents come back at login and open where they were | `kit/resume.h` (a header alone): `kitLeaving()` asks Plasma's session manager over D-Bus (`org.kde.ksmserver /KSMServer isShuttingDown`, 300 ms at most, never starting it), which says yes from before the windows are closed at a log out, restart or shut down (polled through a log out in the test VM: yes 0.4 s before the apps were gone); `kitKeepWindow(app, urls)` adds a window to `~/.local/state/ambrosia/<app>-windows.json` and `kitTakeKept(app)` reads and removes it, leaving out files that are gone. TextEdit's and Preview's `App::leaving`, `keep`, `takeKept`; `Main.qml` in each keeps a window closed while leaving and opens the kept ones at the start beside what it was started for. `kitFrameName(url)` in `kit/placing.h` (FNV-1a into 256 names): `App::frameFor`, the `frameName` of a TextEdit document's window and of a PDF's in Preview. Files asks `kitLeaving()` too: a window closed by anything but the user or the session's end (the Dock's Quit) is forgotten at once | In the test VM, dev builds over r602: two text files in TextEdit moved to (100, 600) and (1200, 100), a PDF in Preview to (950, 40), a picture beside them; after ⇧⌘Q and a login all four were open again, the three named ones where they had been, with Files' two windows and Notes; the kept files were gone from the state folder. Closed by ⌘W and by KWin with no log out under way, nothing was kept and TextEdit started with Untitled; `long.txt` opened again at (100, 600). A Files window closed by KWin outside a log out left `files-windows.json` at once, and both windows came through a log out. From the packages (r605): `long.txt` at (140, 640) and `Pages.pdf` at (930, 60) were open there again after ⇧⌘Q and a login, with Files' windows. Not tried: a document with unsaved changes at log out; a kept document deleted before the next login. `bun test`, `bun run build` |
| 74, 2026-11-28 | 6, windows open where they were left; 26, Files' windows and tabs at login | `kit/placing.h` (a header alone): `KitPlacing placing(argc, argv, "<app id>")` before the application object adds `-session <app id>` to what Qt reads, so Qt asks KWin for that session by `xdg_session_manager_v1` (only the first process of an app does: it holds a `flock` on `$XDG_RUNTIME_DIR/<app id>.placing.lock`, because a second asking would have KWin take the session from the first, and our apps' second launches only hand over and leave); `kitPlacing(&app)` installs a filter that, as a window's platform surface is made (before its `xdg_toplevel`), reads its `frameName` property and gives Qt's private `QNativeInterface::Private::QWaylandWindow::setSessionRestoreId` the first free of that name, `name-2`, `name-3` (two live windows of one name end the app by the protocol), told back in `framedAs`; it does nothing off Wayland, without Qt's private headers (`Qt6::GuiPrivate`, looked for quietly in each CMakeLists), or under a Qt of another major.minor than it was built with. `frameName: "main"` on the windows of Settings, Notes, Calculator, Activity Monitor, Font Book and Disk Utility. Files: `App::makeWindow` names windows `window`, `App::remember` (called by `FinderWindow.keepWatch`: url, view, columnRoot, tabAt, tabs) writes `files-windows.json` 400 ms later from each window's `kept()`, `App::restore` at the start of the process opens them (`takeKept`), dropping tabs `stillThere` refuses; `FinderWindow.shut()` marks a window closed by the user (the light, ⌘W, the menu), and one closed otherwise (the session ending) stays in the file until a new window opens or two minutes pass; a launch naming no folder opens a window only if none came back. `session/xdg/ksmserverrc`: `excludeApps=org.ambrosia.files.desktop` | In the test VM, dev builds on r599: Calculator moved to (300, 500) by a KWin script and killed opened there again; Files with two windows, one of two tabs (a list and columns), moved to (60, 60) and (900, 500): the same two, tabs, views and places, after `systemctl --user restart ambrosia-files` and after ⇧⌘Q and a login (a third window came with Plasma's own restore until Files was excluded from it); a window closed by ⌘W wasn't in the file; one closed by KWin stayed in it and left it when the next window opened, which took its name and place; a window searching in a folder was kept as the folder, and not opened once the folder was deleted. From the packages (r602): Notes moved to (150, 120) and quit opened there again, Calculator at (300, 500) as left; Files' two windows, moved, were at (60, 60) and (900, 500) after ⇧⌘Q and a login, with Plasma's restore starting Notes again and not Files. After `systemctl reboot` with the windows open (no log out) Files' windows and tabs came back but stepped from the middle: KWin had not kept their places on its way down. `bun test`, `bun run build` |
| 73, 2026-11-28 | 12, the green light enters full screen | `decoration/src/button.cpp`: the zoom light's click is taken from KDecoration's maximize (`disconnect` of `clicked` from the decoration) and goes to `zoomOrFill`: the frame's parent is KWin's window, whose `fullScreen` property (the one scripts use) is toggled; with Option down at the release (`mouseReleaseEvent`), or with no such property, `requestToggleMaximization`. Each app's `TrafficLights.qml` (Files, TextEdit, Notes, Preview, Font Book, Disk Utility, Activity Monitor): `showFullScreen`/`showNormal`, the zoom with `Qt.AltModifier` from the tap; their Window menus gain Enter/Exit Full Screen; Files' frame is square while `full`. Shell: `Apps.activeFullScreen` and `fullScreenOn(screen)` (TaskManager's `IsFullScreen` and `ScreenGeometry` of the window in front); `MenuBar.qml` and `Dock.qml` hide as they do when told to hide always, on the Overlay layer, while it holds (the bar gives up its exclusive zone then: kept, it pushed the window 28 down); the shell's own Window menu says Exit Full Screen | In the test VM, the frame, the shell's files and dev builds of Files and TextEdit over r596: Konsole's green light filled the screen (0,0 1920 by 1200), the pointer at the top brought the menu bar with Terminal's menus and at the bottom the Dock; ⌃⌘F gave the window's size back; ⌥-click zoomed it (0,28 1920 by 1082). Files' green light: the whole screen, every corner pixel the content's color, the light again gave 920 by 580 back, ⌥-click zoomed. TextEdit the same; Window ▸ Enter Full Screen from the bar brought down over it filled the screen and the row again gave it back. From the packages (r599, 2026-11-28): Konsole's green light filled the screen, the bar came down at the top, ⌃⌘F gave its size back; Files' light filled the screen and gave 920 by 580 back. Not seen: two screens, the Dock at a side, a menu bar set to hide always or never, Light |
| 72, 2026-11-28 | 26, Files: Compress's progress; Hide Sidebar, the path bar and the status bar | `CompressJob` in `files/src/expand.cpp` (a `KJob` beside `ExpandJob`: the items walked on a thread into a `KZip`, folders written as entries so an empty one is kept, hidden files in, links as links, a file a megabyte at a time so its bytes count and a stop lands partway; `KZip` writes to a file with no name until it is whole, then it takes the zip's name), which `FileOps::compress` hands to the jobs model as "Archive Utility"; `Prefs.sidebar`, `pathBar` and `statusBar` (files.conf; the path bar now off until asked for), `FinderWindow.sidebarShown`, `pathBarShown`, `statusBarShown` and `footer`, a `TrafficLights` of the window's own for when the sidebar is away, `StatusBar.qml` with `App::roomOn` (QStorageInfo, two places past a gigabyte); View ▸ Hide Sidebar, Show Path Bar, Show Status Bar; `packaging/keyd/command-control` names ⌃⌘S (Meta+Ctrl+S; unnamed it would be ⌘S) | In the test VM, dev build: a new window had no path bar; ⌥⌘P and ⌘/ brought the path bar and under it "1 of 120 selected, 30.63 GB available", both kept in files.conf; ⌃⌘S (through keyd with the new layer file) took the sidebar away, lights and toolbar at the left, and brought it back; Compress 9 Items on 900 MB showed "Compressing 9 items, 689.1 MB of 900 MB, About 5 seconds" and made Archive.zip holding the empty folder, the hidden file and the link as a link; stopped partway a second one left nothing; a third (1.8 GB) became Archive 2.zip. From the packages (r596, 2026-11-28): ⌥⌘P, ⌘/ and ⌃⌘S (the packaged key layer) showed both bars and took the sidebar away, and again put all three back; Compress made a zip of a folder's 120 files |
| 71, 2026-11-28 | 28, scrolling in apps that aren't ours and the shell | `kitScrolling` installs once an app whoever asks (a property on the application object), only on Qt's Wayland platform (so never in KWin itself), and `AMBROSIA_SCROLLING=off` is read there. `Style::polish(QApplication *)` calls it: every Qt app drawing with our style. `style/scrolling/` is a QML module, `org.ambrosia.scrolling` (built with the style, in ambrosia-style, which now needs qt6-declarative): importing it installs the filter, queued to the application's thread (QML loads plugins on another); the shell loads `shell/Scrolling.qml`, which imports it, through a `Loader`, so a system without the module still has a shell. `KitWidgetScrolling` in `kit/scrolling.h`: for a `QWidgetWindow`, the window's `QScrollBar`s are noted at the fingers' first move (found by class name and properties: no QtWidgets needed), and at the lift each one that moved is carried on by the fading speed times what it moved for a pixel of the fingers' way; it stops at the bar's end, or when anything else moves the bar | In the test VM, the style, the module and the shell's files from a dev build over r590, the trace on for the session: the emoji picker's grid glided from a flick and stood pulled down at its top; with the module moved away the shell came up all the same, saying it isn't installed; Konsole after `seq 1 3000`: a flick carried its scroll bar 167 lines on over 2.3 s (0.3 of a line a pixel); KDE's Shortcuts module (`kcmshell6 kcm_keys`): its list glided and stood pulled down with its scroll bar short; Files with both its own call and the style's: one list took the fingers and went as far as before. Firefox, untouched, gave at a page's top. From the packages (r593, 2026-11-28): the shell had the module loaded and the emoji picker's grid glided; Konsole's scroll bar ran 184 lines on after a flick |
| 70, 2026-11-28 | 28, scrolling | `kit/scrolling.h`: `kitScrolling(&app)` in the `main()` of eight apps installs one event filter for the app. A wheel event with a phase (a trackpad's; Qt sends a wheel's without) is taken at the window while a list has the gesture, and otherwise as Qt hands it to the first `QQuickFlickable` under the pointer with room to scroll the fingers' way, which then keeps the gesture; no Flickable sees a trackpad's event itself. The list's `contentX`/`contentY` are set on whole pixels: following the fingers (past an end by DESIGN's rubber), then from a `QAbstractAnimation` the glide (`p + v(1 − e^(−kt))/k`, k = −ln 0.998 a millisecond, over at 12 px/s) and the spring (critically damped, 0.012/ms; a glide crosses an end with 0.55 of its speed). Qt's beginning and end come twice over (an event per direction) and the second is dropped. All by properties, no Qt Quick class, so a plugin without Qt Quick could carry it. Qt's scroll bars are set `active` through the list's `QQuickScrollBarAttached`; Settings' pages have a `scrolling` property for their own thumbs. `AMBROSIA_SCROLLING=trace` logs it, `=off` leaves Qt's. `tools/fake-touchpad.py` gained `pull`, `flick` and `across` | In the test VM, dev builds, by the made-up trackpad with the trace on: Activity Monitor's table pulled 300 down at its top stood about 110 low with its scroll bar showing and went home when the fingers lifted; a flick glided 1.7 s to rest, a hard one ran 40 past the end and was back in 0.55 s; Files' list (ends −85 to 1848: its top margin counted), icons, a column and the gallery's strip sideways each glided, the list's stripes carrying on above its rows in a pull; with the pointer on the column view's preview nothing moved; the pointer moved 30 during a glide stopped it; a wheel still scrolled; Settings' sidebar, and in a window made 420 tall General and About (its own thumb showing in a pull past the end); TextEdit's 400 lines both ways; Preview's PDF down, and across and down when zoomed in; a long note in Notes. From the packages (r590, 2026-11-28): Files' list glided from a flick and a hard flick up ran past its top and came home; Activity Monitor's table glided to its end. Not seen: a real trackpad, Font Book and Disk Utility (built only), Light, two lists one inside the other going the same way |
| 69, 2026-11-28 | 21, the last Qt dialog; 26, Files' alerts over their window | Settings' `WallpaperPage.qml` plus tile calls `Colors.show(color, apply, window)` (the kit's `ColorPanel.qml`, `Colors.qml` and `screencolor.h` join Settings' module; `Preferences::chooseWallpaperColor` and its `QColorDialog` are gone); `App::tell` in Files gives the alert the focused window as `transientParent` | In the test VM, dev builds: the plus tile raised the Colors panel over Settings, a pencil clicked made the wallpaper that gray at once (the pane said Custom Color), ⌘W closed the panel and Nectar was put back; Files' Empty Trash question and a failed expansion each came up centered on the Files window in front. From the packages (r587, 2026-11-28): the plus tile's Colors panel set a gray wallpaper and Nectar was put back; Empty Trash's question stood on the Files window and emptied the Trash. Not tried: the eyedropper from Settings, an alert while a second Files window is in front of the one it is about |
| 68, 2026-11-28 | 25, Preview's Export; 26, Files' alerts | `App::exportAs` and `exportFormats` in Preview (a picture read with its turn and written by `QImageWriter` through a `QSaveFile`, JPEG flattened on white at quality 90; a PDF's page drawn by `QPdfDocument` at 150 to the inch on white; a picture as a PDF of one page its size; a PDF as a PDF copied), `PreviewWindow.exportAs`, File ▸ Export… and Export as PDF… on `Saving.show` (the name's label is the job's `prompt`, "Export As:"); `kit/AlertWindow.qml` (measured from macOS 27's alert shown behind everything by a throwaway AppKit program, with one button, with two and a secure field: 260 wide, words from 21, field 228 by 24, buttons 28 tall, 110 each 8 apart, Cancel at the left; the icon's place from Disk Utility's; its shadow drawn inside a larger see-through window so an app needs nothing else), raised from C++ by `kit/alert.h` (`kitAlert(engine, module, what, then)`); Files' `App::tell` behind `FileOps::alert`, the zip's password, Empty Trash's question and `places.cpp`'s alert (Qt's box only when no alert can be made) | In the test VM, dev builds. Files: a file that is no archive (the alert with Files' icon, OK by Return), a locked zip (Archive Utility's icon, the field, a wrong password asked again, the right one expanded), ⇧⌘⌫ (Cancel by Escape kept the Trash, Empty Trash emptied it). Preview: a PNG exported as JPEG through the Format pop-up (a JFIF of the same size) and as a PDF of one page; a PDF's page as a PNG of 1275 by 1650. From the packages (r584, 2026-11-28): a locked zip asked by the alert and expanded; Preview's Export as PDF wrote its file. Not tried: TIFF, a turned picture, a failed export's alert, an alert in Light, two alerts at once |
| 67, 2026-11-28 | 20, the small Save sheet | `kit/SavePanel.qml` and `kit/Saving.qml` (`Saving.show({ name, extension, rows, filter, save, cancel }, window)`: a frameless dialog of the window's, made anew each time, which KWin puts over its middle, as the Print panel; measured from macOS 27's small Save sheet shown behind everything by a throwaway AppKit program: 370 wide, corners 16, 145 tall bare and with an app's rows between two rules; the replace question on the panel itself; the last folder per app in `~/.config/ambrosia/save.conf`), `kit/saving.h` and `saving.cpp` (the `Places` singleton: the folders at hand, whether a name is taken, Files' whole panel by `QFileDialog` through the portal, the panel's shadow); TextEdit's `save` and `exportPdf` and Notes' `exportPdf` use it, their own `chooseSave` and `choosePdf` are gone | In the test VM, dev builds: TextEdit ⌘S on a new rich document (the sheet over the window's middle, File Format under a rule; Return saved `Untitled.rtf` in Documents and the title took the name), the same name again (asked on the sheet; Escape went back to it, another name saved; Replace not pressed), the arrow button (Files' panel with the name typed in it; its Save saved and named the window), a plain document (Plain Text Encoding; ⌘D chose the Desktop; saved with `.txt`), closing an edited new document, Save, then Escape (the document stayed), Export as PDF (the bare sheet, 145 tall; a PDF of one page), Notes' Export as PDF (saved; each app's last folder kept apart). From the packages (r581, 2026-11-28): TextEdit's ⌘S sheet saved a new document under a typed name and Notes' Export as PDF wrote its file. Not tried: Light, a folder that can't be written to, a name that is a folder, Other… under Where, two documents' sheets at once |
| 66, 2026-11-28 | 25, Disk Utility: Rename and a new blank image; Archive Utility's password | `Disks::rename` (Unmount, `Filesystem.SetLabel`, Mount again whatever came of it) and `Disks::newImage` (the file by `QFile::resize`, `LoopSetup`, then what Erase does, now shared as `Disks::make`; the loop device and the file are taken away when it comes to nothing), `Disks::roomIn`; `disks.mjs`: `parseSize`, `leastImage`, `imageFile`, `imageTrouble`, `imageSchemes`, `can().rename`; `Sidebar.qml`: one field over the row whose name is changed (outside the rows, which are built again at every read of the disks), Return or a slow click on the chosen name starts it; `Sheets.qml` mode `image`, the Save sheet measured from macOS 27's small one (a throwaway AppKit program showing an `NSSavePanel` sheet with a form in it behind everything: 370 wide, fields 26 tall from 99, names ending at 93, rules over and under the form, buttons 79 by 26); `App::places`, `chooseFolder`, `exists`; File ▸ New Image ▸ Blank Image… ⌘N, File ▸ Rename, Rename in the sidebar's menu; `--sheet image` and `rename` for grabs | `bun test` (the sizes, the file's name, what stands in the way, what may be renamed). In the test VM, a dev build: an ext4 image of 100 MB on a GUID map made in Documents, mounted and owned by the user; renamed in the sidebar (mount point follows); a FAT image with no map (name in capitals) renamed; an ExFAT one on a map made with no second password and renamed; a rename refused while a shell stood in the volume (said so, still mounted); a size too small said under the form with Save off; a name already open refused, one that exists asked about (Cancel returns to the sheet as left, Replace goes on); the password prompt dismissed left no file; Where set from Files' folder panel; Tab from field to field selecting each; the system's volume not renamed; the File menu's rows read. Archive Utility's password: `ExpandJob` takes one (`archive_read_add_passphrase`) and fails `locked` when a zip wants one it wasn't given or the right one; `FileOps::expandOne` asks (a `QInputDialog`, password echo) and tries again. In the VM, a dev build of Files: an AES-256 zip of a file and a folder (bsdtar's) asked, a wrong password asked again, the right one expanded both; a classic-encrypted zip of one file likewise; Cancel left nothing and said nothing; a plain zip as before. From the packages (r578, 2026-11-28): a 30 MB ext4 image made by ⌘N with the fields reached by Tab, its volume renamed in the sidebar and ejected by ⌘E; an AES zip asked for its password and expanded. Not tried: Btrfs, XFS or NTFS images (their tools aren't in the VM), an image larger than the room left, a real disk's volume, Light (a forced-Light grab draws the pop-ups in the session's Dark) |
| 65, 2026-11-28 | 26, Files' tabs; 10, the About panel's light | `files/qml/TabBar.qml` (the strip, one MouseArea for every tab so a press lives through the tabs being drawn anew, `preventStealing` so a drag along the bar isn't the window's move; a DropArea that brings a tab forward after 0.7 s and hands a drop to `dropOn`), in `FinderWindow.qml` the tabs as snapshots (`tabs`, `tabAt`, `tabState`, `takeTab`, `showTab`, `newTab`, `closeTab`, `moveTab`, `tabToWindow`, `tabMenu`): the window's own properties are the tab in front, the others are kept as they were left and their folder read again when shown; `open(row, modifiers)` from every pane; `Finder.tabStrip` pushes the view and the scope bar down; File ▸ New Tab, Close Tab/Close Window, View ▸ Show Tab Bar (⇧⌘T), Window ▸ Show Previous/Next Tab, Move Tab to New Window; `SearchField` hands ⌃Tab on. `session/xdg/kwinrulesrc`: a rule by the About panel's zero-width title that forbids minimizing it, which dims its yellow light | `bun test` (173), `bun run build`. Measured from macOS 27.2.1 in Dark: the system's window tab bar on tabbed windows of a program of our own, behind everything: capsule 28 tall from 8 in under a 52 toolbar, the tab in front 24 tall 2 in, hairlines 16 tall, names in 11 centered, the plus on a disc 28 across 8 from the right, 8 of ground under the capsule. VM, dev build: ⌘T made a second tab and the bar; ⌘↓ into Documents named the tab; ⇧⌘[ ⇧⌘] ⌃Tab ⇧⌃Tab stepped; a selection was still there on return; the plus, a tab dragged from third to first (the window stayed where it was once the bar kept its drags), the tab's menu, Move Tab to New Window, ⌘W closing the tab then the bar gone with one tab, ⇧⌘T showing it for one; ⌘-click on a sidebar place and Open in New Tab; a file held over a tab brought it forward and the drop moved it into that folder; icons, columns, gallery and a search's scope bar under the strip; a search still there after ⌃Tab away from its field and back; the close button; Light. VM, from the packages (r574): ⌘T and ⇧⌘O made a Documents tab, ⇧⌘[ and ⌃Tab stepped between the two; About Files from the app menu came up with its yellow and green lights gray and the red one lit. Not seen: 2x, a tab on a disk that was ejected, twenty tabs |
| 64, 2026-11-28 | 21, printing | `kit/PrintPanel.qml` and `kit/Printing.qml` (`Printing.show({ title, make(file, size), save }, window)`, or `{ title, file }` for a PDF as it is: a frameless dialog of the window's, made anew each time, which KWin puts over its middle), `kit/printing.h` and `printing.cpp` (the `Cups` singleton: printers by `cupsGetDests2`, a printer's papers and the sending by CUPS's destination calls, off the main thread; the pages' pictures `image://printing/ID/PAGE` drawn by Qt's PDF library; scratch files in a folder gone with the app; the shadow by the app's own `makeShadow`); File ▸ Print… ⌘P in TextEdit (`EditorWindow.printOut`), Notes (`NotesWindow.printOut`) and Preview (`PreviewWindow.printOut`; `App::picturesPdf` puts pictures on pages); `Editor::exportPdf` takes the paper's size in both editors and lays the text out for the page itself, so Qt no longer numbers the pages (it did in every exported PDF); the three packages depend on `libcups`, TextEdit's and Notes' on `qt6-webengine` for the PDF library | `bun test` (173), `bun run build`. Measured from macOS 27.2.1 in Dark: AppKit's print sheet on a window of a program of our own, behind everything: 780 by 373 with corners of 16, the pages 190 wide from 20 in a column 247 wide, boxes 493 wide from 267 with rows 43.5 apart, fields 60.5 by 24, buttons 70 by 24 with corners of 6 at 330 down, the capsule 30 tall 14 above a page's foot; one page reads "All Pages", more "All 2 Pages". VM, dev builds, against a cups-pdf queue and an `ippeveprinter` added by address: ⌘P in TextEdit raised the panel centered over the document, six pages drawn; US Letter then Landscape made the pages anew each time (792 by 612); a range of 2 to 3 dimmed the others and the job came out as two pages; two copies of a three-page PDF from Preview came out as six pages; a picture took the turned paper whole; a note printed from Notes; Open in Preview opened the PDF under the note's name; PDF went to the app's Export as PDF; the IPP printer listed its five papers only and a job sent as A4 arrived as A4; a queue rejecting jobs said so in the panel; ⌘W and a click on the window behind did nothing, ⌘. and Escape closed it; Printers & Scanners Settings… opened Settings there; seen in Light and Dark. VM, from the packages (r571): ⌘P in TextEdit, the printer's menu with its check mark, the PDF printer chosen, three copies of pages 1 to 2 came out as six A4 pages and the printer was kept for next time; Preview's and Notes' panels came up on ⌘P; nothing logged. Not seen: a real printer, a printer found and never added (the VM's CUPS could not make its queue: `lp` failed too), two documents with a panel each, a locked PDF, 2x |
| 63, 2026-11-28 | 21, the Colors and Fonts panels | `kit/ColorPanel.qml` and `kit/Colors.qml` (`Colors.show(color, apply, window)`: one panel for the app, each color chosen told at once; the wheel by a conical and a radial gradient, bars painted by a Canvas, slider rows that stay while the color changes under a held knob; the way, the kind of sliders, the list and the kept colors in `~/.config/ambrosia/colors.conf` for every app), `kit/screencolor.h` (the eyedropper: KWin's `org.kde.kwin.ColorPicker.pick`), `kit/FontPanel.qml` and `kit/Fonts.qml` (`Fonts.show(source, font, apply, window)`; a name the system only answers to is shown as the family standing in for it); TextEdit: Format ▸ Font ▸ Show Fonts ⌘T and Show Colors ⇧⌘C, `EditorWindow.applyFont`, `applyColor`, `tellPanels`; its Settings' Change…; Preview's Settings' background color. Both panels belong to the window that asked (they stay over it) and claim ⌘W before shortcuts are looked at: as a Shortcut the key went to the document's Close in turn | `bun test` (173), `bun run build`. Measured from macOS 27.2.1 in Dark: NSColorPanel in five of its ways and NSFontPanel, raised behind every window by a program of our own (no app of Justin's opened): 266 wide, ways on 44 by 25 fills, the wheel 177 across, bars 21 tall and 46 apart with figures 48 by 22, the well 32 by 28, swatches 17 square 19 apart, the list's rows 20, pencils 40 apart; Fonts 470 by 270, family rows 32 with tiles 26, typeface rows 30, the bar 38. VM, dev builds: ⇧⌘C in TextEdit raised the panel over the document; a click on the wheel colored the selected word; the sliders page showed its red, green and blue with the hex; the lists and the pencils drew as the Mac's; the eyedropper took the wallpaper's purple; a click on an empty swatch kept it (read back from `colors.conf`) and Preview's panel showed it too; in Preview's Settings a pencil chosen was the window's ground at once, Reset put it back; ⌘T opened Fonts on Inter Variable for Helvetica with Regular chosen; JetBrains Mono, Light Italic and 24 typed each changed the selection (the format bar said so); Settings' Change… kept Inter Display 14; ⌘W closed each panel and not the document, with a field focused too. VM, from the packages (r568): ⌘T, a family chosen, then ⌘B pressed with the panel in front made the selection bold and the panel moved to Bold; ⌘W closed the panel alone; ⇧⌘C and a pencil colored the selection. Not seen: the panels in Light, two documents taking the panel in turn, the CMYK and gray sliders used, a search in either panel, a color typed as figures |
| 62, 2026-11-28 | 25, Notes' leftovers | `notes/qml/FindBar.qml` over the note (`NotePane`), `Editor::find`, `count`, `replace`, `replaceAll`; Edit ▸ Find with a Mac's seven items and keys (Note List Search… ⌥⌘F, Find… ⌘F, Find and Replace… ⇧⌘F, Find Next ⌘G, Find Previous ⇧⌘G, Use Selection for Find ⌘E, Jump to Selection ⌘J; the names and keys read from macOS 27's menu); a row of the list dragged onto a folder of the sidebar (`NotesWindow.dragged`, `Sidebar.folderAt`; onto Recently Deleted deletes, out of it recovers); `Store` watches its directories and says `changed`, `NotesWindow.sync` compares each file's time with what it listed (also when the window comes forward) and reads only what differs, the note being typed in staying as it is here; a monostyled paragraph with marks is a `<code>…</code>` line (Markdown reads marks inside it; between fences it would not), one test more | `bun test` (173), `bun run build`. VM, dev build: ⌘F and a word chose it in the note and said "1 found"; ⇧⌘F, a replacement and Return changed it in the file; a letter found six times, ⌘G stepped, All replaced all six and one ⌘Z put them back; Escape closed the bar from the field and from the note; ⇧⌘M on a bold italic line wrote `<code>x***marked***</code>` and it read back monostyled, bold and italic after a restart; a file written into another folder from outside raised that folder's count at once, the open note's file replaced from outside showed its new text, its file removed took the row away and opened the next; a note dragged onto Work moved there (its file too), the folder ringed and the note's name beside the pointer on the way, a drag let go elsewhere moved nothing; the folder's right-click menu renamed it, a fixed folder's has New Folder alone. VM, from the packages (r565): ⌘F through the packaged keyboard layer found a word ("1 found"); a note made from outside was counted in its folder at once; a note dragged onto a folder moved there. Not seen: a drag onto Recently Deleted, a file changed in place, the bar in Light, a Mac's own Find bar |
| 61, 2026-11-28 | 25, Notes | `notes/` (ambrosia-notes, `org.ambrosia.notes`, package of its own, pinned to a new user's Dock): `qml/notes.mjs` (a note as paragraphs of one kind each; the file, Markdown with a line a paragraph under its dates, read back exactly as written; a note's name and the line under it; the list's sections; folders; searching; 22 tests in `notes.test.ts`), `src/editor.cpp` (keeps the TextEdit's document a note: each paragraph's kind, level, check and quote in its format, every character dressed as its kind after any change, the marks beside the text told to QML, which draws them; paragraphs to and from the clipboard; a PDF), `src/store.cpp` (folders as directories, a note a file, written whole or not at all), `NotesWindow`, `Toolbar`, `Sidebar`, `NoteList`, `NotePane`, `FormatMenu`, `SettingsWindow`, `Look.qml` (the Mac's measures); the kit's Settings window has no strip of tabs when it has one page; icon `notes` in `design/icons.ts`; `packaging/keyd/command-shift` passes ⇧⌘H and ⇧⌘M on to the app (they fell to ⌘H and ⌘M and reached nothing) | bun: 172 tests. macOS 27.2.1 Notes in Dark, behind other windows, by frames and runs of color only (no note was read): columns 228, 280 and the rest under a bar of 52, round buttons 36, sidebar rows 32, list headings 40 and rows 56, the Format menu 178 wide. VM, dev build over a store of sample notes: the window's rows, name, count and marks land where the Mac's do (row text 14 and 30 down, list fill 10 in); typing is written half a second later; ⌘N then a title, Return and body; "- " starts a dashed list and Return in an empty item ends it; ⇧⌘L makes a checklist and a click ticks a ring; Numbered List from the Format menu; searching finds one note of ten; ⇧⌘N makes a folder and names it in place; Delete in the list moves a note to Recently Deleted with its date and folder, Recover puts it back; Pin Note; deleting a folder with a note in it asks first; ⌘, opens Settings; ⌘B types bold; every Format chord (⇧⌘T H J B M 7 8 9 L U and ⌘') changes the line, read back from the file; ⌘Q. Light by an off-screen grab. VM from the packages (r561, then r562 with the fix): Notes starts on no notes at all and says so; ⌘N, a title and a dashed list; ⌘] and ⌘[ move an item a level in and out; ⇧⌘H through the packaged keyboard layer; two lines pasted from outside come in as two paragraphs of text; a whole note copied into a new one keeps every paragraph's kind; B and I from the Format menu; Export as PDF writes the note (read back with pdftotext); Move to from the list's menu moved nothing at first (inside the submenu's items `menu` was the item's own property, not the list's menu): fixed, and seen moving a note to a folder and back with its own folder grayed; Preview's Settings still has its tabs. tenet: r562 installed, locked, nothing run there. Not seen: a store of thousands of notes, a note changed on disk by another program, the Sidebar's Rename and Delete from its menu (by key and in place they were), 2x |
| 60, 2026-11-28 | 25, Disk Utility | `disk-utility/` (ambrosia-disk-utility, `org.ambrosia.diskutility`, package of its own; the default for ISO and raw disk images in `session/xdg/mimeapps.list`): `src/disks.cpp` (UDisks2 over the system bus read into plain maps; Mount, Unmount, Lock, Unlock, Check, Repair, Format, CreatePartitionAndFormat, LoopSetup, Loop.Delete, PowerOff and Eject, each UDisks2's own method with polkit asking when its rules say so), `qml/disks.mjs` (the disks and their volumes, the sidebar both ways, a page's words, bar and table, what each button may do, the Info rows, a name each file system can carry; 23 tests in `disks.test.ts`), `DiskUtilityWindow`, `Toolbar`, `Sidebar`, `DiskPage`, `DiskIcon`, `Sheets` (Erase, the First Aid alert, the password, the sheet that stays while a job runs), `InfoWindow`, `Look.qml` (the measures); its icon in `design/icons.ts`. | `bun test` (150), `bun run build`. Measured from macOS 27's Disk Utility in Dark, in the background: a volume's page and a disk's, Show Only Volumes and Show All Devices, the Erase sheet, the First Aid alert and the Info window (the Erase and First Aid sheets were opened on an external volume and cancelled by name). VM, dev build: the system's volume with everything but Info gray; a blank 300 MB image opened (the shell's password prompt for the loop device), shown as an uninitialized disk; Erase with GUID and ext4 made "Untitled", mounted and chosen, the steps under Show Details; First Aid asked, unmounted, verified and mounted again; Get Info's window; Unmount and Mount; every device listed with the disk's page (EFI and the system's volume along the bar); the eject mark detached the image; an encrypted image listed locked, a wrong password told, the right one mounted it under its own name as "ext4 (Encrypted)", Unmount locked it again; a loop disk with a device-mapper target on it had Erase, Mount, First Aid and its eject mark gray; Light by an off-screen grab. VM, from the packages (r558, which bring dosfstools and exfatprogs): the image opened as Files opens one (the default app), its volume mounted and chosen, the menus in the menu bar and the icon in the Dock; Erase as MS-DOS (FAT) made `PHOTOS2026X` of "Photos2026x", First Aid passed on it, Erase as ExFAT, ⌘E detached the image, ⌘Q quit. Not seen: a real USB disk or card (power off, a busy volume's refusal), a failing check and Repair, Master Boot Record, an optical disc, LVM, NVMe's S.M.A.R.T., erasing a system device's other partition (polkit's administrator prompt), the legend past three parts, a disk under LVM, RAID, ZFS or a Btrfs set (their protection is tested in `disks.test.ts` only), 2x |
| 59, 2026-11-28 | 25 and 10, Preview's Settings; a key that opened the wrong thing | `preview-app/qml/SettingsWindow.qml` (the kit's window at 500: General, Images, PDF, rows placed by the Mac's measures), `qml/Prefs.qml` (`~/.config/ambrosia/preview.conf`: ground, separate, printout, lastPage and where each PDF was left), read by `PreviewWindow` (the ground), `Main` (`View.groups(…, separately)`), `PdfView` (⌘0 through `View.printScale`; the page it was left at); `kit/PrefRadio.qml`, `kit/PreferencesWindow.qml` (`wide`, two more glyphs); **`kit/firstshortcut.h`**, called first thing in all seven apps: Qt's platform menu items keep -1 for "no shortcut", which is also the number of an app's first shortcut, so the menu item that took it was never struck off when its window closed and another item built in its place answered the key | Measured from macOS 27's Preview Settings in Dark, in the background (three tabs). VM, dev build: the window on ⌘, with each tab as the Mac's; a PDF left on page 3 reopened there; ⌘0 gave a page 612 wide with "1 point equals 1 screen pixel" and a wider one as printed; two pictures opened in two windows with "each file in its own window"; a color picked for the background showed in every window at once, Reset put it back. The fault: in a PDF window opened after the first was closed, ⌘, opened About on every other press; with the fix, Settings three times of three. VM, from the packages (r554): Preview's Settings on ⌘,; a PDF closed and opened again, then ⌘, twice from it: Settings both times; the same in TextEdit with a second document: Settings both times, never About; Font Book starts. Not seen: the same sequence in Files (same cause, same fix), a real screen's density, the color panel in Light, 2x |
| 58, 2026-11-28 | 25, Font Book | `fontbook/`: `src/library.cpp` (the `Library`: fontconfig's list through a configuration of its own, families with their styles, what each can write and its languages; FreeType for a file's names, glyph count and embedding; install into `~/.local/share/fonts`, remove to the Trash, a watcher on the folder; `Repertoire`, a model of every character a face draws), `qml/fontbook.mjs` (the sidebar's places, what each lists, search, the letters and line that stand for a typeface by script, the info pane's rows, collections; 31 tests), the window (`FontBookWindow`, `Sidebar`, `Toolbar` with `Segments` and `SizeSlider`, `GridPane`, `SamplesPane`, `ListPane`, `TypefacePage`, `InfoPane`), `FontFileWindow` (a font file's preview with Install), menus and About from the kit; `design/icons.ts` (Font Book's icon, a font file's page); `packaging/PKGBUILD` (ambrosia-fontbook); `session/xdg/mimeapps.list` (font files open in it); `kit/PrefPopup.qml` (`below`: a long menu drops under its button) | Measured from macOS 27's Font Book in Dark, in the background (the three views, a page, the info pane with its four parts open, a font file's preview). VM, dev build: the grid, samples and list as the Mac's; a card chosen and opened to its page; the styles' menu; the page's samples with the info pane; a typeface opened to its styles in the list; a font file (Amiri Bold) opened to its preview, installed (the file in `~/.local/share/fonts`, its page shown in its own face, its names read), found under My Fonts, removed after the alert (the file in the Trash); a collection made by ⌘N, named, filled from a card's menu, listed and kept; search; Light; a narrow window with the sidebar hidden. From the packages (r551) in the VM: it is the default for font files, a font opened through KDE's opener came up in its preview, installed and showed its page, was removed to the Trash; the About panel; its icon in the Dock. Outside a desktop session `xdg-open` knows a `.ttf` only as what `file` calls it and hands it to the browser: `font/sfnt` is now among Font Book's kinds. Not seen: a font with several files removed, a `.ttc`, a Type 1 font, a second language in the sidebar, a drop of files on the window, a double click on a font in Files, 2x |
| 57, 2026-11-28 | 25 and 10, TextEdit's Settings; a window brought forward from the menu | `textedit/qml/SettingsWindow.qml` (a Mac's by measure: 439 wide, the box with its two tabs astride its top edge, bold headings, Restore All Defaults; only what our TextEdit does, so the box ends sooner) over `textedit/qml/Prefs.qml` (a singleton over `~/.config/ambrosia/textedit.conf`, QML's own `Settings`): a new document's format, its window's width in characters and height in lines (`Prefs.windowSize`: the Mac's measured sizes at 96 by 30, in proportion otherwise), the plain and rich fonts (Change… opens the platform's font panel), the ruler, RTF shown as its code, ".txt" added to a plain document's name, the encoding plain text is read and written in (`App.read`/`App.write`: UTF-8, UTF-16 with its mark, Latin 1, or the file's own). TextEdit > Settings… and ⌘,. `session/kwin-scripts/ambrosia_forward`: a window KWin marks as wanting attention is activated when the active window is its own app's | Mac: TextEdit's Settings captured in Dark, both tabs (439 by 676; box 22 in from 65; tabs 24 tall; rows read off the pictures to a point). Test VM, dev build copied in, script loaded by hand: the window as the Mac's; Plain text and a width of 60 gave a new plain window 434 wide; RTF as code showed Notes.rtf's code; saved as UTF-16 the file began ff fe; Change… opened the font panel and "Hack 10" was taken; the ruler gone from a new rich document; Restore All Defaults put all back; ⌘, brought the window forward from behind a document, and so did Settings… from the menu once the script was loaded (not before). From the packages (r548, the VM restarted): both scripts loaded at login, and Settings… from the menu brought the window over a document. The ⌘Tab switcher says Terminal for Konsole (a leftover of round 54, seen now) |
| 56, 2026-11-28 | 26 and 10, Files' Settings; a lit window under the shell's menus | `kit/PreferencesWindow.qml` (a Mac's Settings window: a strip of tabs, each a glyph over its name, the page under it, as tall as the page asks), `kit/Preferences.qml` (shows the app's one, `Preferences.show("Files", "SettingsWindow")`), `kit/PrefCheck.qml` and `kit/PrefPopup.qml` (its menu is the platform's, drawn by our widget style, with the current row over the button). `files/src/prefs.cpp` (`Prefs`, over `~/.config/ambrosia/files.conf`; the 30 days are KDE's own `ktrashrc`), `files/qml/SettingsWindow.qml` (General, Sidebar, Advanced). Read by: `Places::sections` (which items; Movies, Music, Pictures are new), `foldermodel.cpp` (folders on top when by name), `FileOps::emptyTrash` and `sweepTrash` (run by `App` a minute after start, every six hours, and when turned on), `FinderWindow` (⌘N, the extension warning on rename through `PanelAlert`'s new second action, the search's first scope). `session/kwin-scripts/ambrosia_anchor`: a window nobody else can resize keeps its top left corner when it resizes itself (KWin 6.8 grows it around its middle), moved up only to stay above the Dock. `shell/MenuBar.qml` holds a `QsMenuOpener` on the app's own-name menu while anything is open over the screen; each app's `MenuBar.qml` sets `shellOpen` from it | Mac: Finder Settings measured in Dark (377 wide; bar 32, strip to 88, tabs 48 tall with corners of 8; checkboxes 16 at 28, 26 apart; the Sidebar tab's 14 at 41, 28 apart, titles 32.5 under and 22.5 over; pop-ups 24 tall). Test VM, dev build of Files and the shell's `MenuBar.qml` copied in: ⌘, opened the window; each tab, the window keeping its corner with the script loaded (without it the top moved up 230); a new window's folder set to Documents and ⌘N opening it; Movies added and Recents taken out, an open window's sidebar following; folders on top in a mixed folder; `hi.txt` renamed to `tt.md` asked, Return kept `.txt` under the new name, "Use .md" changed it; a search starting in the folder; the Trash emptied by ⇧⌘⌫ without asking once the warning was off (first press); an item whose record said 40 days ago swept, two fresh ones kept. Lights: lit under the app menu and a status item's menu, gray again with Calculator in front, after each of five ways of opening and closing. From the packages (r545, the VM restarted): the script loaded at login, ⌘, opened the window, the corner held across the three tabs, the pop-up's current row came up over the button. Not seen: Light, 2x, a disk plugged in with "External disks" off, the other five apps' lit windows (same lines, built by the packages) |
| 55, 2026-11-27 | 10, our apps' app menu and About | `kit/AboutWindow.qml` and `kit/About.qml` (a singleton that shows the one panel), one source compiled into each of the six apps (`../kit` in each `CMakeLists.txt`, by `QT_RESOURCE_ALIAS`); each app's `MenuBar.qml` starts with a menu titled with the app's name holding About. `shell/AppMenu.qml`: a top-level menu whose title is the app's name is `lifted.own`; `MenuBar.appNameMenu` shows its rows first, and it is no title of the bar's. `shell/Apps.qml`: a window with no menus takes those of another window of its app. Files: `FileOps.emptyTrash` (asks, `KIO::emptyTrash`, the sound) and `trashEmpty` (KIO's `trashrc`, watched) | Mac: the panel measured from macOS 27 TextEdit's (284 by 204, icon box 66 at 39, baselines 126.5, 147, 168, 181). Test VM, dev builds of the six apps and the shell's files copied in: TextEdit's, Files', System Settings' and Activity Monitor's app menus (no second title of the app's name), About TextEdit and About Activity Monitor (measured against the Mac's: 284 wide, baselines within a point), the bar keeping TextEdit's menus with the panel in front; Empty Trash… asked, emptied the Trash, and was grey after; ⇧⌘⌫ through keyd opened the same confirmation (twice before that it did nothing, with keyd sending the right keys: not explained, focus suspected). Calculator's panel came out light under a dark frame from the first packages (it alone never tells the theme the appearance): the panel reads the system's appearance itself now, seen dark, and light after a live switch. From the packages (r542), after a fresh login in the VM: Calculator's menu and its panel in Dark, Preview's menu. Installed on tenet. Not seen: the panel at 2x |
| 54, 2026-11-27 | 25, Archive Utility and the stand-ins' names | `files/src/expand.cpp` (`ExpandJob`, a KJob over libarchive on a thread: the archive's kinds named one by one, entries put under a hidden work folder beside the archive with paths made safe (no `..`, no absolute, nothing through a link), `__MACOSX` dropped, then the one item or the folder given a free name under a lock; bytes read reported, stopped by a flag); `FileOps.expand`, `App.Expand` on DBus, `App.expands` (the kind's app is ours), `ambrosia-files --unarchive`, `FinderWindow.open`; `files/org.ambrosia.archive.desktop` (NoDisplay, the archive kinds) and `session/xdg/mimeapps.list`; the archiver icon answers to `org.ambrosia.archive`. `files/src/main.cpp`: `setQuitLockEnabled(false)`, so the resident Files outlives its jobs. `session/startambrosia` makes renamed copies of the stand-ins' own desktop entries at login from `session/mac-names` into `~/.cache/ambrosia/xdg/applications`, first in `XDG_DATA_DIRS` (the shipped copy of Konsole's entry is gone) | Test VM, dev build of Files copied in. By command (`--unarchive`): one item, the same three times (`notes.txt`, `notes 2.txt`, `notes 3.txt`), several (`many`, `many 2`), a tarball's folder, a lone `.gz`, a Mac's zip without `__MACOSX`, 7z, an entry with `../..` and one written through a link both refused, no work folder left, Files still running after. In the window: a double-click put the item beside the archive, selected; a fake zip and an encrypted one each gave an alert; 900 MB showed the progress window (Archive Utility, amount, time left), Stop left nothing, unstopped made `big 2.bin`; Open With lists Archive Utility (default) and Ark; `kioclient exec` expanded one. From the packages (r537), after a fresh login in the VM: the three renamed entries made in `~/.cache/ambrosia/xdg/applications` (actions' names untouched), Search finding Screenshot and System Information, Terminal still Terminal; an encrypted zip refused in our words; `many.zip` into `many`; Open With with the archiver's icon. Installed on tenet. Not seen: rar, cpio, lha, cab, xar; a zip with non-UTF-8 names; a read-only folder; a full disk |
| 53, 2026-11-27 | 10, the app menu | `packaging/quickshell/dbusmenu-source.patch` (pkgrel 6): `DBusMenuItem.loadedChildren`, a menu's rows as the app has sent them, read without opening it (a `QsMenuOpener` tells the app its menu opens, and our own apps count theirs). `shell/AppMenu.qml` finds the app's About, settings and Quit among the rows right under its titles (`lifted`); `MenuBar.appNameMenu` shows them as About (name), Settings… (with the app's own shortcut) and Quit, each choosing the app's row; `MenuView` leaves those rows out of the app's menus (`lifted`, handed over by `Overlay.qml` from its own bar) and draws a terminal's shortcuts by the terminal's keyboard (`Apps.keyLayer`, from `KeyLayer.qml`: Ctrl+Shift as ⌘, a Ctrl without Shift as ⌃). The app's Help is drawn after our Window (`appHelp`); the arrow keys walk Go before Window, as drawn. `tools/gen/targets/kde.ts`: kdeglobals `[Shortcuts] Preferences=Ctrl+,`; `session/xdg/konsolerc` keeps Konsole's on Ctrl+Shift+, | Mac, the stand-in shell (`make shell-shots`, sample menus with Quit, Configure Kate… and About Kate added): the app menu and File without Quit, light and dark. Test VM, new Quickshell and the shell's files copied in: Konsole's app menu (About Terminal, Settings… ⌘,, Quit), Shell's chords ⌘N ⌘T ⌘W, Settings and Help without the lifted rows, the bar's order; Settings… and ⌘, (through keyd) opened Konsole's settings; Kate: the same rows, ⌘, opened its settings, About Kate its About, Quit Kate ended it; Files: ⌘N and its menus unchanged. From the packages (r537, Quickshell pkgrel 6), after a fresh login in the VM: Terminal's app menu and the bar's order. Installed on tenet. Not seen: a GTK or plain Qt app's rows, two screens, a status item's menu while a terminal is in front |
| 52, 2026-11-27 | 25, Terminal | Konsole dressed, not replaced: `session/konsole/ClearDark.profile` and `ClearLight.profile` with their `.colorscheme`s (macOS 27 Terminal's two default profiles, read from its stored settings with `defaults export com.apple.Terminal`: 120 by 30, every color, 95% and 93% backgrounds), `session/xdg/konsolerc` (the profile follows the system's appearance; a new window takes the profile's size; tabs when there are two, sharing the width), `session/konsole/konsoleui.rc` and `sessionui.rc` (Konsole 26.08's own, taken out of its library, with the menus as Terminal's and both toolbars hidden; installed where their higher number makes Konsole take them), `session/applications/org.kde.konsole.desktop` (the name Terminal, from `/usr/share/ambrosia/xdg`, which `startambrosia` now puts first among the data folders), a step in `startambrosia` dropping Konsole's remembered toolbars once, and in the frame (`decoration/src/decoration.cpp`) a title without the app's own name after its last dash, for every app that adds it (Konsole, Kate, Firefox) | This Mac's Terminal measured in the background (a script printing the sixteen colors and a line of letters; its cell 7 by 15 points) and its profiles decoded. Test VM, the files copied in: the colors, size and title format; the menus in the menu bar once the two layout files were taken (a comment holding the word "version" before the attribute made KDE's reader pass the file over; a menu named `file` kept KDE's title File until it said `noMerge`, and one named anything else went after View). From the r532 packages there, logged in afresh: Search found Terminal by that name, Return opened it 120 by 30 with no toolbar, the title "mina — bash", the sixteen colors as the profile has them, the menu bar reading Terminal, Shell, Edit, View, Settings, Help; the system switched to Light with the window open, which turned to Clear Light at once, and back. Not seen: a second tab, the blur through the background, a user with Konsole settings of their own from before (the remembered toolbars are dropped at the next login), a remote title, 2x, the title trimmed on Kate or Firefox (the rule was compiled and seen on Konsole only) |
| 51, 2026-11-27 | 25, Activity Monitor | `activity-monitor/`: `src/sampler.cpp` (the `Sampler`: /proc/PID's stat, statm, each thread's status, io and fd, kept between readings to make rates; the kernel's threads folded into kernel_task; names past the kernel's 15 letters from the file run or the first argument; the launcher's apps by the file each runs, through KService, for a name and icon; every TCP connection's counters from the kernel's socket diagnostics over netlink, credited to the process whose open files hold the socket; logind's blocking inhibitors; /proc/stat, meminfo with zram, pressure, diskstats for whole disks, net/dev; one process in full and its open files for the inspector; `kill`, or `pkexec kill` for another user's), `qml/monitor.mjs` (the tabs' columns, a Mac's ways of writing bytes, counts, processor time and bit rates, which processes a view keeps, the search, the order, the processor's shares, memory's parts and pressure, rates and graph tops; `monitor.test.ts`, 7 tests), `qml/MonitorWindow.qml` with `Toolbar`, `Tabs`, `Table` (a screenful of rows that show whichever process stands at each place, so a reading changes words without the view moving), `Panel`, `StatRows`, `Graph` (a Canvas: stacked, filled, mirrored), `Alert`, `MenuBar`, `InspectorWindow.qml` and `Main.qml` (one window, an inspector per process, one process over the bus). ambrosia-activity-monitor in the packages and in ambrosia-desktop; `org.ambrosia.activitymonitor` and the other system monitors' names on a new icon (a dark screen with a trace) | This Mac's Activity Monitor measured in the background, its tabs, a row's selection, the inspector and the quit alert reached by accessibility scripting without bringing it forward (`screencapture -l`, `tools/px.py`), then quit as it was found. `bun test` (95), `bun run build`. Off-screen grabs on tenet in Dark and Light. Test VM, a build moved in: each tab's columns and panel with live numbers; a row chosen and still chosen across tabs and sorts; Process Name sorted both ways; "kwin" in the search (two rows), Escape; the views' pop-down and All Processes (root's rows, kernel_task with 85 threads); arrows moving the choice, Return and ⌘I opening the inspector (Memory, Statistics, Open Files and Ports with the window taller); a 30 MB download over loopback credited as it ran (python3 7.7 MB sent, curl 7.7 MB received, the packets beside); a `sleep` of the user's quit from the alert (gone); root's `sleep` quit (the alert naming root, the shell's password prompt, the account's password, gone); the View menu in the menu bar with its shortcuts; a heading's rule dragged wider; the window at its narrowest (the search a round button, the title gone, the wheel scrolling); the disk graph switched from IO to Data and the colored numbers with it; a second launch (still one process); ⌥⌘Q and Force Quit on another `sleep` (systemd logged it killed by signal 9); the inspector's arrow (Files opened on /usr/bin with the program chosen). Found and fixed there: a column for energy stayed empty (what the Sampler hands QML is its list seen through a window, and a value written to it didn't stay: the window now copies it into an array of its own); Inter's letters ran the inspector's names into their values (the values now begin past the longest name); a cell of the tab before asked for a column that was gone. From the r529 packages there, logged in afresh: Search found Activity Monitor by name under its new icon, Return opened it, the Dock showed its tile lit and the menu bar its menus. Not seen: a 2x screen, a trackpad, a laptop (no battery there), a machine short of memory (the pressure's yellow and red), zram or zswap, UDP-heavy traffic, more than a few hundred processes, the table moved sideways in a narrow window (the wheel there only goes up and down), the front window's look against a Mac's (measured behind others) |
| 50, 2026-11-27 | 25, TextEdit | `textedit/`: `qml/rtf.mjs` (RTF read into a plain model of paragraphs and runs and written from one, in Cocoa's dialect: its font and color tables with the expanded one beside, `\'hh` bytes by each font's code page, `\u`, lists from the list table and written back with their markers as text for readers without lists, `\vieww`; `rtf.test.ts`, 11 tests under bun on RTF made by this Mac's `textutil`, kept in `textedit/samples`), `src/editor.cpp` (the model into a QTextDocument and back; the format at the cursor for the bar and ruler; changes to the selection's characters and paragraphs; a format chosen with nothing selected applied to what is typed next as one undo step; lists; find and replace; a PDF), `src/app.cpp` (files read and written whole, the font families without fontconfig's per-weight doubles, the Open and Save panels, one process over the bus), `qml/EditorWindow.qml` with `FormatBar`, `Ruler`, `FindBar`, `Alert`, `MenuBar`, the bar's controls (`Segments`, `PopUp`, `SizeField`, `ColorWell`) and `Main.qml` (a window per document; a new one nothing was typed in gives way to the first opened). `QT_FONT_DPI=72` in `main.cpp` makes a point a pixel. ambrosia-textedit in the packages in Kate's place, the default for text and RTF (`session/xdg/mimeapps.list`), in the Dock's default with a migration, `org.ambrosia.textedit` on the text editor's icon. Also: Files' scroll thumbs no longer show under the pointer when there is nothing to scroll | This Mac's TextEdit measured in the background (a plain and a rich document; `screencapture -l`, `tools/px.py`): bars, every control's place in the format bar, the ruler's marks and markers. `bun test` (88). Test VM, a build moved in: Cocoa's sample opened (bold, italic, underline, strike, red, a highlight, super and subscript, centred, right, justified with indents, a nested bulleted and a numbered list); typing at the end in the font the text ended in; ⌘B on and off between words; a word double-clicked and made italic, red, highlighted from the bar, which read Times, Italic, 24, centred back; the size and font menus; a numbered list and 1.5 spacing from the pop-ups; ⌘S, and the saved file read by this Mac's `textutil` with every style, color, list and indent as set; Find (19 found, Return through them), Replace and All, ⌘Z taking All back at once; ⌘N, typing, ⌘W, the sheet, Save… with Files' Save panel naming it, the file written and the window gone; a .txt in the fixed-width font, ⇧⌘T to rich and back with the sheet; Export as PDF from the File menu (a Letter page, an inch of margin once Qt's own 2 cm were taken off, read with Quick Look here); the indent markers dragged, a tab stop added by a click and dragged off; Return, Tab and ⇧Tab in a list and Return ending it; the right-click menu; the light appearance; in Dark a yellow highlight from a file shown deep under white text, a green one set from the well, the file saved with the true colors, and the system switched to Light and back with the document open (pale highlights under black text, then deep again); a file that isn't there (the sheet, then gone); Shift-JIS bytes decoded (two characters, boxes: no Japanese font there); a 1.6 MB, 20,000-line text opened in about a second and typed at its end; ⌘Q with a changed document (the sheet, ⌘D, gone, the file as it was). Found and fixed there: text typed after the last paragraph took the first font, not the last; a highlight at a paragraph's start painted the whole paragraph after reopening (Qt Quick paints a paragraph's own character background across it); a pale highlight couldn't be read under Dark's white text, which brought the color mapping. From the r526 packages there, logged in afresh: the Dock's Kate pin now TextEdit's (the migration) and opening it, a text file double-clicked in Files opening in it with its tile lit, Search finding TextEdit by name. Not seen: a 2x screen (the half points), a trackpad, a Mac opening a file with lists made here in TextEdit itself (`textutil` read one), East Asian text drawn (no font there), drag and drop of text, a very long rich document, the Open panel's filter, the inch ruler against a Mac's (measured in centimetres) |
| 49, 2026-11-27 | 25, Preview | `preview-app/`: `src/document.cpp` (a PDF through Qt's PDF library: page sizes, outline, a search that goes through the pages a few milliseconds at a time, text between two points with each moved onto the nearest line), `src/pages.cpp` (pages drawn off the main thread as `image://page/…`), `qml/view.mjs` (zoom steps, fitting, the pages' layout, the window a document opens in; `view.test.ts`, 10 tests under bun), `qml/PreviewWindow.qml` with `Toolbar`, `Sidebar`, `PdfView`, `ImageView`, `MenuBar`, and `Main.qml` (a window per document, one process); ambrosia-preview in the packages, in Gwenview's and Okular's place, the default for pictures and PDFs (`session/xdg/mimeapps.list`), in the Dock's default with a migration. Found on the way: a key that is both a window's `Shortcut` and a menu item's was acted on only every second press (Settings, Calculator); every such `Shortcut` now acts when handed over as ambiguous too | This Mac's Preview measured in the background (`screencapture -l`, `tools/px.py`, the new `tools/crop.py`). Test VM, a build moved in: a 3-page PDF (window 913 wide as the Mac's, sidebar, page at 612, dark colors as measured), a 65-page and a 477-page manual (contents, a click on an entry, "color" found 1,761 times in about two seconds, Return through them), zoom in, a page turned, the sidebar's menu, a drag from the margin selecting a line and ⌘C read back by `wl-paste`, a locked PDF (wrong then right password), three pictures together (arrows between them, 100% for one that fits, zoom, turn, ⌘C as an image), a file that isn't a picture, a second launch handing over, ⌘O through Files' panel, the toolbar's double click zooming the window and back. The Calculator's ⌘C four times in a row after the fix (every second failed before). From the r521 packages, logged in afresh: the Dock's Gwenview pin had become Preview's (the picture icon), a PDF double-clicked in Files opened in `/usr/bin/ambrosia-preview` with the menu bar saying Preview and the tile lit, the packaged Calculator copied three times running, Search found Preview by its name, Return on it with nothing to open brought Files' Open panel up in Pictures, and Escape there left no Preview running; Dark chosen in Settings turned an open Preview window dark at once, to the colors measured. Not seen: a pinch (no trackpad; a wheel with ⌘ held was tried and taken out: a Mac's Preview has none), 2x scale, HEIF or a camera's turned JPEG, a picture past 8192 pixels, resizing by the edges, the Zoom light, a picture opened from Firefox or another app |
| 48, 2026-11-27 | 25, Calculator | `calculator/`: `qml/calc.mjs` (the arithmetic as a module: what has been typed as a row of numbers and operators, `press`, `evaluate` with × and ÷ first and a percentage's two meanings, `format` to fifteen figures with thousands apart, copy and paste), `calc.test.ts` (13 tests under bun), `qml/CalculatorWindow.qml` (frameless, its own corners and lights, the display fitting its figures, twenty keys from one list), `Key.qml` (the three faces, the delete and sign glyphs drawn), `MenuBar.qml`, `src/` (the shadow as Settings makes it, the clipboard, `--grab` and `--keys`). A package, ambrosia-calculator, which ambrosia-desktop asks for in KCalc's place | Sizes from this Mac's Calculator (macOS 27.2.1), opened in the background and its window captured: 230 by 408, the corner 15, keys 47 across and 54 apart from 10.5 and 133.5, the lights' first center at 26 and 27, the figure "0" 22 high ending 12 from the right edge, the faces' grays (it was behind another window, so its orange was not seen: ours is the theme's). `bun test`. Test VM, a build moved in: opened by its command, 12 × 3 Return on the keyboard (36 under a small 12×3), 5 + 8 = by clicks on the keys, ⌘C, AC, ⌘V (13 again), Delete, the File menu in the menu bar; with Konsole in front the keys and lights gray. From the r518 packages there, logged in afresh: Search finding Calculator first for "calcul" (KCalc, still installed there, under it), Return opening it, 200 + 10% Return giving 220 under 200+10%, ⌘Q closing it; and round 47 from the package: a file dragged over Photos, held, and dropped on the opened folder's empty space (the file in Photos, the window back in its folder). On tenet r518 is in, ambrosia-calculator with it; KCalc is still installed there (`pacman -Rns kcalc` removes it). Not seen: a 2x scale, its Dock tile, on tenet's screen |
| 47, 2026-11-27 | 26, spring-loaded folders | `FinderWindow.qml`: `springOver` (what takes drops says which folder the drag rests on), a half-second wait, two blinks (`springDim`), `springOpen` (the folder in this window; in columns the next column, by `browse`), `springEnd` (the history, place and first column as the drag found them) at a drop, a drag given up, or 250 ms after the drag left everything that takes drops; a `DropArea` under the whole window so the toolbar counts as inside. `ListPane`, `IconPane`, `ColumnPane`, `SidebarList`, `PathBar` report to it; `Finder.springDelay`, `springBlink`. `tools/chord.py` (keys pressed together on a keyboard keyd takes) | Test VM, a build moved in, drags by a virtual pointer held down: list view, a file over Photos (opened), over Inner in it (opened), dropped: the file in `Photos/Inner`, the window back in Try with Back and Forward dimmed; a file over the sidebar's Documents (opened) and dropped on its empty space (the file in Documents); a file sprung into Photos and carried to the menu bar (back in Try while still held, nothing moved); columns: Photos as a second column, Inner as a third, the pointer over the toolbar for two seconds (still open), out of the window (one column again: the journal's order was left, 250 ms, end). Found on the way: in columns a sprung folder restarted the columns, and the toolbar counted as outside. Not seen: the icon view, the path bar, a drag from another app, the blink itself |
| 45, 2026-11-27 | 10, ⇧⌘Q | `session/org.ambrosia.logout.desktop` (Super+Ctrl+Alt+Shift+Q runs `ambrosia log-out`), keyd's ⇧⌘Q sending it (it had been the app's Ctrl+Shift+Q, which quits Firefox), the shell's IPC `logOut` and `Session.askLogOut` (the Ambrosia menu's question, now in one place), the row's ⇧⌘Q | Test VM from the r513 packages, logged in afresh: `ambrosia log-out` bringing up the question; Super+Ctrl+Alt+Shift+Q pressed directly, and ⇧⌘Q on a keyboard-only virtual device through keyd, each bringing it up; Escape putting it away. The same packages gave rounds 42 to 44 and 46 their look from a package: the Ambrosia menu with its chords, Files' shortcut menu with Open With. On tenet r513 is in; the chord is held from the next login. Not done: logging out by it |
| 46, 2026-11-25 | 26, Quick Look's full screen | `files/qml/QuickLook.qml`: in full screen the panel is black with no rim, a picture takes the whole screen, text keeps its page in the middle, anything else its small layout in the middle in light letters; the bar's things sit on a dark strip that fades away, with the pointer, two seconds after the pointer last moved | Test VM, a build moved in: a picture (the whole screen, the strip and its circles over it), then a text file: black either side of an 806-wide page, the bar there just after a move, gone 3.5 s later, back on the next move, Escape back to the panel. Found on the way: fading the bar redrew the window, Qt sent a hover again at the same place and that woke it (only a pointer that has moved wakes it now). Not seen: a folder or an app in full screen, dark, two screens |
| 44, 2026-11-25 | 26, Files' tags | A sidebar tag's menu: Rename (a field over the name, `SidebarList.qml`) and Delete Tag… (asked on the alert card, `PanelAlert.question`); `Tags.rename`, `Tags.removeTag` (the list, and each item the index has under the tag). The shortcut menu is modal and its rows, the pop-up menus' and the tag editor's are `MouseArea`s | Test VM, a build moved in, two files tagged Red by hand: Rename to Rose (both files' `user.xdg.tags` read Rose, the sidebar and `tags.json` too, the window still in its folder); Delete Tag…, Escape (still there), again and Delete Tag (gone from the list and from both files). Found on the way: a click on a menu row also reached the sidebar row under it (the window went to the Orange tag): hence the mouse areas, seen fixed. Not seen: a tag shown in the window as it is renamed or deleted, a name already taken, dark |
| 43, 2026-11-25 | 26, Files' shortcut menu | `files/qml/ContextMenu.qml`: rows with a `submenu` (another menu beside the row, opened by the pointer after a moment or by →), an `icon` and a check mark; placed by its rows' heights. `App.appsFor` and `App.openWith` (KDE's apps for a kind; no app named opens KDE's chooser), `FileOps.compress` (KZip on a thread, a hidden name until whole) and `FileOps.makeAlias` (a link, recorded for Undo), `FinderWindow.sortBy`; a link's Kind is Alias. The File menu's Make Alias and Compress, the View menu's Sort By | Test VM, a build moved in: a picture's Open With showing Gwenview (default), Firefox and Other…, Gwenview chosen and running with the file; by the keyboard alone a text file's Open With (↓ ↓ → ↓ Return: KWrite running with it; ← back and ↓ on to the next row, the submenu gone); Other… bringing up KDE's Choose Application; Make Alias (`picture.png alias`, a link, Kind Alias); Compress on a folder (`Photos.zip` holding its picture and its hidden file); Sort By on empty space (Size: the largest first, the header following) and in the menu bar's View menu through the shell. Found on the way: a menu opened after a taller one was placed by the taller one's height (fixed). Not seen: a zip of something large, several items at once, Undo of an alias, dark, on tenet |
| 42, 2026-11-25 | 10, our menus' shortcuts | `shell/MenuBar.qml`: the Ambrosia menu's, the app menu's and the Window menu's rows carry the chord that does them on the Mac-first keyboard (`shortcut`, which `MenuView` already drew for apps' rows) | `make shell-shots` for the three menus' sheets, light and dark, looked at: the chords right-aligned in the secondary color, the menus wider by them. Not on KWin: nothing changed but the rows' text |
| 41, 2026-11-25 | 5, glass sidebars | Files' and Settings' floating sidebars as panes of regular glass. `GlassPane` learns `available` (whether the compositor offers the protocol; asked on a queue of its own and waited for, so a window knows before its first frame). The effect offers the protocol only while it is loaded (`GlassProtocol::announce`: the global is removed as the effect goes and made again as it comes), where it used to stay up for good. In each app: `Backing.qml` (the window's color as a shape with a hole a pixel inside the sidebar's outline; closed while Files' columns have scrolled in under the sidebar), the frame see-through only while `available`, and `Sidebar.qml`'s panel: the shadow cut away under the panel, a `GlassPane`, the sidebar's color at 82% in light and 80% in dark over it (`sidebarGlass` in `Finder.qml` and `Look.qml`), fading to solid when the window isn't in front. ambrosia-files and ambrosia-settings depend on ambrosia-glass | `bun test`, `bun run build`, a shell sheet on the stand-in. Test VM, the three binaries and the effect moved in and KWin started again. Files over one hard edge: 28.4 through the sidebar, the black side and the white side each the color the tint computes to. With Konsole in front: solid `#191915`; clicked again: glass. The effect unloaded: solid at once; loaded again: glass (before the effect's fix it stayed see-through with nothing blurred behind). Columns six folders deep: the hole closed, the columns blurred under the sidebar's color. Resized by a KWin script: the hole where the sidebar went. Over the day wallpaper, both apps side by side in dark and in light (the one in front tinted by the wallpaper from yellow at the top to lilac at the bottom, the other solid). No crash of KWin or either app. From the r503 packages there, after a restart: 28.8 through Files' sidebar in light, each side the color the tint computes to, no crash. On tenet the packages are in: its running KWin has no such effect, so there the sidebars stay solid until the next login. Not seen: a 2x scale, an Open or Save panel, Settings under a sheet, on tenet |
| 40, 2026-11-25 | 5, glass in KWin's own pictures | KWin's own windows can't speak the protocol: `BlurBehind` (`decoration/qml`) takes a `material` and writes the item's outline and material as a property of its window (`ambrosia_glass_pane`), which the effect reads as a pane (the smooth corner, the rim); ⌘Tab's strip names thick, the tiling preview clear. The effect answers QML inside KWin for a window's panes (`Panes.panesOf(window)`, the singleton of `org.ambrosia.glass.kwin`, registered when the effect first loads). Mission Control's `FixtureGlass.qml` asks it for the bar's, the Dock's and a banner's panes and puts the wallpaper's picture behind each, blurred by `MultiEffect` to the material (a measured table: `blurMax` is no plain multiple of the Gaussian it gives), saturated, cut to the pane's corner, not fading at the screen's edge; it is loaded by name, so where the glass effect was never loaded Mission Control is as before | Test VM, the files moved in and KWin started again. Mission Control over one hard edge: the Dock 27.2 (28), the bar 19.8 (20), and the same the moment it is left (28.1). `MultiEffect` measured there, twelve strips in one picture: 64 gives 20.7, 96 gives 27.4, 128 gives 32.5 and more gives no more. ⌘Tab held over a window's edge by a virtual keyboard: the strip's glass a slow ramp across the edge, as thick's would be (too narrow a strip for a number). A window dragged to the screen's edge and held: the preview shown. No crash. From the r500 packages there, after a restart: the effect loaded and KWin's blur not, the desktop's Dock 27.3 and bar 19.7, Mission Control's 28.7 and 19.7, ⌘Tab's strip up as dark glass over a window, nothing in KWin's journal and no crash. On tenet the packages are in and the shell runs; its KWin takes them at the next login. Not seen: a banner in Mission Control; the preview over anything but white; on tenet |
| 39, 2026-11-25 | 5, the rim | In the effect's last pass (`glass/effect/shaders/onscreen.frag`): inside a pane's rim (`glass.refraction.edge`, 14 px) the blurred picture is read further out along the outline's normal (straight off a side, along a corner's radius), by `strength` times the rim's width at the edge and less inward by the square; red and blue by `dispersion` less and more. What lies past the pane's own edge is its edge drawn out: the effect keeps only the pane's own background, so nothing outside it can go stale. Only panes: another app's blur region is left a blur | Test VM, the effect's file moved in and KWin started again: the same two screens photographed before and after. The control center over a line 7 px inside its left edge: the four pixels at the edge hold the edge's value, the picture 4 px in went from 128 to 116 (the value 3.9 px further out was 114), 7 px in from 142 to 132 (1.9 px out: 131), 12 px in unchanged; red a level over green and blue through the rim. The Dock's rim over a line: a level's difference at most. Its corner enlarged: smooth. Panes opened and closed four times round, KWin up, the materials' middles unchanged (19.5, 28.1, 35.2). Not from packages yet (built with the next round's); not on tenet's card |
| 38, 2026-11-25 | 5, glass | `glass/`: a protocol (`protocol/ambrosia-glass-v1.xml`: a surface's panes, each a rounded rectangle with a material, an opacity and what clips it, applied with the surface's commit), a KWin effect forked from KWin 6.8's blur (`effect/`, GPL-2.0-or-later: a window's blur as a list of sheets, each with its own blur strength, saturation, outline and opacity; the grain drawn in the last pass; it unloads KWin's blur once it is up and says blur can still be had), and a QML module (`qml/`, `org.ambrosia.glass`: `GlassPane`, which follows its item's place, clip, fading and showing, and sends the panes just before each frame). The materials reach the effect through `dist/glass/tokens.h`; `tools/gen/kawase.ts` runs KWin's blur passes over an edge to find the halvings and offset that blur as the design's Gaussian does. `shell/Glass.qml` takes a material's name and holds the pane; the menu bar, the control center (a backdrop pane, and one a module), and the welcome's and installer's veils name theirs. The session's `kwinrc` switches the effect on and leaves KWin's blur on behind it. A new package, ambrosia-glass. `tools/blur.py` makes the test wallpaper and measures a blur from a screenshot; `tools/glass-try.sh` runs the effect on a headless KWin of its own | `bun test` (the blur settings against the tokens, the materials' order against the protocol), `bun run build`, `make shell-shots` (36 sheets on a stand-in `GlassPane`). Test VM (KWin 6.8.2 as on tenet, drawn in software), the effect and module copied in: each material measured against one hard edge and one flat color (the numbers are in gap 5), light and dark, at 1x and 2x; a banner, a menu, Search, the control center, Notification Center, the welcome; a window dragged under the Dock and away (the glass followed both ways); Mission Control and back; the lock screen and back; the effect unloaded and loaded six times with panes opening; the display's scale changed six times; a plain blur-region client and Konsole's menu. Found there: KWin keeps "blur can be had" as one flag, which its own blur took down as ours unloaded it, so Qt apps stopped asking (ours puts it up again); a Wayland menu doesn't say it is one (a popup with a blur is taken for one). One KWin crash, traced to the test itself: the effect's file overwritten in place while KWin had it loaded. A build for KWin 6.8.2 offered to KWin 6.8.3: refused with a line in the journal, KWin's blur left on. On tenet: `tools/glass-try.sh` on its NVIDIA card, 20.0 and 27.6. From the r495 packages in the VM: the effect loaded and KWin's blur gone at login, the bar 19.5, the Dock 28.1, Search 35.6, no crash. On tenet from the same packages: the shell started again on the running KWin's own blur and the Dock looked as before (its panes do nothing where the compositor has no such effect). Not seen: tenet's live session with the effect (its KWin loads it at the next login) |
| after 37, 2026-11-25 | the shell, when it crashes | `session/ambrosia-shell.service` sets `QS_DISABLE_CRASH_HANDLER=1`; `packaging/quickshell/PKGBUILD` builds without the handler (`CRASH_HANDLER=OFF`, pkgrel 5; the option it had passed, `CRASH_REPORTER`, no longer exists). Found when the shell crashed once in the test VM during a `pacman -S` (in KDE's icon code; not repeated in two more tries): it came back under Quickshell's "has crashed, file a bug" window and could no longer be the notification server. | Test VM, the variable in a drop-in: `kill -SEGV` twice; each time no window, the desktop back within seconds, `NRestarts` one higher, `org.freedesktop.Notifications` owned by the new shell, a core in `coredumpctl`. From packages r492 and Quickshell pkgrel 5 there: the same once more (`NRestarts` 0 to 1, one process, the notification server's name with it), and the welcome kept the keyboard as Konsole opened over it. |
| 37, 2026-11-25 | 24, the installer | `shell/Installer.qml` (a layer surface as the welcome's; pages as inline `Page`s, `Field` a focus scope round a TextInput, `Asked` a named field with its hint, `Choice` a list's row; the script's answers through `Process`es, the answers to `run` written to its input and `progress FRACTION words` lines read back), `Popups.installerOpen`, the shell's IPC `install` and `ambrosia install` (only where the live image's script is), `size.installer` tokens, the `drive` and `warning` icons. `iso/airootfs/usr/local/bin/ambrosia-install` reworked into subcommands, a progress filter over the root half's output (pacman's count of packages, each named as fetched and as installed), `AMBROSIA_INSTALL_PRETEND=1` and `--dialogs`; the launcher no longer opens a terminal. Sheets: `desktop-install` and eight more, one a page, on `parts/Installing.qml`, which answers for the script; the stand-in `Process` can now end with a code. | `make shell-shots`: nine pages, light and dark, driven by keys. Test VM (the installed system, the script in pretend mode): opened by `ambrosia install` and gone through by the VM's keyboard alone, Return, Tab and typing: the disk, the account (the account name followed the full name; Continue dimmed until the passwords matched), the time zones (598, the guessed one in view; typing "seo" chose Seoul), Ready to Install, the bar filling over half a minute, Ambrosia Is Installed; a run killed midway showed The Installation Couldn't Finish. `wifi` and `join` against a stand-in `nmcli`: strongest first, a name twice listed once, a colon in a name kept, hidden ones left out, an open network joined without a password, a refused one reported. The image (`sudo make iso`, packages r487) in a UEFI VM with an empty 40 GB disk: the live desktop came up with the assistant open; Return, the disk tile, "Mina Park", Tab, Tab, the password twice, Return, "seoul", Return, Ready to Install, Return; the bar reached "Installing the system…" at 45 s and Ambrosia Is Installed by 3.5 min. Booted from the disk: our login screen with Mina Park at 3:49 (Seoul), password, the welcome, Search to a terminal: `[mina@minas-ambrosia ~]$`, `Timezone=Asia/Seoul`, ambrosia-shell r487. That install is kept as `out/vm/fresh-1125.qcow2` (user mina, password nectar). Not seen: Wi-Fi for real, a BIOS computer, two disks, the failure page from a real failure, the dialogs' fallback. The keyboard's return after a window opens over the welcome (a later commit) was seen on that install: the log's `Window.active` went true, false, true as Konsole opened, and Return moved the welcome on. From packages r489 with the screen dimmed it did not come back, so a last resort was added (the window put up afresh after 300 ms) and seen working by itself. |
| 36, 2026-11-25 | 23, sounds | `design/sounds.ts` (seven recipes: layers of struck tones with partials, band-kept noise bursts, grains) and `tools/gen/targets/sounds.ts` (a seeded synthesizer, 48 kHz 16-bit WAVs, `index.theme` inheriting Ocean, the other names as links) into `dist/sounds/ambrosia`; `tools/gen/sounds.test.ts`. The session names the theme (`[Sounds] Theme` in the generated kdeglobals, GTK's `org.gnome.desktop.sound theme-name` in dconf) and has the volume pop off (`session/xdg/plasmaparc`). `session/sound` (`/usr/lib/ambrosia/sound NAME`, in ambrosia-theme: the theme chosen, what it inherits, freedesktop; `paplay` in the event role). Played by `shell/Screenshot.qml`, the Dock's Empty Trash and Files' `FileOps::trash`. Found on the way: the Dock's Empty Trash had never emptied anything (`kioclient empty-trash` is no command; now `ktrash6 --empty`). | `bun test` (9 tests of the waveforms). Test VM, the files copied in, a new login: the helper played our alert, crumple and a linked name, Ocean's for a sound we lack, nothing for an unknown one (the server's streams listed while they played); the alert recorded from the null sink's monitor measured peak -6.0 dB, 660 Hz, 255 ms; `strace` showed libcanberra (`canberra-gtk-play -i bell`) and KWin (a GTK 4 window's `beep()`) opening `ambrosia/stereo/bell.wav`; the volume key cached no sample by default and `ambrosia/stereo/audio-volume-change.wav` once switched on; `ambrosia screenshot screen` played the shutter; Empty Trash from the Dock's menu played the crumple and left the Trash empty (2 files to 0). From packages r484 there, a new login: the links are links, Files played the thump for a file moved to the Trash through its DBus `Trash` and the shell's fallback did with Files closed (a later commit, copied in), Settings' Sound showed Ambrosia as the alert sound with the feedback switch off, and F11 slid the windows off and back (round 35's script, from the package). Never heard: the VM has no sound card and nobody listened; on tenet the files are installed and nothing was played. |
| 35, 2026-11-25 | 15, Show Desktop's keys | `session/kwin-scripts/ambrosia_desktop`, a KWin script: a script is told of KWin's Show Desktop only window by window (`hiddenByShowDesktopChanged`), so at the first one it waits for KWin's pass to end (a `QTimer` of 0 ms), toggles KWin's off again and presses `Ambrosia Show Desktop` through kglobalaccel. `kwinrc` enables it and switches off KWin's two Show Desktop animations (`windowaperture`, `eyeonscreen`). keyd's `[main]` sends F11 as Super+Ctrl+Alt+D. | Test VM on packages r479 with the three files copied in: KWin's `Show Desktop` shortcut pressed by name, `org.kde.KWin.showDesktop true` over DBus and F11 at the VM's keyboard each slid the windows off with the wallpaper, menu bar and Dock in place (a picture mid-slide, one after) and brought them back; eight shortcut presses 150 ms apart and six DBus on/off pairs, then no KWin core dump and `showingDesktop` false. Not on tenet: its running KWin has neither the script nor the effect's Show Desktop until the next login. |
| 34, 2026-11-25 | 15, trackpad gestures | In `ambrosia_mission/contents/ui/main.qml`: three-finger swipes up and down beside the four-finger ones; `PinchGestureHandler`s for four fingers, which press shortcuts by name through kglobalaccel (`DBusCall`: Search's `_launch`, the windows effect's `Ambrosia Windows Aside` and `Ambrosia Windows Back`). In `ambrosia_windows/contents/code/main.js`: Show Desktop (`showDesktop`, `left`, `showWindows`; a held `set` Translation per window off its nearest edge, a twin animation to say when it is over, then minimized into `aside`; back by cancelling the hold, unminimizing quietly and sliding in), three shortcuts. `tools/fake-touchpad.py` now in the repo, with `swipe N DIR` and `pinch N in|out` | `bun test`, the Mission Control sheet. In the test VM as the new account, with `KWIN_EFFECTS_FORCE_ANIMATIONS=1` (KWin on software rendering loads no animation effect otherwise): swipes of 3 and 4 fingers each way (the desktop's id changing and changing back; `ambrosia_mission` among the active effects and gone again), spread (the screen's row 500 bare wallpaper), pinch (the windows where they were), pinch again (Search's panel), a new window while the desktop was shown (all back). Found on the way: KWin's own Show Desktop blackens our screen (so ours); the first version cancelled and started animations inside `animationEnded` and KWin crashed 3.5 s later in `AnimationEffect::postPaintScreen` (four core dumps): nothing there but minimizing now; a window closed mid-slide was held for good (`keepAlive: false`). Then the stress run of the gap's text: no new dump, `activeEffects` back to `blur`. From the r479 packages in the VM after a restart: spread, pinch and three fingers up again, no dump. On tenet the packages are in; its running KWin keeps the effects it loaded, so there they start with the next login (and it has no trackpad) |
| 33, 2026-11-25 | 24, the first minutes | `shell/Welcome.qml`, a layer surface over the first screen (the compositor's blur behind a veil, the keyboard its own while open): two pages on a glass panel, the looks as small drawn desktops (`Mini`, from the Theme's light and dark colors and the two Nectar pictures), `size.welcome` tokens; `Settings.welcome` (set where the shell finds no settings at all, so only a new account), `Popups.welcomeOpen`, the shell's IPC and `ambrosia welcome`; the live image's user service writes it empty settings; two sheets, `desktop-welcome` and `desktop-welcome-look` | `bun test`, `bun run build`, the two sheets in light and dark. On tenet, the shell copied over the installed one: opened by IPC, the panel 800 wide by measure, Return to the second page, → choosing Dark (the panel, the desktop, `settings.json` and GTK 3's import all dark within three seconds), ← Light again, Return ending it (`"welcome": false`, the wallpaper clear again). In the test VM from the r475 packages: a new account (`useradd`, SDDM logging it in) got the flag but no welcome: with no settings file the shell wrote its defaults and never called them loaded, so nothing that waits for that ran in an account's first session (the welcome, and telling apps of a change of look). `Settings.qml` now finishes loading in that branch; with it, the settings removed and the shell started again: the welcome by itself, 800 wide, then by clicks alone Continue, Dark (`settings.json`, `kdeglobals` and GTK 3's import dark), Continue (`"welcome": false`); the same first login again from the r476 packages. On tenet from r476: `ambrosia welcome`, the panel, Return twice, the desktop back and the settings as they were |
| 32, 2026-11-25 | 4, GTK apps' controls | `tools/gen/targets/gtkcontrols.ts`: one set of rules for both toolkits (GTK 4's colors as `--amb-*` variables for light and dark, GTK 3's written out per mode), the marks of a checkbox and a radio button as filled outlines GTK can recolor (`assets/*-symbolic.svg` beside each stylesheet), GTK 3's surfaces and selections; `gtk.ts` puts them before the traffic lights, and GTK 4's lights are redrawn on the button's image, named by class so the controls' rules don't pad them. `session/gtk-appearance` (in ambrosia-shell, `/usr/lib/ambrosia/`) and `Appearance.qml` running it; `tools/install.sh` copies the pictures; `tools/gen/gtk.test.ts` | `bun test` (8 new: closed rules, nothing GTK 3 can't read, every variable defined in both modes, the two GTK 3 files alike but for colors, every picture named is there, sizes from the tokens, the marks wound one way), `bun run build`, the shell loaded by a sheet. In the test VM (the 11-24 install, today's Arch), the stylesheets copied over the installed ones: `gtk3-widget-factory` (two pages, its menu, a context menu and the row under the pointer, read off the pixels: the accent, 5 in from the menu's edge), `gtk4-widget-factory` (the lights measured: 14 wide, 23 apart, 17 from the top), a libadwaita window in Python (rows with switches, a pop-up, a stepper, an entry; the menu open; the pop-up's list), each in light and dark; `gtk-appearance dark` and `light` by hand (the import and `settings.ini` change and change back); GTK's journal clean of CSS errors after two fixes (`transform` in GTK 3, an icon size of 0). Then from the packages (r471, the VM restarted): the shell changing to dark moved GTK 3's import and `settings.ini` by itself, a GTK 3 window opened after it dark (window #242321, read off the pixels; buttons 24 tall, the default one 64 wide, a switch 36), the libadwaita window and its menu dark; Firefox's settings page and its context menu as before. Found there: at the shell's start two runs of the helper could cross and leave the import dark and `settings.ini` light; the shell now waits half a second and runs the last (three starts, each right). `tools/px.py` (the runs of color along a line of a screenshot) and `tools/vm-try.sh pull` came out of this round. On tenet from r472: the shell's restart wrote `gtk-application-prefer-dark-theme=false` into `settings.ini` unasked; a GTK 3 window in Python measured as in the VM (buttons 24 tall, Done 64 wide in #127eee, a switch 36), and again after the shell was set to dark (window #242321, Done #3792fd), then light put back |
| 31, 2026-11-24 | 21, the emoji picker | `shell/EmojiPicker.qml` on the Overlay (kind "emoji": `Popups.toggleEmoji`, the shell's IPC, `ambrosia emoji`): a search field, the groups as a list of grid lines so only those in view are drawn, a strip of nine glyphs (new in `icons.js`), the ones chosen lately in Quickshell's state folder; `shell/emoji.js`, 1923 emoji with names and words, written by `tools/emoji.ts` from Unicode's emoji-test.txt (Emoji 18.0) and CLDR's English annotations; `size.emoji` tokens. `input/` (`ambrosia-input`, C on libwayland, a new package): KWin's input method for the session (`[Wayland] InputMethod` in the session's `kwinrc`), which commits what `ambrosia-input type TEXT` hands it over a socket, once the field in front has gone quiet. `session/org.ambrosia.emoji.desktop` (Super+Ctrl+Alt+Space) and keyd's ⌃⌘Space sending it; two sheets, `desktop-emoji` and `desktop-emoji-search` | `bun test`, `bun run build`, `make shell-shots` (the two sheets, light and dark); the search run over the whole list outside QML ("fire" 🔥 first, "flag jap" 🇯🇵, "thumbs up" 👍). In the test VM: the helper named in KWin by hand and `type` putting "😀 hi ❤️ 👨‍👩‍👧" into a Qt Quick field, the keyboard still typing after; then from the r467 packages after a restart: KWin starting it unasked, the picker by command and by ⌃⌘Space (keyd), "rocket" Return: 🚀 in the field, the arrows and Return: 👍. Found there: a choice was typed into the picker's own search field as it closed (the helper writes to the field that is active), so the field is one the input method doesn't see (read-only to Qt, its keys put in by hand). On tenet, live, the helper started in the running KWin by a notified setting: the picker photographed in light and dark, 🔥 by search, a flag by the Flags tab and a click, ❤️ into KWrite (saved and read back), 😃 into Konsole's prompt, 🎉 with nothing in front (pasted afterwards). Found there: one click's choice was lost though the helper had written it. Its log (`AMBROSIA_INPUT_DEBUG`) showed why: after the picker closes the app's field sends its state twice, 50 to 100 ms apart, and Qt drops text that arrives between. The helper now waits for the second round; twelve choices in a row, six by click and six by Return, all arrived. From the r468 packages: four more on tenet, and in the VM Firefox on a page with one text box taking 🚀 (read from its window's title). Not seen: a GTK app, Firefox on tenet, a second screen |
| 30, 2026-11-24 | 20, Open and Save | `files/src/portal.cpp` (`Portal`: the portal's `FileChooser` on the resident Files, `OpenFile`, `SaveFile`, `SaveFiles` answered late, each request an object with `Close`; filters read from and written back as `(sa(us))`; the last folder kept in `files.conf`), `App.openPanel`, `accepts` and `exists`; `FinderWindow`'s `panel` (what dims, what the button says and whether it can be pressed, `panelChoose`, Return and Escape, no menus or lights), `PanelBar.qml`, `PanelName.qml`, `PanelAlert.qml`, `PushButton.qml`; `--panel` to open a stand-in; `files/ambrosia.portal` and a D-Bus service file; the session's `xdg-desktop-portal/portals.conf`, three environment variables in `startambrosia`, a Firefox pref | `bun test`, `bun run build`; `files/tools/tenet.sh grab` of `--panel open` and `--panel save`. On tenet, live, a test build as the resident Files and requests sent with `busctl`: open with two filters (photographed in Documents and in a test folder, the text file dimmed, a click on it and Open doing nothing, the picture chosen: `0`, its URL and the filter), save under a name that exists (the question photographed; Escape, a new name typed: its URL; again with Replace: the old name's URL), Escape (`1`), the request's `Close` (`1`), a folder (Return: the folder's URL); an ordinary Files window still with its menus. In the VM (a copy of the 2026-11-24 install, packages r464, logged in afresh): the three variables in the session's environment, `kdialog --getopenfilename` and `--getsavefilename` answered through xdg-desktop-portal by the panel |
| 29, 2026-11-23 | 18, starting up and shutting down | `tools/gen/targets/plymouth.ts` (a Plymouth theme on the script plugin, generated: the mark, the bar's track and fill, a password field and its dot at 1x to 4x, and a script that sizes them by the screen's height, fills the bar from Plymouth's progress, shows the mark alone when shutting down and a field with dots for a disk's password), `size.boot`; `packaging/plymouth/boot-picture` (`/usr/lib/ambrosia/boot-picture [on\|off]`: sets the theme, adds the hook after `systemd` or `udev`, adds `splash` to systemd-boot's entries, syslinux's menu and `/etc/kernel/cmdline`, rebuilds the initramfs) and `plymouth-quit.conf` (Plymouth leaves its last frame up); the installer installing `plymouth` and running it; the live image's package, hook, `quiet splash` and `plymouthd.conf` | `bun test` (new `plymouth.test.ts`: every picture the script asks for exists at every scale), `bun run build`, the drawn sheet. In the test VM (`tools/vm-try.sh`, plymouth installed there, the theme and the script copied in): `boot-picture` run, off, on and on again (one `splash`, one hook); two restarts photographed every quarter second (the mark alone going down, the firmware's logo, the mark and the bar at 75% to full, a second of black, the login screen); `plymouth ask-for-password` showing the field, five dots for five keys, four after Backspace, the bar back after Return and the password handed over. The packages (r460) carry the theme, the script and the drop-in where they belong (`pacman -Qlp`) and are installed on tenet, where nothing was switched on. Then from an image built with it (`sudo make iso`, 2026-11-24): `tools/vm.sh live` photographed (systemd-boot's menu, the mark and the bar for six seconds, black, the desktop with the installer), `tools/vm.sh install` to the end, the installed system's first start (Plymouth's text fallback, see the gap), and its second start and shutdown from a copy with a shell (`tools/vm-try.sh` with `VM_TRY_DISK`): the mark both ways, `splash`, the hook and the theme all set by the installer, and a login into a working desktop on today's Arch (KDE 6.8.3) |
| 28, 2026-11-23 | 19, password prompts | `shell/Authorization.qml` (Quickshell's `PolkitAgent`: a request opens a confirmation, its answer goes to `flow.submit`, a failure shakes it, an end closes it) in `shell.qml`; `ConfirmDialog` learning `glyph`, `shown`, `hold` and the shake, `Popups` learning `cancel` (what to do when a confirmation is put away unanswered, by anything), `finish()` and `refused()`; `session/plasma-polkit-agent.conf` (Plasma's agent not started in our session); a stand-in agent and a sheet, `desktop-password` | `bun test`, `bun run build`, `make shell-shots` (new sheet `desktop-password`). On tenet, live, Plasma's agent stopped and the shell restarted: `pkexec true` started inside the session bringing up the prompt (photographed: the lock, polkit's sentence, "justin06lee", the field), Cancel ending pkexec with 126, Escape the same on a second one; no password typed there (it is Justin's account). After the r457 packages, installed in a throwaway copy of the test install and logged in afresh: Plasma's agent not started, `pkexec true` bringing up the prompt, `wrong` refused (`pam_unix(polkit-1:auth): authentication failure`, the dialog still up with its field emptied, photographed), `ambrosia` ending pkexec with 0. On tenet from the packages: the prompt again, Escape, 126. Not seen: the shake itself (a picture after it), dark, a prompt whose answer is shown, two prompts at once, a request ended by polkit while the dialog is up, a click beside it. |
| 27, 2026-11-23 | 17, the lock screen | `session/plasma-shell/org.ambrosia.desktop` (a Plasma shell package with only `contents/lockscreen`: `LockScreen.qml`, which gives the login screen's file the `sddm`, `userModel`, `sessionModel`, `keyboard` and `config` it expects and passes the password to the locker's `authenticator`, keeping PAM asking, as Plasma's does; `Login.qml`, a link to `packaging/sddm-theme/Main.qml`); that file's new `lockScreen` (no picture of its own, no power buttons); the session's `plasmashellrc` naming the package; `Wallpaper.tellLocker` (the first screen's wallpaper writes the picture, or the color, and how it fills into `kscreenlockerrc`); a stand-in for Plasma's key-state module and a sheet, `lock-screen`; `tools/vm-try.sh` (a throwaway copy of the test install with root SSH, typed at and photographed through QEMU) | `bun test`, `bun run build`, `make shell-shots` (new sheet `lock-screen`, light and dark, over a stand-in authenticator). On tenet: the package as a user copy opened by `kscreenlocker_greet --testing --shell org.ambrosia.desktop` and photographed (the clock, the account, the field, over the locker's own picture; nothing typed: it is Justin's account), nothing in the journal about a fallback; the shell restarted and `~/.config/kscreenlockerrc` read back with the desktop's picture. In a throwaway copy of the test install (same KDE, 6.8.2), with the new files copied in: the login screen still drawing and logging in; `loginctl lock-session` showing ours over the picture named in `kscreenlockerrc`; `wrong` refused (`pam_unix(kde:auth): authentication failure`, LockedHint yes), `ambrosia` letting in (LockedHint no, the locker gone), three locks in two boots; `tools/vm-try.sh` itself run once, every part. After the r454 packages, installed in another throwaway copy (all eight and our Quickshell) and logged in afresh: `kscreenlockerrc` written by the shell itself; a lock showing ours, `wrong` refused, `ambrosia` letting in; and round 26's Mission Control as packaged, loaded by the session with KWin's Overview off, opened by its shortcut and photographed with no errors in the journal. On tenet from the packages: the testing mode without `--shell` (the session's `plasmashellrc` names ours), over the desktop's picture. Not seen: dark, Caps Lock's mark, a picture of the user's own or a color, an account without a password, two screens, the grace period, Justin's own unlock on tenet. |
| 26, 2026-11-23 | 8, Mission Control and Spaces | `session/kwin-effects/ambrosia_mission`, a KWin scene effect in QML: `main.qml` (the effect, its two shortcuts and two swipes, its modes and the timing), `MissionScreen.qml` (one screen: the wallpaper and the bars as window thumbnails, the windows in KWin's own `ExpoLayout` with a shadow, a ring and a name, a drag to a desktop, the arrows), `SpacesBar.qml` and `WindowLabel.qml` (the strip and the name, pictures only), the shell's `Label.qml` by a link; on in the session's `kwinrc`, KWin's Overview off; keyd's `[control]` layer (⌃ with an arrow); `Apps.showWindows` and the Dock menu's Show All Windows; `size.mission` tokens; a sheet, `mission-control` | `bun test`, `bun run build`, `make shell-shots` (new sheet `mission-control`: the strip closed and open, a ringed window with its name). On tenet, live, from a copy of the effect loaded into the running KWin under another id (with numbers for the new tokens, which that KWin doesn't hold): opened by its shortcut over Files, Kate and Konsole; the ring and the name under the pointer; the strip opened by the pointer, + adding Desktop 2, Konsole dragged onto its picture and found there by KWin, a click on the picture going to it, KWin's Switch One Desktop to the Left coming back, the picture's button removing it (the window back on Desktop 1); → → Return going to a window; Esc, the shortcut again and a click on the Dock leaving; the one-app spread with two Konsole windows, one minimized, and a click bringing the minimized one back; the switch from one mode to the other while up; the motion both ways at 4 s; dark. The Dock menu's Show All Windows. keyd reads the new layer without complaint (`keyd check`). After the r451 packages: the installed effect loaded into the running KWin opens, but that KWin holds the tokens from before (`Theme.size.mission` isn't there: no ring, the strip unsized), so it was unloaded again and is to be seen as packaged after a login; a copy of the installed files with numbers for those tokens, and keyd switched on for the test: ⌃↑ opening and closing it, ⌃↓ the app's windows, Esc, ⌃→ and ⌃← between two desktops, pressed on a virtual keyboard keyd took for one. Not checked: the installed effect as it is (needs a login); the four-finger swipes (no trackpad); two screens; a full-screen window; Show All Windows for an app that isn't in front or has every window minimized; more windows than fit comfortably. |
| 25, 2026-11-23 | 14, icons on the desktop | `shell/DesktopIcons.qml` on the first screen's wallpaper (`Wallpaper.qml` loads it, with the room the menu bar and the Dock take): ~/Desktop watched by a `FolderListModel` and read with `stat` and `file`, laid out in columns from the right, choosing by click, ⌘/Shift and a dragged rectangle, opening, a menu, dragging out (`Drag.Automatic` with the URLs) and drops in (`kioclient move`); `shell/FileKinds.qml` (the icon for a kind of file, shared with the Dock's stack); `Session.trash` (was the Dock's); the desktop menu's Sort By and `desktopSort` in the settings; `size.desktop` tokens. | `bun test`, `bun run build`, `make shell-shots` (new sheet `desktop-icons`). On tenet, live: four test things on the Desktop shown, one chosen, a double click opening a text file in Kate, an icon's menu and its Move to Trash, New Folder appearing, Sort By Date Modified, an icon dragged onto the Dock's Trash, a rectangle dragged over three; the Downloads stack still opening. Not checked: ⌘-click, a drop from a window, the Dock at a side, more icons than one column holds, a second screen. |
| 24, 2026-11-23 | 10 and 22, ⌘H, ⌥⌘Esc and menus opened by a command | Hiding in the session's KWin effect (`ambrosia_windows`: Hide App, Hide Others, Show All and Show Without Motion as KWin shortcuts; windows minimized while the effect has the whole screen, so no Genie; a hidden app's other windows follow the one brought forward); the app menu's Hide, Hide Others, Show All (`Apps.hideFront` and the rest, `Apps.kwin`), and the Dock telling the effect before it brings back an app with every window put away; `ambrosia quit` and the `quit` key layer for apps without Ctrl+Q; desktop files for ⌥⌘Esc and that quit; keyd's ⌘H, ⌥⌘H and ⌥⌘Esc; `packaging/quickshell/popup-grab.patch` (a popup that takes the keyboard before the shell's first input; pkgrel 4). | `bun test`, `bun run build`, `make shell-shots` (new sheet `desktop-app-menu`). On tenet, live, with the Genie slowed to 6 s and KWin asked which effects were running: Hide on Konsole's two windows, back from the Dock and from Alt+Tab, Hide Others, Show All, the app menu's rows, a plain minimize as the control (the Genie ran); `ambrosia quit` closing Kate; the patched Quickshell installed and Force Quit opened by command straight after a shell restart, Down moving the choice. With keyd switched on for the test (and off again after), ⌘H and ⌥⌘H pressed on a keyboard-only virtual device hid Kate and then the others. Not checked: ⌥⌘Esc and the `quit` layer's ⌘Q by their keys (a desktop file's chord is taken up at the next login), the green light's menu before a click (it needs the installed frame, so a login too), dark, an app with a dialog open, an Xwayland app. |
| 23, 2026-11-23 | 13, screenshots | `shell/Screenshot.qml` (runs Spectacle in the background into a file on the Desktop named as a Mac names one, then shows it) and `ScreenshotThumb.qml` (the picture fitted in a box, a white edge, a shadow) on a layer surface in the bottom right corner; `ambrosia screenshot screen|region` and the shell's IPC; two desktop files holding Super+Ctrl+Alt+3 and 4, which keyd's ⇧⌘3 and ⇧⌘4 now send (they were Spectacle's own Shift+Print chords); `screenshot` size and choreography tokens; a sheet, `screenshot` | On the Mac: `out/shots/shell-screenshot-*.png` (a wide picture, a tall one, one not read yet). On tenet: the command for the screen and for a part (dragged with the virtual pointer, Return), the files' sizes read back, the thumbnail photographed in the corner and gone five seconds on, a click opening Gwenview. A second Spectacle started while the crosshair was up ended it without a picture. After the r444 packages: once more from the installed files (the thumbnail comes some three seconds after the command: Spectacle starting). The shortcut daemon reads new desktop files at login, so the two chords aren't held yet on tenet. Not seen: the keys, dark |
| 22, 2026-11-23 | 12, the rest of tiling | `session/kwin-scripts/ambrosia_tiles` (a KWin script: a padding of 8 on any tile of KWin's own a window lands in; on in the session's `kwinrc`); `Apps.placeWindow` and `placeEntries` (KWin's quick-tile actions by their shortcuts' names, over kglobalaccel), Center and Move & Resize in the Window menu, `ambrosia window-menu X Y` (the shell's IPC opens the menu at that place); the frame's green light starts a 600 ms timer when the pointer comes to rest on it and runs that command with its own place on the screen (the pointer's, less its place in the frame); no tooltips on the lights; a sheet, `desktop-window-menu` | On the Mac: the sheet, light and dark. On tenet: the script loaded into the running KWin by a reconfigure; Konsole sent Right and Top Right from the menu (x 1284, width 1268, height 649: 8 and 4); the top edge's preview held and photographed; the green light's menu from a test copy of the plugin under another name, named in the user's `kwinrc` and taken out again. After the r441 packages: the Window menu's Move & Resize on tenet, Bottom Left chosen from it (a list set inside a menu row didn't come through as a list: a row's `submenu` is a function now). Not seen: dark, two tiles side by side dragged at their shared edge |
| 21, 2026-11-23 | 3, the Qt controls left | In `style/src/style.cpp`: the list of a combo to type in (rows of our own put in before Breeze puts its own, `ComboRows`; the frame round it is the menu's panel, `CE_ShapedFrame`), glass behind both kinds of combo list where KWindowSystem is built in (`Glass`), `CC_Dial`, `CE_ToolBoxTab`, `CE_DockWidgetTitle` and its two buttons, the calendar (its bar on the sheet's color, the weekend out of Qt's red, headings small, today, the chosen day's disc), `CE_ProgressBar` put together here, a menu button's title without Breeze's arrow. The gallery has the new controls and `--show`, which opens it as a window to use | On the Mac: `out/shots/style-*.png`, light and dark. On tenet: the gallery drawn there over Breeze, then opened in the live session with `--show`: both combo lists opened (the dropped one tinted by the slider behind it), the progress bars and the menu button before and after. From the r438 packages: Dolphin with its panels unlocked, Places under our heading. Not seen: a calendar in a real app, dark on tenet |
| 20, 2026-11-23 | 22, Force Quit | `shell/ForceQuit.qml` on the Overlay (kind "forceQuit": `Popups.toggleForceQuit`, the Overlay's keys, the Ambrosia menu, the shell's IPC and the `ambrosia` command), `Apps.forceQuit` (kill -KILL on the pids of the app's windows) after the confirmation dialog; the stand-in task model gives a pid; a sheet, `desktop-force-quit` | On the Mac: `out/shots/shell-desktop-force-quit-*.png`. On tenet: opened with `ambrosia force-quit` over Konsole, Return for the confirmation, Return again, Konsole's process gone. Light only; not from the menu itself, not with several apps |
| 19, 2026-11-23 | 16, hiding a status item | The shell records each app status item it sees (`menuBarExtras` in the settings, id and title, from `shell/MenuBar.qml`); Settings' Menu Bar pane lists them under Allow in the Menu Bar with a switch (`settings/qml/MenuBarPage.qml`: off is `extra:<id>` among the hidden). `shell/StatusIcon.qml` takes an icon for a glyph only when it is one gray and leaves most of its square empty | On the Mac: the extras sheet with a pale app icon as a status item, left as a picture. On tenet: a test item (Qt's tray icon from `qml6 --apptype widget`, Kate's icon) shown first as a dark square, then as itself; listed in Settings; switched off there, gone from the bar. Light only |
| 18, 2026-11-23 | What rounds 13 to 17 left unseen | A look at tenet's first fresh login since those rounds, and one fix: the Dock's layer surface is named "dock", which is how KWin knows it for a panel (`shell/Dock.qml`); `tools/live.sh unlock` and `lock` find the session themselves (its number changes with each login) | On tenet: ⌘Tab's strip of our own, at last from a KWin that started with it; in dark, a banner with Firefox on its tile, Kate's menu with the Mac's shortcut glyphs, the tiling preview at a corner; a file dialog part-way open with the effect slowed. The Genie with the Dock on the left showed nothing: KWin found no panel under the tile and poured the window downwards; with the surface named "dock" it pours into the tile, seen twice. Still not seen: the tiling preview at the top edge, Settings' pane showing Genie chosen |
| 17, 2026-11-18 | 12, the tiling preview | `session/kwin-outline/outline.qml`: KWin's outline window with a pane of our glass in it (the theme's clear tint, edge and rim, the window radius, KWin told to blur behind it through our `BlurBehind`), installed to `/usr/share/kwin/outline/ambrosia/` by ambrosia-shell and named by `[Outline] QmlPath` in the session's `kwinrc` | On tenet's running KWin (which loads the outline the first time it shows one, and had not yet): Konsole dragged to the left edge with the virtual pointer held down (`ui.py down`, `glide`, `sleep`, `up` in one call: the button is let go when the call ends), photographed while held. Light only; no corner or top edge |
| 16, 2026-11-18 | 6, opening and closing | A KWin effect of ours, `session/kwin-effects/ambrosia_windows` (a scripted effect: `metadata.json`, `contents/code/main.js`, a `Duration` setting in `contents/config/main.xml`), installed to `/usr/share/kwin/effects/` by ambrosia-shell and switched on by the session's `kwinrc` with KWin's Scale off: a window opens from 90% with a fade over the snappy spring's 290 ms; nothing answers a window closing | On tenet, loaded into the running KWin over DBus: with `Duration` at 20 s, a picture of Konsole part-way open, smaller and half see-through over Firefox; after it, no open/close effect but ours is loaded, so a closing window has nothing to play. The first try ignored `Duration`: KWin reads a scripted effect's settings only when its `main.xml` declares them. Not seen at its real speed, nor a dialog |
| 15, 2026-11-18 | 6, minimizing | Genie is the session's default for minimizing (`session/xdg/kwinrc`: Magic Lamp on, Squash off, 400 ms), and the gap's line is put right: the Dock already published each tile's place (`requestPublishDelegateGeometry` in `shell/Dock.qml`), so a window lands on its own tile | On tenet: KWin's `iconGeometry` for Konsole and Firefox is their Dock tiles (52 px squares in the Dock); with the effect slowed to 5 s, a picture of Konsole pouring into its tile; the defaults read back through the session's config path. A running KWin doesn't take the new default on reconfigure, so the live session was switched by hand the way Settings does it. Not seen: the Dock at a side, Settings' pane showing Genie chosen |
| 14, 2026-11-18 | 3, menus' shortcuts | The widget style prints a menu row's shortcut with the Mac's glyphs (`macShortcut` in `style/src/style.cpp`: it reads Qt's own spelling back into keys, so any language's; modifiers as ⌃⌥⇧⌘, Ctrl as ⌘ and Meta as ⌃ like the shell's menu bar, arrows and editing keys as symbols; text that isn't a shortcut is left alone), and takes back the width QMenu added for the longer spelling (`shortcutsSaved`). The gallery's menu has more shortcuts to show it | On the Mac: `out/shots/style-*.png` (Qt on a Mac prints glyphs itself, so this shows only that nothing broke). On tenet: the gallery drawn there (⌘N, ⇧⌘S, ⌥←, ⌦, the menu as wide as the Mac's), and Kate's right-click menu in the live session from the r422 packages (⌘X ⌘C ⌘V, ⇧⌘Ins), light only |
| 13, 2026-11-18 | 2, notifications' icons | A banner's and a Notification Center card's icon goes through `AppTile`: one by name that isn't ours gets the plain tile (`NotificationStore.plainOf`; what was heard before is judged by its source, `plainSource`), a picture or a file doesn't. Found on tenet and fixed: notify-send hands an icon's name over as the picture (`image://icon/<name>`), so the rule reads that too; and a banner pushed down while still arriving stayed faint (ListView cuts the arrival short: the displaced transition now finishes it). The Mac's stand-in for icons answers from `sheets/art/` too (`other-app`) | On the Mac: `out/shots/shell-desktop-banner-*.png`, `shell-desktop-notifications-*.png` with a stand-in for another app's icon, light and dark. On tenet: Firefox's and a warning's icon by name on the tile, Kate's and Files' as they are, a PNG by path untiled, an entry from last week tiled, three banners arriving together all opaque; as banners and in Notification Center, light only |
| 12, 2026-11-18 | 16, menu bar extras | Apps' status items in the menu bar through Quickshell's tray service: a `MenuBarItem` can carry a picture; `shell/StatusIcon.qml` tells a glyph from a picture by its pixels and draws a glyph in the bar's text color; a press opens the app's own menu (the path the focused app's menus already take). A stand-in tray for the Mac (`stubs/Quickshell/Services/SystemTray`) and a sheet | On the Mac: `out/shots/shell-desktop-extras-*.png` (a white glyph with a blue dot comes out dark on the light bar and white on the dark one, a colored mark stays, a passive item stays out, the menu opens under its item). On tenet: Discover's notifier in the bar in light and dark, its menu opened and closed by pressing the item |
| 11, 2026-11-18 | 2, folders and files | The icon theme's folders (`places/`: plain, nine special ones with a glyph, eleven colors, the Trash), kinds of file (`mimetypes/`: ten kinds under 178 names) and the line icons a theme with "folder" must bring (`actions/`: New Folder and four more), each with a drawing for under 32 px and @2x folders for doubled screens; `tools/gen/lookup.ts` is KDE's rule for a name a theme lacks, and a test over Breeze's names (`tools/gen/breeze-names.txt`) holds that we take nothing we don't mean to. It found that every settings module in KDE's System Settings wore our gear since round 2 (the names `preferences-system` and `preferences-desktop`): taken out. In the stack, a picture that can't be read wears its kind's icon | On the Mac: `dist/icons/sheet.html` (every drawing at 96, 48, 32, 22 and 16, the small ones on light and dark), the stack's sheet with the theme's icons. On tenet: Dolphin (icons at home and in Downloads with a file of each kind, its sidebar, its shortcut menu's color row and Create New), Kate's file dialog (16 px rows and sidebar), the Downloads stack; Dolphin again in the dark scheme and at twice the scale; KDE's System Settings' own module icons after the package was installed |
| 10, 2026-11-18 | 2, app icons | A plain tile under any app icon that has none of its own: `shell/AppTile.qml` (only QtQuick, so KWin's switcher uses it too), in the Dock, Search's app results and ⌘Tab; the KWin module tells the switcher which icon an app wears (`Apps.icon`) | On the Mac: the switcher's sheet with a stand-in for another app's icon. On tenet: Firefox on its tile in the Dock, Search and ⌘Tab (from a test copy), light and dark. Looked at along the way: the Dock on the left and right (the stack and a Dock menu beside it), ⌘Tab's pointer and Q, ⌘Tab in dark |
| The tenet check, 2026-11-18 | Rounds 1 to 9 | Every round installed on tenet and driven on KWin 6.8 and Quickshell 0.3.2. All nine worked. Fixed from that look: ⌘Tab had no blur and named apps by their window's title (a module of ours inside KWin now gives both: `decoration/qml`); the style's menus were see-through by accident (painted as a disabled control) and are now glass on purpose, where KWin blurs behind them; a chosen row in the file dialog was two colors; KDE's push buttons kept their pictures; the Dock's menu overlapped the Dock's glass; a notification stack's peeking card had square corners; the note on showing the HUD by hand was wrong (`call hud -- show volume 45`). The session names our widget style since | On tenet's live session: pictures of each (`spectacle`), keys and clicks through a virtual keyboard and pointer. ⌘Tab's new files ran there from a test copy: a running KWin keeps the layout it loaded, so the installed one shows at the next login |
| 9, 2026-11-18 | 14, the desktop | A right-click on the desktop opens its menu at the pointer (`shell/Wallpaper.qml`, on the Overlay like every menu): New Folder (a script names it as a Mac does and Files is asked to show it) and Change Wallpaper… (Settings' pane) | On the Mac, through the stand-ins: a right press on the sheet's desktop opens the menu at the pointer in light and dark (`out/shots/shell-desktop-context-menu-*.png`); choosing New Folder ran the script and asked Files to show `untitled folder 2` by a well-formed URL. Not run under Quickshell or KWin |
| 8, 2026-11-18 | Tooling, for every shell gap | The shell's own files drawn on the Mac: stand-ins for Quickshell and Plasma (`tools/qmlshot/stubs/`, `stubs.h`), a staged copy of `shell/` with a qmldir for its singletons, `parts/Desk.qml` (the desktop as the shell puts it up) and ten `desktop-*` sheets that open things on it with real pointer and key events. Fixed from the first look: Notification Center's shadows cut by the list's clip, a wrapped card overlapped by the next, the Dock's menus placed from the scene instead of its window | On the Mac: `make shell-shots`, 13 sheets in light and dark, each looked at. The stand-ins are not Quickshell: nothing here has run on it |
| 7, 2026-11-18 | 11, the Dock's right side | Downloads as a stack: `shell/StackGrid.qml` (the grid's picture), `shell/Stack.qml` (reads the folder's newest 24 with `ls -t` and `file`, icons by kind from the icon theme, pictures as themselves), a place on the Overlay, `Popups.toggleStack` | On the Mac: the grid full, part full and empty, light and dark (`out/shots/shell-stack-*.png`). Not run under Quickshell |
| 6, 2026-11-18 | 7, ⌘Tab | A switcher layout of our own in the look-and-feel package (`contents/windowswitcher`): the strip's picture in `SwitcherStrip.qml`, KWin's side in `WindowSwitcher.qml`; kwinrc names it and sets one window an app | On the Mac: the strip with six apps and with fifteen (icons shrink to fit), light and dark (`out/shots/shell-switcher-*.png`); KWin's API read from its sources (TabBoxSwitcher, the model's roles, where a layout is looked for). Not run on KWin |
| 5, 2026-11-18 | 9, the keys' display | `shell/Hud.qml`: a capsule for the volume and brightness keys, fed by Plasma's own calls to `org.kde.osdService` heard on the bus; `tools/qmlshot` and `make shell-shots`, which draw pieces of the shell on the Mac with Qt's real renderer and no window | On the Mac: the panel in six states, light and dark (`out/shots/shell-hud-*.png`), in the Mac's font (no Inter here). The window, the blur and the listening need Quickshell: not run |
| 4, 2026-11-18 | 3, Qt apps' controls | The style's second cut: tabs (segmented for a tab view, a quiet row for a window's own, close buttons on the left under the pointer), group boxes, rows of lists, trees and tables (rounded highlight joining chosen neighbors, gray without the focus), tree arrows, table headers, a pop-up button's choices as a menu, flat toolbars, menu bar items, splitters, the focus ring on checkboxes and radios, a busy bar that moves; new `tab`, `box`, `row` tokens | On the Mac: the gallery in light and dark, each new control looked at, and the busy bar caught moving between two grabs. Over Fusion only; what could differ over Breeze is noted in `CONTEXT.md` |
| 3, 2026-11-18 | 3, Qt apps' controls | A Qt widget style (`style/`, ambrosia-style): a proxy over Breeze drawing twelve kinds of control from the Mac's measured sizes (new `controls` tokens), dialog buttons in the Mac's order, no underlined letters; a gallery that draws them with no display | On the Mac, for real: built against Qt 6.12 and rendered by the gallery in light and dark (`out/shots/style-*.png`), each control and state looked at. Over Fusion only: not yet over Breeze, nor in a real app |
| 2, 2026-11-18 | 2, app icons | The "Ambrosia" icon theme over Breeze: nine app icons drawn in `design/icons.ts` on the tile Files' and Settings' sit on, under the names the installed apps ask for; the pointer moved into it; named by the look-and-feel and the session's GTK defaults; the Dock takes its list of tile icons from the theme | On the Mac: `dist/icons/sheet.html` (each icon at 128, 48, 32 and 20, and in a row at the Dock's size on light and dark glass) and the review site's Iconography chapter; tests for names, links and what Qt's SVG reader can draw. Not on KWin |
| 1, 2026-11-18 | 1, the pointer | The "Ambrosia" pointer theme: 24 shapes drawn in `design/cursors.ts`, generated as Xcursor files, KWin SVGs and CSS; named by the look-and-feel, the session's GTK defaults and the login screen; in the preview and the review site | On the Mac: every shape looked over on `dist/cursors/sheet.html` (light, dark and mid grounds, hotspots marked) and in the review site's Input chapter; tests for the file format, sizes, hotspots on ink and the names apps ask for. Not on KWin: tenet doesn't take this Mac's key yet |
