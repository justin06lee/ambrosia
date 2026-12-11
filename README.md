<div align="center">

<img src="assets/ambrosia.svg" alt="ambrosia" width="330" />

# ambrosia

**A Linux desktop that looks and moves as one thing.**<br>
*Glass, springs, and one design language across every toolkit, on Arch.*

</div>

---

Linux desktops usually look inconsistent because no one owns the whole stack.
Each toolkit, app and theme follows its own rules. ambrosia starts from the
other end. It has one design authority ([`design/DESIGN.md`](design/DESIGN.md)),
one file of design values ([`design/tokens.ts`](design/tokens.ts)), and a
generator that turns those values into a theme for every toolkit. GTK, Qt/KDE,
the shell and font rendering all read the same numbers.

## Status

The design system, the theme generator, a browser preview of the desktop and a
design review site exist. The distro pipeline works end to end: Arch packages,
an Ambrosia session on KWin, our login screen, and an installer image that
boots a live desktop and installs it on UEFI and BIOS computers. A new install
starts behind the mark and a bar that fills, not the kernel's text (a
Plymouth theme; on a system installed before, `sudo pacman -S plymouth &&
sudo /usr/lib/ambrosia/boot-picture`). The shell
works on real hardware: the menu bar with the focused app's own menus (its
About, Settings… and Quit in the menu named for it, as on a Mac), Search
(Super+Space: apps, settings, files and folders, sums), the Dock (drag to
reorder, magnification, a live Trash, Downloads as a stack, apps' counts on red badges), the control center, notification
banners and Notification Center, and a Mac-first keyboard (Command where a
Mac has it). Glass is a compositor effect of our own: each pane blurs and
saturates what is behind it as its material asks, and bends it at the rim;
Files' and Settings' sidebars are panes of it.
Its look still trails the design preview in places.

Six first-party apps are in. Files (a Finder look-alike) has icon, list,
column and gallery views, tabs, Quick Look, Get Info, tags, thumbnails, search by
name and contents, undoable file operations with a progress window, the
Trash, and archives that expand beside themselves when opened, as a Mac's
Archive Utility does it; the windows open at log out, with their tabs, are
there again at the next login, as are TextEdit's documents and Preview's,
and a window of our apps opens where it was last left.
Settings (a System Settings look-alike) has every pane of its plan built on
the system's own services, from Wi-Fi and Bluetooth to Printers &
Scanners, Accessibility and Spotlight (`docs/settings/PLAN.md` says what each
leaves out). Calculator is a Mac's, Basic, Scientific and Programmer: round keys, the sum
shown as it is typed, the keyboard throughout; whole numbers in base 8, 10 or 16 with their bits; the
sums worked out kept in a sidebar; results to as many decimal places as you choose; Convert says a sum
in another unit or currency as you type it, and RPN Mode works on a stack. Preview opens pictures and PDFs: pages
or pictures down a sidebar, zoom, turning, a PDF's table of contents, its
text searched, selected and copied, its links followed, its pages one
or two at a time or all down the window; a picture is
cropped to a selection, resized, flipped, marked up (shapes, arrows, a
sketch by hand, words: ⇧⌘A) and saved, and an inspector (⌘I) says what a
picture or PDF is. TextEdit writes plain text and rich
text with a format bar and a ruler, in RTF a Mac's TextEdit reads and
writes too, in Word's .docx and in LibreOffice's .odt (opened with their
styles, lists, links, tables, pictures and notes; the first change asks
before one is modified in place, as on a Mac), a web page (.html) as
formatted text with its pictures, saved the way a Mac's writes one, a document's properties (File ▸ Show
Properties, ⌥⌘P), File ▸ Open Recent, a Mac's Format menu (Kern, Ligatures, Baseline, Copy and Paste Style and Ruler,
Writing Direction, Hide Ruler, a highlighter, the Spacing and List Options sheets, Styles… with favorites), a paper of its own (File ▸ Page Setup…, ⇧⌘P: size, way up and scale), Insert ▸ Page Break, Select Line… (⌘L), a Mac's View menu (zoom by ⌘0, ⇧⌘. and ⇧⌘,; a white
page in Dark), Format ▸ Prevent Editing, File ▸ Revert To, with links (⌘K), tables (Format ▸ Table… and a Mac's Table
panel: rows and columns, merged cells, borders, fills) and with pictures
and other files in the
text kept as a Mac keeps them (an .rtfd, which Files shows as one
document); it and Notes
mark misspelled words as they are typed and
curl typed quotes. Activity Monitor lists every process on five tabs (CPU, Memory,
Energy, Disk, Network) over a panel about the whole computer, inspects one
and quits one. Font Book shows the computer's typefaces as cards, samples
or a list, a typeface's styles and every character it draws, what its
files say of it, and installs a font file for the user or removes one.
Disk Utility lists the computer's disks and volumes with what is on each,
mounts, unmounts and ejects them, checks and repairs a volume (First Aid),
erases a volume or a whole disk, renames a volume, makes a blank disk image
(⌘N), opens disk images and encrypted volumes.
Notes keeps notes in folders: titles and headings, lists and checklists,
links (⌘K, or a web address as it is typed) and pictures (pasted, dragged
in or attached), tables (⌥⌘T; Tab and Return among the cells, rows and
columns by their handles), pinned notes, search, find and replace,
Recently Deleted;
two clicks on a note open it in a window of its own; each note is a
Markdown file, and one changed by another program shows at once.
Reminders keeps lists of things to do: Today, Scheduled, All, Flagged and
Completed as tiles over your own lists; a reminder has notes, the day and
time it is due, how it comes round again (daily to yearly: ticked, it is
due the next time and leaves a done one behind), a flag and a priority
(its card, or Edit ▸ Mark Due Date
As: ⌘T today, ⌥⌘T tomorrow, ⌘K this weekend, ⌥⌘K next week); a click on
its ring ticks it; several are chosen with ⌘ or ⇧ and changed together;
rows drag into the order you want, onto another reminder to go under it
as a subtask (or ⌘] and ⌘[), and onto a list in the sidebar; a word typed
with a # before it is a tag, and the sidebar's Tags show what has each;
every change can be undone; each list is an iCalendar
file other programs can read. When a reminder falls due a banner says so
and stays: Complete, In an Hour, or a click to open Reminders; its icon
in the Dock wears the count of what is due today, on a red badge, as any
app's does that says a count (and a bar for one that says how far along
it is).
Calendar shows events by day, week, month and year (⌘1 to ⌘4, ⌘T for
today): two clicks on a day or an hour make one, a drag moves it or makes
it longer, its card sets the rest (place, whole days or times, a repeat,
its calendar, an alert, notes); a change to an event that repeats asks
whether it is for this one only or all from here on; ⌘X, ⌘C and ⌘V take an
event up and put it down on the day clicked on; each calendar is an
iCalendar file, and a .ics file opened with Calendar becomes one. An
event's alert comes as a banner that stays (Snooze, or a click to open
Calendar on its day), and Calendar's tile in the Dock says today's date.
Reminders with a day show among the events, each with its circle to tick;
a time written for another time zone shows as it is here; File ▸ Export
writes an event or a calendar as an .ics; its Settings can number the
weeks; by year a click on a day lists what the day holds.
Photos shows the pictures in your Pictures folder where they lie: all of
them as a grid, oldest first, or by months and by years; two clicks or
Space open one large (the arrows go on, Z zooms). A period makes a
favorite, ⌘R turns a picture, ⌘L hides it, ⌘N makes an album of what is
chosen, ⌘I says what took it and how; ⇧⌘I brings pictures in from
elsewhere and ⇧⌘E copies the chosen out. Pictures drag out of it as
copies (to Files, the desktop, another app) and onto an album; a drag
from between them draws a rectangle that chooses; File ▸ Play Slideshow
shows them over the whole screen, one dissolving into the next. The
films in the folder are there too, with their lengths, and play when
opened (Space).
TextEdit, Notes and Preview save and export on a small Save sheet over the
window, as a Mac's (Files' whole panel is one click from it); Preview
exports a picture or a PDF's page as JPEG, PNG, TIFF or PDF, with each
kind's own choices (a JPEG's quality, a page's resolution) and the size
the file will have.
TextEdit, Notes and Preview print (⌘P) through a Print panel of ours on
CUPS, and choose colors and fonts in panels of ours.

## Quick start

```sh
make                       # test, build every theme and the review site, install on Linux
bun run review             # the design review site at http://localhost:4747
make remote-build          # the build gate on tenet, the Arch build box (Mac stays light)
make review-remote         # the review site served from tenet, tunnelled to localhost:4747
make shot-remote           # the mock desktop photographed in headless Firefox on tenet, into out/shots/
make gallery               # the Qt widget style's controls drawn into out/shots/ (needs Qt 6, CMake, Ninja)
make shell-shots           # the shell drawn into out/shots/ with no window on screen: the desktop, menus, panels (needs Qt Quick too)
open preview/index.html    # the mock desktop on its own (xdg-open on Linux)
```

On an Arch machine, the distro builds from the same checkout:

```sh
make package               # ambrosia-keyring, -theme, -shell, -input, -files, -desktop and the rest into out/pkg/
make quickshell            # our Quickshell (with the app menu and popup patches) for the installed Qt
sudo make iso              # the installer image, out/iso/ambrosia-*.iso
tools/vm.sh install        # install the image unattended in a headless VM
tools/vm.sh shot vm.png    # and photograph it
sudo tools/repo-test.sh    # install it in the VM, then pacman -Syu from the hosted repo
```

From the Mac, `make publish` builds the packages on tenet, signs them and
uploads them to Ambrosia's hosted pacman repo (`tools/publish-repo.sh`); the
signing key never leaves the Mac. Installed systems update from that repo:
the installer lists `[ambrosia]` first in their pacman.conf, and
`ambrosia-keyring` trusts its key.

`dd` the image onto a USB drive and boot it (UEFI). It starts a live Ambrosia
desktop and opens the installer, an assistant of our own that asks for a disk,
a name, a password and a time zone and does the rest; the installer needs the
internet (it offers the Wi-Fi networks in reach when there is none). Installing the packages
with `pacman -U` on an existing Arch system adds an "Ambrosia" session to the
login screen instead. `tools/remote.sh <host> <command>` runs a command in the
build box's own git checkout, synced from this one over SSH, and `tools/shot.sh`
photographs the shell on a headless KWin.

`make` needs [bun](https://bun.sh). On Linux it installs the themes for the
current user. Any config file ambrosia didn't write is kept beside it as
`<name>.before-ambrosia`. On other systems it only builds.

In the preview, **D** toggles dark mode, **A** cycles the accent, and
right-clicking a file opens its context menu. You can
also set the starting state in the URL: `?theme=dark&accent=honey&open=cc`
(the `open` value can be `cc` for the control center or `view-menu`).

## The design review site

`bun run review` serves a site for reviewing the design together. It has one
section per chapter of [`design/DESIGN.md`](design/DESIGN.md) and per entry in
[`design/DECISIONS.md`](design/DECISIONS.md). Each section shows the reasoning
and live examples built from the real tokens: the type scale, nested radii,
every accent with its measured contrast, the glass materials with each layer
switchable, the springs plotted and playable, and the desktop preview.

Each section takes a verdict (looks right, change it, discuss) and a notes
thread. With the review server running, these save to `design/review.json` in
the repo. Claude reads that file and replies in the same threads, and replies
appear in the open page within a few seconds. The site reads its text straight
from the two markdown files, so it can't drift from them.

`make build` also writes a static copy to `dist/site/`. Without the server it
keeps verdicts and notes in the browser, and **Copy review** turns them into
markdown you can paste into a chat.

## How it fits together

`design/tokens.ts` holds every value: type scale, 4px spacing grid, concentric
radii, OKLCH colors, glass materials, shadows and spring motion;
`design/cursors.ts` holds every shape the pointer takes, `design/icons.ts`
the app icons and what goes on folders and files, and `design/sounds.ts` the
recipes of the few sounds the desktop makes. `tools/gen`
resolves them once and writes each target from the same resolved model. It
converts colors to gamut-mapped sRGB, derives each accent's text and fill
colors to meet contrast targets, and solves the springs. Because of that,
an accent or a label color is identical in GTK, KDE and the shell.

| Output | For |
|---|---|
| `dist/gtk-4.0/gtk.css` | GTK 4 and libadwaita apps: colors as CSS variables, the controls and the traffic lights, light and dark |
| `dist/gtk-3.0/gtk-{light,dark}.css` | GTK 3 apps on Adwaita: colors, surfaces, the controls and the traffic lights, one file per mode |
| `dist/kde/Ambrosia{Light,Dark}.colors` | Qt and KDE apps |
| `dist/qml/Ambrosia/Theme.qml` | the shell (`import Ambrosia`, then `Theme.color…`) |
| `dist/fontconfig/50-ambrosia.conf` | Inter and JetBrains Mono as system fonts, grayscale AA, slight hinting |
| `dist/environment.d/50-ambrosia-fonts.conf` | FreeType stem darkening, for fuller text; no synthetic bold in Qt |
| `dist/kdecoration/tokens.h` | the KWin window frame (`decoration/`): traffic lights, title, corners, shadow |
| `dist/qstyle/tokens.h` | the Qt widget style (`style/`): the controls' sizes and the colors a palette has no role for |
| `dist/glass/tokens.h` | the glass effect (`glass/effect`): each material's blur as KWin's blur passes take it, its saturation, the law regular and clear are drawn by (gain, knee by the pane's size, lift; whole, and under a tint), the lens a pane is (bevel, depth, index, the size from which it is whole) and the light its rim throws back |
| `dist/icons/Ambrosia/` | the icon theme, over Breeze: our app icons, folders and kinds of file under the names apps ask for, and the pointer (Xcursor files for apps, SVGs for KWin); every other name is a link. `dist/icons/sheet.html` and `dist/cursors/sheet.html` show them all |
| `dist/web/cursors.css`, `icons.css` | the same pointer and app icons for the preview and the review site |
| `dist/web/tokens.css` | the preview and any web surface |
| `dist/tokens.json` | everything resolved, for compositor effects and scripts |

`bun test` checks the spec's rules against the values: label and accent
contrast in both modes, concentric radii, and the spacing grid.

## Layout

```
CONTEXT.md     where things stand and what's next, for picking the work back up
design/        DESIGN.md (the rules), DECISIONS.md (the choices), tokens.ts (the values),
               cursors.ts (the pointer's shapes), icons.ts (app icons, folders, files),
               review.json (review verdicts and notes)
tools/gen/     the generator and its tests
tools/qmlshot/ draws a QML file into a picture with no window on screen; sheets/ lays pieces
               of the shell out, or opens things on the whole desktop (parts/Desk.qml), with
               the shell's own files loaded over stand-ins for Quickshell and Plasma (stubs/);
               make shell-shots
tools/         install.sh (per-user themes), build-iso.sh, vm.sh, shot.sh, remote.sh,
               live.sh (drive and photograph the session logged in on the build box),
               vm-try.sh (a throwaway copy of the test install, for the lock and login screens),
               publish-repo.sh (the hosted repo), repo-test.sh + repo-check.sh (its VM test)
shell/         the shell in QML for Quickshell: wallpaper, the desktop's icons and menu, menu bar (with apps' own
               status items) and menus, Search,
               Dock, control center, notifications, Force Quit, the emoji picker (its list, emoji.js, is written
               by tools/emoji.ts), password prompts (the shell is the polkit agent),
               a new account's welcome (Choose Your Look), the installer's assistant (Installer.qml),
               the volume and brightness keys' display,
               a screenshot's thumbnail in the corner,
               the plain tile under app icons that have none (AppTile.qml)
session/       the Ambrosia session: start script, systemd units, KWin and KDE defaults,
               how windows open and close and Mission Control (kwin-effects/, KWin effects of ours), the
               preview of where a dragged window will tile (kwin-outline/), the margin
               round a tiled window (kwin-scripts/),
               the lock screen (plasma-shell/: the login screen's own file, for KDE's locker),
               GTK's button layout (dconf), the `ambrosia` command and the shell's desktop files,
               what plays one of the sound theme's sounds by name (sound),
               the look-and-feel package with ⌘Tab's app switcher (a KWin switcher layout)
decoration/    the KWin window frame every app gets: a KDecoration3 plugin built on the tokens;
               qml/ is a small QML module for our QML inside KWin (the blur behind ⌘Tab, apps' names and badges)
input/         the session's input method (ambrosia-input, plain C on libwayland): KWin starts it, and the
               shell types into the app in front through it (the emoji picker's choice)
glass/         glass (ambrosia-glass): protocol/ is how a surface names its panes of glass;
               effect/ is the KWin effect that draws behind them, forked from KWin's blur
               (GPL-2.0-or-later, unlike the rest; built for one KWin version);
               qml/ is org.ambrosia.glass, the GlassPane our QML puts where a pane is
style/         the Qt widget style the session names: other apps' buttons, boxes, sliders and menus, over Breeze;
               its gallery draws them all into a picture with no display (make gallery),
               or opens them as a window to use (ambrosia-style-gallery --show); it also brings a
               trackpad's scrolling (kit/scrolling.h) to every app that draws with it, and
               scrolling/ is the QML module that brings it to the shell
files/         Files, Ambrosia's Finder: Qt Quick UI, C++ core, art, benchmarks (bench/);
               it is also every app's Open and Save panel (the desktop portal's file chooser, src/portal.cpp)
               and tools/tenet.sh to build and photograph it on tenet
settings/      Settings, Ambrosia's System Settings: Qt Quick window, C++ core, art
calculator/    Calculator (ambrosia-calculator): the window in QML, its arithmetic in qml/calc.mjs and
               qml/prog.mjs (the Programmer view's), its history in qml/history.mjs, Convert's units
               in qml/units.mjs, RPN Mode in qml/rpn.mjs; each has a test file bun runs
preview-app/   Preview (ambrosia-preview), for pictures and PDFs: the window in QML, PDFs through Qt's PDF
               library (src/document.cpp, src/pages.cpp), its zoom and layout arithmetic in qml/view.mjs,
               which view.test.ts runs under bun (preview/ is the older mock desktop, not this)
textedit/      TextEdit (ambrosia-textedit), plain and rich text: the window in QML, the document through
               src/editor.cpp, RTF read and written by qml/rtf.mjs, which rtf.test.ts runs under bun on
               Cocoa's own samples (samples/), Word's .docx by qml/docx.mjs (docx.test.ts on samples/docx/)
               and OpenDocument's .odt by qml/odt.mjs (odt.test.ts on samples/odt/), both over qml/xml.mjs,
               web pages by qml/html.mjs (html.test.ts on samples/html/, against Cocoa's reading and writing)
               (the zips themselves are src/docx.cpp's); the files a document holds (.rtfd) in src/attachments.cpp,
               its tables in src/tables.cpp
kit/           what our apps share, compiled into each: the About panel, the Settings window and its
               controls (Files' Settings is files/qml/SettingsWindow.qml over src/prefs.cpp), the
               Colors and Fonts panels, the Print panel (printing.cpp asks CUPS), firstshortcut.h,
               which every app's main() calls first, scrolling.h, which it calls next (a
               trackpad's momentum and rubber band in every list; hold.h hears fingers come
               to rest, which stops a glide), placing.h, by which a
               window opens where it was last left, and resume.h, by which the documents open
               at log out are open again at login
activity-monitor/ Activity Monitor (ambrosia-activity-monitor): the window in QML, the kernel read by
               src/sampler.cpp, what the numbers mean and how they are written in qml/monitor.mjs, which
               monitor.test.ts runs under bun
fontbook/      Font Book (ambrosia-fontbook): the windows in QML, the fonts listed through fontconfig and
               their files read with FreeType by src/library.cpp, what is listed and in what words in
               qml/fontbook.mjs, which fontbook.test.ts runs under bun
disk-utility/  Disk Utility (ambrosia-disk-utility): the windows in QML, the disks read from UDisks2 and
               everything done to them through it by src/disks.cpp, what is listed, said and allowed in
               qml/disks.mjs, which disks.test.ts runs under bun
notes/         Notes (ambrosia-notes): the windows in QML (the main one, and a note's own), a note's text kept a note by src/editor.cpp,
               the files by src/store.cpp, the Markdown format and what is listed in qml/notes.mjs,
               which notes.test.ts runs under bun
reminders/     Reminders (ambrosia-reminders): the window in QML, the files by src/store.cpp, iCalendar read and
               written by kit/ical.mjs, the lists, smart lists and headings in qml/reminders.mjs,
               which reminders.test.ts runs under bun
calendar/      Calendar (ambrosia-calendar): the window and its four views in QML, the files by src/store.cpp,
               events, repeats and where each view puts them in qml/calendar.mjs (over kit/ical.mjs and kit/days.mjs),
               which calendar.test.ts runs under bun
photos/        Photos (ambrosia-photos): the window, grid, cards and viewer in QML, the pictures found and kept
               track of by src/library.cpp, a camera's notes by src/shot.cpp (libexif), thumbnails by src/thumbs.cpp,
               dates, layout and keys in qml/photos.mjs, which photos.test.ts runs under bun
docs/GAPS.md   what still tells Ambrosia from a Mac, biggest first, and the rounds closing it
docs/finder/   the Files plan: research, stack, v1 scope, performance targets
docs/settings/ the Settings plan: the panes, their backends, the order of work
packaging/     PKGBUILDs: ambrosia-* and the Quickshell rebuild (with our DBusMenuSource patch),
               the repo's public key (keyring/), the os-release that names the system,
               what switches on the picture while starting up (plymouth/)
iso/           the archiso profile: live desktop, installer (ambrosia-install: the script under
               the shell's assistant, shell/Installer.qml)
preview/       the mock desktop, styled only from dist/web/tokens.css; glass.css is shared
site/          the design review site and its server
assets/        banner, icon and the "nectar" day/night wallpapers
```

## Roadmap

1. **Design system and theme generator.** Done.
2. **Packages and installer image.** First cut done: packages, the session, a
   live image, an unattended-testable installer for UEFI and BIOS computers,
   a login screen of our own, and a hosted, signed package repo installed
   systems update from. Everything after this ships through it.
3. **Shell** on KWin and Quickshell: menu bar, Dock, control center,
   notifications and Search work (first cut); next, matching the preview's
   look. The Mac-first keyboard is in: Super is Command in every app,
   through keyd (`docs/keyboard.md`). Built
   and judged on tenet, the Arch desktop, with a Magic Trackpad.
4. **Compositor**: a KWin effect for glass refraction and window animations on
   the spring tokens. Window frames are done: our own KWin decoration gives
   every app the traffic lights, and GTK's own titlebars match.
5. **Toolkits**: GTK apps' controls (begun: CSS over GTK 3's and GTK 4's
   stock themes draws buttons, fields, checkboxes, switches, sliders,
   menus, tabs and scroll bars from the same tokens, and GTK 3 follows
   dark), and a Qt widget style, which
   is begun (`style/`): push buttons, checkboxes, radio buttons, text
   fields, pop-ups, steppers, sliders, progress and scroll bars, menus,
   tabs, group boxes, the rows and headers of lists, trees and tables, and
   toolbars are drawn as macOS 26 draws them, over Breeze for the rest; it is
   the session's style, and its menus are glass where KWin blurs behind
   them. The
   "Ambrosia" icon theme is begun: the pointer (a Mac's black arrow and white
   hands, a wheel of our own for busy), icons for the apps a new install
   starts with, and folders and kinds of file as Files draws them, over
   Breeze for the rest.
6. **Apps**: the core first-party apps. Open and Save in other apps are
   Files' own panels already, through the desktop portal.
7. **Onboarding**: the installer is an assistant of our own and a new
   account is welcomed; asking Mac-first or Linux-first is still to do. The picture while starting up
   is there already.

Later: an ARM64 build for the Jetson Orin Nano.
