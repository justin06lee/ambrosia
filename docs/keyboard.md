# The Mac-first keyboard

Super is Command. `design/DECISIONS.md` ("Mac-first keyboard") says why and
`design/DESIGN.md` ("Keyboard") what the hands should find; this is what
ships, how it works, and what it doesn't do yet.

## How it works

[keyd](https://github.com/rvaiya/keyd) sits between the keyboards and
everything else (KWin, the login screen, the console), so one layer covers
every app and toolkit. ambrosia-desktop depends on it and carries its config;
the installer enables `keyd.service`. On a system installed before this:
`sudo systemctl enable --now keyd`. **Linux-first is the same switch the other
way** (`sudo systemctl disable --now keyd`): with keyd off nothing is
remapped and nothing else here runs.

- **⌘ held is Ctrl** for the app. `⌘C` reaches it as the `Ctrl+C` its menus
  document, `⇧⌘Z` as `Ctrl+Shift+Z`, a ⌘-click as a Ctrl-click, in any app,
  with nothing to list per app. The menu bar draws an app's `Ctrl` as ⌘ for
  the same reason, as do the menus inside Qt apps (the widget style,
  `macShortcut` in `style/src/style.cpp`), and Files binds `Ctrl` where
  Finder has ⌘. A terminal's menus in the bar are drawn by its own rule
  (below): its `Ctrl+Shift+N` as ⌘N, a `Ctrl` of its own without Shift as ⌃.
- **Ctrl, Shift and the right Alt (AltGr) are untouched,** but for Ctrl
  with an arrow, which is the desktop's as on a Mac (⌃↑ Mission Control;
  the table has the four). `Ctrl+C` still interrupts in a terminal.
- **What ⌘ does that isn't Ctrl is written out** in `/etc/keyd/ambrosia.conf`
  (the layers) and `/usr/share/keyd/ambrosia/` (the system's shortcuts, which
  every layer includes). The tables below are those files.
- **Terminals and Files get their own bindings while they have the keyboard.**
  The shell (`shell/KeyLayer.qml`) knows the focused app; when its kind
  changes it writes one word (`terminal`, `files`, `default`) to the pipe
  `/run/ambrosia-keys`. `ambrosia-keys.service` reads it and runs
  `keyd bind reset …` with the bindings filed under that word in
  `/etc/ambrosia/keys/` or `/usr/share/ambrosia/keys/`. keyd's own socket
  gives whoever can reach it the whole keyboard, so no account is put in the
  `keyd` group: the service runs as a throwaway user that is, and takes
  nothing from the pipe but the name of a file root wrote.

## What ⌘ does

Everywhere:

| Keys | Does | Sent on as |
|---|---|---|
| ⌘ + any key not below | the app's Ctrl shortcut: ⌘C ⌘V ⌘X ⌘Z ⇧⌘Z ⌘A ⌘S ⌘F ⌘N ⌘T ⌘W ⌘Q ⌘, … | Ctrl + the key |
| ⌘Space | Search | Super+Space (the shell's shortcut) |
| ⌘Tab, ⇧⌘Tab | switch apps, forward and back, on a strip of their icons; while it's up ` steps back, ← → move, Q quits the chosen app (every window of it is asked to close) | Alt+Tab, Alt held until ⌘ is let go (KWin's switcher, our layout) |
| ⌘` , ⇧⌘` | the app's next window, and the one before | Alt+` |
| ⌘M | minimize the window | Super+PgDn (KWin's Minimize) |
| ⌘H, ⌥⌘H | hide the app in front, every window of it at once and with no motion; hide every other app. They come back the same way when the app does (the Dock, ⌘Tab), or with the app menu's Show All | Super+Ctrl+Alt+H, Super+Ctrl+Alt+Shift+H (the session's KWin effect, `ambrosia_windows`, holds both) |
| ⌃↑, ⌃↓ | Mission Control: this desktop's windows spread out under a strip of the desktops; the front app's windows spread out, minimized ones too. The same key, Esc or a click beside the windows leaves; ← → ↑ ↓ and Return choose a window | Super+Ctrl+Alt+↑, Super+Ctrl+Alt+↓ (the session's KWin effect, `ambrosia_mission`, holds both) |
| F11 | Show Desktop: every window slides off past the nearest edge; again, or any window brought forward, and they slide back. On a trackpad: the thumb and three fingers spread, and pinched back. | Super+Ctrl+Alt+D (ours, in the windows effect). Apps never see F11: full screen is ⌃⌘F. With the Linux-first keyboard Super+D does the same (KWin's own Show Desktop, turned into ours by the `ambrosia_desktop` script) |
| ⌃←, ⌃→ | the desktop to the left, to the right | Super+Ctrl+←, Super+Ctrl+→ (KWin's own) |
| ⇧⌘3, ⇧⌘4 | picture of the screen, of a part dragged out: saved to the Desktop, its thumbnail in the screen's corner for a moment | Super+Ctrl+Alt+3, Super+Ctrl+Alt+4 (`session/org.ambrosia.screenshot*.desktop`) |
| ⇧⌘5 | the screenshot tool | Print (Spectacle) |
| ⇧⌘[ , ⇧⌘] | the tab before, the tab after (Files' tabs too, which also take ⌃Tab and ⇧⌃Tab; ⌘T makes one there, ⌘W closes it and ⇧⌘W the window, ⇧⌘T shows the tab bar) | Ctrl+PgUp, Ctrl+PgDn |
| ⌃⌘S | in Files, the sidebar away and back (View ▸ Hide Sidebar); ⌥⌘P its path bar, ⌘/ its status bar | Super+Ctrl+S, which the ⌃⌘ layer names (Files takes it as Meta+Ctrl+S); Ctrl+Alt+P; Ctrl+/ |
| ⌃⌘F | full screen and back (the green light does the same; the menu bar and Dock come back at the screen's edges) | Super+Ctrl+F (`session/org.ambrosia.fullscreen.desktop`) |
| ⌃⌘Q | lock the screen | Super+L |
| ⌃⌘Space | the emoji picker: type to search, the arrows and Return to choose; the choice is typed into the app in front | Super+Ctrl+Alt+Space (`session/org.ambrosia.emoji.desktop`; Super+. is still KDE's own picker) |
| ⌥⌘Esc | Force Quit Applications: the apps to choose one from, as the Ambrosia menu's Force Quit… | Super+Ctrl+Alt+Esc (`session/org.ambrosia.force-quit.desktop`) |
| ⇧⌘Q | log out, after asking (left alone for a minute it goes ahead, as a Mac's): the Ambrosia menu's Log Out… | Super+Ctrl+Alt+Shift+Q (`session/org.ambrosia.logout.desktop`) |
| ⇧⌘H, ⇧⌘M | the app's own (Notes' Heading and Monostyled): passed on as they are, not taken for ⌘H and ⌘M with Shift held | Ctrl+Shift+H, Ctrl+Shift+M (`packaging/keyd/command-shift`) |

In every app but a terminal:

| Keys | Does | Sent on as |
|---|---|---|
| ⌘← ⌘→ | start and end of the line (with ⇧, select to it) | Home, End |
| ⌘↑ ⌘↓ | start and end of the document; a web page's top and bottom | Ctrl+Home, Ctrl+End |
| ⌘[ ⌘] | back, forward | Alt+←, Alt+→ |
| ⌥← ⌥→ | by word (with ⇧, select) | Ctrl+←, Ctrl+→ |
| ⌥⌫ ⌥⌦ | delete the word before, after | Ctrl+Backspace, Ctrl+Delete |
| ⌥⌘G | Go to Page…, in Preview | Ctrl+Alt+G |
| ⌘1 ⌘2 ⌘3 | Continuous Scroll, Single Page, Two Pages, in Preview with a PDF | Ctrl+1, Ctrl+2, Ctrl+3 |
| ⌘1 ⌘2 ⌘3 | Basic, Scientific, Programmer, in Calculator | Ctrl+1, Ctrl+2, Ctrl+3 |
| ⌥⌘C | Convert, in Calculator | Ctrl+Alt+C |
| ⌥⌘T | a table, in Notes (Terminal's stand-in no longer opens by it: `session/startambrosia` drops Konsole's Ctrl+Alt+T from the session's copy of its entries) | Ctrl+Alt+T |
| ⌥⌘P | Show Properties, in TextEdit: the Document Properties panel (author, organization, copyright, title, subject, keywords, comment); again to hide it | Ctrl+Alt+P |
| ⇧⌘P | Page Setup…, in TextEdit: the document's paper, which way up it is, and its scale | Ctrl+Shift+P |
| ⌘L | Select Line…, in TextEdit: its panel; a paragraph's number ("12"), a stretch ("3-5"), or so many after or before the cursor ("+2", "-2") | Ctrl+L |
| ⌘R | Hide Ruler and Show Ruler, in TextEdit: the ruler (the format bar over it stays) | Ctrl+R |
| ⌥⌘C, ⌥⌘V | Copy Style and Paste Style, in TextEdit: the characters' whole look where the selection begins, given to another selection | Ctrl+Alt+C, Ctrl+Alt+V |
| ⌃⌘C, ⌃⌘V | Copy Ruler and Paste Ruler, in TextEdit: a paragraph's alignment, indents, tab stops, line height and direction | Super+Ctrl+C, Super+Ctrl+V (the ⌃⌘ layer; TextEdit takes them as Meta+Ctrl) |
| ⌥⌘[, ⌥⌘] | Tighten and Loosen, in TextEdit (Format ▸ Font ▸ Kern): the room between the selection's letters, a 72nd of their size at a time. keyd's ⌥⌘ layer names the two keys: without that they were ⌘'s Back and Forward | Ctrl+Alt+[, Ctrl+Alt+] |
| ⌘0, ⇧⌘., ⇧⌘, | Actual Size, Zoom In and Zoom Out, in TextEdit (View): the text twice as large or half at a step, from a quarter to sixteen times | Ctrl+0, Ctrl+Shift+., Ctrl+Shift+, |
| ⇧⌘S | Duplicate, in TextEdit: a new document, "… copy", with what this one holds | Ctrl+Shift+S |
| Tab, ⇧Tab | in a table in TextEdit (Format ▸ Table…): the next cell, and from the last one the paragraph under the table; the end of the cell before | Tab, Shift+Tab |
| ⌥⌘↑ ⌥⌘↓ ⌥⌘← ⌥⌘→ | in a table of Notes: a row over or under the cursor's, a column before or after it. Passed to every app as Ctrl+Alt with the arrow (keyd's ⌥⌘ layer names them; without it they were ⌘'s line ends or ⌥'s words) | Ctrl+Alt+↑ ↓ ← → (with the Linux-first keyboard Super+Alt+arrows are KWin's window switching, so there it is Ctrl+Alt) |
| Tab, ⇧Tab, Return, ⌥Return | in a table of Notes: the next cell, the one before, the one below (a new row after the last; out of the table from an empty last row), a new line in the cell | the same keys |
| ⌘R | RPN Mode, in Calculator | Ctrl+R |
| ⌃⌘S | Show History, in Calculator (as Files' sidebar: keyd's ⌃⌘ layer names it) | Meta+Ctrl+S |
| ↑ ↓, ⇧↑ ⇧↓, ⌘A | in Calculator's History with a sum chosen: the one above or below, several, all of them | the same keys; Ctrl+A |
| ⌘0 | Notes, in Notes: the main window, brought forward or opened again when it was closed with notes in windows of their own | Ctrl+0 |
| ⌘N, ⇧⌘N, ⌘I | in Reminders: a new reminder (after the chosen one), a new list, the chosen reminder's card (a list's name and color with none chosen) | Ctrl+N, Ctrl+Shift+N, Ctrl+I |
| ⇧⌘C, ⇧⌘F, ⇧⌘H | in Reminders: the chosen reminder done or not, flagged or not; what is done shown or hidden | Ctrl+Shift+C, Ctrl+Shift+F, Ctrl+Shift+H |
| ⌘T, ⌥⌘T, ⌘K, ⌥⌘K, ⌥⇧⌘T, ⌃⌘T | in Reminders, Mark Due Date As: today, tomorrow, this weekend, next week, none; every overdue one to today (keyd's ⌃⌘ layer names T) | Ctrl+T, Ctrl+Alt+T, Ctrl+K, Ctrl+Alt+K, Ctrl+Alt+Shift+T, Meta+Ctrl+T |
| Return, Tab, Esc, ↑ ↓, ⌫ | in Reminders: Return types the chosen reminder's title, and in a title keeps it and starts the next; Tab goes to its notes; Esc ends; the arrows choose (with ⇧: more); ← and → put a reminder's subtasks away and bring them out; Delete removes the chosen ones | the same keys |
| ⌘], ⌘[, ⌘E, ⇧⌘E, ⇧⌘T | in Reminders: the chosen reminders under the one above (subtasks) and out again (keyd's `reminders` layer: elsewhere ⌘[ and ⌘] are Back and Forward); every reminder's subtasks shown, put away; a tag for the chosen reminder | Ctrl+], Ctrl+[, Ctrl+E, Ctrl+Shift+E, Ctrl+Shift+T |
| ⌘A, ⌘X, ⌘C, ⌘V | in Reminders, with no field typed in: every reminder shown chosen; the chosen ones cut or copied as their titles, a line each; each line on the clipboard made a reminder (a # word in it a tag) | Ctrl+A, Ctrl+X, Ctrl+C, Ctrl+V |
| ⌘1, ⌘2, ⌘3, ⌘4 | in Calendar: by Day, Week, Month, Year | Ctrl+1 to Ctrl+4 |
| ⌘←, ⌘→, ⌘T, ⇧⌘T | in Calendar: the day, week, month or year before and after; today; Go to Date… (keyd gives Calendar ⌘ with the arrows as Ctrl, `profiles/calendar`: in one of its fields they move by a word, not to the line's ends) | Ctrl+Left, Ctrl+Right, Ctrl+T, Ctrl+Shift+T |
| ⌘N, ⌥⌘N, ⌘E, ⌘I, ⌘D, ⌘F | in Calendar: a new event, a new calendar, the chosen event's card with its title to type, its card, the same event once more, Search | Ctrl+N, Ctrl+Alt+N, Ctrl+E, Ctrl+I, Ctrl+D, Ctrl+F |
| ⌘X, ⌘C, ⌘V | in Calendar, with no field in use: the chosen event cut or copied (one time round of an event that repeats), and put down on the day last clicked on (none: today where it is in view) at its own time | Ctrl+X, Ctrl+C, Ctrl+V |
| ⇧⌘C, ⌘], ⌘[ | in Calendar: the chosen reminder ticked (or its tick taken away); the chosen event the next time it comes round, and the time before (keyd gives Calendar ⌘[ and ⌘] as Ctrl, `profiles/calendar`: elsewhere they are Back and Forward) | Ctrl+Shift+C, Ctrl+], Ctrl+[ |
| Return, Tab, ⇧Tab, Esc, ⌫ | in Calendar: Return opens the chosen event's card; Tab and ⇧Tab choose the next and the one before; Esc puts the card away, then chooses nothing; ⌫ deletes the chosen event (one that repeats: asked which) | the same keys |
| ⌘N, ⇧⌘I, ⇧⌘E, ⌘I | in Photos: a new album (of what is chosen), Import…, Export…, Info | Ctrl+N, Ctrl+Shift+I, Ctrl+Shift+E, Ctrl+I |
| ⌘R, ⌥⌘R, ⌘L, ⌘A, ⌥⌘A, ⌘C, ⌘F | in Photos: Rotate Left and Right, Hide, Select All, Deselect All, Copy (the files), Search | Ctrl+R, Ctrl+Alt+R, Ctrl+L, Ctrl+A, Ctrl+Alt+A, Ctrl+C, Ctrl+F |
| ⌘+, ⌘−, ⌥T, ⌃⌘S | in Photos: larger and smaller pictures (an open picture zoomed), Aspect Ratio Grid, the sidebar | Ctrl++, Ctrl+-, Alt+T, Meta+Ctrl+S |
| ← → ↑ ↓, Space, Return, Esc, a period, ⌫, ⌘⌫, Z | in Photos: the arrows move the choice (⇧ grows it; with a picture open, the one before and after); Space or Return open the chosen picture large and close it; Esc goes back, then chooses nothing; a period makes favorites; ⌫ deletes (in an album: takes out of it; with ⌘ always to the Trash); Z shows an open picture at its true size and back | the same keys |
| Space, ⌥Space | in Photos, with a film open large: play it and hold it | Space, Alt+Space |
| Space, ← →, Esc | in Photos' slideshow (File ▸ Play Slideshow): hold it and let it go, the picture before and after, end it (⌘W and ⌘. end it too) | the same keys |
| ⌘I | Show Inspector, in Preview: the panel that says what the picture or PDF is | Ctrl+I |
| ⌘K | Crop, in Preview: the picture cut to the part selected by a drag | Ctrl+K |
| ⌘K | Add Link…, in Notes: the selection made a link, or the link the insertion point is in changed; Link…, in TextEdit: the same, on a Mac's Link Destination sheet | Ctrl+K |
| ⇧⌘A | Attach File…, in Notes: pictures chosen and put in the note; Attach Files…, in TextEdit: any files put in a rich document; Show Markup Toolbar, in Preview: the drawing tools under a picture's toolbar | Ctrl+Shift+A |
| ⌘; | Check Document Now, in TextEdit and Notes: the next misspelled word, selected | Ctrl+; |
| ⌥⇧⌘V | Paste and Match Style, in TextEdit: the clipboard's words in the look of the text they land in | Ctrl+Alt+Shift+V |
| ⌘P | Print…, in TextEdit, Notes and Preview: the Print panel over the window (in a KDE app, its own print dialog) | Ctrl+P |
| ⌘, | the app's settings, where it has them on Ctrl+, : Files', TextEdit's and Preview's own Settings windows, and every KDE app's in this session (its kdeglobals moves KDE's "Configure…" there from Ctrl+Shift+,) | Ctrl+, |

In a terminal (any app whose desktop file says `TerminalEmulator`):

| Keys | Does | Sent on as |
|---|---|---|
| ⌘ + a key | the terminal's own shortcut: ⌘C copy, ⌘V paste, ⌘T tab, ⌘N window, ⌘W close, ⌘F find, ⌘K clear, ⌘Q quit, ⌘+ larger, ⌘, settings | Ctrl+Shift + the key |
| ⌘- | smaller text | Ctrl+- |
| ⌘⌫ | clear the line typed so far | Ctrl+U |
| ⌘← ⌘→ | start and end of the line | Home, End |
| ⌥← ⌥→ | by word | Ctrl+←, Ctrl+→ |
| ⌥⌫, ⌥⌦ | delete the word before, after | Alt+Backspace, Alt+D |
| ⌥ + anything else | the shell's Meta, as Terminal's "Use Option as Meta key" | Alt + the key |

In Files, ⌘ with the arrows and the brackets is Files' own (⌘↑ enclosing
folder, ⌘↓ open, ⌘[ back, ⌘] forward): they go on as plain Ctrl.

## An app of your own

- **Which layer an app gets**: `~/.config/ambrosia/keys.json` names it by
  the app's desktop file id, as `{ "org.wezfurlong.wezterm": "terminal",
  "org.kde.kate": "default" }`. Read at once, no restart.
- **An app that ignores ⌘Q** (it has no Quit on Ctrl+Q): name it `"quit"`
  there. ⌘Q then goes to the shell (as Super+Ctrl+Alt+Q,
  `session/org.ambrosia.quit.desktop`, `ambrosia quit`), which asks every
  window of the app to close.
- **A new set of bindings**: a file in `/etc/ambrosia/keys/` named for it,
  one keyd binding a line (`cmd.r = f5`, `cmd.t = C-S-t`), the same file name
  as an app's layer in `keys.json`. A file there with a shipped name
  (`terminal`, `files`) replaces the shipped one.
- **The layers themselves**: `/etc/keyd/ambrosia.conf`, then
  `sudo keyd reload` (`keyd check` reads it for mistakes first). It says how
  to put ⌘ beside the space bar on a PC keyboard.

## What it doesn't do

- **⌘Q and ⌘W are the app's Ctrl+Q and Ctrl+W.** An app with no such
  shortcut ignores them (most Electron apps have no Ctrl+Q) until it is
  named `"quit"` in `keys.json` (above): the shell can't tell by itself
  which apps those are, and an app's own Quit is the better one where it
  has it (it keeps its windows for next time; closing them one by one
  doesn't, and leaves an app that lives in the menu bar running). Files,
  like Finder, has no Quit; the windows it has open when you log out are
  there again, tabs and all, when you log in.
- **⌘Tab walks apps, one window each** (KWin's switcher set to one window
  an app, drawn by the look-and-feel's `windowswitcher`): since round 142
  switching brings every window of the app forward, the listed one on
  top, as a Mac does (the session's windows effect brings the rest), and Q
  while it is up closes every window of the app; H there does nothing
  yet. An icon in the strip wears the app's badge. An app's name there
  is its desktop entry's, the Mac name where it has one (Terminal for
  Konsole; seen in the test VM, 2026-11-28).
  A hidden app is minimized windows to KWin: the Dock shows it no
  differently, and the Dock brings back every window of an app that has
  them all put away, hidden or not.
- **⌘⌫ deletes a word, not the line**: it is the app's Ctrl+Backspace, so
  that in Files it still moves to the Trash. The Mac's would take two
  keystrokes (select to the line's start, delete), which in a list is a
  different, destructive thing.
- **The exceptions are by key position on a US keyboard** (`m`, `h`, `[`,
  `` ` ``…), keyd's way. The rule itself, ⌘ as Ctrl, follows any layout.
- **Shortcuts on Super are out of reach of ⌘**: KWin's Super+arrows (tiling),
  Super+L, Super+W and the rest answer only to what the tables above send.
  Other sessions on the same machine (Plasma) get the same keyboard.
- **⌘C in Konsole with nothing selected does nothing**, as in the Mac's
  Terminal. Konsole's Copy is off until there is a selection, and Konsole
  hands a Ctrl+Shift chord it has no use for to the shell as the plain
  control character (⌘C interrupted the job, ⌘U would clear the line). The
  session's Konsole profiles (`session/konsole/ClearDark.profile` and
  `ClearLight.profile`, the defaults through `/etc/xdg/ambrosia/konsolerc`)
  use a key table of ours
  (`ambrosia.keytab`: Konsole's own, plus Ctrl+Shift with any letter doing
  nothing). A profile of your own gets the same by choosing the "Ambrosia"
  key bindings in its Keyboard page.
- **Some ⌘ chords are Konsole's own**, not Terminal's: ⌘D is Select Mode
  (Esc leaves it), ⌘A, ⌘I and ⌘R watch the tab for activity, silence and
  the prompt, ⌘P prints, ⌘E and ⌘Z maximize and zoom a split view.
- **A terminal the desktop doesn't know as one** (no `TerminalEmulator` in
  its desktop file, or run inside another app) gets ⌘C as Ctrl+C, an
  interrupt. Name it in `keys.json`.
- **The per-app half needs the shell.** At the login screen, on a console,
  or with the shell down, ⌘ is the plain layer. After `keyd reload` or a keyd
  restart the focused app's bindings come back with the next switch of app.
- **Not asked at install yet**: Mac-first is simply on. The question
  (DECISIONS) belongs to onboarding and the switch to Settings › Keyboard.
- **A laptop's trackpad keeps resting while you type**: keys reach libinput
  from keyd's virtual keyboard, which a quirk
  (`/usr/share/libinput/50-ambrosia-keyd.quirks`) marks as the built-in one.
  libinput reports the quirk on keyd's keyboard; not tried on a laptop.

## Checked

In the test VM (2026-11-10), from a fresh install: keyd up with this config;
what it sends for each row of the tables read back with `keyd monitor`, in
the plain layer, a terminal's and Files'; the shell switching the three as
Konsole, Kate and Files took the keyboard; ⌘Space, ⌘Tab held, ⌘M, ⌃⌘F both
ways, ⌃⌘Q, ⌃⌘Space and ⇧⌘4 doing what the tables say; a line copied in Kate
with ⌘A ⌘C and pasted into Konsole with ⌘V. Not driven there: ⌘`, ⇧⌘3 and
⇧⌘5, ⌥⌘Esc's click, ⌘Q, copying a Konsole selection (it needs a mouse drag),
a keyboard that isn't US.

On tenet's own session (2026-11-23), keyd switched on for the test: ⌘H
hid Kate and ⌥⌘H every other app, pressed on a virtual keyboard keyd took
for one. Not pressed there: ⌥⌘Esc and the `quit` layer's ⌘Q, whose chords
the session takes up from their desktop files at the next login.

Also there (2026-11-23), keyd on for the test again: ⌃↑ opened Mission
Control and closed it, ⌃↓ spread Konsole's windows, ⌃→ and ⌃← went to a
second desktop and back.
