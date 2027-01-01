import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Ambrosia
import "nc_calendar.mjs" as NcCal
import "nc_batteries.mjs" as NcBat
import "nc_worldclock.mjs" as NcClock
import "nc_notes.mjs" as NcNotes
import "nc_mail.mjs" as NcMail
import "nc_photos.mjs" as NcPhotos
import "nc_weather.mjs" as NcWeather
import "nc_text.mjs" as NcText
import "focus_schedule.mjs" as FocusSched

// Notification Center, which the clock opens as on macOS 26: a column down
// the right of the screen, on the glass of its cards alone. At the top, the
// Focus state (a click switches Do Not Disturb) and Clear All; then the
// notifications by app, the app heard from last first. An app's several
// notifications stack, the newest on top; a click on the stack spreads it,
// with Show Less and a close for the app's whole group above. Under them,
// the Calendar widget: today and its month. A click on a
// notification runs it; its close (on hover) clears it. It slides in from
// the edge, as the banners do, and scrolls when it's taller than the screen.
Item {
    id: nc
    LayoutMirroring.enabled: Tr.isRtl
    LayoutMirroring.childrenInherit: true

    property bool open: false
    Accessible.role: Accessible.Pane
    Accessible.name: Tr.t("Notification Center")
    // Up while open and while sliding/fading out (when Reduce Motion is on,
    // panel.x stays at 0 and cross-fades via opacity, so panel.x < width must
    // NOT keep Overlay open forever with ghost glass blur panes!).
    readonly property bool shown: open || (Settings.reduceMotion ? panel.opacity > 0 : (slide.running || Math.abs(panel.x) < width))
    // The cards' glass, for the window's blur: only what's in view.
    readonly property Region blurArea: Region {
        regions: {
            nc.revision;
            const list = [];
            if (clearAll.visible) list.push(clearAll.blurArea);
            // Only cards in view: a scrolled-off card's glass isn't drawn.
            const top = flick.mapToItem(null, 0, 0).y, bottom = top + flick.height;
            for (const area of nc.cardAreas()) {
                const at = area.item.mapToItem(null, 0, 0).y;
                if (at < bottom && at + area.item.height > top) list.push(area);
            }
            return list;
        }
    }
    // Which apps' stacks are spread.
    property var spread: Object.create(null)
    // Bumped when anything moves, for the blur regions: they follow an
    // item's own geometry only, not its parents' moving or scrolling.
    property int revision: 0
    property real maxHeight: 600
    property var calChunks: []
    property var hiddenCalendars: []
    property var todayEvents: []
    property var dueReminders: []
    property var batteries: []
    property var recentNotes: []
    property var mailSummary: ({ unreadCount: 0, totalCount: 0, items: [] })
    property var featuredPhotos: []
    property int photoIndex: 0
    readonly property var activePlayer: {
        const list = Mpris.players?.values ?? [];
        return list.find(p => p && p.isPlaying) ?? list[0] ?? null;
    }
    property string weatherRaw: ""
    readonly property var weather: NcWeather.parseWttrJson(weatherRaw, Settings.regionTemperature === "fahrenheit", Settings.clock24, Tr)
    property bool editingWidgets: false
    property int focusGroup: -1
    readonly property string widgetStyle: Settings.iconStyle || "default"
    readonly property string widgetMaterial: widgetStyle === "clear" ? "clear" : "regular"
    function widgetStyleTint(lightAlpha) {
        if (widgetStyle === "dark")
            return Qt.rgba(0.08, 0.08, 0.09, 0.62);
        if (widgetStyle === "clear")
            return Theme.dark ? Qt.rgba(1, 1, 1, 0.05) : Qt.rgba(1, 1, 1, 0.34);
        if (widgetStyle === "tinted")
            return Qt.rgba(Theme.accent.bg.r, Theme.accent.bg.g, Theme.accent.bg.b, Theme.dark ? 0.20 : 0.24);
        return Theme.dark ? Qt.rgba(0.14, 0.14, 0.16, 0.54) : Qt.rgba(0.96, 0.97, 1.0, lightAlpha);
    }
    function widgetVisible(id) {
        if (!widgetShown(id)) return false;
        if (editingWidgets) return true;
        if (id === "calendar" || id === "worldclock") return true;
        if (id === "weather") return weather !== null;
        if (id === "reminders") return dueReminders.length > 0;
        if (id === "batteries") return batteries.length > 0;
        if (id === "notes") return recentNotes.length > 0;
        if (id === "mail") return mailSummary.items.length > 0;
        if (id === "photos") return featuredPhotos.length > 0;
        if (id === "music") return activePlayer !== null;
        return false;
    }

    readonly property var widgetCatalog: [
        { id: "calendar",   name: Tr.t("Calendar"),    detail: Tr.t("Today & Month"),          accent: "#ff3b30" },
        { id: "weather",    name: Tr.t("Weather"),     detail: Tr.t("Current & Hourly"),       accent: "#38a5ff" },
        { id: "reminders",  name: Tr.t("Reminders"),   detail: Tr.t("Due & Overdue"),          accent: "#007aff" },
        { id: "batteries",  name: Tr.t("Batteries"),   detail: Tr.t("Computer & Accessories"), accent: "#34c759" },
        { id: "worldclock", name: Tr.t("World Clock"), detail: Tr.t("4 Cities"),               accent: "#ff9500" },
        { id: "notes",      name: Tr.t("Notes"),       detail: Tr.t("Recent Notes"),           accent: "#f5b800" },
        { id: "mail",       name: Tr.t("Mail"),        detail: Tr.t("Inbox"),                  accent: "#007aff" },
        { id: "photos",     name: Tr.t("Photos"),      detail: Tr.t("Featured Photos"),        accent: "#ff2d55" },
        { id: "music",      name: Tr.t("Music"),       detail: Tr.t("Now Playing"),            accent: "#fa243c" },
    ]
    readonly property var defaultWidgetOrder: ["calendar", "weather", "reminders", "batteries", "worldclock", "notes", "mail", "photos", "music"]
    readonly property var orderedWidgets: {
        const raw = Array.from(Settings.ncWidgetOrder ?? []);
        const valid = defaultWidgetOrder;
        const out = [];
        for (const id of raw) {
            if (valid.includes(id) && !out.includes(id))
                out.push(id);
        }
        for (const id of valid) {
            if (!out.includes(id))
                out.push(id);
        }
        return out;
    }
    readonly property var orderedCatalog: orderedWidgets.map(id => widgetCatalog.find(w => w.id === id)).filter(Boolean)
    function moveWidget(id, delta) {
        const list = orderedWidgets.slice();
        const at = list.indexOf(id);
        const to = at + delta;
        if (at < 0 || to < 0 || to >= list.length)
            return;
        list.splice(at, 1);
        list.splice(to, 0, id);
        Settings.ncWidgetOrder = list;
        nc.moved();
    }
    function resetWidgetOrder() {
        Settings.ncWidgetOrder = defaultWidgetOrder.slice();
        nc.moved();
    }
    function widgetShown(id) {
        return !(Settings.ncHiddenWidgets ?? []).includes(id);
    }
    function toggleWidget(id) {
        const cur = Array.from(Settings.ncHiddenWidgets ?? []);
        Settings.ncHiddenWidgets = cur.includes(id)
            ? cur.filter(x => x !== id)
            : cur.concat([id]);
        nc.moved();
    }

    width: 344
    height: flick.y + flick.height
    visible: shown

    function todayIso() {
        const d = clock.date;
        return String(d.getFullYear()).padStart(4, "0") + "-"
            + String(d.getMonth() + 1).padStart(2, "0") + "-"
            + String(d.getDate()).padStart(2, "0");
    }

    function openWidgetMenu(widgetId, globalY) {
        const meta = widgetCatalog.find(w => w.id === widgetId);
        const name = meta ? meta.name : Tr.t("Widget");
        const items = [];
        if (widgetId === "calendar") {
            items.push({ text: Tr.t("New Event"), action: () => { Popups.close(); Session.run(["ambrosia-calendar", "--new"]); } });
            items.push({ text: Tr.t("Open Calendar"), action: () => { Popups.close(); Session.run(["ambrosia-calendar"]); } });
        } else if (widgetId === "reminders") {
            items.push({ text: Tr.t("New Reminder"), action: () => { Popups.close(); Session.run(["ambrosia-reminders", "--new"]); } });
            items.push({ text: Tr.t("Open Reminders"), action: () => { Popups.close(); Session.run(["ambrosia-reminders"]); } });
        } else if (widgetId === "batteries")
            items.push({ text: Tr.t("Battery Settings…"), action: () => { Popups.close(); Session.settings("battery"); } });
        else if (widgetId === "worldclock") {
            const cur = NcClock.resolveCities(Array.from(Settings.ncWorldClockCities ?? [])).map(c => c.label);
            items.push({ text: Tr.t("Cities (4 Shown)"), submenu: () => NcClock.CITY_PRESETS.map(city => ({
                text: NcClock.cityDisplayName(city, Tr) + " (" + city.label + ")",
                checked: cur.includes(city.label),
                action: () => {
                    const list = NcClock.resolveCities(Array.from(Settings.ncWorldClockCities ?? [])).map(c => c.label);
                    if (list.includes(city.label)) {
                        const rest = list.filter(x => x !== city.label);
                        Settings.ncWorldClockCities = NcClock.resolveCities(rest).map(c => c.label);
                    } else {
                        Settings.ncWorldClockCities = list.slice(0, 3).concat([city.label]);
                    }
                }
            })) });
            items.push({ text: Tr.t("Reset Default Cities"), action: () => { Settings.ncWorldClockCities = ["CUP", "NYC", "LON", "TYO"]; } });
            items.push({ text: Tr.t("Date & Time Settings…"), action: () => { Popups.close(); Session.settings("datetime"); } });
        }
        else if (widgetId === "notes") {
            items.push({ text: Tr.t("Quick Note"), action: () => { Popups.close(); Session.run(["ambrosia-notes", "--quicknote"]); } });
            items.push({ text: Tr.t("New Note"), action: () => { Popups.close(); Session.run(["ambrosia-notes", "--new"]); } });
            items.push({ text: Tr.t("Open Notes"), action: () => { Popups.close(); Session.run(["ambrosia-notes"]); } });
        }
        else if (widgetId === "mail") {
            items.push({ text: Tr.t("New Message"), action: () => { Popups.close(); Session.run(["ambrosia-mail", "--", "mailto:"]); } });
            if (nc.mailSummary.unreadCount > 0)
                items.push({ text: Tr.t("Mark All Inbox Read"), action: () => nc.markMailRead("") });
            items.push({ text: Tr.t("Open Mail"), action: () => { Popups.close(); Apps.activateEntry("org.ambrosia.mail"); } });
        }
        else if (widgetId === "photos") {
            const cur = nc.featuredPhotos[nc.photoIndex];
            if (nc.featuredPhotos.length > 1)
                items.push({ text: Tr.t("Next Featured Photo"), action: () => { if (nc.featuredPhotos.length > 0) nc.photoIndex = (nc.photoIndex + 1) % nc.featuredPhotos.length; } });
            if (cur && cur.path)
                items.push({ text: Tr.t("Set Desktop Picture"), action: () => { Popups.close(); FileKinds.setDesktopPicture(cur.path); } });
            items.push({ text: Tr.t("Open Photos"), action: () => { Popups.close(); Apps.activateEntry("org.ambrosia.photos"); } });
        }
        else if (widgetId === "music") {
            const p = nc.activePlayer;
            if (p) {
                items.push({ text: p.isPlaying ? Tr.t("Pause") : Tr.t("Play"), action: () => p.togglePlaying() });
                if (p.canGoNext)
                    items.push({ text: Tr.t("Next Track"), action: () => p.next() });
                if (p.canGoPrevious)
                    items.push({ text: Tr.t("Previous Track"), action: () => p.previous() });
                items.push({ separator: true });
            }
            items.push({ text: Tr.t("Open Music"), action: () => { Popups.close(); Apps.activateEntry("org.ambrosia.music"); } });
        }
        else if (widgetId === "weather") {
            const isF = Settings.regionTemperature === "fahrenheit";
            const curLoc = (Settings.ncWeatherLocation || "").trim();
            const setCity = (city) => {
                Settings.ncWeatherLocation = city;
                weatherForceReader.running = false;
                weatherForceReader.running = true;
            };
            const presets = ["Cupertino", "San Francisco", "New York", "London", "Seoul", "Tokyo", "Sydney"];
            items.push({ text: Tr.t("Location"), submenu: () => {
                const sub = [
                    { text: Tr.t("Current Location"), checked: curLoc === "", action: () => setCity("") },
                    { separator: true },
                ];
                for (let i = 0; i < presets.length; i++) {
                    const c = presets[i];
                    sub.push({ text: c, checked: curLoc.toLowerCase() === c.toLowerCase(), action: () => setCity(c) });
                }
                sub.push({ separator: true });
                sub.push({ text: Tr.t("Custom Location…"), action: () => Popups.confirm(Popups.screen ?? Quickshell.screens[0], {
                    glyph: "search",
                    title: Tr.t("Weather Location"),
                    text: Tr.t("Enter a city name or postal code. Leave blank to use your current location."),
                    placeholder: Tr.t("City name (e.g. Seoul)"),
                    initial: curLoc,
                    password: true,
                    shown: true,
                    accept: Tr.t("Set Location"),
                    action: val => setCity(String(val || "").trim()),
                }) });
                return sub;
            } });
            items.push({ text: isF ? Tr.t("Switch to Celsius (°C)") : Tr.t("Switch to Fahrenheit (°F)"), action: () => { Settings.regionTemperature = isF ? "celsius" : "fahrenheit"; } });
            items.push({ text: Tr.t("Refresh Weather"), action: () => { if (!weatherForceReader.running) weatherForceReader.running = true; } });
            items.push({ text: Tr.t("Language & Region Settings…"), action: () => { Popups.close(); Session.settings("language"); } });
        }
        items.push({ separator: true });
        const idx = orderedWidgets.indexOf(widgetId);
        if (idx > 0)
            items.push({ text: Tr.t("Move Up"), action: () => nc.moveWidget(widgetId, -1) });
        if (idx >= 0 && idx < orderedWidgets.length - 1)
            items.push({ text: Tr.t("Move Down"), action: () => nc.moveWidget(widgetId, 1) });
        items.push({ text: Tr.t("Reset Widget Order"), action: () => nc.resetWidgetOrder() });
        items.push({ separator: true });
        items.push({ text: Tr.t("Edit Widgets…"), action: () => Popups.openEditWidgets(Popups.screen ?? Quickshell.screens[0]) });
        items.push({ text: Tr.fmt("Remove “%1”", name), action: () => nc.toggleWidget(widgetId) });
        const screen = Popups.screen ?? (Quickshell.screens && Quickshell.screens.length > 0 ? Quickshell.screens[0] : null);
        if (!screen) return;
        Popups.openMenu(screen, "nc-widget-" + widgetId, items,
            Math.max(8, screen.width - 240),
            Math.max(8, Math.min(globalY, Math.max(8, screen.height - 260))));
    }

    function jumpFocus(first) {
        const count = NotificationStore.groups.length;
        if (count === 0) { focusGroup = -1; return; }
        focusGroup = first ? 0 : count - 1;
        const item = groups.itemAt(focusGroup);
        if (item && flick.height > 0) {
            if (first) flick.contentY = 0;
            else flick.contentY = Math.max(0, Math.min(flick.contentHeight - flick.height, item.y + item.height - flick.height + 12));
        }
    }

    function moveFocus(delta) {
        const count = NotificationStore.groups.length;
        if (count === 0) {
            focusGroup = -1;
            return;
        }
        if (focusGroup < 0) {
            focusGroup = delta >= 0 ? 0 : count - 1;
        } else {
            focusGroup = (focusGroup + delta + count) % count;
        }
        const item = groups.itemAt(focusGroup);
        if (item && flick.height > 0) {
            const top = item.y;
            const bottom = item.y + item.height;
            if (top < flick.contentY)
                flick.contentY = Math.max(0, top - 8);
            else if (bottom > flick.contentY + flick.height)
                flick.contentY = Math.min(Math.max(0, flick.contentHeight - flick.height), bottom - flick.height + 12);
        }
    }
    function expandFocused(expand) {
        const g = NotificationStore.groups[focusGroup];
        if (!g || g.records.length < 2 || !g.app || g.app === "__proto__" || g.app === "constructor" || g.app === "prototype") return;
        const next = Object.assign(Object.create(null), spread);
        if (expand) next[g.app] = true;
        else delete next[g.app];
        spread = next;
    }
    function activateFocused() {
        const g = NotificationStore.groups[focusGroup];
        if (!g || g.records.length === 0) return;
        if (g.records.length > 1 && !(g.app && Object.prototype.hasOwnProperty.call(spread, g.app) && spread[g.app])) {
            expandFocused(true);
            return;
        }
        NotificationStore.open(g.records[0]);
    }
    function dismissFocused() {
        const g = NotificationStore.groups[focusGroup];
        if (!g || g.records.length === 0) return;
        const isSpread = g.app && Object.prototype.hasOwnProperty.call(spread, g.app) && spread[g.app];
        if (g.records.length > 1 && !isSpread)
            NotificationStore.clearApp(g.app);
        else
            NotificationStore.dismissOne(g.records[0]);
        const nextCount = NotificationStore.groups.length;
        if (nextCount === 0) focusGroup = -1;
        else if (focusGroup >= nextCount) focusGroup = nextCount - 1;
    }
    function handleEscape() {
        if (editingWidgets) {
            editingWidgets = false;
            return true;
        }
        return false;
    }

    onOpenChanged: {
        if (!open) {
            spread = ({});
            editingWidgets = false;
            focusGroup = -1;
        } else {
            if (Popups.ncEditWidgets) {
                editingWidgets = true;
                Popups.ncEditWidgets = false;
            }
            if (!calReader.running) calReader.running = true;
            if (!remReader.running) remReader.running = true;
            if (!batReader.running) batReader.running = true;
            if (!notesReader.running) notesReader.running = true;
            if (!mailReader.running && nc.widgetShown("mail")) mailReader.running = true;
            if (!photosReader.running && nc.widgetShown("photos")) photosReader.running = true;
            if (!weatherReader.running && nc.widgetShown("weather")) weatherReader.running = true;
        }
    }

    Process {
        id: batReader
        command: ["sh", "-c", "command -v upower >/dev/null 2>&1 && upower -d 2>/dev/null || true"]
        stdout: StdioCollector {
            onStreamFinished: {
                nc.batteries = NcBat.parseUpowerDump(text, Tr);
            }
        }
    }

    FileView {
        id: calConf
        path: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/ambrosia/calendar.conf"
        watchChanges: true
        printErrors: false
        onLoaded: {
            const raw = text();
            nc.hiddenCalendars = (raw && raw.length <= (1 << 20)) ? NcCal.parseHiddenCalendars(raw) : [];
            nc.todayEvents = NcCal.parseTodayEvents(nc.calChunks, nc.todayIso(), Settings.clock24, nc.hiddenCalendars, Tr);
        }
        onFileChanged: reload()
    }
    Process {
        id: calReader
        command: ["sh", "-c", 'dir="${XDG_DATA_HOME:-$HOME/.local/share}/ambrosia/calendars"; [ -d "$dir" ] || exit 0; for f in "$dir"/*.ics; do [ -f "$f" ] && [ ! -L "$f" ] && [ -r "$f" ] || continue; b=$(basename -- "$f" .ics); printf "X-AMBROSIA-CALID:%s\\n" "$b"; head -c 4194304 -- "$f"; printf "\\n---AMBROSIA-ICS-SPLIT---\\n"; done']
        stdout: StdioCollector {
            onStreamFinished: {
                const chunks = text.split("\n---AMBROSIA-ICS-SPLIT---\n").filter(s => s.trim() !== "");
                nc.calChunks = chunks;
                nc.todayEvents = NcCal.parseTodayEvents(chunks, nc.todayIso(), Settings.clock24, nc.hiddenCalendars, Tr);
            }
        }
    }
    Process {
        id: remReader
        command: ["sh", "-c", 'dir="${XDG_DATA_HOME:-$HOME/.local/share}/ambrosia/reminders"; [ -d "$dir" ] || exit 0; for f in "$dir"/*.ics; do [ -f "$f" ] && [ ! -L "$f" ] && [ -r "$f" ] || continue; printf "X-AMBROSIA-FILE:%s\\n" "$f"; head -c 4194304 -- "$f"; printf "\\n---AMBROSIA-ICS-SPLIT---\\n"; done']
        stdout: StdioCollector {
            onStreamFinished: {
                const chunks = text.split("\n---AMBROSIA-ICS-SPLIT---\n").filter(s => s.trim() !== "");
                nc.dueReminders = NcCal.parseDueReminders(chunks, nc.todayIso(), Settings.clock24);
            }
        }
    }
    function completeReminder(item) {
        if (!item) return;
        nc.dueReminders = nc.dueReminders.filter(r => !(r.uid && item.uid ? r.uid === item.uid : (r.title === item.title && r.dueDate === item.dueDate)));
        if (Settings.uiSoundEffects) Session.sound("complete");
        if (!item.file || !item.uid)
            return;
        const stamp = new Date().toISOString().replace(/[-:]/g, "").replace(/\.\d+Z$/, "Z");
        Quickshell.execDetached(["python3", "-c",
            'import os, sys, time\n'
            + 'path, uid, stamp = sys.argv[1], sys.argv[2], sys.argv[3]\n'
            + 'xdg = os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share")\n'
            + 'rdir = os.path.realpath(os.path.join(xdg, "ambrosia", "reminders"))\n'
            + 'realp = os.path.realpath(path)\n'
            + 'if os.path.dirname(realp) != rdir or not realp.endswith(".ics"): raise SystemExit(0)\n'
            + 'if not os.path.isfile(path) or os.path.islink(path) or os.path.getsize(path) > 16 * 1024 * 1024: raise SystemExit(0)\n'
            + 'with open(path, "r", encoding="utf-8") as rf: txt = rf.read()\n'
            + 'eol = "\\r\\n" if "\\r\\n" in txt else "\\n"\n'
            + 'lines = txt.splitlines()\n'
            + 'out, block, in_t, alarm_d, match = [], [], False, 0, False\n'
            + 'for ln in lines:\n'
            + '  up = ln.strip().upper()\n'
            + '  if up == "BEGIN:VTODO": in_t, alarm_d, block, match = True, 0, [ln], False\n'
            + '  elif up == "END:VTODO" and in_t:\n'
            + '    if match:\n'
            + '      hs = hc = hp = hm = False\n'
            + '      upd, sub_a = [], 0\n'
            + '      for b in block:\n'
            + '        bu = b.strip().upper()\n'
            + '        if bu == "BEGIN:VALARM": sub_a += 1; upd.append(b); continue\n'
            + '        if bu == "END:VALARM" and sub_a > 0: sub_a -= 1; upd.append(b); continue\n'
            + '        if sub_a == 0 and (bu.startswith("STATUS:") or bu.startswith("STATUS;")): hs = True; upd.append("STATUS:COMPLETED")\n'
            + '        elif sub_a == 0 and (bu.startswith("COMPLETED:") or bu.startswith("COMPLETED;")): hc = True; upd.append("COMPLETED:" + stamp)\n'
            + '        elif sub_a == 0 and (bu.startswith("PERCENT-COMPLETE:") or bu.startswith("PERCENT-COMPLETE;")): hp = True; upd.append("PERCENT-COMPLETE:100")\n'
            + '        elif sub_a == 0 and (bu.startswith("LAST-MODIFIED:") or bu.startswith("LAST-MODIFIED;")): hm = True; upd.append("LAST-MODIFIED:" + stamp)\n'
            + '        else: upd.append(b)\n'
            + '      if not hs: upd.append("STATUS:COMPLETED")\n'
            + '      if not hc: upd.append("COMPLETED:" + stamp)\n'
            + '      if not hp: upd.append("PERCENT-COMPLETE:100")\n'
            + '      if not hm: upd.append("LAST-MODIFIED:" + stamp)\n'
            + '      out.extend(upd)\n'
            + '    else: out.extend(block)\n'
            + '    out.append(ln); in_t, alarm_d, block = False, 0, []\n'
            + '  elif in_t:\n'
            + '    if up == "BEGIN:VALARM": alarm_d += 1\n'
            + '    elif up == "END:VALARM" and alarm_d > 0: alarm_d -= 1\n'
            + '    elif alarm_d == 0 and (up.startswith("UID:") or up.startswith("UID;")) and ":" in ln and ln.split(":", 1)[1].strip() == uid: match = True\n'
            + '    block.append(ln)\n'
            + '  else: out.append(ln)\n'
            + 'tmp = os.path.join(os.path.dirname(path) or ".", f".{os.path.basename(path)}.{os.getpid()}.{time.time_ns()}.tmp")\n'
            + 'try:\n'
            + '  with open(tmp, "w", encoding="utf-8") as wf: wf.write(eol.join(out) + eol)\n'
            + '  os.replace(tmp, path)\n'
            + 'except Exception:\n'
            + '  try:\n'
            + '    if os.path.lexists(tmp): os.remove(tmp)\n'
            + '  except OSError: pass\n'
            + '  raise\n',
            item.file, item.uid, stamp]);
        nc.moved();
    }
    Process {
        id: notesReader
        command: ["python3", "-c",
            'import os, re\n'
            + 'xdg = os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share")\n'
            + 'ndir = os.path.join(xdg, "ambrosia", "notes")\n'
            + 'if not os.path.isdir(ndir): raise SystemExit(0)\n'
            + 'rows = []\n'
            + 'for root, dirs, files in os.walk(ndir):\n'
            + '    dirs[:] = [d for d in dirs if not d.startswith(".") and not os.path.islink(os.path.join(root, d))]\n'
            + '    rel = os.path.relpath(root, ndir)\n'
            + '    folder = "Notes" if rel == "." else rel\n'
            + '    for fn in files:\n'
            + '        if not fn.endswith(".md"): continue\n'
            + '        p = os.path.join(root, fn)\n'
            + '        if "\\t" in p or "\\n" in p or "\\r" in p or os.path.islink(p) or not os.path.isfile(p): continue\n'
            + '        try:\n'
            + '            mt = int(os.path.getmtime(p))\n'
            + '            with open(p, "r", encoding="utf-8", errors="ignore") as f: txt = f.read(4096)\n'
            + '        except Exception: continue\n'
            + '        title, body, locked, deleted = "", txt, False, False\n'
            + '        if txt.startswith("---"):\n'
            + '            end = txt.find("\\n---", 3)\n'
            + '            if end > 0:\n'
            + '                hdr = txt[3:end]\n'
            + '                if re.search(r"^deleted:\\s*\\S+", hdr, re.M): deleted = True\n'
            + '                if re.search(r"^locked:\\s*true\\b", hdr, re.M): locked = True\n'
            + '                m = re.search(r"^lock-title:\\s*(.+)$", hdr, re.M)\n'
            + '                if m: title = m.group(1).strip()\n'
            + '                body = txt[end+4:]\n'
            + '        if deleted: continue\n'
            + '        if locked:\n'
            + '            title = title or "Locked Note"\n'
            + '            snippet = "Locked"\n'
            + '        else:\n'
            + '            lines = [ln.lstrip("#*- ").strip() for ln in body.splitlines() if ln.strip()]\n'
            + '            if not title and lines: title = lines[0]\n'
            + '            snippet = lines[1] if len(lines) > 1 else ""\n'
            + '        if title:\n'
            + '            clean = lambda s: s.replace("\\r", " ").replace("\\t", " ").replace("\\n", " ")[:90]\n'
            + '            rows.append((mt, f"{mt}\\t{clean(folder)}\\t{clean(title)}\\t{clean(snippet)}\\t{p}"))\n'
            + '            if len(rows) >= 500: break\n'
            + '    if len(rows) >= 500: break\n'
            + 'rows.sort(key=lambda r: r[0], reverse=True)\n'
            + 'for _, ln in rows[:6]: print(ln)\n']
        stdout: StdioCollector {
            onStreamFinished: {
                nc.recentNotes = NcNotes.parseRecentNotes(text, 3, clock.date, Settings.clock24, Tr);
            }
        }
    }
    Process {
        id: mailReader
        command: ["sh", "-c", 'base="${XDG_DATA_HOME:-$HOME/.local/share}"; for f in "$base/ambrosia/ambrosia-mail/messages.json" "$base/ambrosia-mail/messages.json" "$base/ambrosia/mail/messages.json"; do if [ -f "$f" ]; then head -c 8388608 -- "$f"; break; fi; done']
        stdout: StdioCollector {
            onStreamFinished: {
                nc.mailSummary = NcMail.parseInboxSummary(text, 3, clock.date, Settings.clock24, Tr);
            }
        }
    }
    function markMailRead(msgId) {
        nc.mailSummary = NcMail.applyMarkReadSummary(nc.mailSummary, msgId);
        if (Settings.uiSoundEffects) Session.sound("complete");
        Quickshell.execDetached(["python3", "-c",
            'import json, os, sys\n'
            + 'mid = sys.argv[1]\n'
            + 'base = os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share")\n'
            + 'cands = [os.path.join(base, "ambrosia", "ambrosia-mail", "messages.json"), os.path.join(base, "ambrosia-mail", "messages.json"), os.path.join(base, "ambrosia", "mail", "messages.json")]\n'
            + 'path = next((p for p in cands if os.path.isfile(p) and not os.path.islink(p)), "")\n'
            + 'if not path or os.path.getsize(path) > 16 * 1024 * 1024: raise SystemExit(0)\n'
            + 'try:\n'
            + '  with open(path, "r", encoding="utf-8") as rf: data = json.load(rf)\n'
            + 'except Exception: raise SystemExit(0)\n'
            + 'if not isinstance(data, list): raise SystemExit(0)\n'
            + 'changed = False\n'
            + 'for m in data:\n'
            + '  if not isinstance(m, dict): continue\n'
            + '  if str(m.get("mailbox", "")).lower() != "inbox": continue\n'
            + '  if (not mid or str(m.get("id", "")) == mid) and m.get("read") is False:\n'
            + '    m["read"] = True\n'
            + '    changed = True\n'
            + 'if changed:\n'
            + '  tmp = os.path.join(os.path.dirname(path) or ".", f".{os.path.basename(path)}.{os.getpid()}.tmp")\n'
            + '  try:\n'
            + '    with open(tmp, "w", encoding="utf-8") as wf: wf.write(json.dumps(data, indent=4))\n'
            + '    os.replace(tmp, path)\n'
            + '  except Exception:\n'
            + '    try:\n'
            + '      if os.path.exists(tmp): os.remove(tmp)\n'
            + '    except OSError: pass\n'
            + '    raise\n',
            String(msgId || "")]);
    }
    Process {
        id: photosReader
        command: ["python3", "-c",
            'import json, os, re\n'
            + 'cfg = os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config")\n'
            + 'pconf = os.path.join(cfg, "ambrosia", "photos.conf")\n'
            + 'if os.path.isfile(pconf) and not os.path.islink(pconf):\n'
            + '    try:\n'
            + '        with open(pconf, "r", encoding="utf-8", errors="ignore") as cf:\n'
            + '            if re.search(r"^featuredContent\\s*=\\s*false\\b", cf.read(65536), re.M | re.I): raise SystemExit(0)\n'
            + '    except SystemExit: raise\n'
            + '    except Exception: pass\n'
            + 'pdir = os.path.expanduser("~/Pictures")\n'
            + 'if not os.path.isdir(pdir): raise SystemExit(0)\n'
            + 'xdg = os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share")\n'
            + 'hidden = set()\n'
            + 'for lp in (os.path.join(xdg, "ambrosia", "photos", "library.json"), os.path.join(pdir, ".photos", "library.json")):\n'
            + '    if os.path.isfile(lp) and not os.path.islink(lp) and os.path.getsize(lp) <= 32 * 1024 * 1024:\n'
            + '        try:\n'
            + '            with open(lp, "r", encoding="utf-8", errors="ignore") as lf: d = json.load(lf)\n'
            + '            if isinstance(d, dict) and isinstance(d.get("hidden"), list):\n'
            + '                for h in d["hidden"]:\n'
            + '                    if isinstance(h, str) and h: hidden.add(h)\n'
            + '        except Exception: pass\n'
            + 'exts = {".jpg", ".jpeg", ".png", ".webp", ".heic", ".heif", ".avif", ".jxl"}\n'
            + 'rows = []\n'
            + 'for root, dirs, files in os.walk(pdir):\n'
            + '    rel = os.path.relpath(root, pdir)\n'
            + '    depth = 0 if rel == "." else rel.count(os.sep) + 1\n'
            + '    if depth >= 6: dirs[:] = []\n'
            + '    else: dirs[:] = [d for d in dirs if not d.startswith(".") and not os.path.islink(os.path.join(root, d))]\n'
            + '    folder = "Pictures" if rel == "." else rel.split(os.sep)[-1]\n'
            + '    for fn in files:\n'
            + '        if os.path.splitext(fn)[1].lower() not in exts: continue\n'
            + '        p = os.path.join(root, fn)\n'
            + '        if "\\t" in p or "\\n" in p or "\\r" in p or os.path.islink(p) or not os.path.isfile(p): continue\n'
            + '        if p in hidden or os.path.relpath(p, pdir) in hidden: continue\n'
            + '        try: mt = int(os.path.getmtime(p))\n'
            + '        except Exception: continue\n'
            + '        rows.append((mt, f"{mt}\\t{folder}\\t{fn}\\t{p}"))\n'
            + '        if len(rows) >= 2000: break\n'
            + '    if len(rows) >= 2000: break\n'
            + 'rows.sort(key=lambda r: r[0], reverse=True)\n'
            + 'for _, ln in rows[:12]: print(ln)\n']
        stdout: StdioCollector {
            onStreamFinished: {
                const parsed = NcPhotos.parseFeaturedPhotos(text, 12, Tr);
                nc.featuredPhotos = parsed;
                if (parsed.length > 0 && nc.photoIndex >= parsed.length)
                    nc.photoIndex = NcPhotos.dailyFeaturedIndex(parsed.length, clock.date);
                else if (parsed.length > 0 && nc.photoIndex === 0)
                    nc.photoIndex = NcPhotos.dailyFeaturedIndex(parsed.length, clock.date);
            }
        }
    }

    readonly property string weatherUrl: {
        const loc = (Settings.ncWeatherLocation || "").trim();
        return "https://wttr.in/" + (loc ? encodeURIComponent(loc) : "") + "?format=j1";
    }

    Process {
        id: weatherReader
        command: ["sh", "-c", 'url="$1"; c="${XDG_CACHE_HOME:-$HOME/.cache}/ambrosia/weather.json"; lc="${c}.url"; mkdir -p "$(dirname "$c")"; if [ -s "$c" ] && [ -f "$lc" ] && [ "$(cat -- "$lc" 2>/dev/null)" = "$url" ] && [ -n "$(find "$c" -mmin -15 2>/dev/null)" ]; then cat -- "$c"; exit 0; fi; tmp="$(dirname "$c")/.weather.$$.tmp"; if command -v curl >/dev/null 2>&1 && curl -fsS --proto =https --max-redirs 0 --max-time 4 --max-filesize 2097152 "$url" -o "$tmp" 2>/dev/null; then mv -f -- "$tmp" "$c"; printf "%s" "$url" > "$lc"; cat -- "$c"; else rm -f -- "$tmp"; if [ -s "$c" ] && [ -f "$lc" ] && [ "$(cat -- "$lc" 2>/dev/null)" = "$url" ]; then cat -- "$c"; fi; fi', "sh", nc.weatherUrl]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim() !== "") nc.weatherRaw = text;
            }
        }
    }
    Process {
        id: weatherForceReader
        command: ["sh", "-c", 'url="$1"; c="${XDG_CACHE_HOME:-$HOME/.cache}/ambrosia/weather.json"; mkdir -p "$(dirname "$c")"; tmp="$(dirname "$c")/.weather.$$.tmp"; if command -v curl >/dev/null 2>&1 && curl -fsS --proto =https --max-redirs 0 --max-time 5 --max-filesize 2097152 "$url" -o "$tmp" 2>/dev/null; then mv -f -- "$tmp" "$c"; cat -- "$c"; else rm -f -- "$tmp"; fi', "sh", nc.weatherUrl]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim() !== "") nc.weatherRaw = text;
            }
        }
    }

    function cardAreas() {
        const list = [];
        if (liveTimerCard.visible) list.push(liveTimerCard.blurArea);
        if (activeFocusPill.visible) list.push(activeFocusPill.blurArea);
        for (let i = 0; i < groups.count; i++) {
            const group = groups.itemAt(i);
            if (group) list.push(...group.areas);
        }
        for (let i = 0; i < widgetSlots.count; i++) {
            const slot = widgetSlots.itemAt(i);
            if (slot && slot.visible && slot.item && slot.item.blurArea)
                list.push(slot.item.blurArea);
        }
        if (widgetGallery.visible) list.push(widgetGallery.blurArea);
        if (editWidgetsPill.visible) list.push(editWidgetsPill.blurArea);
        return list;
    }
    function moved() {
        revision++;
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
        enabled: nc.open
    }

    // Slides in from past the screen's edge.
    Item {
        id: panel
        width: parent.width
        height: parent.height
        x: (nc.open || Settings.reduceMotion) ? 0 : (Tr.isRtl ? -(nc.width + Theme.space.s6) : (nc.width + Theme.space.s6))
        opacity: nc.open ? 1 : 0
        onXChanged: nc.moved()
        Behavior on x {
            NumberAnimation {
                id: slide
                duration: Settings.reduceMotion ? 0 : (nc.open ? Theme.spring.smooth.duration : Theme.exit.smooth.duration)
                easing.type: Easing.OutQuart
            }
        }
        Behavior on opacity { NumberAnimation { duration: Settings.reduceMotion ? 0 : (nc.open ? Theme.fade.base : Theme.fade.fast) } }

        Flickable {
            id: flick
            // Room above for the close buttons, which stand out past a card's
            // corner, and to the sides and below for the cards' shadows: cut
            // any closer, their edge shows as a straight line.
            readonly property int bleed: Theme.space.s12
            y: -8
            x: -bleed
            width: parent.width + bleed + Theme.space.s2
            height: Math.min(column.height + 8 + bleed, Math.max(0, nc.maxHeight - y))
            contentHeight: column.height + 8 + bleed
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            interactive: contentHeight > height
            onContentYChanged: nc.moved()

            Column {
                id: column
                x: flick.bleed
                y: 8
                width: nc.width
                spacing: Theme.space.s2
                onHeightChanged: nc.moved()
                onYChanged: nc.moved()

                // macOS 27 Live Activity Timer card (only shown while a Spotlight countdown timer is active).
                Item {
                    id: liveTimerCard
                    visible: Timers.active
                    width: nc.width
                    height: visible ? 76 : 0
                    readonly property Region blurArea: Region { item: liveTimerCard; radius: 22 }
                    readonly property real progress: Timers.totalSeconds > 0 ? Math.max(0, Math.min(1, Timers.remainingSeconds / Timers.totalSeconds)) : 0
                    onVisibleChanged: nc.moved()

                    Glass {
                        anchors.fill: parent
                        material: "regular"
                        radius: 22
                        tint: Theme.dark ? Qt.rgba(0.14, 0.14, 0.16, 0.54) : Qt.rgba(0.96, 0.97, 1.0, 0.58)
                        rimColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.34) : Qt.rgba(1, 1, 1, 0.88)
                        edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)
                        shadow: Theme.color.shadow.popover
                        ring: true
                    }

                    // Amber clock disc
                    Rectangle {
                        id: timerDisc
                        anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
                        width: 40
                        height: 40
                        radius: 20
                        color: Timers.paused ? Qt.rgba(1, 0.62, 0.04, 0.35) : "#ff9f0a"
                        Icon {
                            anchors.centerIn: parent
                            name: "clock"
                            size: 20
                            color: "#ffffff"
                        }
                    }

                    Column {
                        anchors { left: timerDisc.right; leftMargin: 12; right: timerCtrls.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        spacing: 1
                        Label {
                            width: parent.width
                            horizontalAlignment: Text.AlignLeft
                            elide: Text.ElideRight
                            text: (Timers.label !== "" ? Timers.label : Tr.t("Timer")) + (Timers.paused ? (" · " + Tr.t("Paused")) : "")
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            color: Theme.dark ? Qt.rgba(1, 1, 1, 0.68) : Qt.rgba(0, 0, 0, 0.56)
                        }
                        Label {
                            width: parent.width
                            horizontalAlignment: Text.AlignLeft
                            text: Timers.formatted
                            font.pixelSize: 22
                            font.weight: Font.DemiBold
                            font.features: ({ "tnum": 1 })
                            color: Theme.dark ? "#ffffff" : "#1c1c1e"
                        }
                    }

                    Row {
                        id: timerCtrls
                        anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                        spacing: 6

                        Rectangle {
                            width: 30; height: 30; radius: 15
                            color: Theme.dark ? Qt.rgba(1, 0.62, 0.04, 0.24) : Qt.rgba(1, 0.62, 0.04, 0.18)
                            Accessible.role: Accessible.Button
                            Accessible.name: Timers.paused ? Tr.t("Resume timer") : Tr.t("Pause timer")
                            Icon {
                                anchors.centerIn: parent
                                name: Timers.paused ? "play" : "pause"
                                size: 15
                                color: "#ff9f0a"
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Timers.togglePause()
                            }
                        }
                        Rectangle {
                            width: 32; height: 30; radius: 15
                            color: Theme.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08)
                            Accessible.role: Accessible.Button
                            Accessible.name: Tr.t("Add one minute to timer")
                            Label {
                                anchors.centerIn: parent
                                text: "+1m"
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                                color: Theme.dark ? "#ffffff" : "#1c1c1e"
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Timers.addMinute()
                            }
                        }
                        Rectangle {
                            width: 30; height: 30; radius: 15
                            color: Theme.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08)
                            Accessible.role: Accessible.Button
                            Accessible.name: Tr.t("Cancel timer")
                            Label {
                                anchors.centerIn: parent
                                text: "×"
                                font.pixelSize: 15
                                font.weight: Font.Medium
                                color: Theme.dark ? Qt.rgba(1, 1, 1, 0.85) : Qt.rgba(0, 0, 0, 0.68)
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Timers.cancel()
                            }
                        }
                    }

                    // Bottom progress strip
                    Rectangle {
                        anchors { left: parent.left; right: parent.right; leftMargin: 18; rightMargin: 18; bottom: parent.bottom; bottomMargin: 7 }
                        height: 3
                        radius: 2
                        color: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.10)
                        Rectangle {
                            width: parent.width * liveTimerCard.progress
                            height: parent.height
                            radius: 2
                            color: "#ff9f0a"
                            Behavior on width { NumberAnimation { duration: Settings.reduceMotion ? 0 : 250 } }
                        }
                    }
                }

                // Active Focus status pill (only shown while a Focus mode is active).
                Item {
                    id: activeFocusPill
                    visible: Settings.doNotDisturb
                    width: nc.width
                    height: visible ? 38 : 0
                    readonly property Region blurArea: Region { item: activeFocusPill; radius: 19 }
                    onVisibleChanged: nc.moved()

                    Glass {
                        anchors.fill: parent
                        material: "regular"
                        radius: 19
                        tint: Theme.dark ? Qt.rgba(0.24, 0.23, 0.44, 0.58) : Qt.rgba(0.93, 0.93, 0.99, 0.68)
                        rimColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(1, 1, 1, 0.86)
                        edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)
                        shadow: Theme.color.shadow.popover
                        ring: true
                    }

                    Icon {
                        id: focusGlyph
                        anchors { left: parent.left; leftMargin: 13; verticalCenter: parent.verticalCenter }
                        name: "moonSolid"
                        size: 16
                        color: Theme.dark ? "#a5a3ff" : "#5856d6"
                    }
                    Label {
                        anchors { left: focusGlyph.right; leftMargin: 8; right: focusOffBtn.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: {
                            const lbl = Tr.t(FocusSched.activeFocusLabel(Settings.doNotDisturb, Settings.focusMode, Settings.focusCustomList) || "Do Not Disturb");
                            if (Settings.dndUntil > Date.now())
                                return Tr.fmt("%1 · Until %2", lbl, Qt.formatTime(new Date(Settings.dndUntil), Settings.clock24 ? "HH:mm" : "h:mm\u202FAP"));
                            return Tr.fmt("%1 On", lbl);
                        }
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        color: Theme.dark ? "#ffffff" : "#1c1c1e"
                    }
                    Rectangle {
                        id: focusOffBtn
                        anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        width: focusOffLbl.implicitWidth + 16
                        height: 24
                        radius: 12
                        color: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)
                        Label {
                            id: focusOffLbl
                            anchors.centerIn: parent
                            text: Tr.t("Turn Off")
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            color: Theme.dark ? "#ffffff" : "#1c1c1e"
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Settings.doNotDisturb = false;
                                Settings.dndUntil = 0;
                                Settings.focusMode = "";
                            }
                        }
                    }
                }

                Repeater {
                    id: groups
                    model: NotificationStore.groups

                    Group {
                        focused: nc.focusGroup === index
                    }
                }

                // Customizable ordered macOS Notification Center widgets.
                Repeater {
                    id: widgetSlots
                    model: nc.orderedWidgets
                    delegate: Loader {
                        id: slotLoader
                        required property string modelData
                        width: nc.width
                        visible: nc.widgetVisible(modelData)
                        active: visible
                        sourceComponent: modelData === "calendar" ? calendarComp
                            : modelData === "weather" ? weatherComp
                            : modelData === "reminders" ? remindersComp
                            : modelData === "batteries" ? batteriesComp
                            : modelData === "worldclock" ? worldClockComp
                            : modelData === "mail" ? mailComp
                            : modelData === "photos" ? photosComp
                            : modelData === "music" ? musicComp
                            : notesComp
                        onVisibleChanged: nc.moved()
                        onItemChanged: nc.moved()
                    }
                }

                Component {
                    id: calendarComp
                    CalendarWidget {
                        id: calendar
                        readonly property Region blurArea: Region { item: calendar; radius: 22 }
                        TapHandler { acceptedButtons: Qt.RightButton; onTapped: pt => nc.openWidgetMenu("calendar", calendar.mapToItem(null, 0, pt.position.y).y) }
                        WidgetRemoveBadge { widgetId: "calendar" }
                    }
                }
                Component {
                    id: weatherComp
                    WeatherWidget {
                        id: weatherWidget
                        readonly property Region blurArea: Region { item: weatherWidget; radius: 22 }
                        TapHandler { acceptedButtons: Qt.RightButton; onTapped: pt => nc.openWidgetMenu("weather", weatherWidget.mapToItem(null, 0, pt.position.y).y) }
                        WidgetRemoveBadge { widgetId: "weather" }
                    }
                }
                Component {
                    id: remindersComp
                    RemindersWidget {
                        id: remindersWidget
                        readonly property Region blurArea: Region { item: remindersWidget; radius: 22 }
                        TapHandler { acceptedButtons: Qt.RightButton; onTapped: pt => nc.openWidgetMenu("reminders", remindersWidget.mapToItem(null, 0, pt.position.y).y) }
                        WidgetRemoveBadge { widgetId: "reminders" }
                    }
                }
                Component {
                    id: batteriesComp
                    BatteriesWidget {
                        id: batteriesWidget
                        readonly property Region blurArea: Region { item: batteriesWidget; radius: 22 }
                        TapHandler { acceptedButtons: Qt.RightButton; onTapped: pt => nc.openWidgetMenu("batteries", batteriesWidget.mapToItem(null, 0, pt.position.y).y) }
                        WidgetRemoveBadge { widgetId: "batteries" }
                    }
                }
                Component {
                    id: worldClockComp
                    WorldClockWidget {
                        id: worldClockWidget
                        readonly property Region blurArea: Region { item: worldClockWidget; radius: 22 }
                        TapHandler { acceptedButtons: Qt.RightButton; onTapped: pt => nc.openWidgetMenu("worldclock", worldClockWidget.mapToItem(null, 0, pt.position.y).y) }
                        WidgetRemoveBadge { widgetId: "worldclock" }
                    }
                }
                Component {
                    id: notesComp
                    NotesWidget {
                        id: notesWidget
                        readonly property Region blurArea: Region { item: notesWidget; radius: 22 }
                        TapHandler { acceptedButtons: Qt.RightButton; onTapped: pt => nc.openWidgetMenu("notes", notesWidget.mapToItem(null, 0, pt.position.y).y) }
                        WidgetRemoveBadge { widgetId: "notes" }
                    }
                }
                Component {
                    id: mailComp
                    MailWidget {
                        id: mailWidget
                        readonly property Region blurArea: Region { item: mailWidget; radius: 22 }
                        TapHandler { acceptedButtons: Qt.RightButton; onTapped: pt => nc.openWidgetMenu("mail", mailWidget.mapToItem(null, 0, pt.position.y).y) }
                        WidgetRemoveBadge { widgetId: "mail" }
                    }
                }
                Component {
                    id: photosComp
                    PhotosWidget {
                        id: photosWidget
                        readonly property Region blurArea: Region { item: photosWidget; radius: 22 }
                        TapHandler { acceptedButtons: Qt.RightButton; onTapped: pt => nc.openWidgetMenu("photos", photosWidget.mapToItem(null, 0, pt.position.y).y) }
                        WidgetRemoveBadge { widgetId: "photos" }
                    }
                }
                Component {
                    id: musicComp
                    MusicWidget {
                        id: musicWidget
                        readonly property Region blurArea: Region { item: musicWidget; radius: 22 }
                        TapHandler { acceptedButtons: Qt.RightButton; onTapped: pt => nc.openWidgetMenu("music", musicWidget.mapToItem(null, 0, pt.position.y).y) }
                        WidgetRemoveBadge { widgetId: "music" }
                    }
                }

                // Inline macOS Widget Gallery drawer when Edit Widgets is active.
                Item {
                    id: widgetGallery
                    visible: nc.editingWidgets
                    width: nc.width
                    height: galleryCol.implicitHeight + 24
                    readonly property Region blurArea: Region { item: widgetGallery; radius: 22 }

                    Glass {
                        anchors.fill: parent
                        material: "regular"
                        tint: Theme.dark ? Qt.rgba(0.14, 0.14, 0.16, 0.56) : Qt.rgba(0.96, 0.97, 1.0, 0.62)
                        rimColor: Qt.rgba(1, 1, 1, Theme.dark ? 0.34 : 0.88)
                        edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)
                        radius: 22
                        shadow: Theme.color.shadow.popover
                        ring: true
                    }

                    Column {
                        id: galleryCol
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        y: 12
                        spacing: 6

                        Label {
                            text: Tr.t("WIDGETS")
                            font.pixelSize: 10
                            font.weight: Font.Bold
                            color: Theme.color.label.secondary
                        }

                        Repeater {
                            model: nc.orderedCatalog
                            Item {
                                id: catRow
                                required property var modelData
                                required property int index
                                readonly property bool shown: nc.widgetShown(modelData.id)
                                width: galleryCol.width
                                height: 34

                                Rectangle {
                                    anchors.fill: parent
                                    radius: 9
                                    color: catArea.containsMouse
                                        ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.06))
                                        : "transparent"
                                }

                                Rectangle {
                                    anchors { left: parent.left; leftMargin: 6; verticalCenter: parent.verticalCenter }
                                    width: 10
                                    height: 10
                                    radius: 5
                                    color: catRow.modelData.accent
                                }

                                Column {
                                    anchors { left: parent.left; leftMargin: 24; right: orderRow.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
                                    Label {
                                        width: parent.width
                                        horizontalAlignment: Text.AlignLeft
                                        elide: Text.ElideRight
                                        text: catRow.modelData.name
                                        font.pixelSize: 12
                                        font.weight: Font.Medium
                                        color: Theme.color.label.primary
                                    }
                                    Label {
                                        width: parent.width
                                        horizontalAlignment: Text.AlignLeft
                                        elide: Text.ElideRight
                                        text: catRow.modelData.detail
                                        font.pixelSize: 10
                                        color: Theme.color.label.secondary
                                    }
                                }

                                MouseArea {
                                    id: catArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: nc.toggleWidget(catRow.modelData.id)
                                }

                                Row {
                                    id: orderRow
                                    anchors { right: togglePill.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
                                    spacing: 3
                                    Rectangle {
                                        width: 20; height: 20; radius: 6
                                        opacity: catRow.index > 0 ? 1 : 0.3
                                        Accessible.role: Accessible.Button
                                        Accessible.name: Tr.fmt("Move %1 up", catRow.modelData.name)
                                        color: upArea.containsMouse && catRow.index > 0
                                            ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(0, 0, 0, 0.10))
                                            : "transparent"
                                        Label { anchors.centerIn: parent; text: "↑"; font.pixelSize: 11; color: Theme.color.label.secondary }
                                        MouseArea {
                                            id: upArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            enabled: catRow.index > 0
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: nc.moveWidget(catRow.modelData.id, -1)
                                        }
                                    }
                                    Rectangle {
                                        width: 20; height: 20; radius: 6
                                        opacity: catRow.index < nc.orderedCatalog.length - 1 ? 1 : 0.3
                                        Accessible.role: Accessible.Button
                                        Accessible.name: Tr.fmt("Move %1 down", catRow.modelData.name)
                                        color: downArea.containsMouse && catRow.index < nc.orderedCatalog.length - 1
                                            ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(0, 0, 0, 0.10))
                                            : "transparent"
                                        Label { anchors.centerIn: parent; text: "↓"; font.pixelSize: 11; color: Theme.color.label.secondary }
                                        MouseArea {
                                            id: downArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            enabled: catRow.index < nc.orderedCatalog.length - 1
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: nc.moveWidget(catRow.modelData.id, 1)
                                        }
                                    }
                                }

                                Rectangle {
                                    id: togglePill
                                    anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                                    width: 44
                                    height: 22
                                    radius: 11
                                    color: catRow.shown
                                        ? Theme.accent.bg
                                        : (Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.10))
                                    Label {
                                        anchors.centerIn: parent
                                        text: catRow.shown ? Tr.t("On") : Tr.t("Add")
                                        font.pixelSize: 11
                                        font.weight: Font.DemiBold
                                        color: catRow.shown ? "#ffffff" : Theme.color.label.primary
                                    }
                                }
                            }
                        }
                    }
                }

                // macOS 27.3 "Edit Widgets" pill + circular × Clear All button side-by-side at the foot.
                Item {
                    width: nc.width
                    height: 36

                    Row {
                        anchors.centerIn: parent
                        spacing: 8

                        Capsule {
                            id: editWidgetsPill
                            width: editWidgetsLabel.implicitWidth + 32
                            height: 28
                            activeFocusOnTab: true
                            Accessible.role: Accessible.Button
                            Accessible.name: nc.editingWidgets ? Tr.t("Done editing widgets") : Tr.t("Edit Widgets")
                            Keys.onPressed: (event) => {
                                if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                    nc.editingWidgets = !nc.editingWidgets;
                                    nc.moved();
                                    event.accepted = true;
                                }
                            }
                            onClicked: {
                                nc.editingWidgets = !nc.editingWidgets;
                                nc.moved();
                            }

                            Rectangle {
                                visible: editWidgetsPill.activeFocus
                                anchors.fill: parent
                                anchors.margins: -2
                                radius: height / 2
                                color: "transparent"
                                border.width: 2
                                border.color: Theme.accent.bg
                            }

                            Label {
                                id: editWidgetsLabel
                                anchors.centerIn: parent
                                text: nc.editingWidgets ? Tr.t("Done") : Tr.t("Edit Widgets")
                                style: Theme.text.callout
                                font.weight: Font.Medium
                                color: Theme.color.label.primary
                            }
                        }

                        Capsule {
                            id: clearAll
                            visible: NotificationStore.history.length > 0
                            width: 28
                            height: 28
                            activeFocusOnTab: true
                            Accessible.role: Accessible.Button
                            Accessible.name: Tr.t("Clear All Notifications")
                            Keys.onPressed: (event) => {
                                if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                    NotificationStore.clearAll();
                                    event.accepted = true;
                                }
                            }
                            onClicked: NotificationStore.clearAll()

                            Rectangle {
                                visible: clearAll.activeFocus
                                anchors.fill: parent
                                anchors.margins: -2
                                radius: height / 2
                                color: "transparent"
                                border.width: 2
                                border.color: Theme.accent.bg
                            }

                            Icon {
                                anchors.centerIn: parent
                                name: "close"
                                size: 11
                                weight: 2.2
                                color: Theme.dark ? Qt.rgba(1, 1, 1, 0.88) : Qt.rgba(0, 0, 0, 0.68)
                            }
                        }
                    }
                }
            }
        }
    }

    // macOS-style top-left circular '−' remove badge shown on widgets while editing.
    component WidgetRemoveBadge: Rectangle {
        id: badge
        required property string widgetId
        visible: nc.editingWidgets
        anchors { left: parent.left; leftMargin: -6 }
        y: -6
        z: 50
        width: 22
        height: 22
        radius: 11
        color: remArea.containsMouse
            ? (Theme.dark ? Qt.rgba(0.32, 0.32, 0.34, 0.96) : Qt.rgba(1, 1, 1, 0.98))
            : (Theme.dark ? Qt.rgba(0.20, 0.20, 0.22, 0.92) : Qt.rgba(0.95, 0.95, 0.96, 0.94))
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1.25 : 0.75
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
            : (Theme.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.16))

        Rectangle {
            anchors.centerIn: parent
            width: 9
            height: 1.75
            radius: 0.9
            color: Theme.color.label.primary
        }
        MouseArea {
            id: remArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: nc.toggleWidget(badge.widgetId)
        }
    }

    // Today and this month's days, today ringed in red. Clicking any day in
    // the month grid previews that day's events; double-clicking opens Calendar.
    component CalendarWidget: Item {
        id: widget
        readonly property date today: clock.date
        property int monthOffset: 0
        property int selectedDay: 0
        readonly property date viewMonth: new Date(today.getFullYear(), today.getMonth() + monthOffset, 1)
        readonly property bool isCurrentMonth: monthOffset === 0
        readonly property date first: viewMonth
        readonly property int days: new Date(viewMonth.getFullYear(), viewMonth.getMonth() + 1, 0).getDate()
        readonly property date shownDate: selectedDay > 0
            ? new Date(viewMonth.getFullYear(), viewMonth.getMonth(), Math.min(selectedDay, days))
            : (isCurrentMonth ? today : viewMonth)
        readonly property bool isShowingToday: isCurrentMonth && (selectedDay === 0 || selectedDay === today.getDate())
        readonly property string shownIso: {
            const d = shownDate;
            return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}-${String(d.getDate()).padStart(2, "0")}`;
        }
        readonly property var shownEvents: isShowingToday
            ? nc.todayEvents
            : NcCal.parseTodayEvents(nc.calChunks, shownIso, Settings.clock24, nc.hiddenCalendars, Tr)
        Connections {
            target: nc
            function onOpenChanged() {
                if (!nc.open) {
                    widget.monthOffset = 0;
                    widget.selectedDay = 0;
                }
            }
        }
        // The grid starts on the System Settings › Language & Region first day of week, or locale default.
        readonly property int weekStart: {
            const pref = (Settings.regionFirstDay || "").toLowerCase();
            const map = { sunday: 0, monday: 1, tuesday: 2, wednesday: 3, thursday: 4, friday: 5, saturday: 6 };
            return pref in map ? map[pref] : (Qt.locale().firstDayOfWeek % 7);
        }
        readonly property int lead: (first.getDay() - weekStart + 7) % 7
        width: nc.width
        height: 164
        layer.enabled: nc.widgetStyle === "clear" || nc.widgetStyle === "tinted"
        layer.effect: MultiEffect {
            saturation: nc.widgetStyle === "clear" ? -1.0 : 0.0
            colorization: nc.widgetStyle === "tinted" ? 0.42 : 0.0
            colorizationColor: Theme.accent.bg
        }

        Glass {
            anchors.fill: parent
            material: nc.widgetMaterial
            tint: nc.widgetStyleTint(0.56)
            rimColor: Qt.rgba(1, 1, 1, Theme.dark ? 0.34 : 0.88)
            edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)
            radius: 22
            shadow: Theme.color.shadow.popover
            ring: true
        }
        MouseArea {
            anchors.fill: parent
            onClicked: {
                Popups.close();
                Session.run(["ambrosia-calendar"]);
            }
        }

        Column {
            anchors { left: parent.left; leftMargin: Theme.space.s4; top: parent.top; topMargin: Theme.space.s4 }
            width: 132
            Label {
                text: Qt.locale().toString(widget.shownDate, "dddd").toUpperCase()
                style: Theme.text.footnote
                font.weight: Font.DemiBold
                color: widget.isShowingToday ? Theme.color.palette.red : Theme.accent.bg
            }
            Label {
                text: widget.shownDate.getDate()
                style: Theme.text.largeTitle
                font.pixelSize: 38
                font.weight: Font.Normal
            }
            Label {
                visible: widget.shownEvents.length === 0
                topPadding: Theme.space.s1
                text: widget.isShowingToday ? Tr.t("No events today") : Tr.t("No events")
                style: Theme.text.callout
                color: Theme.color.label.secondary
            }
            Column {
                visible: widget.shownEvents.length > 0
                topPadding: 4
                width: parent.width
                spacing: 4
                Repeater {
                    model: widget.shownEvents.slice(0, 2)
                    Item {
                        required property var modelData
                        width: parent.width
                        height: 24
                        Rectangle {
                            anchors { left: parent.left; top: parent.top; topMargin: 2 }
                            width: 3; height: 20; radius: 1.5
                            color: modelData.color || Theme.accent.bg
                        }
                        Column {
                            anchors { left: parent.left; leftMargin: 7; right: parent.right }
                            Label {
                                width: parent.width
                                elide: Text.ElideRight
                                text: modelData.title === "Untitled Event" ? Tr.t("Untitled Event") : modelData.title
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                            }
                            Label {
                                width: parent.width
                                elide: Text.ElideRight
                                text: modelData.timeLabel === "All day" ? Tr.t("All day") : modelData.timeLabel
                                font.pixelSize: 10
                                color: Theme.color.label.secondary
                            }
                        }
                    }
                }
                Label {
                    visible: widget.shownEvents.length > 2
                    text: Tr.fmt("+%1 more", widget.shownEvents.length - 2)
                    font.pixelSize: 10
                    color: Theme.color.label.secondary
                }
            }
        }

        Column {
            id: month
            anchors { right: parent.right; rightMargin: Theme.space.s4; top: parent.top; topMargin: Theme.space.s4 }
            spacing: 2
            HoverHandler { id: monthHover }
            Item {
                width: 7 * 22
                height: monthTitle.implicitHeight + 2
                Label {
                    id: monthTitle
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: Qt.locale().toString(widget.viewMonth, widget.viewMonth.getFullYear() === widget.today.getFullYear() ? "MMMM" : "MMM yyyy").toUpperCase()
                    style: Theme.text.footnote
                    font.weight: Font.DemiBold
                    color: Theme.color.palette.red
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: widget.monthOffset !== 0 || widget.selectedDay !== 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: (mouse) => {
                            mouse.accepted = true;
                            widget.monthOffset = 0;
                            widget.selectedDay = 0;
                        }
                    }
                }
                Row {
                    visible: monthHover.hovered || widget.monthOffset !== 0
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    Item {
                        width: 16; height: 16
                        Label {
                            anchors.centerIn: parent
                            text: Tr.isRtl ? "›" : "‹"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            color: prevMonthArea.containsMouse ? Theme.color.label.primary : Theme.color.label.secondary
                        }
                        MouseArea {
                            id: prevMonthArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: (mouse) => { mouse.accepted = true; widget.monthOffset -= 1; widget.selectedDay = 0; }
                        }
                    }
                    Item {
                        width: 16; height: 16
                        Label {
                            anchors.centerIn: parent
                            text: Tr.isRtl ? "‹" : "›"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            color: nextMonthArea.containsMouse ? Theme.color.label.primary : Theme.color.label.secondary
                        }
                        MouseArea {
                            id: nextMonthArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: (mouse) => { mouse.accepted = true; widget.monthOffset += 1; widget.selectedDay = 0; }
                        }
                    }
                }
            }
            Grid {
                columns: 7
                columnSpacing: 0
                rowSpacing: 0
                Repeater {
                    model: 7
                    Label {
                        required property int index
                        width: 22
                        height: 16
                        horizontalAlignment: Text.AlignHCenter
                        text: Qt.locale().standaloneDayName((widget.weekStart + index) % 7, Locale.NarrowFormat)
                        style: Theme.text.footnote
                        color: Theme.color.label.secondary
                    }
                }
                Repeater {
                    model: widget.lead + widget.days
                    Item {
                        id: dayCell
                        required property int index
                        readonly property int day: index - widget.lead + 1
                        readonly property bool isToday: widget.isCurrentMonth && day === widget.today.getDate()
                        readonly property bool isPicked: day > 0 && day === widget.selectedDay && !isToday
                        width: 22
                        height: 17
                        Rectangle {
                            visible: dayCell.isToday || dayCell.isPicked
                            anchors.centerIn: parent
                            width: 18
                            height: 18
                            radius: 9
                            color: dayCell.isToday ? Theme.color.palette.red : Theme.accent.bg
                        }
                        Label {
                            visible: dayCell.day > 0
                            anchors.centerIn: parent
                            text: dayCell.day
                            style: Theme.text.footnote
                            font.weight: (dayCell.isToday || dayCell.isPicked) ? Font.DemiBold : Font.Medium
                            font.features: ({ "tnum": 1 })
                            color: (dayCell.isToday || dayCell.isPicked) ? "white" : Theme.color.label.primary
                        }
                        MouseArea {
                            anchors.fill: parent
                            enabled: dayCell.day > 0
                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: {
                                if (dayCell.isToday || widget.selectedDay === dayCell.day)
                                    widget.selectedDay = 0;
                                else
                                    widget.selectedDay = dayCell.day;
                            }
                            onDoubleClicked: {
                                Popups.close();
                                Session.run(["ambrosia-calendar"]);
                            }
                        }
                    }
                }
            }
        }
    }

    // macOS 27 Weather medium widget: sky gradient, current temperature (°C/°F), High/Low, 5 hourly slots,
    // and click-to-expand 3-day forecast + Feels Like / Humidity / UV strip (0 px delta at rest).
    component WeatherWidget: Item {
        id: wWidget
        readonly property var info: nc.weather
        property bool expanded: false
        readonly property int dailyCount: (info?.daily ?? []).length
        width: nc.width
        height: expanded && info !== null ? (184 + Math.max(1, dailyCount) * 24 + 26) : 164
        onHeightChanged: nc.moved()
        Behavior on height { NumberAnimation { duration: Settings.reduceMotion ? 0 : 180; easing.type: Easing.OutCubic } }
        layer.enabled: nc.widgetStyle === "clear" || nc.widgetStyle === "tinted"
        layer.effect: MultiEffect {
            saturation: nc.widgetStyle === "clear" ? -1.0 : 0.0
            colorization: nc.widgetStyle === "tinted" ? 0.42 : 0.0
            colorizationColor: Theme.accent.bg
        }

        Glass {
            anchors.fill: parent
            material: "clear"
            tint: Qt.rgba(0, 0, 0, 0)
            rimColor: Qt.rgba(1, 1, 1, Theme.dark ? 0.34 : 0.72)
            edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.14)
            radius: 22
            shadow: Theme.color.shadow.popover
            ring: true
        }
        Rectangle {
            anchors.fill: parent
            radius: 22
            opacity: nc.widgetStyle === "clear" ? 0.46 : 0.90
            gradient: Gradient {
                GradientStop { position: 0.0; color: (wWidget.info?.night ?? false) ? "#16213c" : "#1f6fd4" }
                GradientStop { position: 1.0; color: (wWidget.info?.night ?? false) ? "#2b395e" : "#5aa4f5" }
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (wWidget.info === null) {
                    if (!weatherForceReader.running) weatherForceReader.running = true;
                } else {
                    wWidget.expanded = !wWidget.expanded;
                }
            }
        }

        Item {
            anchors { fill: parent; margins: Theme.space.s4 }
            visible: wWidget.info !== null
            clip: true

            Column {
                anchors { left: parent.left; top: parent.top }
                width: parent.width * 0.56
                spacing: 0
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    text: Tr.t(wWidget.info?.city ?? "")
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: "#ffffff"
                    elide: Text.ElideRight
                }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    text: wWidget.info?.temp ?? "--"
                    font.pixelSize: 38
                    font.weight: Font.Light
                    color: "#ffffff"
                }
            }
            Column {
                anchors { right: parent.right; top: parent.top }
                width: parent.width * 0.44
                spacing: 2
                Label {
                    anchors.right: parent.right
                    text: wWidget.info?.glyph ?? "☀"
                    font.pixelSize: 18
                    color: (wWidget.info?.kind === "sun" && !(wWidget.info?.night ?? false)) ? "#ffd60a" : "#ffffff"
                }
                Label {
                    anchors.right: parent.right
                    width: parent.width
                    horizontalAlignment: Text.AlignRight
                    text: Tr.t(wWidget.info?.condition ?? "")
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: Qt.rgba(1, 1, 1, 0.92)
                    elide: Text.ElideRight
                }
                Label {
                    anchors.right: parent.right
                    text: ((wWidget.info?.high ?? "") + "  " + (wWidget.info?.low ?? "")).trim()
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    color: Qt.rgba(1, 1, 1, 0.84)
                }
            }

            Rectangle {
                id: hourlySep
                anchors { left: parent.left; right: parent.right; top: parent.top; topMargin: 64 }
                height: 0.5
                color: Theme.increaseContrast ? Qt.rgba(1, 1, 1, 0.50) : Qt.rgba(1, 1, 1, 0.24)
            }

            Row {
                id: hourlyRow
                anchors { left: parent.left; right: parent.right; top: hourlySep.bottom; topMargin: 6 }
                Repeater {
                    model: wWidget.info?.hourly ?? []
                    Column {
                        required property var modelData
                        width: hourlyRow.width / Math.max(1, (wWidget.info?.hourly ?? []).length)
                        spacing: 2
                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Tr.t(modelData.label)
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                            color: Qt.rgba(1, 1, 1, 0.80)
                        }
                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.glyph
                            font.pixelSize: 13
                            color: modelData.kind === "sun" ? "#ffd60a" : "#ffffff"
                        }
                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.temp
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            color: "#ffffff"
                        }
                    }
                }
            }

            // Expanded 3-Day Forecast + Feels Like / Humidity / UV / Refresh strip
            Column {
                visible: wWidget.expanded
                anchors { left: parent.left; right: parent.right; top: hourlyRow.bottom; topMargin: 10 }
                spacing: 6

                Rectangle {
                    width: parent.width
                    height: 0.5
                    color: Qt.rgba(1, 1, 1, 0.24)
                }

                Item {
                    width: parent.width
                    height: 18
                    Label {
                        anchors { left: parent.left; right: weatherRefreshBtn.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
                        elide: Text.ElideRight
                        font.pixelSize: 10
                        font.weight: Font.Medium
                        color: Qt.rgba(1, 1, 1, 0.86)
                        text: {
                            const parts = [];
                            if (wWidget.info?.feelsLike) parts.push(Tr.fmt("Feels %1", wWidget.info.feelsLike));
                            if (wWidget.info?.precipChance && parseInt(wWidget.info.precipChance, 10) > 0) parts.push(Tr.fmt("Rain %1", wWidget.info.precipChance));
                            if (wWidget.info?.humidity) parts.push(Tr.fmt("Humidity %1", wWidget.info.humidity));
                            if (wWidget.info?.uvIndex) parts.push(Tr.fmt("UV %1", wWidget.info.uvIndex));
                            if (wWidget.info?.wind) parts.push(wWidget.info.wind);
                            if (wWidget.info?.sunset) parts.push(Tr.fmt("Sunset %1", wWidget.info.sunset));
                            return parts.join(" · ");
                        }
                    }
                    Rectangle {
                        id: weatherRefreshBtn
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        width: 20
                        height: 18
                        radius: 9
                        color: weatherRefMa.containsMouse ? Qt.rgba(1, 1, 1, 0.26) : Qt.rgba(1, 1, 1, 0.14)
                        Label {
                            anchors.centerIn: parent
                            text: "↻"
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            color: "#ffffff"
                        }
                        MouseArea {
                            id: weatherRefMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (!weatherForceReader.running) weatherForceReader.running = true;
                            }
                        }
                    }
                }

                Repeater {
                    model: wWidget.info?.daily ?? []
                    Item {
                        required property var modelData
                        width: parent.width
                        height: 20
                        Label {
                            id: dayLbl
                            anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                            width: 44
                            horizontalAlignment: Text.AlignLeft
                            text: Tr.t(modelData.label)
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            color: "#ffffff"
                        }
                        Label {
                            id: glyphLbl
                            anchors { left: dayLbl.right; leftMargin: 4; verticalCenter: parent.verticalCenter }
                            width: 22
                            horizontalAlignment: Text.AlignHCenter
                            text: modelData.glyph
                            font.pixelSize: 12
                            color: modelData.kind === "sun" ? "#ffd60a" : "#ffffff"
                        }
                        Label {
                            id: lowLbl
                            anchors { left: glyphLbl.right; leftMargin: 4; verticalCenter: parent.verticalCenter }
                            width: 30
                            horizontalAlignment: Text.AlignRight
                            text: modelData.low
                            font.pixelSize: 11
                            font.weight: Font.Medium
                            color: Qt.rgba(1, 1, 1, 0.72)
                        }
                        Rectangle {
                            id: rangeTrack
                            anchors { left: lowLbl.right; leftMargin: 8; right: highLbl.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                            height: 4
                            radius: 2
                            color: Qt.rgba(0, 0, 0, 0.22)
                            Rectangle {
                                anchors.left: parent.left
                                anchors.leftMargin: Math.round(rangeTrack.width * (modelData.barStart ?? 0))
                                width: Math.max(8, Math.round(rangeTrack.width * Math.max(0.08, (modelData.barEnd ?? 1) - (modelData.barStart ?? 0))))
                                height: parent.height
                                radius: 2
                                gradient: Gradient {
                                    orientation: Gradient.Horizontal
                                    GradientStop { position: 0.0; color: "#5ac8fa" }
                                    GradientStop { position: 0.5; color: "#ffd60a" }
                                    GradientStop { position: 1.0; color: "#ff9f0a" }
                                }
                            }
                        }
                        Label {
                            id: highLbl
                            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                            width: 32
                            horizontalAlignment: Text.AlignRight
                            text: modelData.high
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            color: "#ffffff"
                        }
                    }
                }
            }
        }

        Label {
            anchors.centerIn: parent
            visible: wWidget.info === null
            text: Tr.t("Weather — click to refresh")
            style: Theme.text.callout
            color: Qt.rgba(1, 1, 1, 0.88)
        }
    }

    // Live Reminders widget showing due-today and overdue reminders on Liquid Glass.
    component RemindersWidget: Item {
        id: rw
        width: nc.width
        height: 44 + Math.min(3, nc.dueReminders.length) * 26 + (nc.dueReminders.length > 3 ? 18 : 0)
        layer.enabled: nc.widgetStyle === "clear" || nc.widgetStyle === "tinted"
        layer.effect: MultiEffect {
            saturation: nc.widgetStyle === "clear" ? -1.0 : 0.0
            colorization: nc.widgetStyle === "tinted" ? 0.42 : 0.0
            colorizationColor: Theme.accent.bg
        }

        Glass {
            anchors.fill: parent
            material: nc.widgetMaterial
            tint: nc.widgetStyleTint(0.56)
            rimColor: Qt.rgba(1, 1, 1, Theme.dark ? 0.34 : 0.88)
            edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)
            radius: 22
            shadow: Theme.color.shadow.popover
            ring: true
        }
        MouseArea {
            anchors.fill: parent
            onClicked: {
                Popups.close();
                Session.run(["ambrosia-reminders"]);
            }
        }
        Column {
            anchors { fill: parent; margins: Theme.space.s4 }
            spacing: 4
            Item {
                width: parent.width; height: 20
                Label {
                    anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                    text: Tr.t("REMINDERS")
                    style: Theme.text.footnote
                    font.weight: Font.DemiBold
                    color: Theme.accent.bg
                }
                Row {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    spacing: 6
                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: String(nc.dueReminders.length)
                        style: Theme.text.footnote
                        font.weight: Font.DemiBold
                        color: Theme.color.label.secondary
                    }
                    Rectangle {
                        width: 18
                        height: 18
                        radius: 9
                        color: addRemMa.containsMouse
                            ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(0, 0, 0, 0.10))
                            : (Theme.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.05))
                        Label {
                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: -1
                            text: "+"
                            font.pixelSize: 13
                            font.weight: Font.Medium
                            color: Theme.accent.bg
                        }
                        MouseArea {
                            id: addRemMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Popups.close();
                                Session.run(["ambrosia-reminders", "--new"]);
                            }
                        }
                    }
                }
            }
            Repeater {
                model: nc.dueReminders.slice(0, 3)
                Item {
                    id: remRow
                    required property var modelData
                    width: parent.width; height: 22
                    Rectangle {
                        id: remCheck
                        anchors.left: parent.left
                        y: 4; width: 14; height: 14; radius: 7
                        readonly property color ringColor: remRow.modelData.overdue ? Theme.color.palette.red : (remRow.modelData.color || Theme.accent.bg)
                        color: remCheckMa.containsMouse ? Qt.alpha(ringColor, 0.24) : "transparent"
                        border.width: 1.5
                        border.color: ringColor
                        MouseArea {
                            id: remCheckMa
                            anchors.fill: parent
                            anchors.margins: -3
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: nc.completeReminder(remRow.modelData)
                        }
                    }
                    Label {
                        anchors { left: remCheck.right; leftMargin: 6; right: remTime.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: remRow.modelData.title === "Reminder" ? Tr.t("Reminder") : remRow.modelData.title
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }
                    Label {
                        id: remTime
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        text: (remRow.modelData.timeLabel === "Overdue" || remRow.modelData.timeLabel === "Today")
                            ? Tr.t(remRow.modelData.timeLabel)
                            : remRow.modelData.timeLabel
                        font.pixelSize: 11
                        color: remRow.modelData.overdue ? Theme.color.palette.red : Theme.color.label.secondary
                    }
                }
            }
            Label {
                visible: nc.dueReminders.length > 3
                text: Tr.fmt("+%1 more reminders", nc.dueReminders.length - 3)
                font.pixelSize: 10
                color: Theme.color.label.secondary
            }
        }
    }

    // macOS 27.3 Batteries widget with circular progress rings for laptop & peripherals.
    component BatteriesWidget: Item {
        id: bw
        width: nc.width
        height: 112
        onYChanged: nc.moved()
        onHeightChanged: nc.moved()
        layer.enabled: nc.widgetStyle === "clear" || nc.widgetStyle === "tinted"
        layer.effect: MultiEffect {
            saturation: nc.widgetStyle === "clear" ? -1.0 : 0.0
            colorization: nc.widgetStyle === "tinted" ? 0.42 : 0.0
            colorizationColor: Theme.accent.bg
        }

        Glass {
            anchors.fill: parent
            material: nc.widgetMaterial
            tint: nc.widgetStyleTint(0.60)
            rimColor: Qt.rgba(1, 1, 1, Theme.dark ? 0.34 : 0.88)
            edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)
            radius: 22
            shadow: Theme.color.shadow.popover
            ring: true
        }
        MouseArea {
            id: batMouse
            anchors.fill: parent
            hoverEnabled: true
            Accessible.role: Accessible.Button
            Accessible.name: Tr.t("Batteries")
            onClicked: { Popups.close(); Session.settings("battery"); }
        }
        Row {
            anchors.centerIn: parent
            spacing: Math.max(12, Math.floor((bw.width - 36 - nc.batteries.length * 64) / Math.max(1, nc.batteries.length - 1)))

            Repeater {
                model: nc.batteries
                Column {
                    id: ringCol
                    required property var modelData
                    width: 64
                    spacing: 5
                    Accessible.role: Accessible.StaticText
                    Accessible.name: `${ringCol.modelData.name}: ${ringCol.modelData.percent}%${ringCol.modelData.charging ? (", " + Tr.t("charging")) : ""}${ringCol.modelData.timeLeft ? (", " + ringCol.modelData.timeLeft) : ""}`

                    Item {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 48
                        height: 48

                        Shape {
                            anchors.fill: parent
                            preferredRendererType: Shape.CurveRenderer
                            ShapePath {
                                strokeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.10)
                                strokeWidth: 4.5
                                fillColor: "transparent"
                                PathAngleArc { centerX: 24; centerY: 24; radiusX: 20; radiusY: 20; startAngle: -90; sweepAngle: 360 }
                            }
                            ShapePath {
                                strokeColor: ringCol.modelData.low ? "#ff3b30" : (ringCol.modelData.charging ? "#34c759" : "#30d158")
                                strokeWidth: 4.5
                                capStyle: ShapePath.RoundCap
                                fillColor: "transparent"
                                PathAngleArc {
                                    centerX: 24; centerY: 24; radiusX: 20; radiusY: 20
                                    startAngle: -90
                                    sweepAngle: Math.max(6, (ringCol.modelData.percent / 100) * 360)
                                }
                            }
                        }
                        Label {
                            anchors.centerIn: parent
                            text: ringCol.modelData.charging ? "⚡" : (ringCol.modelData.percent + "%")
                            font.pixelSize: ringCol.modelData.charging ? 15 : 11
                            font.weight: Font.DemiBold
                            font.features: ({ "tnum": 1 })
                        }
                    }
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: batMouse.containsMouse && ringCol.modelData.timeLeft
                            ? ringCol.modelData.timeLeft
                            : (ringCol.modelData.charging ? (ringCol.modelData.percent + "%") : Tr.t(ringCol.modelData.name))
                        font.pixelSize: 10
                        font.weight: Font.Medium
                        color: Theme.color.label.secondary
                    }
                }
            }
        }
    }

    // macOS 27.3 World Clock medium widget: 4 analog dials with day/night faces.
    component WorldClockWidget: Item {
        id: wc
        readonly property var clocks: NcClock.worldClocksFor(clock.date, NcClock.resolveCities(Array.from(Settings.ncWorldClockCities ?? [])), undefined, Tr)
        width: nc.width
        height: 114
        onYChanged: nc.moved()
        onHeightChanged: nc.moved()
        layer.enabled: nc.widgetStyle === "clear" || nc.widgetStyle === "tinted"
        layer.effect: MultiEffect {
            saturation: nc.widgetStyle === "clear" ? -1.0 : 0.0
            colorization: nc.widgetStyle === "tinted" ? 0.42 : 0.0
            colorizationColor: Theme.accent.bg
        }

        Glass {
            anchors.fill: parent
            material: nc.widgetMaterial
            tint: nc.widgetStyleTint(0.60)
            rimColor: Qt.rgba(1, 1, 1, Theme.dark ? 0.34 : 0.88)
            edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)
            radius: 22
            shadow: Theme.color.shadow.popover
            ring: true
        }
        MouseArea {
            anchors.fill: parent
            onClicked: { Popups.close(); Session.settings("datetime"); }
        }
        Row {
            anchors.centerIn: parent
            spacing: 16

            Repeater {
                model: wc.clocks
                Item {
                    id: dialCol
                    required property var modelData
                    readonly property bool night: modelData.night
                    readonly property color handInk: night ? "#ffffff" : "#1c1c1e"
                    width: 66
                    height: dialInner.implicitHeight

                    Column {
                        id: dialInner
                        width: parent.width
                        spacing: 4

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 54
                        height: 54
                        radius: 27
                        color: dialCol.night ? "#1c1c1e" : "#f7f7f7"
                        border.width: 0.5
                        border.color: dialCol.night ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(0, 0, 0, 0.12)

                        // 12 crisp radial hour ticks
                        Repeater {
                            model: 12
                            Item {
                                required property int index
                                x: 27; y: 27
                                rotation: index * 30
                                Rectangle {
                                    x: -0.75
                                    y: -24
                                    width: (index % 3 === 0) ? 1.5 : 1
                                    height: (index % 3 === 0) ? 4.5 : 3
                                    radius: 0.5
                                    color: dialCol.night ? Qt.rgba(1, 1, 1, index % 3 === 0 ? 0.85 : 0.42) : Qt.rgba(0, 0, 0, index % 3 === 0 ? 0.78 : 0.36)
                                }
                            }
                        }

                        // Hour hand
                        Item {
                            x: 27; y: 27
                            rotation: dialCol.modelData.hourAngle
                            Rectangle {
                                x: -1.25
                                y: -14
                                width: 2.5
                                height: 15.5
                                radius: 1.25
                                color: dialCol.handInk
                            }
                        }

                        // Minute hand
                        Item {
                            x: 27; y: 27
                            rotation: dialCol.modelData.minuteAngle
                            Rectangle {
                                x: -0.9
                                y: -20
                                width: 1.8
                                height: 21.5
                                radius: 0.9
                                color: dialCol.handInk
                            }
                        }

                        // macOS orange center pivot dot
                        Rectangle {
                            anchors.centerIn: parent
                            width: 4
                            height: 4
                            radius: 2
                            color: "#ff9500"
                        }
                    }

                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: dialCol.modelData.label
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        color: Theme.color.label.primary
                    }
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: dialMouse.containsMouse ? NcClock.formatDigitalTime(dialCol.modelData.hour, dialCol.modelData.minute, Settings.clock24, Tr) : dialCol.modelData.offset
                        font.pixelSize: 9
                        font.features: ({ "tnum": 1 })
                        color: dialMouse.containsMouse ? Theme.color.label.primary : Theme.color.label.secondary
                    }
                    }

                    MouseArea {
                        id: dialMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const t = NcClock.formatDigitalTime(dialCol.modelData.hour, dialCol.modelData.minute, Settings.clock24, Tr);
                            const rel = dialCol.modelData.dayRel === "Tomorrow" ? (" (" + Tr.t("Tomorrow") + ")")
                                : dialCol.modelData.dayRel === "Yesterday" ? (" (" + Tr.t("Yesterday") + ")") : "";
                            Session.copyText((dialCol.modelData.displayName || Tr.t(dialCol.modelData.name)) + ": " + t + rel);
                        }
                        onDoubleClicked: { Popups.close(); Session.settings("datetime"); }
                    }
                }
            }
        }
    }

    // macOS 27.3 Notes medium widget: amber header bar + 3 recently edited notes.
    component NotesWidget: Item {
        id: nw
        width: nc.width
        height: 40 + nwCol.implicitHeight + 10
        onYChanged: nc.moved()
        onHeightChanged: nc.moved()
        layer.enabled: nc.widgetStyle === "clear" || nc.widgetStyle === "tinted"
        layer.effect: MultiEffect {
            saturation: nc.widgetStyle === "clear" ? -1.0 : 0.0
            colorization: nc.widgetStyle === "tinted" ? 0.42 : 0.0
            colorizationColor: Theme.accent.bg
        }

        Glass {
            anchors.fill: parent
            material: nc.widgetMaterial
            tint: nc.widgetStyleTint(0.60)
            rimColor: Qt.rgba(1, 1, 1, Theme.dark ? 0.34 : 0.88)
            edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)
            radius: 22
            shadow: Theme.color.shadow.popover
            ring: true
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { Popups.close(); Apps.activateEntry("org.ambrosia.notes"); }
        }

        // Amber macOS Notes widget top strip.
        Rectangle {
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: 34
            topLeftRadius: 22
            topRightRadius: 22
            color: Theme.dark ? "#d49b00" : "#f5b800"

            Label {
                anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
                text: Tr.t("Notes")
                font.pixelSize: 13
                font.weight: Font.Bold
                color: "#ffffff"
            }
            Row {
                anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                spacing: 6
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: nc.recentNotes.length === 1
                        ? Tr.fmt("%1 Note", 1)
                        : Tr.fmt("%1 Notes", nc.recentNotes.length)
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    color: Qt.rgba(1, 1, 1, 0.88)
                }
                Rectangle {
                    width: 20
                    height: 20
                    radius: 10
                    color: addNoteMa.containsMouse ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(1, 1, 1, 0.16)
                    Label {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: -1
                        text: "+"
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        color: "#ffffff"
                    }
                    MouseArea {
                        id: addNoteMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Popups.close();
                            Session.run(["ambrosia-notes", "--new"]);
                        }
                    }
                }
            }
        }

        Column {
            id: nwCol
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 10
            y: 40
            spacing: 0

            Repeater {
                model: nc.recentNotes
                Item {
                    id: nRow
                    required property var modelData
                    required property int index
                    width: nwCol.width
                    height: 36

                    Rectangle {
                        anchors.fill: parent
                        anchors.topMargin: 1
                        anchors.bottomMargin: 1
                        radius: 8
                        color: noteRowMa.containsMouse
                            ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.06))
                            : "transparent"
                    }

                    Rectangle {
                        visible: nRow.index > 0
                        anchors { left: parent.left; leftMargin: 6; right: parent.right; rightMargin: 6; top: parent.top }
                        height: 0.5
                        color: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)
                    }

                    Label {
                        id: nTitle
                        anchors { left: parent.left; leftMargin: 6; right: nWhen.left; rightMargin: 8; top: parent.top; topMargin: 5 }
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: nRow.modelData.title || Tr.t("Untitled Note")
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        color: Theme.color.label.primary
                    }
                    Label {
                        id: nWhen
                        anchors { right: parent.right; rightMargin: 6; baseline: nTitle.baseline }
                        text: nRow.modelData.when || ""
                        font.pixelSize: 10
                        font.features: ({ "tnum": 1 })
                        color: Theme.color.label.secondary
                    }
                    Label {
                        anchors { left: parent.left; leftMargin: 6; right: parent.right; rightMargin: 6; top: parent.top; topMargin: 20 }
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: (nRow.modelData.snippet || "") !== "" ? ((nRow.modelData.folder || "") + " · " + nRow.modelData.snippet) : (nRow.modelData.folder || "")
                        font.pixelSize: 11
                        color: Theme.color.label.secondary
                    }

                    MouseArea {
                        id: noteRowMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Popups.close();
                            if (nRow.modelData.path)
                                Session.run(["ambrosia-notes", "--", nRow.modelData.path]);
                            else
                                Apps.activateEntry("org.ambrosia.notes");
                        }
                    }
                }
            }
        }
    }

    // macOS 27.3 Mail Inbox widget: blue header strip with unread badge & compose button,
    // plus up to 3 recent inbox rows with unread dot, sender, timestamp & subject.
    component MailWidget: Item {
        id: mw
        width: nc.width
        height: 40 + (nc.mailSummary.items.length > 0 ? mwCol.implicitHeight : 34) + 10
        onYChanged: nc.moved()
        onHeightChanged: nc.moved()
        layer.enabled: nc.widgetStyle === "clear" || nc.widgetStyle === "tinted"
        layer.effect: MultiEffect {
            saturation: nc.widgetStyle === "clear" ? -1.0 : 0.0
            colorization: nc.widgetStyle === "tinted" ? 0.42 : 0.0
            colorizationColor: Theme.accent.bg
        }

        Glass {
            anchors.fill: parent
            material: nc.widgetMaterial
            tint: nc.widgetStyleTint(0.60)
            rimColor: Qt.rgba(1, 1, 1, Theme.dark ? 0.34 : 0.88)
            edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)
            radius: 22
            shadow: Theme.color.shadow.popover
            ring: true
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { Popups.close(); Apps.activateEntry("org.ambrosia.mail"); }
        }

        // Blue macOS Mail widget top strip.
        Rectangle {
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: 34
            topLeftRadius: 22
            topRightRadius: 22
            color: Theme.dark ? "#0a84ff" : "#007aff"

            Label {
                anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
                text: Tr.t("Inbox")
                font.pixelSize: 13
                font.weight: Font.Bold
                color: "#ffffff"
            }
            Row {
                anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                spacing: 6
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: nc.mailSummary.unreadCount > 0
                        ? Tr.fmt("%1 Unread", nc.mailSummary.unreadCount)
                        : (nc.mailSummary.totalCount === 1
                            ? Tr.fmt("%1 Message", 1)
                            : Tr.fmt("%1 Messages", nc.mailSummary.totalCount))
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    color: Qt.rgba(1, 1, 1, 0.90)
                }
                Rectangle {
                    width: 20
                    height: 20
                    radius: 10
                    color: composeMailMa.containsMouse ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(1, 1, 1, 0.16)
                    Label {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: -1
                        text: "+"
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        color: "#ffffff"
                    }
                    MouseArea {
                        id: composeMailMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Popups.close();
                            Session.run(["ambrosia-mail", "--", "mailto:"]);
                        }
                    }
                }
            }
        }

        Label {
            visible: nc.mailSummary.items.length === 0
            anchors { left: parent.left; leftMargin: 16; right: parent.right; rightMargin: 16; top: parent.top; topMargin: 46 }
            horizontalAlignment: Text.AlignLeft
            text: Tr.t("No messages in Inbox")
            font.pixelSize: 12
            color: Theme.color.label.secondary
        }

        Column {
            id: mwCol
            visible: nc.mailSummary.items.length > 0
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 10
            y: 40
            spacing: 0

            Repeater {
                model: nc.mailSummary.items
                Item {
                    id: mRow
                    required property var modelData
                    required property int index
                    width: mwCol.width
                    height: 38

                    Rectangle {
                        anchors.fill: parent
                        anchors.topMargin: 1
                        anchors.bottomMargin: 1
                        radius: 8
                        color: mailRowMa.containsMouse
                            ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.06))
                            : "transparent"
                    }

                    Rectangle {
                        visible: mRow.index > 0
                        anchors { left: parent.left; leftMargin: 6; right: parent.right; rightMargin: 6; top: parent.top }
                        height: 0.5
                        color: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)
                    }

                    Rectangle {
                        visible: mRow.modelData.unread
                        anchors { left: parent.left; leftMargin: 5; top: parent.top; topMargin: 8 }
                        width: 9
                        height: 9
                        radius: 5
                        color: mailDotMa.containsMouse ? Qt.rgba(0.04, 0.52, 1.0, 0.35) : (Theme.dark ? "#0a84ff" : "#007aff")
                        border.width: mailDotMa.containsMouse ? 1.5 : 0
                        border.color: Theme.dark ? "#0a84ff" : "#007aff"
                        z: 2
                        MouseArea {
                            id: mailDotMa
                            anchors.fill: parent
                            anchors.margins: -4
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: nc.markMailRead(mRow.modelData.id)
                        }
                    }

                    Label {
                        id: mSender
                        anchors { left: parent.left; leftMargin: mRow.modelData.unread ? 17 : 6; right: mWhen.left; rightMargin: 8; top: parent.top; topMargin: 5 }
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: mRow.modelData.sender || Tr.t("Unknown Sender")
                        font.pixelSize: 12
                        font.weight: mRow.modelData.unread ? Font.Bold : Font.DemiBold
                        color: Theme.color.label.primary
                    }
                    Label {
                        id: mWhen
                        anchors { right: parent.right; rightMargin: 6; baseline: mSender.baseline }
                        text: mRow.modelData.when || ""
                        font.pixelSize: 10
                        font.features: ({ "tnum": 1 })
                        color: Theme.color.label.secondary
                    }
                    Label {
                        anchors { left: parent.left; leftMargin: mRow.modelData.unread ? 17 : 6; right: parent.right; rightMargin: 6; top: parent.top; topMargin: 21 }
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: (mRow.modelData.preview || "") !== ""
                            ? ((mRow.modelData.subject || Tr.t("(No Subject)")) + " — " + mRow.modelData.preview)
                            : (mRow.modelData.subject || Tr.t("(No Subject)"))
                        font.pixelSize: 11
                        color: Theme.color.label.secondary
                    }

                    MouseArea {
                        id: mailRowMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Popups.close();
                            Apps.activateEntry("org.ambrosia.mail");
                        }
                    }
                }
            }
        }
    }

    // macOS 27.3 Photos Featured Memory widget: full-bleed rounded 22 pt photo card
    // with bottom scrim, title & date, and hover next/prev cycling.
    component MusicWidget: Item {
        id: mw
        readonly property var player: nc.activePlayer
        readonly property string trackTitle: (player?.trackTitle ?? "").trim() || Tr.t("Not Playing")
        readonly property string trackSub: {
            if (!player) return Tr.t("Open Music to play a song");
            const parts = [player.trackArtist, player.trackAlbum].filter(s => s && String(s).trim() !== "");
            return parts.length > 0 ? parts.join(" — ") : (player.identity || "Music");
        }
        width: nc.width
        height: 112
        onYChanged: nc.moved()
        onHeightChanged: nc.moved()

        Glass {
            anchors.fill: parent
            material: nc.widgetMaterial
            tint: nc.widgetStyleTint(0.60)
            rimColor: Qt.rgba(1, 1, 1, Theme.dark ? 0.34 : 0.88)
            edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)
            radius: 22
            shadow: Theme.color.shadow.popover
            ring: true
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                Popups.close();
                Apps.activateEntry("org.ambrosia.music");
            }
        }

        // Rounded album art tile (or macOS Music pink-red gradient fallback).
        Item {
            id: artWrap
            anchors { left: parent.left; leftMargin: 14; top: parent.top; topMargin: 16 }
            width: 80
            height: 80
            layer.enabled: true
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: artMask
            }
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#fc5c7d" }
                    GradientStop { position: 1.0; color: "#fa243c" }
                }
                Label {
                    anchors.centerIn: parent
                    text: "♫"
                    font.pixelSize: 32
                    color: "#ffffff"
                }
            }
            Image {
                anchors.fill: parent
                source: {
                    const u = String(mw.player?.trackArtUrl ?? "");
                    return /^(?:https?|file):\/\//i.test(u) ? u : "";
                }
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize: Qt.size(160, 160)
                visible: status === Image.Ready
            }
            Rectangle {
                id: artMask
                anchors.fill: parent
                radius: 14
                visible: false
                layer.enabled: true
            }
        }

        Column {
            anchors { left: artWrap.right; leftMargin: 12; right: parent.right; rightMargin: 14; top: parent.top; topMargin: 16 }
            spacing: 2
            Row {
                spacing: 5
                Rectangle {
                    width: 6
                    height: 6
                    radius: 3
                    anchors.verticalCenter: parent.verticalCenter
                    color: mw.player?.isPlaying ? "#fa243c" : Theme.color.label.tertiary
                }
                Label {
                    text: mw.player?.isPlaying ? Tr.t("NOW PLAYING") : Tr.t("MUSIC")
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    color: "#fa243c"
                }
            }
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: mw.trackTitle
                font.pixelSize: 14
                font.weight: Font.DemiBold
                color: Theme.color.label.primary
            }
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: mw.trackSub
                font.pixelSize: 12
                color: Theme.color.label.secondary
            }
        }

        Row {
            anchors { left: artWrap.right; leftMargin: 10; top: parent.top; topMargin: 68 }
            spacing: 10
            Repeater {
                model: [
                    { key: "prev", glyph: "⏮", enabled: Boolean(mw.player?.canGoPrevious) },
                    { key: "play", glyph: mw.player?.isPlaying ? "⏸" : "▶", enabled: mw.player !== null },
                    { key: "next", glyph: "⏭", enabled: Boolean(mw.player?.canGoNext) }
                ]
                Rectangle {
                    id: ctl
                    required property var modelData
                    width: 34
                    height: 28
                    radius: 14
                    color: ctlMa.pressed
                        ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(0, 0, 0, 0.16))
                        : ctlMa.containsMouse
                            ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08))
                            : (Theme.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.05))
                    opacity: ctl.modelData.enabled ? 1.0 : 0.4
                    Label {
                        anchors.centerIn: parent
                        text: ctl.modelData.glyph
                        font.pixelSize: ctl.modelData.key === "play" ? 13 : 12
                        color: Theme.color.label.primary
                    }
                    MouseArea {
                        id: ctlMa
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: ctl.modelData.enabled
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const p = mw.player;
                            if (!p) return;
                            if (ctl.modelData.key === "prev") p.previous();
                            else if (ctl.modelData.key === "play") p.togglePlaying();
                            else if (ctl.modelData.key === "next") p.next();
                        }
                    }
                }
            }
        }
    }

    component PhotosWidget: Item {
        id: pw
        readonly property var photo: nc.featuredPhotos.length > 0
            ? nc.featuredPhotos[Math.max(0, Math.min(nc.featuredPhotos.length - 1, nc.photoIndex))]
            : null
        width: nc.width
        height: 168
        onYChanged: nc.moved()
        onHeightChanged: nc.moved()

        Glass {
            anchors.fill: parent
            material: nc.widgetMaterial
            tint: nc.widgetStyleTint(0.52)
            rimColor: Qt.rgba(1, 1, 1, Theme.dark ? 0.34 : 0.88)
            edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)
            radius: 22
            shadow: Theme.color.shadow.popover
            ring: true
        }

        Item {
            anchors.fill: parent
            layer.enabled: true
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: pwMask
            }

            Image {
                anchors.fill: parent
                source: pw.photo ? pw.photo.url : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize: Qt.size(688, 336)
            }

            // Bottom contrast scrim for legible white title & date.
            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 78
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.72) }
                }
            }
        }
        Item {
            id: pwMask
            anchors.fill: parent
            visible: false
            layer.enabled: true
            Rectangle { anchors.fill: parent; radius: 22 }
        }

        MouseArea {
            id: pwHover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                Popups.close();
                Apps.activateEntry("org.ambrosia.photos");
            }
        }

        // Empty-state prompt only visible while editing widgets with no ~/Pictures files.
        Label {
            visible: pw.photo === null
            anchors.centerIn: parent
            text: Tr.t("No Featured Photos")
            font.pixelSize: 13
            font.weight: Font.Medium
            color: Theme.color.label.secondary
        }

        Column {
            visible: pw.photo !== null
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 16; rightMargin: 52; bottomMargin: 13 }
            spacing: 1

            Label {
                text: Tr.t("FEATURED PHOTO")
                font.pixelSize: 10
                font.weight: Font.Bold
                color: Qt.rgba(1, 1, 1, 0.80)
            }
            Label {
                width: parent.width
                elide: Text.ElideRight
                text: pw.photo ? pw.photo.title : ""
                font.pixelSize: 15
                font.weight: Font.Bold
                color: "#ffffff"
            }
            Label {
                visible: text !== ""
                width: parent.width
                elide: Text.ElideRight
                text: pw.photo ? (pw.photo.date || pw.photo.folder) : ""
                font.pixelSize: 11
                color: Qt.rgba(1, 1, 1, 0.82)
            }
        }

        // Subtle next-photo chevron on hover when multiple local photos exist.
        Rectangle {
            visible: pw.photo !== null && nc.featuredPhotos.length > 1 && (pwHover.containsMouse || nextPhotoMa.containsMouse)
            anchors { right: parent.right; rightMargin: 12; bottom: parent.bottom; bottomMargin: 14 }
            width: 26
            height: 26
            radius: 13
            color: nextPhotoMa.containsMouse ? Qt.rgba(0, 0, 0, 0.56) : Qt.rgba(0, 0, 0, 0.36)
            Icon {
                anchors.centerIn: parent
                name: "right"
                size: 12
                color: "#ffffff"
            }
            MouseArea {
                id: nextPhotoMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: if (nc.featuredPhotos.length > 0) nc.photoIndex = (nc.photoIndex + 1) % nc.featuredPhotos.length
            }
        }
    }

    // A glass capsule that takes a click.
    component Capsule: Item {
        id: capsule
        signal clicked
        readonly property Region blurArea: Region { item: capsule; radius: capsule.height / 2 }

        Glass {
            anchors.fill: parent
            material: "regular"
            tint: Theme.dark ? Qt.rgba(0.14, 0.14, 0.16, 0.54) : Qt.rgba(0.96, 0.97, 1.0, 0.62)
            rimColor: Qt.rgba(1, 1, 1, Theme.dark ? 0.34 : 0.88)
            edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)
            radius: height / 2
            shadow: Theme.color.shadow.popover
            ring: true
        }
        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: Theme.color.fill.primary
            opacity: capsuleArea.pressed ? 1 : 0
        }
        MouseArea {
            id: capsuleArea
            anchors.fill: parent
            onClicked: capsule.clicked()
        }
    }

    // One app's notifications: one card, a stack, or spread out.
    component Group: Column {
        id: group
        required property var modelData
        required property int index
        property bool focused: false
        readonly property var records: modelData.records
        readonly property bool stacked: records.length > 1 && !nc.spread[modelData.app]
        readonly property bool isSpread: records.length > 1 && !stacked
        // How many cards show under the top of a stack.
        readonly property int peeks: stacked ? Math.min(records.length - 1, 2) : 0
        readonly property var areas: {
            nc.revision;
            const list = [];
            if (header.visible) list.push(header.blurArea);
            for (let i = 0; i < cards.count; i++) {
                const card = cards.itemAt(i);
                if (card?.visible) list.push(card.blurArea);
            }
            return list;
        }

        width: nc.width
        spacing: Theme.space.s2
        onYChanged: nc.moved()
        onHeightChanged: nc.moved()

        function spreadOut(on) {
            const next = Object.assign({}, nc.spread);
            next[modelData.app] = on;
            nc.spread = next;
        }

        // The app's name, Show Less and a close for all of them, when spread.
        Capsule {
            id: header
            visible: group.isSpread
            width: parent.width
            height: 32
            onClicked: group.spreadOut(false)

            Label {
                anchors { left: parent.left; leftMargin: Theme.space.s4; right: lessLabel.left; rightMargin: Theme.space.s2; verticalCenter: parent.verticalCenter }
                horizontalAlignment: Text.AlignLeft
                text: group.modelData.app
                style: Theme.text.headline
                elide: Text.ElideRight
            }
            Label {
                id: lessLabel
                anchors { right: clearApp.left; rightMargin: Theme.space.s2; verticalCenter: parent.verticalCenter }
                text: Tr.t("Show Less")
                style: Theme.text.callout
                color: Theme.color.label.secondary
            }
            Rectangle {
                id: clearApp
                anchors { right: parent.right; rightMargin: Theme.space.s1; verticalCenter: parent.verticalCenter }
                width: 24
                height: 24
                radius: 12
                color: clearAppArea.pressed ? Theme.color.fill.primary : Theme.color.fill.secondary
                Label {
                    anchors.centerIn: parent
                    text: "×"
                    style: Theme.text.body
                    color: Theme.color.label.secondary
                }
                MouseArea {
                    id: clearAppArea
                    anchors.fill: parent
                    onClicked: NotificationStore.clearApp(group.modelData.app)
                }
            }
        }

        // The stack, or each of them when spread. Under a stack's top card,
        // the next ones peek out, narrower.
        Item {
            id: stack
            width: parent.width
            // (The count, so it's read again once the card is there.)
            height: (cards.count, cards.itemAt(0)?.height ?? 64) + group.peeks * 7
            visible: !group.isSpread

            Repeater {
                id: peekCards
                model: group.peeks
                // Only what the card above doesn't cover shows: glass is
                // see-through. Match NotificationCard's exact 19 pt corner
                // radius so stacked peeks blend seamlessly with zero notches.
                Item {
                    id: peek
                    required property int index
                    readonly property real cardHeight: (cards.count, cards.itemAt(0)?.height ?? 64)
                    readonly property real corner: 19
                    readonly property real insetX: 8
                    readonly property real stepY: 7
                    z: -index - 1
                    x: (index + 1) * insetX
                    y: cardHeight - corner + index * stepY
                    width: stack.width - 2 * x
                    height: stepY + corner
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        maskEnabled: true
                        maskInverted: true
                        maskSource: above
                    }

                    NotificationCard {
                        y: parent.height - peek.cardHeight
                        width: parent.width
                        height: peek.cardHeight
                        blank: true
                        opacity: 1 - 0.28 * (peek.index + 1)
                    }

                    Item {
                        id: above
                        anchors.fill: parent
                        visible: false
                        layer.enabled: true

                        Rectangle {
                            x: -peek.insetX
                            y: peek.corner - peek.cardHeight
                            width: peek.width + 2 * peek.insetX
                            height: peek.cardHeight
                            radius: peek.corner
                        }
                    }
                }
            }
        }

        Repeater {
            id: cards
            // A stack shows its newest; spread, all of them.
            model: group.isSpread ? group.records : group.records.slice(0, 1)

            NotificationCard {
                id: card
                required property var modelData
                required property int index
                readonly property var notification: NotificationStore.live(modelData.nid)
                readonly property Region blurArea: Region { item: card; radius: 19 }

                Rectangle {
                    visible: group.focused && card.index === 0
                    anchors.fill: parent
                    anchors.margins: -2
                    radius: 21
                    color: "transparent"
                    border.width: 2
                    border.color: Qt.rgba(1, 1, 1, 0.85)
                }

                // A stack's top card sits over its peeks.
                parent: group.isSpread ? group : stack
                width: nc.width
                appName: modelData.app
                iconSource: modelData.icon
                iconPlain: modelData.plain ?? NotificationStore.plainSource(modelData.icon)
                summary: notification ? NotificationStore.summaryOf(notification) : modelData.summary
                body: {
                    if (group.stacked && Settings.notificationsSummarize && group.records.length > 1) {
                        const snippets = [];
                        for (let i = 0; i < Math.min(group.records.length, 3); i++) {
                            const r = group.records[i];
                            const liveN = NotificationStore.live(r.nid);
                            const rawPiece = liveN ? (NotificationStore.summaryOf(liveN) || NotificationStore.bodyOf(liveN)) : (r.summary || r.body);
                            const piece = NcText.plainNotificationText(rawPiece);
                            if (piece !== "") snippets.push(piece);
                        }
                        if (snippets.length > 0)
                            return Tr.fmt("%1 notifications: %2", group.records.length, snippets.join(" · "));
                    }
                    return notification ? NotificationStore.bodyOf(notification) : modelData.body;
                }
                time: modelData.time
                now: clock.date
                buttons: notification ? notification.actions.filter(a => a.identifier !== "default") : []
                onActivated: {
                    if (group.stacked) group.spreadOut(true);
                    else NotificationStore.open(modelData);
                }
                onCloseClicked: {
                    if (group.stacked) NotificationStore.clearApp(group.modelData.app);
                    else NotificationStore.dismissOne(modelData);
                }
                onCloseAllClicked: NotificationStore.clearAll()
                onSwipedDismiss: {
                    if (group.stacked) NotificationStore.clearApp(group.modelData.app);
                    else NotificationStore.dismissOne(modelData);
                }
                onContextRequested: (gx, gy) => {
                    const app = group.modelData.app;
                    const items = [];
                    const copyBody = [summary, NcText.plainNotificationText(body)].filter(s => s && s.trim() !== "").join("\n");
                    if (copyBody !== "") {
                        items.push({ text: Tr.t("Copy Notification Text"), action: () => Session.copyText(copyBody) });
                        items.push({ separator: true });
                    }
                    for (const entry of NotificationStore.appMenuEntries(app, () => NotificationStore.clearApp(app)))
                        items.push(entry);
                    if (group.stacked)
                        items.push({ text: Tr.fmt("Clear All from “%1”", app), action: () => NotificationStore.clearApp(app) });
                    else
                        items.push({ text: Tr.t("Clear"), action: () => NotificationStore.dismissOne(modelData) });
                    items.push({ separator: true });
                    items.push({ text: Tr.t("Notification Settings…"), action: () => Session.settings("notifications") });
                    const screen = Popups.screen ?? Quickshell.screens[0];
                    Popups.openMenu(screen, "nc-card", items, Math.max(8, screen.width - 260), Math.max(8, gy));
                }
            }
        }
    }
}
