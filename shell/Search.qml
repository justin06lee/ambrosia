import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import QtQuick
import Ambrosia
import "search_convert.mjs" as Convert
import "search_privacy.mjs" as SearchPrivacy
import "nc_weather.mjs" as NcWeather
import "clipboard_history.mjs" as ClipHist

// Search (Super+Space, or the magnifier in the menu bar): type to find an
// app, one of System Settings' panes, a file or a folder, or a sum to work
// out; arrows to choose, Return to open it (a sum's answer is copied;
// ⌘Return shows a file in its folder), Escape or a click outside to close. Settings' Spotlight pane says which
// kinds show. It covers the screen while open so the click outside lands here.
PanelWindow {
    id: search

    // The screen this window was made for (its live `screen` changes as it
    // maps and unmaps, which would loop through `visible`).
    required property ShellScreen home
    readonly property bool open: Popups.searchOpen && Popups.searchScreen === home
    property string query: ""
    property int current: 0
    // macOS 27 Spotlight Scope Modes: "" (All) | "apps" (⌘1) | "files" (⌘2) | "actions" (⌘3) | "clipboard" (⌘4)
    property string scopeMode: ""
    readonly property string scopeLabel:
        scopeMode === "apps" ? Tr.t("Apps")
        : scopeMode === "files" ? Tr.t("Files")
        : scopeMode === "actions" ? Tr.t("Actions")
        : scopeMode === "clipboard" ? Tr.t("Clipboard")
        : ""
    function toggleScope(mode) {
        scopeMode = scopeMode === mode ? "" : mode;
        current = 0;
    }
    // Persisted history of submitted queries (press Up on empty input to recall;
    // cleared via System Settings ▸ Spotlight ▸ Delete Search History…).
    readonly property var recentQueries: Array.from(Settings.searchHistory ?? [])
    property int historyCursor: -1
    // Where the pointer last was over the rows, while open.
    property var pointer: undefined
    readonly property int rowHeight: Theme.size.row.large
    readonly property int maxRows: 8

    // System Settings' panes, found by name like apps (the names Settings'
    // sidebar shows; a pane this computer lacks just opens Settings).
    readonly property var panes: [
        ["wifi", "Wi‑Fi", "wireless network internet"], ["bluetooth", "Bluetooth", "devices pair"],
        ["appleaccount", "Apple Account", "icloud apple id drive account"],
        ["network", "Network", "ethernet vpn"], ["battery", "Battery", "energy power low power mode"],
        ["general", "General", ""], ["about", "About", "name version serial"],
        ["softwareupdate", "Software Update", "updates upgrade"], ["storage", "Storage", "disk space"],
        ["datetime", "Date & Time", "clock time zone"], ["language", "Language & Region", "locale formats"],
        ["loginitems", "Login Items", "startup autostart"], ["sharing", "Sharing", "remote login ssh"],
        ["accessibility", "Accessibility", "zoom color filters sticky keys"], ["appearance", "Appearance", "dark light accent"],
        ["dock", "Desktop & Dock", "magnification hot corners"], ["displays", "Displays", "resolution scale night shift brightness"],
        ["menubar", "Menu Bar", "clock control center"], ["spotlight", "Spotlight", "search results"],
        ["wallpaper", "Wallpaper", "background picture"],
        ["notifications", "Notifications", "banners"], ["sound", "Sound", "volume output input alert"],
        ["focus", "Focus", "do not disturb"], ["lockscreen", "Lock Screen", "screen saver sleep"],
        ["privacy", "Privacy & Security", "camera microphone"], ["password", "Login Password", "change password"],
        ["users", "Users & Groups", "accounts"], ["keyboard", "Keyboard", "key repeat shortcuts input sources"],
        ["mouse", "Mouse", "tracking speed scrolling"], ["trackpad", "Trackpad", "tap to click"],
        ["printers", "Printers & Scanners", "print paper"],
    ]

    // How well a query matches: prefix (3), acronym (2.2/1.8), word start (2),
    // multi-word AND (1.6/1.1), substring (1), or 0.
    function score(q, name, words) {
        return Convert.scoreQuery(q, name, words);
    }

    // Files and folders by name, from Files' index (Files runs from login
    // with every visible name in the home in memory, so an answer takes a few
    // milliseconds): asked a moment after the typing pauses, from two
    // letters on. Each is {path, dir, thumb}, thumb the picture the
    // thumbnail cache already has of it.
    property var files: []
    readonly property string wanted: fold(query.trim())
    readonly property bool wantsFiles: wanted.length >= 2 && !((Settings.searchOff ?? []).includes("files") && (Settings.searchOff ?? []).includes("folders"))
    onWantedChanged: {
        if (wantsFiles) pause.restart();
        else files = [];
    }
    // The kind of file a name's ending says it is, as Spotlight's sheet of
    // file kinds sorts them ("files:images" in searchOff leaves one out).
    readonly property var kinds: ({
        developer: "c h cc cpp cxx hpp hh m mm rs go py rb php pl lua js mjs ts jsx tsx java kt swift cs sh bash zsh fish sql html htm css scss json yaml yml toml xml qml cmake mk diff patch",
        documents: "txt md markdown rtf doc docx odt pages tex epub",
        images: "png jpg jpeg gif webp heic heif tif tiff bmp svg avif ico raw cr2 nef arw dng psd xcf kra",
        movies: "mp4 m4v mov mkv webm avi mpg mpeg wmv flv",
        music: "mp3 m4a flac wav ogg oga opus aac aiff aif wma mid midi",
        pdfs: "pdf",
        presentations: "ppt pptx odp key",
        spreadsheets: "xls xlsx ods csv tsv numbers",
    })
    readonly property var kindByEnding: {
        const map = Object.create(null);
        for (const kind of Object.keys(kinds))
            for (const ending of kinds[kind].split(" ")) map[ending] = kind;
        return map;
    }
    function kindOf(name) {
        const dot = name.lastIndexOf(".");
        return (dot > 0 && kindByEnding[name.slice(dot + 1).toLowerCase()]) || "others";
    }
    // Lower case without accents, as the index folds names.
    function fold(text) {
        return text.normalize("NFKD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
    }
    // A folder as the line under a name gives it: "Documents › Taxes".
    readonly property string homeDir: Quickshell.env("HOME") ?? ""
    function where(folder) {
        if (folder === homeDir) return homeDir.slice(homeDir.lastIndexOf("/") + 1);
        return (folder.startsWith(homeDir + "/") ? folder.slice(homeDir.length + 1) : folder).split("/").join(" › ");
    }
    function find() {
        if (finder.running || !wantsFiles) return; // one at a time; it asks again when it's back
        finder.asked = wanted;
        finder.running = true;
    }
    Timer {
        id: pause
        interval: 40
        onTriggered: search.find()
    }
    Process {
        id: finder
        property string asked: ""
        command: ["busctl", "--user", "--auto-start=no", "--timeout=2", "--json=short", "call", "org.ambrosia.files", "/org/ambrosia/files",
            "org.ambrosia.Files", "Find", "si", asked, "24"]
        stdout: StdioCollector {
            onStreamFinished: {
                let found = [];
                try {
                    // Two strings each: the path (a folder's ends in a slash), its thumbnail.
                    const items = JSON.parse(text)?.data?.[0];
                    if (Array.isArray(items)) {
                        for (let i = 0; i + 1 < items.length; i += 2) {
                            if (typeof items[i] !== "string" || typeof items[i + 1] !== "string") continue;
                            found.push({ path: items[i].replace(/\/$/, ""), dir: items[i].endsWith("/"), thumb: items[i + 1] });
                        }
                    }
                } catch (error) {
                    // Files isn't running, or is an older one: no files then.
                }
                if (search.wantsFiles) search.files = found;
            }
        }
        onExited: if (asked !== search.wanted) search.find()
    }

    // Cached live currency rates written by Calculator (~/.cache/ambrosia/calculator-rates.json).
    property var currencyRates: ({})
    // Cached weather JSON shared with Notification Center (~/.cache/ambrosia/weather.json).
    property string weatherRaw: ""
    // Spotlight live City Weather (`weather <city>` / `<city> weather`) cache + async lookup.
    property var weatherCityCache: ({})
    property int weatherCityRev: 0
    readonly property string weatherCity: Convert.parseWeatherQuery(query)
    // Local Ambrosia Notes, Calendar events, and Reminders scanned on open.
    property var localItems: []
    // Live system status snapshot (IP, uptime, RAM, root storage) refreshed on open.
    property var sysStatus: null
    property string entropyHex: ""
    Process {
        id: entropyReader
        command: ["od", "-An", "-tx1", "-N", "128", "/dev/urandom"]
        stdout: StdioCollector {
            onStreamFinished: search.entropyHex = String(text ?? "").replace(/[^0-9a-fA-F]/g, "")
        }
    }
    // Spotlight live Dictionary Lookup (`define <word>`) cache + async lookup.
    property var dictCache: ({})
    property int dictRev: 0
    readonly property string defineWord: Convert.parseDefineQuery(query)

    function hasOwn(obj, key) {
        return obj !== null && obj !== undefined && Object.prototype.hasOwnProperty.call(obj, key);
    }

    onDefineWordChanged: {
        if (defineWord === "" || hasOwn(dictCache, defineWord)) {
            dictPause.stop();
            return;
        }
        dictPause.restart();
    }
    Timer {
        id: dictPause
        interval: 220
        onTriggered: {
            const w = search.defineWord;
            if (!w || search.hasOwn(search.dictCache, w) || dictFetcher.running)
                return;
            dictFetcher.word = w;
            dictFetcher.allowWeb = !(Settings.searchOff ?? []).includes("web");
            dictFetcher.running = true;
        }
    }
    Process {
        id: dictFetcher
        property string word: ""
        property bool allowWeb: true
        command: [
            "sh", "-c",
            'w="$1"; wenc="$2"; web="$3"; '
            + 'case "$w" in -*) exit 0 ;; esac; '
            + 'if command -v wn >/dev/null 2>&1; then '
            + '  out=$(wn "$w" -over 2>/dev/null); '
            + '  if printf "%s" "$out" | grep -q -- "--"; then printf "WN\\n%s" "$out"; exit 0; fi; '
            + 'fi; '
            + 'if [ "$web" = "1" ] && command -v curl >/dev/null 2>&1; then '
            + '  body=$(curl -sfL --proto =https --proto-redir =https --max-redirs 3 --max-time 3 --max-filesize 262144 "https://api.dictionaryapi.dev/api/v2/entries/en/$wenc" 2>/dev/null); '
            + '  if [ -n "$body" ]; then printf "JSON\\n%s" "$body"; exit 0; fi; '
            + 'fi',
            "sh",
            word,
            encodeURIComponent(word),
            allowWeb ? "1" : "0"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const w = dictFetcher.word;
                if (!w || w === "__proto__" || w === "constructor" || w === "prototype") return;
                const raw = String(text ?? "");
                let parsed = null;
                if (raw.startsWith("WN\n"))
                    parsed = Convert.parseWordNetText(w, raw.slice(3));
                else if (raw.startsWith("JSON\n"))
                    parsed = Convert.parseDictionaryJson(w, raw.slice(5));
                const next = Object.assign(Object.create(null), search.dictCache);
                const keys = Object.keys(next);
                if (keys.length >= 128)
                    delete next[keys[0]];
                next[w] = parsed; // null caches negative lookup for this session
                search.dictCache = next;
                search.dictRev += 1;
            }
        }
        onExited: {
            if (search.defineWord !== "" && !search.hasOwn(search.dictCache, search.defineWord))
                dictPause.restart();
        }
    }

    onWeatherCityChanged: {
        const key = weatherCity.toLowerCase();
        if (key === "" || hasOwn(weatherCityCache, key)) {
            weatherCityPause.stop();
            return;
        }
        weatherCityPause.restart();
    }
    Timer {
        id: weatherCityPause
        interval: 280
        onTriggered: {
            const c = search.weatherCity;
            const key = c.toLowerCase();
            if (!c || c.length > 100 || /[\r\n\0]/.test(c) || search.hasOwn(search.weatherCityCache, key) || weatherCityFetcher.running)
                return;
            if ((Settings.searchOff ?? []).includes("web"))
                return;
            weatherCityFetcher.city = c;
            weatherCityFetcher.running = true;
        }
    }
    Process {
        id: weatherCityFetcher
        property string city: ""
        command: [
            "sh", "-c",
            'c="$1"; if command -v curl >/dev/null 2>&1; then curl -sfL --proto =https --proto-redir =https --max-redirs 3 --max-time 4 --max-filesize 524288 "https://wttr.in/${c}?format=j1" 2>/dev/null; fi',
            "sh",
            encodeURIComponent(city)
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const key = weatherCityFetcher.city.toLowerCase();
                if (!key || key === "__proto__" || key === "constructor" || key === "prototype") return;
                const raw = String(text ?? "").trim();
                const next = Object.assign(Object.create(null), search.weatherCityCache);
                const keys = Object.keys(next);
                if (keys.length >= 128)
                    delete next[keys[0]];
                next[key] = raw;
                search.weatherCityCache = next;
                search.weatherCityRev += 1;
            }
        }
        onExited: {
            const key = search.weatherCity.toLowerCase();
            if (key !== "" && !search.hasOwn(search.weatherCityCache, key))
                weatherCityPause.restart();
        }
    }

    FileView {
        id: weatherCacheFile
        path: (Quickshell.env("XDG_CACHE_HOME") || (search.homeDir + "/.cache")) + "/ambrosia/weather.json"
        watchChanges: true
        printErrors: false
        onLoaded: {
            const raw = text();
            search.weatherRaw = (raw && raw.length <= (4 << 20)) ? raw : "";
        }
        onFileChanged: reload()
    }

    FileView {
        id: ratesFile
        path: (Quickshell.env("XDG_CACHE_HOME") || (search.homeDir + "/.cache")) + "/ambrosia/calculator-rates.json"
        watchChanges: true
        printErrors: false
        onLoaded: {
            try {
                const raw = text();
                if (!raw || raw.length > (4 << 20)) return;
                const parsed = JSON.parse(raw);
                if (parsed && parsed.rates) search.currencyRates = parsed.rates;
            } catch (_) {}
        }
        onFileChanged: reload()
    }

    Process {
        id: localScanner
        command: ["python3", "-c",
            'import os, re, glob, json\n'
            + 'def clean(s, lim=100):\n'
            + '  return str(s or "").replace("\\r", " ").replace("\\n", " ").replace("\\t", " ").strip()[:lim]\n'
            + 'def ics_unescape(s):\n'
            + '  return re.sub(r"\\\\([\\\\,;nN])", lambda m: " " if m.group(1) in "nN" else m.group(1), s)\n'
            + 'def is_reg(p):\n'
            + '  return os.path.isfile(p) and not os.path.islink(p)\n'
            + 'def safe_path(p):\n'
            + '  return "\\t" not in p and "\\n" not in p and "\\r" not in p\n'
            + 'xdg = os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share")\n'
            + 'base = os.path.join(xdg, "ambrosia")\n'
            + 'ndir = os.path.join(base, "notes")\n'
            + 'if os.path.isdir(ndir):\n'
            + '  seen_n = 0\n'
            + '  for root, dirs, files in os.walk(ndir):\n'
            + '    dirs[:] = [d for d in dirs if not d.startswith(".") and not os.path.islink(os.path.join(root, d))]\n'
            + '    rel = os.path.relpath(root, ndir)\n'
            + '    folder = "Notes" if rel == "." else rel\n'
            + '    for fn in files:\n'
            + '      if not fn.endswith(".md"): continue\n'
            + '      p = os.path.join(root, fn)\n'
            + '      if not safe_path(p) or not is_reg(p): continue\n'
            + '      try:\n'
            + '        with open(p, "r", encoding="utf-8", errors="ignore") as f: txt = f.read(4096)\n'
            + '      except Exception: continue\n'
            + '      title, locked, deleted = "", False, False\n'
            + '      if txt.startswith("---"):\n'
            + '        end = txt.find("\\n---", 3)\n'
            + '        hdr = txt[3:end] if end > 0 else ""\n'
            + '        if re.search(r"^deleted:\\s*\\S+", hdr, re.M): deleted = True\n'
            + '        if re.search(r"^locked:\\s*true\\b", hdr, re.M): locked = True\n'
            + '        m = re.search(r"^lock-title:\\s*(.+)$", hdr, re.M)\n'
            + '        if m: title = m.group(1).strip()\n'
            + '        body = txt[end+4:] if end > 0 else ""\n'
            + '      else: body = txt\n'
            + '      if deleted: continue\n'
            + '      if locked:\n'
            + '        title = title or "Locked Note"\n'
            + '      elif not title:\n'
            + '        for ln in body.splitlines():\n'
            + '          s = ln.lstrip("# ").strip()\n'
            + '          if s: title = s; break\n'
            + '      t = clean(title, 100)\n'
            + '      if t:\n'
            + '        print("note\\t" + t + "\\t" + clean(folder, 80) + "\\t" + p)\n'
            + '        seen_n += 1\n'
            + '        if seen_n >= 400: break\n'
            + '    if seen_n >= 400: break\n'
            + 'for sub, kind, tag in [("calendars", "event", "VEVENT"), ("reminders", "reminder", "VTODO")]:\n'
            + '  d = os.path.join(base, sub)\n'
            + '  if not os.path.isdir(d): continue\n'
            + '  for p in glob.glob(os.path.join(d, "*.ics")):\n'
            + '    if not safe_path(p) or not is_reg(p): continue\n'
            + '    try:\n'
            + '      with open(p, "r", encoding="utf-8", errors="ignore") as f: txt = f.read(262144)\n'
            + '    except Exception: continue\n'
            + '    txt = re.sub(r"\\r?\\n[ \\t]", "", txt.lstrip("\\ufeff"))\n'
            + '    cm = re.search(r"^X-WR-CALNAME(?:;[^:]*)?:([^\\r\\n]+)", txt, re.M | re.I)\n'
            + '    cname = clean(ics_unescape(cm.group(1)) if cm else os.path.splitext(os.path.basename(p))[0], 60)\n'
            + '    for blk in re.findall(r"BEGIN:" + tag + r"\\r?\\n(.*?)END:" + tag, txt, re.S | re.I):\n'
            + '      body_blk = re.sub(r"BEGIN:VALARM\\b.*?END:VALARM", "", blk, flags=re.S | re.I)\n'
            + '      if kind == "reminder" and re.search(r"^STATUS(?:;[^:]*)?:\\s*COMPLETED\\b", body_blk, re.M | re.I): continue\n'
            + '      sm = re.search(r"^SUMMARY(?:;[^:]*)?:([^\\r\\n]+)", body_blk, re.M | re.I)\n'
            + '      if not sm: continue\n'
            + '      dm = re.search(r"^(?:DTSTART|DUE)(?:;[^:]*)?:(\\d{8})", body_blk, re.M | re.I)\n'
            + '      when = (dm.group(1)[:4]+"-"+dm.group(1)[4:6]+"-"+dm.group(1)[6:8]) if dm else ""\n'
            + '      det = clean(cname + (" · " + when if when else ""), 80)\n'
            + '      title = clean(ics_unescape(sm.group(1)), 100)\n'
            + '      if title: print(kind + "\\t" + title + "\\t" + det + "\\t" + p)\n'
            + 'for mp in [os.path.join(base, "ambrosia-mail", "messages.json"), os.path.join(xdg, "ambrosia-mail", "messages.json"), os.path.join(base, "mail", "messages.json")]:\n'
            + '  if not is_reg(mp) or os.path.getsize(mp) > 8*1024*1024: continue\n'
            + '  try:\n'
            + '    with open(mp, "r", encoding="utf-8", errors="ignore") as f: arr = json.load(f)\n'
            + '  except Exception: continue\n'
            + '  if isinstance(arr, list):\n'
            + '    valid = [m for m in arr if isinstance(m, dict) and str(m.get("mailbox") or "").lower() not in ("trash", "junk")]\n'
            + '    valid.sort(key=lambda m: float(m.get("timestamp") or 0) if isinstance(m.get("timestamp"), (int, float)) else 0.0, reverse=True)\n'
            + '    for m in valid[:150]:\n'
            + '      subj = clean(m.get("subject"), 100)\n'
            + '      who = clean(m.get("sender") or m.get("from"), 80) or "Mail"\n'
            + '      mid = clean(m.get("id"), 120)\n'
            + '      if subj: print("mail\\t" + subj + "\\t" + who + "\\t" + mid)\n'
            + '  break\n'
            + 'cp = os.path.join(base, "contacts", "index.json")\n'
            + 'if is_reg(cp) and os.path.getsize(cp) <= 4*1024*1024:\n'
            + '  try:\n'
            + '    with open(cp, "r", encoding="utf-8", errors="ignore") as f: arr = json.load(f)\n'
            + '  except Exception: arr = []\n'
            + '  if isinstance(arr, list):\n'
            + '    for c in arr[:200]:\n'
            + '      if not isinstance(c, dict): continue\n'
            + '      nm = clean(c.get("name"), 80)\n'
            + '      ems = c.get("emails") or []\n'
            + '      em = clean(ems[0], 120) if isinstance(ems, list) and ems else ""\n'
            + '      if nm and em: print("contact\\t" + nm + "\\t" + em + "\\t" + em)\n'
            + 'mdir = os.path.expanduser("~/Music")\n'
            + 'if os.path.isdir(mdir):\n'
            + '  seen_m = 0\n'
            + '  exts = (".mp3", ".flac", ".m4a", ".aac", ".ogg", ".opus", ".wav")\n'
            + '  for root, dirs, files in os.walk(mdir):\n'
            + '    dirs[:] = [d for d in dirs if not d.startswith(".") and not os.path.islink(os.path.join(root, d))]\n'
            + '    rel = os.path.relpath(root, mdir)\n'
            + '    alb = "Music" if rel == "." else rel.replace(os.sep, " · ")\n'
            + '    for fn in files:\n'
            + '      if not fn.lower().endswith(exts): continue\n'
            + '      p = os.path.join(root, fn)\n'
            + '      if not safe_path(p) or not is_reg(p): continue\n'
            + '      title = clean(os.path.splitext(fn)[0].replace("_", " "), 100)\n'
            + '      if title: print("music\\t" + title + "\\t" + clean(alb, 80) + "\\t" + p)\n'
            + '      seen_m += 1\n'
            + '      if seen_m >= 250: break\n'
            + '    if seen_m >= 250: break\n']
        stdout: StdioCollector {
            onStreamFinished: {
                search.localItems = Convert.parseLocalItems(text);
            }
        }
    }

    Process {
        id: sysStatusReader
        command: [
            "sh", "-c",
            'printf "host=%s\\n" "$(hostname 2>/dev/null || true)"; '
            + 'printf "ip=%s\\n" "$(hostname -I 2>/dev/null | awk \'{print $1}\')"; '
            + 'awk \'{printf "uptimeSec=%d\\n", $1}\' /proc/uptime 2>/dev/null || true; '
            + 'awk \'/^MemTotal:/{t=$2} /^MemAvailable:/{a=$2} END{if(t>0) printf "memUsedMb=%d\\nmemTotalMb=%d\\n", int((t-a)/1024), int(t/1024)}\' /proc/meminfo 2>/dev/null || true; '
            + 'df -BG --output=avail,size / 2>/dev/null | awk \'NR==2{gsub(/G/,""); printf "diskAvailGb=%s\\ndiskTotalGb=%s\\n", $1, $2}\''
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                search.sysStatus = Convert.parseSystemStatus(text, Tr);
            }
        }
    }

    // Arithmetic, math functions, natural percentages, and unit conversions.
    function calculate(text) {
        return Convert.evaluateMath(text);
    }

    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    readonly property var activePlayer: (Mpris.players?.values ?? []).find(p => p && p.isPlaying) ?? (Mpris.players?.values ?? [])[0] ?? null

    function localizeClipDetail(raw) {
        const parts = String(raw || "").split(" · ");
        return parts.map(p => {
            if (p === "Just now") return Tr.t("Just now");
            let m = p.match(/^(\d+)m ago$/);
            if (m) return Tr.fmt("%1m ago", m[1]);
            m = p.match(/^(\d+)h ago$/);
            if (m) return Tr.fmt("%1h ago", m[1]);
            m = p.match(/^(\d+) lines$/);
            if (m) return Tr.fmt("%1 lines", m[1]);
            m = p.match(/^(\d+) chars?$/);
            if (m) return Tr.fmt("%1 chars", m[1]);
            return Tr.t(p);
        }).join(" · ");
    }

    // macOS 27 Spotlight Quick System Actions & Quick Keys.
    readonly property var actions: [
        { enTitle: Theme.dark ? "Switch to Light Mode" : "Switch to Dark Mode", title: Theme.dark ? Tr.t("Switch to Light Mode") : Tr.t("Switch to Dark Mode"), detail: Tr.t("Appearance Action"), icon: "org.ambrosia.settings", quickKey: "dm", keywords: ["dark", "light", "mode", "theme", "appearance", "toggle"], run: () => Appearance.setDark(!Theme.dark) },
        { enTitle: "Lock Screen", title: Tr.t("Lock Screen"), detail: Tr.t("System Action"), icon: "system-lock-screen", quickKey: "lk", keywords: ["lock", "screen", "security"], run: () => Session.lock() },
        { enTitle: "Put Display to Sleep", title: Tr.t("Put Display to Sleep"), detail: Tr.t("Display Action"), icon: "video-display", quickKey: "ds", keywords: ["display sleep", "screen off", "sleep display", "monitor off"], run: () => Quickshell.execDetached(["kscreen-doctor", "--dpms", "off"]) },
        { enTitle: "Sleep", title: Tr.t("Sleep"), detail: Tr.t("System Action"), icon: "system-suspend", quickKey: "sl", keywords: ["sleep", "suspend", "power"], run: () => Session.sleep() },
        { enTitle: Settings.clockAnalog ? "Switch to Digital Clock" : "Switch to Analog Clock", title: Settings.clockAnalog ? Tr.t("Switch to Digital Clock") : Tr.t("Switch to Analog Clock"), detail: Tr.t("Menu Bar Action"), icon: "org.kde.kclock", quickKey: "ac", keywords: ["analog clock", "digital clock", "clock", "menu bar", "time"], run: () => { Settings.clockAnalog = !Settings.clockAnalog; } },
        { enTitle: Settings.bgSoundsEnabled ? "Turn Off Background Sounds" : ("Play Background Sounds (" + Settings.bgSoundKind + ")"), title: Settings.bgSoundsEnabled ? Tr.t("Turn Off Background Sounds") : Tr.fmt("Play Background Sounds (%1)", Tr.t(Settings.bgSoundKind)), detail: Tr.t("Accessibility Action"), icon: "audio-speakers", quickKey: "bg", keywords: ["background sounds", "rain", "ocean", "stream", "fire", "night", "white noise", "dark noise", "ambient"], run: () => { Settings.bgSoundsEnabled = !Settings.bgSoundsEnabled; } },
        { enTitle: "Hearing & Background Sounds", title: Tr.t("Hearing & Background Sounds"), detail: Tr.t("Control Center Popover"), icon: "audio-headphones", quickKey: "hr", keywords: ["hearing", "background sounds", "ambient", "rain", "ocean", "stream", "noise", "equalizer"], run: () => Popups.toggleStatusPopover(search.home, "hearing", Tr.isRtl ? 160 : ((search.home?.width ?? 1440) - 180)) },
        { enTitle: "Speak Clipboard Text", title: Tr.t("Speak Clipboard Text"), detail: Tr.t("Accessibility Speech Action"), icon: "audio-speakers", quickKey: "spk", keywords: ["speak", "speech", "read aloud", "tts", "clipboard", "voice", "accessibility"], run: () => Session.speakClipboard() },
        { enTitle: "Stop Speaking", title: Tr.t("Stop Speaking"), detail: Tr.t("Accessibility Speech Action"), icon: "audio-speakers", quickKey: "stpspk", keywords: ["stop speaking", "silence", "speech", "tts", "accessibility"], run: () => Session.stopSpeaking() },
        { enTitle: "Take Screenshot", title: Tr.t("Take Screenshot"), detail: Tr.t("Screenshot Toolbar"), icon: "applets-screenshooter", quickKey: "sc", keywords: ["screenshot", "capture", "screen", "record"], run: () => Session.run(["ambrosia", "screenshot", "bar"]) },
        { enTitle: "Extract Text from Screen", title: Tr.t("Extract Text from Screen"), detail: Tr.t("Live Text OCR Action"), icon: "applets-screenshooter", quickKey: "ocr", keywords: ["ocr", "live text", "extract text", "copy text", "screen text", "scan"], run: () => Session.extractTextFromScreen() },
        { enTitle: "Pick Screen Color", title: Tr.t("Pick Screen Color"), detail: Tr.t("Digital Color Meter Action"), icon: "kcolorchooser", quickKey: "pick", keywords: ["color picker", "eyedropper", "digital color meter", "hex", "sample color", "pick color"], run: () => Session.pickScreenColor() },
        { enTitle: "Force Quit Applications", title: Tr.t("Force Quit Applications"), detail: Tr.t("System Action"), icon: "utilities-system-monitor", quickKey: "fq", keywords: ["force", "quit", "kill", "freeze"], run: () => { Popups.forceQuitOpen = true; } },
        { enTitle: Settings.doNotDisturb ? "Turn Off Do Not Disturb" : "Turn On Do Not Disturb", title: Settings.doNotDisturb ? Tr.t("Turn Off Do Not Disturb") : Tr.t("Turn On Do Not Disturb"), detail: Tr.t("Focus Action"), icon: "notifications-disabled", quickKey: "dnd", keywords: ["dnd", "do not disturb", "focus", "mute", "notifications"], run: () => { const next = !Settings.doNotDisturb; Settings.doNotDisturb = next; if (!next) Settings.dndUntil = 0; } },
        { enTitle: Appearance.nightLight ? "Turn Off Night Shift" : "Turn On Night Shift", title: Appearance.nightLight ? Tr.t("Turn Off Night Shift") : Tr.t("Turn On Night Shift"), detail: Tr.t("Display Action"), icon: "org.ambrosia.settings", quickKey: "ns", keywords: ["night shift", "night light", "warm", "blue light", "display"], run: () => Appearance.setNightLight(!Appearance.nightLight) },
        { enTitle: Settings.stageManager ? "Turn Off Stage Manager" : "Turn On Stage Manager", title: Settings.stageManager ? Tr.t("Turn Off Stage Manager") : Tr.t("Turn On Stage Manager"), detail: Tr.t("Desktop Action"), icon: "org.ambrosia.settings", quickKey: "stm", keywords: ["stage manager", "windows", "desktop", "workspace"], run: () => { Settings.stageManager = !Settings.stageManager; } },
        { enTitle: Settings.dockAutohide ? "Turn Dock Hiding Off" : "Turn Dock Hiding On", title: Settings.dockAutohide ? Tr.t("Turn Dock Hiding Off") : Tr.t("Turn Dock Hiding On"), detail: Tr.t("Dock Action"), icon: "org.ambrosia.settings", quickKey: "dh", keywords: ["dock", "autohide", "hide dock", "show dock"], run: () => { Settings.dockAutohide = !Settings.dockAutohide; } },
        { enTitle: Settings.desktopStacks ? "Turn Off Desktop Stacks" : "Turn On Desktop Stacks", title: Settings.desktopStacks ? Tr.t("Turn Off Desktop Stacks") : Tr.t("Turn On Desktop Stacks"), detail: Tr.t("Desktop Action"), icon: "org.ambrosia.files", quickKey: "st", keywords: ["stacks", "desktop", "group", "organize"], run: () => { Settings.desktopStacks = !Settings.desktopStacks; } },
        { enTitle: "Desktop View Options", title: Tr.t("Desktop View Options"), detail: Tr.t("Desktop Action"), icon: "org.ambrosia.files", quickKey: "dvo", keywords: ["desktop view options", "icon size", "grid spacing", "show item info", "desktop"], run: () => Popups.openDesktopViewOptions(search.home) },
        { enTitle: "Screen Mirroring", title: Tr.t("Screen Mirroring"), detail: Tr.t("Display Action"), icon: "org.ambrosia.settings", quickKey: "smr", keywords: ["screen mirroring", "displays", "mirror", "extend", "monitor"], run: () => Popups.toggleStatusPopover(search.home, "displays", Tr.isRtl ? 160 : ((search.home?.width ?? 1440) - 160)) },
        { enTitle: Settings.reduceTransparency ? "Turn Off Reduce Transparency" : "Turn On Reduce Transparency", title: Settings.reduceTransparency ? Tr.t("Turn Off Reduce Transparency") : Tr.t("Turn On Reduce Transparency"), detail: Tr.t("Accessibility Action"), icon: "org.ambrosia.settings", quickKey: "rt", keywords: ["transparency", "accessibility", "glass", "opaque", "contrast"], run: () => { Settings.reduceTransparency = !Settings.reduceTransparency; } },
        { enTitle: Settings.increaseContrast ? "Turn Off Increase Contrast" : "Turn On Increase Contrast", title: Settings.increaseContrast ? Tr.t("Turn Off Increase Contrast") : Tr.t("Turn On Increase Contrast"), detail: Tr.t("Accessibility Action"), icon: "org.ambrosia.settings", quickKey: "hc", keywords: ["contrast", "accessibility", "borders", "high contrast"], run: () => { Settings.increaseContrast = !Settings.increaseContrast; } },
        { enTitle: Settings.showBorders ? "Turn Off Show Borders" : "Turn On Show Borders", title: Settings.showBorders ? Tr.t("Turn Off Show Borders") : Tr.t("Turn On Show Borders"), detail: Tr.t("Accessibility Action"), icon: "org.ambrosia.settings", quickKey: "sb", keywords: ["borders", "accessibility", "outline", "show borders"], run: () => { Settings.showBorders = !Settings.showBorders; } },
        { enTitle: Settings.differentiateWithoutColor ? "Turn Off Differentiate Without Color" : "Turn On Differentiate Without Color", title: Settings.differentiateWithoutColor ? Tr.t("Turn Off Differentiate Without Color") : Tr.t("Turn On Differentiate Without Color"), detail: Tr.t("Accessibility Action"), icon: "org.ambrosia.settings", quickKey: "dwc", keywords: ["color", "accessibility", "differentiate", "colorblind", "labels"], run: () => { Settings.differentiateWithoutColor = !Settings.differentiateWithoutColor; } },
        { enTitle: "Toggle Invert Colors", title: Tr.t("Toggle Invert Colors"), detail: Tr.t("Accessibility Action"), icon: "org.ambrosia.settings", quickKey: "ic", keywords: ["invert", "colors", "accessibility", "negative", "display"], run: () => Quickshell.execDetached(["sh", "-c", "if qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded invert 2>/dev/null | grep -qx true; then qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect invert; kwriteconfig6 --file kwinrc --group Plugins --key invertEnabled false --notify; else kwriteconfig6 --file kwinrc --group Plugins --key invertEnabled true --notify; qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.loadEffect invert; qdbus6 org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut Invert; fi"]) },
        { enTitle: "Toggle Color Filters", title: Tr.t("Toggle Color Filters"), detail: Tr.t("Accessibility Action"), icon: "org.ambrosia.settings", quickKey: "cf", keywords: ["color filters", "colorblind", "accessibility", "display"], run: () => Quickshell.execDetached(["sh", "-c", "if qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded colorblindnesscorrection 2>/dev/null | grep -qx true; then qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect colorblindnesscorrection; kwriteconfig6 --file kwinrc --group Plugins --key colorblindnesscorrectionEnabled false --notify; else kwriteconfig6 --file kwinrc --group Plugins --key colorblindnesscorrectionEnabled true --notify; qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.loadEffect colorblindnesscorrection; fi"]) },
        { enTitle: "Toggle Reduce Motion", title: Tr.t("Toggle Reduce Motion"), detail: Tr.t("Accessibility Action"), icon: "org.ambrosia.settings", quickKey: "rm", keywords: ["reduce motion", "animations", "accessibility", "motion"], run: () => {
            const next = !Settings.reduceMotion;
            Settings.reduceMotion = next;
            Quickshell.execDetached(["sh", "-c", next
                ? "kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor 0 --notify"
                : "kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor --delete --notify"]);
        } },
        { enTitle: Settings.menuBarSize === "large" ? "Use Default Menu Bar Size" : "Use Large Menu Bar Size", title: Settings.menuBarSize === "large" ? Tr.t("Use Default Menu Bar Size") : Tr.t("Use Large Menu Bar Size"), detail: Tr.t("Accessibility Action"), icon: "org.ambrosia.settings", keywords: ["menu bar", "large", "size", "accessibility", "font"], run: () => { Settings.menuBarSize = Settings.menuBarSize === "large" ? "default" : "large"; } },
        { enTitle: "Emoji & Symbols", title: Tr.t("Emoji & Symbols"), detail: Tr.t("Character Viewer"), icon: "accessories-character-map", quickKey: "em", keywords: ["emoji", "symbols", "characters", "unicode", "smiley"], run: () => Popups.toggleEmoji(search.home) },
        { enTitle: "Switch Input Source", title: Tr.t("Switch Input Source"), detail: Tr.fmt("Keyboard Action (%1)", InputSources.active.longName), icon: "preferences-desktop-keyboard", quickKey: "is", keywords: ["input source", "keyboard layout", "language", "globe", "switch"], run: () => InputSources.next() },
        { enTitle: "Open Control Center", title: Tr.t("Open Control Center"), detail: Tr.t("System Action"), icon: "org.ambrosia.settings", quickKey: "cc", keywords: ["control center", "wifi", "bluetooth", "brightness", "sound"], run: () => Popups.toggleControlCenter(search.home) },
        { enTitle: "Open Notification Center", title: Tr.t("Open Notification Center"), detail: Tr.t("System Action"), icon: "preferences-desktop-notifications", quickKey: "nc", keywords: ["notification center", "notifications", "widgets", "today"], run: () => Popups.toggleNotificationCenter(search.home) },
        { enTitle: "Clear All Notifications", title: Tr.t("Clear All Notifications"), detail: Tr.t("Notification Center Action"), icon: "preferences-desktop-notifications", quickKey: "cn", keywords: ["clear", "dismiss", "notifications"], run: () => NotificationStore.clearAll() },
        { enTitle: "Clear Clipboard History", title: Tr.t("Clear Clipboard History"), detail: Tr.t("Spotlight Action"), icon: "edit-paste", quickKey: "ccb", keywords: ["clear clipboard", "clipboard", "history", "pasteboard"], run: () => ClipboardHistory.clear() },
        { enTitle: "Compose New Mail", title: Tr.t("Compose New Mail"), detail: Tr.t("Mail Action"), icon: "org.ambrosia.mail", quickKey: "nm", keywords: ["compose", "new email", "new mail", "send mail"], run: () => Session.run(["ambrosia-mail", "--", "mailto:"]) },
        { enTitle: "Send Message", title: Tr.t("Send Message"), detail: Tr.t("Messages Action"), icon: "org.ambrosia.messages", quickKey: "sm", keywords: ["send message", "new message", "messages", "chat"], run: () => Session.run(["ambrosia-messages", "--new"]) },
        { enTitle: "New Note", title: Tr.t("New Note"), detail: Tr.t("Notes Action"), icon: "org.ambrosia.notes", quickKey: "nn", keywords: ["new note", "notes", "jot", "memo"], run: () => Session.run(["ambrosia-notes", "--new"]) },
        { enTitle: "New Quick Note", title: Tr.t("New Quick Note"), detail: Tr.t("Notes Action"), icon: "org.ambrosia.notes", quickKey: "qn", keywords: ["quick note", "notes", "jot", "scratchpad"], run: () => Session.run(["ambrosia-notes", "--quicknote"]) },
        { enTitle: "New Terminal Window", title: Tr.t("New Terminal Window"), detail: Tr.t("Terminal Action"), icon: "utilities-terminal", quickKey: "term", keywords: ["terminal", "shell", "console", "command line", "ghostty", "bash", "zsh"], run: () => Session.openTerminal(Quickshell.env("HOME") || "") },
        { enTitle: Pipewire.defaultAudioSink?.audio?.muted ? "Unmute Audio" : "Mute Audio", title: Pipewire.defaultAudioSink?.audio?.muted ? Tr.t("Unmute Audio") : Tr.t("Mute Audio"), detail: Tr.t("Sound Action"), icon: "audio-speakers", quickKey: "mt", keywords: ["mute", "unmute", "volume", "sound", "audio", "silence"], run: () => { if (Pipewire.defaultAudioSink?.audio) Pipewire.defaultAudioSink.audio.muted = !Pipewire.defaultAudioSink.audio.muted; } },
        { enTitle: search.activePlayer?.isPlaying ? "Pause Media" : "Play Media", title: search.activePlayer?.isPlaying ? Tr.t("Pause Media") : Tr.t("Play Media"), detail: search.activePlayer?.trackTitle ? Tr.fmt("Now Playing · %1", search.activePlayer.trackTitle) : Tr.t("Media Action"), icon: "org.ambrosia.music", quickKey: "pp", keywords: ["play", "pause", "music", "media", "playback", "toggle"], run: () => { if (search.activePlayer) search.activePlayer.togglePlaying(); else Session.run(["ambrosia-music"]); } },
        { enTitle: "Next Track", title: Tr.t("Next Track"), detail: Tr.t("Media Action"), icon: "org.ambrosia.music", quickKey: "nxt", keywords: ["next", "skip", "track", "song", "music", "forward"], run: () => { if (search.activePlayer?.canGoNext) search.activePlayer.next(); } },
        { enTitle: "Previous Track", title: Tr.t("Previous Track"), detail: Tr.t("Media Action"), icon: "org.ambrosia.music", quickKey: "prv", keywords: ["previous", "back", "track", "song", "music", "rewind"], run: () => { if (search.activePlayer?.canGoPrevious) search.activePlayer.previous(); } },
        { enTitle: "Start Screen Saver", title: Tr.t("Start Screen Saver"), detail: Tr.t("Display Action"), icon: "preferences-desktop-screensaver", quickKey: "sv", keywords: ["screen saver", "screensaver", "lock", "idle"], run: () => Session.lock() },
        { enTitle: "New TextEdit Document", title: Tr.t("New TextEdit Document"), detail: Tr.t("TextEdit Action"), icon: "org.ambrosia.textedit", quickKey: "nt", keywords: ["new document", "textedit", "write", "rtf"], run: () => Session.run(["ambrosia-textedit", "--new"]) },
        { enTitle: "New Reminder", title: Tr.t("New Reminder"), detail: Tr.t("Reminders Action"), icon: "org.ambrosia.reminders", quickKey: "nr", keywords: ["new reminder", "reminders", "todo", "task"], run: () => Session.run(["ambrosia-reminders", "--new"]) },
        { enTitle: "New Calendar Event", title: Tr.t("New Calendar Event"), detail: Tr.t("Calendar Action"), icon: "org.ambrosia.calendar", quickKey: "ne", keywords: ["new event", "calendar", "schedule", "appointment"], run: () => Session.run(["ambrosia-calendar", "--new"]) },
        { enTitle: "New Files Window", title: Tr.t("New Files Window"), detail: Tr.t("Files Action"), icon: "org.ambrosia.files", quickKey: "nf", keywords: ["new finder", "new files", "browse files"], run: () => Session.run(["ambrosia-files", "--new-window"]) },
        { enTitle: "Mission Control", title: Tr.t("Mission Control"), detail: Tr.t("Window Action"), icon: "org.ambrosia.settings", quickKey: "mc", keywords: ["mission control", "spaces", "expose", "overview", "windows"], run: () => Apps.missionControl() },
        { enTitle: "Application Windows", title: Tr.t("Application Windows"), detail: Tr.t("Window Action"), icon: "org.ambrosia.settings", quickKey: "ae", keywords: ["app expose", "application windows", "expose", "spread"], run: () => Apps.kwin("Ambrosia App Windows") },
        { enTitle: "Tile Window to Left of Screen", title: Tr.t("Tile Window to Left of Screen"), detail: Tr.t("Window Tiling Action"), icon: "org.ambrosia.settings", quickKey: "tl", keywords: ["tile left", "snap left", "left half", "move resize", "window"], run: () => Apps.kwin("Ambrosia Tile Left") },
        { enTitle: "Tile Window to Right of Screen", title: Tr.t("Tile Window to Right of Screen"), detail: Tr.t("Window Tiling Action"), icon: "org.ambrosia.settings", quickKey: "tr", keywords: ["tile right", "snap right", "right half", "move resize", "window"], run: () => Apps.kwin("Ambrosia Tile Right") },
        { enTitle: "Tile Window to Top of Screen", title: Tr.t("Tile Window to Top of Screen"), detail: Tr.t("Window Tiling Action"), icon: "org.ambrosia.settings", quickKey: "tt", keywords: ["tile top", "top half", "move resize", "window"], run: () => Apps.kwin("Ambrosia Tile Top") },
        { enTitle: "Tile Window to Bottom of Screen", title: Tr.t("Tile Window to Bottom of Screen"), detail: Tr.t("Window Tiling Action"), icon: "org.ambrosia.settings", quickKey: "tb", keywords: ["tile bottom", "bottom half", "move resize", "window"], run: () => Apps.kwin("Ambrosia Tile Bottom") },
        { enTitle: "Fill Window", title: Tr.t("Fill Window"), detail: Tr.t("Window Tiling Action"), icon: "org.ambrosia.settings", quickKey: "fw", keywords: ["fill", "maximize", "expand", "move resize", "window"], run: () => Apps.kwin("Ambrosia Tile Fill") },
        { enTitle: "Center Window", title: Tr.t("Center Window"), detail: Tr.t("Window Tiling Action"), icon: "org.ambrosia.settings", quickKey: "cw", keywords: ["center", "middle", "move resize", "window"], run: () => Apps.kwin("Ambrosia Tile Center") },
        { enTitle: "Return Window to Previous Size", title: Tr.t("Return Window to Previous Size"), detail: Tr.t("Window Tiling Action"), icon: "org.ambrosia.settings", quickKey: "rw", keywords: ["return previous size", "untile", "restore", "window"], run: () => Apps.kwin("Ambrosia Return Previous Size") },
        { enTitle: "Arrange Windows Left & Right", title: Tr.t("Arrange Windows Left & Right"), detail: Tr.t("Window Tiling Action"), icon: "org.ambrosia.settings", quickKey: "ar", keywords: ["arrange", "split", "side by side", "left right", "window"], run: () => Apps.kwin("Ambrosia Arrange Left Right") },
        { enTitle: "Move Window to Next Display", title: Tr.t("Move Window to Next Display"), detail: Tr.t("Window Tiling Action"), icon: "org.ambrosia.settings", quickKey: "md", keywords: ["move display", "next monitor", "other screen", "window"], run: () => Apps.kwin("Ambrosia Move Next Screen") },
        { enTitle: "Edit Widgets…", title: Tr.t("Edit Widgets…"), detail: Tr.t("Notification Center Action"), icon: "preferences-desktop-notifications", quickKey: "ew", keywords: ["edit widgets", "widgets", "today", "add widget"], run: () => Popups.openEditWidgets(search.home) },
        { enTitle: "Open System Settings", title: Tr.t("Open System Settings"), detail: Tr.t("System Action"), icon: "org.ambrosia.settings", quickKey: "ss", keywords: ["system settings", "preferences"], run: () => Session.settings("") },
        { enTitle: "Show Desktop", title: Tr.t("Show Desktop"), detail: Tr.t("Mission Control Action"), icon: "org.ambrosia.files", quickKey: "sd", keywords: ["desktop", "reveal", "windows", "hide all"], run: () => Session.showDesktop() },
        { enTitle: "Empty Trash…", title: Tr.t("Empty Trash…"), detail: Tr.t("Files Action"), icon: "user-trash", quickKey: "et", keywords: ["trash", "empty", "bin", "delete"], run: () => Session.askEmptyTrash(search.home, true, false) },
        { enTitle: "Log Out…", title: Tr.t("Log Out…"), detail: Tr.t("System Action"), icon: "system-log-out", keywords: ["logout", "log out", "sign out"], run: () => Session.askLogOut(search.home) },
        { enTitle: "Restart…", title: Tr.t("Restart…"), detail: Tr.t("System Action"), icon: "system-reboot", keywords: ["restart", "reboot"], run: () => Session.askRestart(search.home) },
        { enTitle: "Shut Down…", title: Tr.t("Shut Down…"), detail: Tr.t("System Action"), icon: "system-shutdown", keywords: ["shutdown", "shut down", "power off"], run: () => Session.askShutDown(search.home) },
    ]

    // What the query finds, best first: a sum's answer, then apps,
    // Settings' panes and files by how well their names match (an app before
    // a pane before a file that match as well; files keep the order Files
    // gave them, at most six). Each is {name, detail, icon, open()}, with
    // picture where a file has a thumbnail.
    readonly property var results: {
        const q = query.trim().toLowerCase();
        const scope = search.scopeMode;
        if (q === "" && scope === "") return [];
        const off = Settings.searchOff;
        const found = [];
        // Dedicated macOS 27 Spotlight Scope Modes (⌘1 Apps, ⌘2 Files, ⌘3 Actions, ⌘4 Clipboard).
        if (scope === "clipboard") {
            if (ClipboardHistory.enabled) {
                const clipHits = ClipHist.searchClips(ClipboardHistory.entries, q === "" ? "clip" : ("clip " + query.trim()), Date.now(), ClipboardHistory.maxAgeMs, Tr);
                for (const c of clipHits.items) {
                    found.push({
                        name: c.preview,
                        copyValue: c.kind === "Image" ? "" : c.text,
                        detail: search.localizeClipDetail(c.detail),
                        picture: c.imagePath || "",
                        icon: c.kind === "Files" ? "document-open" : (c.kind === "Image" ? "image-x-generic" : "edit-paste"),
                        category: "Clipboard",
                        rank: c.rank,
                        open: () => ClipboardHistory.restoreClip(c)
                    });
                }
            }
            return found.slice(0, maxRows);
        }
        if (scope === "actions") {
            for (const act of actions) {
                const name = act.title.toLowerCase();
                const enName = (act.enTitle || act.title).toLowerCase();
                const rank = q === "" ? 2 : score(q, name, [name, enName].concat(act.keywords));
                if (q === "" || rank > 0)
                    found.push({ name: act.title, detail: act.detail, quickKey: act.quickKey || "", icon: act.icon, category: "Actions", rank: rank + (act.quickKey ? 0.1 : 0), open: act.run });
            }
            found.sort((a, b) => b.rank - a.rank || a.name.localeCompare(b.name));
            return found.slice(0, maxRows);
        }
        if (scope === "apps") {
            for (const entry of off.includes("apps") ? [] : DesktopEntries.applications.values) {
                if (entry.noDisplay) continue;
                const name = entry.name.toLowerCase();
                const enName = Apps.canonicalAppName(entry.id).toLowerCase();
                const words = [name, entry.genericName.toLowerCase()].concat(enName ? [enName] : []).concat(entry.keywords.map(k => k.toLowerCase()));
                const rank = q === "" ? 1 : Math.max(score(q, name, words), enName ? score(q, enName, words) : 0);
                if (q === "" || rank > 0)
                    found.push({ name: entry.name, detail: entry.genericName || entry.comment, icon: entry.icon, category: "Applications", app: true, rank, open: () => Apps.activateEntry(entry.id) });
            }
            found.sort((a, b) => b.rank - a.rank || a.name.localeCompare(b.name));
            return found.slice(0, maxRows);
        }
        if (scope === "files") {
            if (q === "") return [];
            const excluded = Settings.searchExcludedPaths ?? [];
            const directPath = (off.includes("files") && off.includes("folders")) ? null : Convert.parseFilePath(query.trim(), homeDir);
            if (directPath !== null && !SearchPrivacy.isExcludedPath(directPath.path, excluded, homeDir)) {
                const looksFile = directPath.name.includes(".") && !directPath.name.startsWith(".");
                found.push({
                    name: directPath.name,
                    detail: directPath.display,
                    path: directPath.path,
                    copyValue: directPath.path,
                    dir: !looksFile,
                    icon: looksFile ? "ambrosia-document" : "ambrosia-folder",
                    fallback: looksFile ? "text-x-generic" : "folder",
                    category: looksFile ? "Files" : "Folders",
                    rank: 8.8,
                    open: () => Session.open(directPath.path)
                });
            }
            const words = wanted.split(/\s+/);
            let shown = 0;
            for (const file of files) {
                if (SearchPrivacy.isExcludedPath(file.path, excluded, homeDir)) continue;
                const name = file.path.slice(file.path.lastIndexOf("/") + 1), folded = fold(name);
                if (shown === maxRows || off.includes(file.dir ? "folders" : "files") || !words.every(word => folded.includes(word))) continue;
                const fk = file.dir ? "Folders" : kindOf(name);
                if (!file.dir && off.includes("files:" + fk)) continue;
                const cat = file.dir ? "Folders"
                    : fk === "developer" ? "Developer"
                    : fk === "documents" ? "Documents"
                    : fk === "images" ? "Images"
                    : fk === "pdfs" ? "PDF Documents"
                    : "Files";
                found.push({ name, detail: where(file.path.slice(0, file.path.lastIndexOf("/"))), picture: file.thumb, path: file.path,
                    icon: file.dir ? "ambrosia-folder" : "ambrosia-document", fallback: file.dir ? "folder" : "text-x-generic",
                    category: cat, rank: Math.max(1, score(wanted, folded, [folded])) - 0.25 - shown++ / 1000, open: () => Session.open(file.path) });
            }
            found.sort((a, b) => b.rank - a.rank || a.name.localeCompare(b.name));
            return found.slice(0, maxRows);
        }
        // Spotlight Live Countdown Timer (`timer 5m`, `timer 25m focus`, or active timer controls).
        const timerReq = Convert.parseTimerQuery(query.trim());
        if (timerReq !== null) {
            const title = timerReq.label
                ? Tr.fmt("Start %1 Timer — “%2”", timerReq.display, timerReq.label)
                : Tr.fmt("Start %1 Timer", timerReq.display);
            found.push({
                name: title,
                copyValue: timerReq.display,
                detail: Tr.t("Countdown shown live in Menu Bar"),
                icon: "org.kde.kclock",
                category: "Timer",
                calc: true,
                expr: timerReq.label || Tr.t("Countdown Timer"),
                rank: 9.7,
                open: () => Timers.start(timerReq.seconds, timerReq.label)
            });
        } else if (Timers.active && (q === "timer" || q === "countdown" || q === "stop timer" || q === "cancel timer" || q === "pause timer")) {
            const lbl = Timers.label ? (Timers.label + " · " + Timers.formatted) : Timers.formatted;
            found.push({
                name: Timers.paused ? Tr.fmt("Resume Timer (%1)", lbl) : Tr.fmt("Pause Timer (%1)", lbl),
                detail: Tr.t("Menu Bar Timer"),
                icon: "org.kde.kclock",
                category: "Timer",
                rank: 9.65,
                open: () => Timers.togglePause()
            });
            found.push({
                name: Tr.t("Add 1 Minute to Timer"),
                detail: Tr.fmt("Current: %1", lbl),
                icon: "org.kde.kclock",
                category: "Timer",
                rank: 9.55,
                open: () => Timers.addMinute()
            });
            found.push({
                name: Tr.t("Cancel Timer"),
                detail: Tr.fmt("Stop %1", lbl),
                icon: "org.kde.kclock",
                category: "Timer",
                rank: 9.5,
                open: () => Timers.cancel()
            });
        }
        const conv = off.includes("calculator") ? null : Convert.convertUnits(query.trim(), currencyRates, { temperature: Settings.regionTemperature, measurement: Settings.regionMeasurement });
        if (conv !== null)
            found.push({ name: conv.answer, copyValue: conv.answer, detail: conv.detail, icon: "accessories-calculator", category: "Conversion", calc: true, expr: query.trim(), rank: 9.5, open: () => { Session.copyText(conv.answer); } });
        if ((q === "weather" || q === "forecast" || q === "temp" || q === "temperature") && !off.includes("calculator")) {
            const w = NcWeather.parseWttrJson(weatherRaw, Settings.regionTemperature === "fahrenheit", Settings.clock24, Tr);
            if (w) {
                const wCityLbl = Tr.t(w.city);
                const wCondLbl = Tr.t(w.condition);
                found.push({
                    name: `${w.glyph} ${w.temp} · ${wCondLbl}`,
                    copyValue: `${wCityLbl}: ${w.temp} ${wCondLbl} (${w.high} ${w.low})`,
                    detail: `${wCityLbl} · ${w.high} ${w.low}` + (w.feelsLike ? ` · ${Tr.fmt("Feels %1", w.feelsLike)}` : ""),
                    icon: "org.kde.kweather",
                    category: "Weather",
                    calc: true,
                    expr: Tr.fmt("%1 Weather", wCityLbl),
                    rank: 9.4,
                    open: () => { Popups.toggleNotificationCenter(search.home); }
                });
            }
        }
        // Spotlight live City Weather (`weather Tokyo`, `San Francisco weather`, `forecast Paris`).
        const wCity = (weatherCityRev, weatherCity);
        if (wCity !== "" && !off.includes("web")) {
            const wKey = wCity.toLowerCase();
            if (search.hasOwn(weatherCityCache, wKey)) {
                const w = NcWeather.parseWttrJson(weatherCityCache[wKey], Settings.regionTemperature === "fahrenheit", Settings.clock24, Tr);
                if (w) {
                    const wCityLbl = Tr.t(w.city);
                    const wCondLbl = Tr.t(w.condition);
                    const extra = [];
                    if (w.feelsLike) extra.push(Tr.fmt("Feels %1", w.feelsLike));
                    if (w.humidity) extra.push(Tr.fmt("Humidity %1", w.humidity));
                    const summary = `${wCityLbl}: ${w.temp} ${wCondLbl} (${w.high} ${w.low})`;
                    found.push({
                        name: `${w.glyph} ${w.temp} · ${wCondLbl}`,
                        copyValue: summary,
                        detail: `${wCityLbl} · ${w.high} ${w.low}` + (extra.length ? ` · ${extra.join(" · ")}` : ""),
                        icon: "org.kde.kweather",
                        category: "Weather",
                        calc: true,
                        expr: Tr.fmt("%1 Weather", wCityLbl),
                        rank: 9.55,
                        open: () => { Session.copyText(summary); }
                    });
                    if (w.daily && w.daily.length > 0) {
                        const outlook = w.daily.map(d => `${Tr.t(d.label)} ${d.glyph} ${d.high}/${d.low}`).join("   ·   ");
                        found.push({
                            name: outlook,
                            copyValue: `${Tr.fmt("%1 Forecast", wCityLbl)}: ${outlook}`,
                            detail: Tr.fmt("3-Day Forecast · %1", wCityLbl),
                            icon: "org.kde.kweather",
                            category: "Weather",
                            rank: 9.25,
                            open: () => { Session.copyText(`${Tr.fmt("%1 Forecast", wCityLbl)}: ${outlook}`); }
                        });
                    }
                } else {
                    found.push({
                        name: Tr.fmt("Weather unavailable for “%1”", wCity),
                        detail: Tr.t("Search the Web"),
                        icon: "org.kde.kweather",
                        category: "Weather",
                        rank: 9.1,
                        open: () => Session.open("https://wttr.in/" + encodeURIComponent(wCity))
                    });
                }
            } else {
                found.push({
                    name: Tr.fmt("Checking weather in %1…", wCity),
                    detail: Tr.t("Weather"),
                    icon: "org.kde.kweather",
                    category: "Weather",
                    rank: 9.55,
                    open: () => Session.open("https://wttr.in/" + encodeURIComponent(wCity))
                });
            }
        }
        const quickInfo = (conv !== null || off.includes("calculator")) ? null : Convert.evaluateQuickInfo(query.trim(), new Date(), { clock24: Settings.clock24, entropyHex: search.entropyHex, tr: Tr });
        if (quickInfo !== null)
            found.push({
                name: quickInfo.answer,
                copyValue: quickInfo.copyValue,
                detail: quickInfo.detail,
                icon: quickInfo.icon,
                swatch: quickInfo.swatch || "",
                category: quickInfo.category,
                calc: true,
                expr: quickInfo.detail || query.trim(),
                rank: 9.3,
                open: () => {
                    if (quickInfo.sensitive)
                        ClipboardHistory.ignoreOnce(quickInfo.copyValue);
                    Session.copyText(quickInfo.copyValue);
                }
            });
        const sysHit = (conv !== null || quickInfo !== null || off.includes("calculator")) ? null : Convert.matchSystemStatusQuery(query.trim(), sysStatus, Tr);
        if (sysHit !== null) {
            const sysAction = sysHit.kind === "memory"
                ? () => Apps.activateEntry("org.ambrosia.activitymonitor")
                : sysHit.kind === "disk"
                    ? () => Session.settings("storage")
                    : () => Session.copyText(sysHit.copyValue);
            found.push({ name: sysHit.answer, copyValue: sysHit.copyValue, detail: sysHit.detail, icon: sysHit.icon, category: sysHit.category, calc: true, expr: sysHit.detail, rank: 9.45, open: sysAction });
        }
        const speakMatch = query.trim().match(/^(?:speak|say)\s+(.+)$/i);
        if (speakMatch && speakMatch[1].trim() !== "") {
            const phrase = speakMatch[1].trim();
            found.push({
                name: Tr.fmt("Speak “%1”", phrase.length > 60 ? phrase.slice(0, 59) + "…" : phrase),
                copyValue: phrase,
                detail: Tr.t("Read Aloud · Accessibility Speech"),
                icon: "audio-speakers",
                category: "Actions",
                rank: 9.42,
                open: () => Session.speak(phrase)
            });
        }
        // Spotlight live Dictionary Lookup (`define <word>` / `definition of <word>`).
        const defWord = (dictRev, defineWord);
        if (defWord !== "") {
            if (search.hasOwn(dictCache, defWord)) {
                const entry = dictCache[defWord];
                if (entry) {
                    const head = entry.word + (entry.phonetic ? ("  " + entry.phonetic) : "");
                    const posTag = entry.partOfSpeech ? ("(" + entry.partOfSpeech + ") ") : "";
                    const summary = posTag + entry.definition;
                    found.push({
                        name: head,
                        copyValue: entry.word + ": " + summary,
                        detail: summary,
                        icon: "accessories-dictionary",
                        category: "Definition",
                        calc: true,
                        expr: entry.synonyms && entry.synonyms.length > 0 ? Tr.fmt("Synonyms: %1", entry.synonyms.join(", ")) : Tr.t("Dictionary"),
                        rank: 9.6,
                        open: () => { Session.copyText(entry.word + ": " + summary); }
                    });
                    for (let ei = 1; ei < (entry.entries?.length ?? 0); ei++) {
                        const more = entry.entries[ei];
                        const mPos = more.partOfSpeech ? ("(" + more.partOfSpeech + ") ") : "";
                        found.push({
                            name: mPos + more.definition,
                            copyValue: more.definition,
                            detail: more.example ? ("“" + more.example + "”") : Tr.fmt("Definition · %1", entry.word),
                            icon: "accessories-dictionary",
                            category: "Definition",
                            rank: 9.2 - ei * 0.05,
                            open: () => { Session.copyText(more.definition); }
                        });
                    }
                } else {
                    found.push({
                        name: Tr.fmt("No definition found for “%1”", defWord),
                        detail: Tr.t("Search the Web"),
                        icon: "accessories-dictionary",
                        category: "Definition",
                        rank: 9.1,
                        open: () => Session.open("https://en.wiktionary.org/wiki/" + encodeURIComponent(defWord))
                    });
                }
            } else {
                found.push({
                    name: Tr.fmt("Looking up “%1”…", defWord),
                    detail: Tr.t("Dictionary"),
                    icon: "accessories-dictionary",
                    category: "Definition",
                    rank: 9.6,
                    open: () => Session.open("https://en.wiktionary.org/wiki/" + encodeURIComponent(defWord))
                });
            }
        }
        const answer = (conv !== null || quickInfo !== null || off.includes("calculator")) ? undefined : calculate(query.trim());
        if (answer !== undefined)
            found.push({ name: answer, copyValue: answer, detail: query.trim() + " =", icon: "accessories-calculator", category: "Calculator", calc: true, expr: query.trim(), rank: 9, open: () => { Session.copyText(answer); } });
        const webTarget = (off.includes("web") || !Settings.searchRelatedContent) ? null : Convert.parseWebTarget(query.trim());
        if (webTarget !== null)
            found.push({ name: webTarget.display, copyValue: webTarget.url, detail: Tr.t("Open Website"), icon: "web-browser", category: "Websites", rank: 8.5, open: () => Session.open(webTarget.url) });
        const directPath = (off.includes("files") && off.includes("folders")) ? null : Convert.parseFilePath(query.trim(), homeDir);
        if (directPath !== null) {
            const looksFile = directPath.name.includes(".") && !directPath.name.startsWith(".");
            found.push({
                name: directPath.name,
                detail: directPath.display,
                path: directPath.path,
                copyValue: directPath.path,
                dir: !looksFile,
                icon: looksFile ? "ambrosia-document" : "ambrosia-folder",
                fallback: looksFile ? "text-x-generic" : "folder",
                category: looksFile ? "Files" : "Folders",
                rank: 8.8,
                open: () => Session.open(directPath.path)
            });
        }
        const customKeys = Object.create(null);
        for (const entry of Settings.searchQuickKeys) {
            const sep = String(entry).indexOf("=");
            if (sep > 0) customKeys[String(entry).slice(0, sep).trim().toLowerCase()] = String(entry).slice(sep + 1).trim().toLowerCase();
        }
        for (const act of actions) {
            const mapped = customKeys[q];
            const enName = (act.enTitle || act.title).toLowerCase();
            if ((mapped && (enName === mapped || act.title.toLowerCase() === mapped)) || (!mapped && act.quickKey && q === act.quickKey)) {
                found.push({ name: act.title, detail: Tr.fmt("Quick Key · %1", act.detail), quickKey: act.quickKey || "", icon: act.icon, category: "Actions", rank: 9.1, open: act.run });
                continue;
            }
            const name = act.title.toLowerCase();
            const rank = score(q, name, [name, enName].concat(act.keywords));
            if (rank >= 2)
                found.push({ name: act.title, detail: act.detail, quickKey: act.quickKey || "", icon: act.icon, category: "Actions", rank: rank + 0.2, open: act.run });
        }
        for (const entry of off.includes("apps") ? [] : DesktopEntries.applications.values) {
            if (entry.noDisplay) continue;
            const name = entry.name.toLowerCase();
            const enName = Apps.canonicalAppName(entry.id).toLowerCase();
            const words = [name, entry.genericName.toLowerCase()].concat(enName ? [enName] : []).concat(entry.keywords.map(k => k.toLowerCase()));
            const rank = Math.max(score(q, name, words), enName ? score(q, enName, words) : 0);
            if (rank > 0)
                found.push({ name: entry.name, detail: entry.genericName || entry.comment, icon: entry.icon, category: "Applications", app: true, rank: rank + 0.5, open: () => Apps.activateEntry(entry.id) });
        }
        for (const [id, title, keywords] of off.includes("settings") ? [] : panes) {
            const trTitle = Tr.t(title);
            const name = title.toLowerCase().replace("‑", "-");
            const trName = trTitle.toLowerCase().replace("‑", "-");
            const rank = score(q, trName, [trName, name].concat(keywords.split(" ")));
            if (rank > 0)
                found.push({ name: trTitle, detail: Tr.t("System Settings"), icon: "org.ambrosia.settings", category: "System Settings", rank, open: () => Session.settings(id) });
        }
        // The last answer's files that still match what's typed now, so they
        // narrow with each letter until the next answer comes.
        const excludedAll = Settings.searchExcludedPaths ?? [];
        const words = wanted.split(/\s+/);
        let shown = 0;
        for (const file of files) {
            if (SearchPrivacy.isExcludedPath(file.path, excludedAll, homeDir)) continue;
            const name = file.path.slice(file.path.lastIndexOf("/") + 1), folded = fold(name);
            if (shown === 6 || off.includes(file.dir ? "folders" : "files") || !words.every(word => folded.includes(word))) continue;
            const fk = file.dir ? "Folders" : kindOf(name);
            if (!file.dir && off.includes("files:" + fk)) continue;
            const cat = file.dir ? "Folders"
                : fk === "developer" ? "Developer"
                : fk === "documents" ? "Documents"
                : fk === "images" ? "Images"
                : fk === "pdfs" ? "PDF Documents"
                : "Files";
            found.push({ name, detail: where(file.path.slice(0, file.path.lastIndexOf("/"))), picture: file.thumb, path: file.path,
                icon: file.dir ? "ambrosia-folder" : "ambrosia-document", fallback: file.dir ? "folder" : "text-x-generic",
                category: cat, rank: Math.max(1, score(wanted, folded, [folded])) - 0.25 - shown++ / 1000, open: () => Session.open(file.path) });
        }
        // Local Ambrosia Notes, Calendar events, Reminders, Mail, Contacts, and Music.
        // Score across all kinds first, then pick the highest-ranked matches so
        // an exact Calendar/Mail hit is never crowded out by earlier Notes rows.
        if (wanted.length >= 2) {
            const scoredLocal = [];
            for (const item of localItems) {
                if (item.kind === "note" && off.includes("notes")) continue;
                if (item.kind === "event" && off.includes("calendar")) continue;
                if (item.kind === "reminder" && off.includes("reminders")) continue;
                if (item.kind === "mail" && off.includes("mail")) continue;
                if (item.kind === "contact" && off.includes("contacts")) continue;
                if (item.kind === "music" && off.includes("music")) continue;
                const lowTitle = fold(item.title);
                const rank = score(wanted, lowTitle, [lowTitle, fold(item.detail)]);
                if (rank <= 0) continue;
                scoredLocal.push({ item, rank });
            }
            scoredLocal.sort((a, b) => b.rank - a.rank);
            for (let li = 0; li < Math.min(6, scoredLocal.length); ++li) {
                const item = scoredLocal[li].item;
                const rank = scoredLocal[li].rank;
                if (item.kind === "note") {
                    found.push({ name: item.title, detail: Tr.t("Notes") + " · " + item.detail, icon: "org.ambrosia.notes", category: "Notes", rank: rank - 0.1, open: () => item.extra ? Session.run(["ambrosia-notes", "--", item.extra]) : Apps.activateEntry("org.ambrosia.notes") });
                } else if (item.kind === "event") {
                    found.push({ name: item.title, detail: item.detail, icon: "org.ambrosia.calendar", category: "Events", rank: rank - 0.1, open: () => Apps.activateEntry("org.ambrosia.calendar") });
                } else if (item.kind === "reminder") {
                    found.push({ name: item.title, detail: item.detail, icon: "org.ambrosia.reminders", category: "Reminders", rank: rank - 0.1, open: () => Apps.activateEntry("org.ambrosia.reminders") });
                } else if (item.kind === "mail") {
                    found.push({ name: item.title, detail: Tr.t("Mail") + " · " + item.detail, icon: "org.ambrosia.mail", category: "Mail", rank: rank - 0.12, open: () => Apps.activateEntry("org.ambrosia.mail") });
                } else if (item.kind === "contact") {
                    const safeAddr = String(item.extra || "").trim().replace(/[?#&\s]/g, encodeURIComponent);
                    found.push({ name: item.title, detail: item.detail, copyValue: item.extra, icon: "org.ambrosia.mail", category: "Contacts", rank: rank - 0.08, open: () => Session.run(["ambrosia-mail", "--", "mailto:" + safeAddr]) });
                } else if (item.kind === "music") {
                    found.push({ name: item.title, detail: Tr.t("Music") + " · " + item.detail, path: item.extra, icon: "org.ambrosia.music", category: "Music", rank: rank - 0.12, open: () => Session.run(["ambrosia-music", "--", item.extra]) });
                }
            }
        }
        // macOS 27 Spotlight Clipboard History (`clip`, `cb`, or matching recent clips).
        if (ClipboardHistory.enabled) {
            const clipHits = ClipHist.searchClips(ClipboardHistory.entries, query.trim(), Date.now(), ClipboardHistory.maxAgeMs, Tr);
            for (const c of clipHits.items) {
                found.push({
                    name: c.preview,
                    copyValue: c.kind === "Image" ? "" : c.text,
                    detail: search.localizeClipDetail(c.detail),
                    picture: c.imagePath || "",
                    icon: c.kind === "Files" ? "document-open" : (c.kind === "Image" ? "image-x-generic" : "edit-paste"),
                    category: "Clipboard",
                    rank: c.rank,
                    open: () => ClipboardHistory.restoreClip(c)
                });
            }
        }
        if (q.length >= 2 && !off.includes("web") && conv === null && quickInfo === null && answer === undefined && webTarget === null) {
            const rawQ = query.trim();
            found.push({ name: rawQ, detail: Tr.t("Search the Web"), icon: "web-browser", category: "Web Search", rank: 0.05, open: () => Session.open("https://www.google.com/search?q=" + encodeURIComponent(rawQ)) });
        }
        found.sort((a, b) => b.rank - a.rank || a.name.localeCompare(b.name));
        const sliced = found.slice(0, maxRows);
        // Group after Top Hit by category so macOS 26 section headings never repeat out of order.
        if (sliced.length <= 1) return sliced;
        const top = sliced[0];
        const rest = sliced.slice(1);
        const order = ["Timer", "Definition", "Applications", "Actions", "Clipboard", "Websites", "System Settings", "Contacts", "Mail", "Notes", "Events", "Reminders", "Music", "Folders", "Documents", "PDF Documents", "Images", "Developer", "Files", "Web Search"];
        rest.sort((a, b) => {
            const ia = order.indexOf(a.category), ib = order.indexOf(b.category);
            return ((ia < 0 ? 99 : ia) - (ib < 0 ? 99 : ib)) || (b.rank - a.rank) || a.name.localeCompare(b.name);
        });
        return [top].concat(rest);
    }

    // Visual display rows: section headings + selectable result items (keeping `resultIndex` for keyboard nav).
    readonly property var displayRows: {
        const out = [];
        let lastCat = "";
        for (let i = 0; i < results.length; i++) {
            const r = results[i];
            const cat = i === 0 ? (r.calc ? (r.category || "Calculator") : "Top Hit") : (r.category || "Other");
            if (cat !== lastCat) {
                out.push({ heading: true, title: cat, divider: i > 0 });
                lastCat = cat;
            }
            out.push({ heading: false, item: r, resultIndex: i });
        }
        return out;
    }

    // Inline macOS 26 type-ahead ghost completion for the active selection (e.g. "cal" -> "culator — Application")
    readonly property string ghostCompletion: {
        const q = query;
        const hit = results[current] ?? results[0];
        if (!q || !hit || hit.calc) return "";
        const low = q.toLowerCase();
        if (hit.name.toLowerCase().startsWith(low) && hit.name.length > q.length)
            return hit.name.slice(q.length) + (hit.app ? (" — " + Tr.t("Application")) : hit.category ? (" — " + Tr.t(hit.category)) : "");
        return "";
    }

    function noteQuery(q) {
        if (!Settings.searchSaveHistory) return;
        const clean = String(q ?? "").trim();
        if (!clean) return;
        const cur = Array.from(Settings.searchHistory ?? []);
        Settings.searchHistory = [clean].concat(cur.filter(x => x !== clean)).slice(0, 12);
    }

    // reveal: show a file in its folder instead of opening it (⌘Return / ⌘R).
    function launch(result, reveal) {
        if (!result) return;
        noteQuery(query);
        Popups.searchOpen = false;
        if (reveal && result.path) Session.reveal(result.path);
        else result.open();
    }

    visible: open
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambrosia-search"
    WlrLayershell.keyboardFocus: asking ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    BackgroundEffect.blurRegion: Region {
        regions: [
            panelBlur,
            scopeApps.blurArea,
            scopeFiles.blurArea,
            scopeActions.blurArea,
            scopeClipboard.blurArea,
        ]
    }
    Region { id: panelBlur; item: panel; radius: panel.corner }

    Timer {
        id: openRefreshTimer
        // Defer background scanners until after the first typed characters &
        // instant app/pane matches have painted (Round AEF).
        interval: 450
        onTriggered: {
            if (!search.open) return;
            if (!localScanner.running) localScanner.running = true;
            if (!sysStatusReader.running) sysStatusReader.running = true;
            if (!entropyReader.running) entropyReader.running = true;
        }
    }

    // Reclaim Exclusive keyboard focus if a background/restored window steals
    // it while Spotlight is open, without toggling keyboardFocus off during the
    // initial map frame while the user is already typing (Round AEF).
    property bool asking: true
    property int bufferedLen: 0
    readonly property bool hasKeyboard: panel.Window.active
    onHasKeyboardChanged: {
        if (open && hasKeyboard) {
            ensureFocus.stop();
            field.forceActiveFocus();
        } else if (open && asking && !hasKeyboard) {
            ensureFocus.restart();
        }
    }
    Timer {
        id: ensureFocus
        interval: 280
        onTriggered: {
            if (search.open && search.asking && !search.hasKeyboard) {
                search.asking = false;
                askAgain.restart();
            }
        }
    }
    Timer {
        id: askAgain
        interval: 35
        onTriggered: {
            search.asking = true;
            if (search.open) field.forceActiveFocus();
        }
    }

    Connections {
        target: Popups
        function onSearchFocus() {
            if (!search.open) return;
            if (!search.hasKeyboard) {
                search.asking = false;
                askAgain.restart();
            } else {
                field.forceActiveFocus();
            }
        }
        function onSearchType(text) {
            if (!search.open || !text) return;
            const pos = Math.max(0, Math.min(search.bufferedLen, field.text.length));
            const prevCursor = field.cursorPosition;
            field.text = field.text.slice(0, pos) + text + field.text.slice(pos);
            search.bufferedLen = pos + text.length;
            field.cursorPosition = Math.min(field.text.length, Math.max(search.bufferedLen, prevCursor + text.length));
            field.forceActiveFocus();
        }
        function onSearchBackspace() {
            if (!search.open) return;
            if (search.bufferedLen > 0 && search.bufferedLen <= field.text.length) {
                const pos = search.bufferedLen - 1;
                const prevCursor = field.cursorPosition;
                field.text = field.text.slice(0, pos) + field.text.slice(pos + 1);
                search.bufferedLen = pos;
                field.cursorPosition = Math.max(0, Math.min(field.text.length, prevCursor - 1));
            } else if (field.text.length > 0) {
                field.text = field.text.slice(0, -1);
                field.cursorPosition = field.text.length;
            }
        }
        function onSearchSubmit() {
            if (!search.open) return;
            search.flushQuery();
            if (search.results.length > 0)
                search.launch(search.results[search.current], false);
        }
    }

    // Coalesce rapid keystrokes (35 ms) so field.text paints immediately while
    // results evaluate once per burst; flushed synchronously on Return/Tab/arrows.
    Timer {
        id: queryCommit
        interval: 35
        onTriggered: search.query = field.displayText
    }
    function flushQuery() {
        if (queryCommit.running) {
            queryCommit.stop();
            search.query = field.displayText;
        }
    }

    onOpenChanged: {
        queryCommit.stop();
        query = "";
        field.text = "";
        scopeMode = "";
        files = [];
        current = 0;
        historyCursor = -1;
        pointer = undefined;
        bufferedLen = 0;
        asking = open;
        askAgain.stop();
        ensureFocus.stop();
        if (open) {
            field.forceActiveFocus();
            Qt.callLater(() => { if (search.open) field.forceActiveFocus(); });
            openRefreshTimer.restart();
            ensureFocus.restart();
        } else {
            openRefreshTimer.stop();
        }
    }
    onVisibleChanged: if (visible && open) field.forceActiveFocus()
    onResultsChanged: current = 0

    // Forces a frame commit whenever `asking` toggles so KWin receives the
    // updated zwlr_layer_surface_v1 keyboard_interactivity state.
    Rectangle {
        width: 1
        height: 1
        color: search.asking ? "#01000000" : "#02000000"
    }

    MouseArea {
        anchors.fill: parent
        onPressed: Popups.searchOpen = false
    }

    Item {
        id: panel
        LayoutMirroring.enabled: Tr.isRtl
        LayoutMirroring.childrenInherit: true
        readonly property bool expanded: search.results.length > 0
        // macOS 27 Spotlight: full Liquid Glass capsule (radius = height/2) when
        // compact, 26 pt corners when expanded with results.
        readonly property real corner: expanded ? 26 : fieldRow.height / 2
        // Keep centered on wide screens; shift slightly left on narrow displays so the
        // 4 floating scope circles stay inside the viewport with >= 16 pt margin.
        readonly property real scopeGroupWidth: 14 + 4 * 48 + 3 * 10
        x: Math.max(16, Math.min((parent.width - width) / 2, parent.width - width - scopeGroupWidth - 16))
        y: parent.height * 0.22
        width: 640
        height: fieldRow.height + (expanded ? list.height + 1 + 2 * Theme.space.s2 : 0)

        Glass {
            anchors.fill: parent
            material: "regular"
            // Readable non-compositor fallback tint (used only when ambrosia_glass.so is absent;
            // high opacity prevents busy unblurred windows behind from competing with Search results).
            tint: Theme.dark ? Qt.rgba(0.15, 0.15, 0.16, 0.96) : Qt.rgba(0.96, 0.96, 0.97, 0.97)
            rimColor: Qt.rgba(1, 1, 1, Theme.dark ? 0.24 : 0.44)
            edgeColor: Theme.dark ? Qt.rgba(0, 0, 0, 0.56) : Qt.rgba(0, 0, 0, 0.24)
            radius: panel.corner
            shadow: Theme.color.shadow.popover
            ring: true
        }

        MouseArea {
            anchors.fill: parent
        }

        Item {
            id: fieldRow
            width: parent.width
            height: 58

            Icon {
                id: magnifier
                anchors { left: parent.left; leftMargin: 18.5; verticalCenter: parent.verticalCenter; verticalCenterOffset: -0.5 }
                name: "search"
                size: 31
                weight: 1.55
                color: Theme.dark ? Qt.rgba(1, 1, 1, 0.72) : Qt.rgba(0, 0, 0, 0.56)
            }

            Rectangle {
                id: scopeChip
                visible: search.scopeMode !== ""
                anchors {
                    left: magnifier.right
                    leftMargin: 10
                    verticalCenter: parent.verticalCenter
                }
                width: visible ? scopeChipRow.implicitWidth + 16 : 0
                height: 26
                radius: 13
                color: Theme.accent.bg
                Row {
                    id: scopeChipRow
                    anchors.centerIn: parent
                    spacing: 5
                    Label {
                        text: search.scopeLabel
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: "#ffffff"
                    }
                    Label {
                        text: "×"
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        color: Qt.rgba(1, 1, 1, 0.85)
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: search.scopeMode = ""
                }
            }

            TextInput {
                id: field
                Accessible.role: Accessible.EditableText
                Accessible.name: Tr.t("Spotlight Search")
                anchors {
                    left: scopeChip.visible ? scopeChip.right : magnifier.right
                    right: topHitTile.visible ? topHitTile.left : parent.right
                    leftMargin: scopeChip.visible ? 8 : 12
                    rightMargin: topHitTile.visible ? 12 : 20
                    verticalCenter: parent.verticalCenter
                }
                font.family: Theme.uiFont
                font.pixelSize: 26
                font.letterSpacing: /[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]/.test(displayText) ? 0 : -1.15
                font.weight: Font.Normal
                horizontalAlignment: TextInput.AlignLeft
                color: Theme.dark ? "#ffffff" : Qt.rgba(0, 0, 0, 0.80)
                selectionColor: Theme.textHighlight
                selectedTextColor: Theme.dark ? "#ffffff" : Qt.rgba(0, 0, 0, 0.88)
                selectByMouse: true
                clip: true
                focus: true
                onTextChanged: {
                    const q = displayText;
                    if (q === "") {
                        queryCommit.stop();
                        search.query = "";
                    } else {
                        queryCommit.restart();
                    }
                }
                onPreeditTextChanged: {
                    const q = displayText;
                    if (q === "") {
                        queryCommit.stop();
                        search.query = "";
                    } else {
                        queryCommit.restart();
                    }
                }
                cursorDelegate: Rectangle {
                    width: 2
                    radius: 1
                    color: Theme.dark ? Qt.rgba(1, 1, 1, 0.90) : Qt.rgba(0, 0, 0, 0.72)
                    visible: field.activeFocus && field.cursorVisible
                }

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape) {
                        if (field.inputMethodComposing)
                            Qt.inputMethod.reset();
                        if (field.displayText !== "")
                            field.text = "";
                        else if (search.scopeMode !== "")
                            search.scopeMode = "";
                        else
                            Popups.searchOpen = false;
                        event.accepted = true;
                        return;
                    }
                    if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && field.inputMethodComposing) {
                        Qt.inputMethod.commit();
                        search.flushQuery();
                    } else if (field.inputMethodComposing) {
                        event.accepted = false;
                        return;
                    }
                    const cmd = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
                    const alt = (event.modifiers & Qt.AltModifier) !== 0;
                    const hit = search.results[search.current];
                    if (cmd && event.key === Qt.Key_Period) {
                        Popups.searchOpen = false;
                        event.accepted = true;
                        return;
                    }
                    if (cmd && event.key === Qt.Key_Backspace) {
                        if (field.text !== "") field.text = "";
                        else Popups.searchOpen = false;
                        event.accepted = true;
                        return;
                    }
                    if (((cmd && event.key === Qt.Key_Y) || (alt && event.key === Qt.Key_Space)) && hit && hit.path && !hit.dir) {
                        search.noteQuery(search.query);
                        Popups.searchOpen = false;
                        Session.quickLook(hit.path);
                        event.accepted = true;
                        return;
                    }
                    if (cmd && event.key === Qt.Key_R && hit && hit.path) {
                        search.launch(hit, true);
                        event.accepted = true;
                        return;
                    }
                    if (cmd && event.key === Qt.Key_I && hit && hit.path) {
                        search.noteQuery(search.query);
                        Popups.searchOpen = false;
                        Session.info([hit.path]);
                        event.accepted = true;
                        return;
                    }
                    if (cmd && event.key === Qt.Key_B && search.query.trim() !== "") {
                        const rawQ = search.query.trim();
                        search.noteQuery(rawQ);
                        Popups.searchOpen = false;
                        Session.open("https://www.google.com/search?q=" + encodeURIComponent(rawQ));
                        event.accepted = true;
                        return;
                    }
                    if (cmd && alt && event.key === Qt.Key_C && hit && hit.path) {
                        Session.copyText(String(hit.path));
                        search.noteQuery(search.query);
                        Popups.searchOpen = false;
                        event.accepted = true;
                        return;
                    }
                    if (cmd && event.key === Qt.Key_C && field.selectedText === "" && hit) {
                        const toCopy = hit.copyValue ?? hit.path ?? hit.name;
                        if (toCopy) {
                            Session.copyText(String(toCopy));
                            search.noteQuery(search.query);
                            Popups.searchOpen = false;
                            event.accepted = true;
                            return;
                        }
                    }
                    // macOS 27 Spotlight Scope Modes: ⌘1 Apps, ⌘2 Files, ⌘3 Actions, ⌘4 Clipboard
                    // (when query is empty or with ⌥⌘1–4 at any time).
                    if (cmd && (alt || field.text === "") && event.key >= Qt.Key_1 && event.key <= Qt.Key_4) {
                        const modes = ["apps", "files", "actions", "clipboard"];
                        search.toggleScope(modes[event.key - Qt.Key_1]);
                        event.accepted = true;
                        return;
                    }
                    if (!cmd && !alt && event.key === Qt.Key_Backspace && field.text === "" && search.scopeMode !== "") {
                        search.scopeMode = "";
                        event.accepted = true;
                        return;
                    }
                    if (cmd && !alt && event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
                        const idx = event.key - Qt.Key_1;
                        if (idx < search.results.length) {
                            search.launch(search.results[idx], false);
                            event.accepted = true;
                            return;
                        }
                    }
                    switch (event.key) {
                    case Qt.Key_Escape:
                        if (field.text !== "")
                            field.text = "";
                        else if (search.scopeMode !== "")
                            search.scopeMode = "";
                        else
                            Popups.searchOpen = false;
                        break;
                    case Qt.Key_Right:
                        if (!cmd && !alt && field.cursorPosition === field.text.length && search.ghostCompletion !== ""
                                && (search.results[search.current] ?? search.results[0])) {
                            field.text = (search.results[search.current] ?? search.results[0]).name;
                            field.cursorPosition = field.text.length;
                            break;
                        }
                        return;
                    case Qt.Key_PageDown:
                        if (search.results.length > 0)
                            search.current = Math.min(search.results.length - 1, search.current + 6);
                        break;
                    case Qt.Key_PageUp:
                        if (search.results.length > 0)
                            search.current = Math.max(0, search.current - 6);
                        break;
                    case Qt.Key_Tab:
                        search.flushQuery();
                        if (search.ghostCompletion !== "" && (search.results[search.current] ?? search.results[0])) {
                            field.text = (search.results[search.current] ?? search.results[0]).name;
                            field.cursorPosition = field.text.length;
                        } else if (search.results.length > 0) {
                            const base = search.current < 0 ? -1 : search.current;
                            search.current = (base + 1) % search.results.length;
                        }
                        break;
                    case Qt.Key_Backtab:
                        if (search.results.length > 0) {
                            const base = search.current < 0 ? 0 : search.current;
                            search.current = (base - 1 + search.results.length) % search.results.length;
                        }
                        break;
                    case Qt.Key_Down:
                        search.flushQuery();
                        if (cmd && search.results.length > 0) {
                            const curCat = search.results[search.current]?.category ?? "";
                            let next = search.current + 1;
                            while (next < search.results.length && (search.results[next]?.category ?? "") === curCat)
                                next++;
                            search.current = next < search.results.length ? next : search.results.length - 1;
                        } else if (search.results.length === 0 && search.historyCursor >= 0) {
                            search.historyCursor -= 1;
                            field.text = search.historyCursor >= 0 ? search.recentQueries[search.historyCursor] : "";
                            field.cursorPosition = field.text.length;
                        } else {
                            search.current = Math.min(search.current + 1, search.results.length - 1);
                        }
                        break;
                    case Qt.Key_Up:
                        search.flushQuery();
                        if (cmd && search.results.length > 0) {
                            const curCat = search.results[search.current]?.category ?? "";
                            let prev = search.current - 1;
                            while (prev >= 0 && (search.results[prev]?.category ?? "") === curCat)
                                prev--;
                            if (prev >= 0) {
                                const targetCat = search.results[prev]?.category ?? "";
                                while (prev > 0 && (search.results[prev - 1]?.category ?? "") === targetCat)
                                    prev--;
                                search.current = prev;
                            } else {
                                search.current = 0;
                            }
                        } else if (field.text === "" && search.recentQueries.length > 0) {
                            search.historyCursor = 0;
                            field.text = search.recentQueries[0];
                            field.cursorPosition = field.text.length;
                        } else if (search.historyCursor >= 0 && search.current === 0 && search.historyCursor + 1 < search.recentQueries.length) {
                            search.historyCursor += 1;
                            field.text = search.recentQueries[search.historyCursor];
                            field.cursorPosition = field.text.length;
                        } else {
                            search.current = Math.max(search.current - 1, 0);
                        }
                        break;
                    case Qt.Key_Return:
                    case Qt.Key_Enter:
                        search.flushQuery();
                        search.launch(search.results[search.current], cmd);
                        break;
                    default:
                        return;
                    }
                    event.accepted = true;
                }

                // Inline type-ahead ghost completion immediately after typed text
                Label {
                    readonly property bool rtlArabic: Tr.isRtl && /[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]/.test(field.text)
                    readonly property real availW: Math.max(0, field.width - field.contentWidth - 1)
                    x: rtlArabic ? Math.max(0, availW - Math.min(implicitWidth, availW)) : (field.contentWidth + 1)
                    anchors.verticalCenter: parent.verticalCenter
                    visible: field.text !== "" && search.ghostCompletion !== "" && (!Tr.isRtl || rtlArabic)
                    width: rtlArabic ? Math.min(implicitWidth, availW) : Math.max(0, parent.width - x)
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                    text: search.ghostCompletion
                    font.pixelSize: field.font.pixelSize
                    font.weight: Font.Normal
                    color: Theme.dark ? Qt.rgba(1, 1, 1, 0.40) : Qt.rgba(0, 0, 0, 0.34)
                }

                Label {
                    anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                    horizontalAlignment: Text.AlignLeft
                    visible: field.text === "" && !field.inputMethodComposing
                    text: Tr.t("Spotlight Search")
                    font.pixelSize: field.font.pixelSize
                    font.weight: Font.Normal
                    color: Theme.dark ? Qt.rgba(1, 1, 1, 0.62) : Qt.rgba(0, 0, 0, 0.46)
                }
            }

            // Top-hit icon on the right end of the search bar, as macOS 27 Spotlight shows.
            AppTile {
                        iconStyle: Settings.iconStyle
                        accentColor: Theme.accent.bg
                id: topHitTile
                readonly property var hit: search.results[search.current] ?? null
                visible: hit !== null
                anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
                width: 30
                height: 30
                tiled: !hit || !hit.app || Theme.tileIcons.includes(hit.icon)
                IconImage {
                    visible: !(topHitTile.hit?.swatch)
                    anchors.fill: parent
                    source: !topHitTile.hit ? "" : topHitTile.hit.picture ? FileKinds.url(topHitTile.hit.picture)
                        : Quickshell.iconPath(Apps.iconName(topHitTile.hit.icon), topHitTile.hit.fallback
                            ?? (topHitTile.hit.icon === "accessories-calculator" ? "accessories-calculator-symbolic" : "application-x-executable"))
                }
                Rectangle {
                    visible: Boolean(topHitTile.hit?.swatch)
                    anchors.centerIn: parent
                    width: 24
                    height: 24
                    radius: 7
                    color: topHitTile.hit?.swatch || "transparent"
                    border.width: 1
                    border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.18)
                }
            }
        }

        Rectangle {
            visible: panel.expanded
            anchors.top: fieldRow.bottom
            x: 21
            width: parent.width - 42
            height: 1
            color: Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.12)
        }

        Column {
            id: list
            anchors { top: fieldRow.bottom; topMargin: 1 + Theme.space.s1; left: parent.left; right: parent.right; leftMargin: Theme.space.s2; rightMargin: Theme.space.s2 }
            Accessible.role: Accessible.List
            Accessible.name: Tr.t("Search Results")

            Repeater {
                // Fixed reusable 16-slot pool so typing never destroys/recreates
                // AppTile/Shape/MultiEffect delegates on every keystroke (Round AEF).
                model: 16

                Item {
                    id: rowWrap
                    required property int index
                    readonly property var modelData: index < search.displayRows.length ? search.displayRows[index] : null
                    readonly property bool activeRow: modelData !== null
                    readonly property bool isHeading: activeRow && modelData.heading === true
                    readonly property var item: (!activeRow || isHeading) ? null : modelData.item
                    readonly property bool isCalcHero: activeRow && !isHeading && item !== null && item.calc === true
                    readonly property bool highlighted: activeRow && !isHeading && search.current === modelData.resultIndex
                    visible: activeRow
                    width: list.width
                    height: !activeRow ? 0 : (isHeading ? (modelData.divider ? 28 : 22) : (isCalcHero ? 56 : search.rowHeight))
                    Accessible.role: isHeading ? Accessible.Grouping : Accessible.ListItem
                    Accessible.name: !activeRow ? "" : (isHeading ? String(modelData.title ?? "") : String(item?.name ?? ""))

                    // Subtle inset divider before subsequent category headings
                    Rectangle {
                        visible: rowWrap.isHeading && rowWrap.modelData && rowWrap.modelData.divider === true
                        x: 10
                        y: 3
                        width: parent.width - 20
                        height: 0.5
                        color: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.10)
                    }

                    // macOS 26 Spotlight category section header
                    Label {
                        visible: rowWrap.isHeading
                        anchors { left: parent.left; leftMargin: 10; right: parent.right; rightMargin: 10; bottom: parent.bottom; bottomMargin: 3 }
                        horizontalAlignment: Text.AlignLeft
                        text: (rowWrap.isHeading && rowWrap.modelData) ? Tr.t(rowWrap.modelData.title) : ""
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        color: Theme.dark ? Qt.rgba(1, 1, 1, 0.52) : Qt.rgba(0, 0, 0, 0.46)
                    }

                    // Selection pill
                    Rectangle {
                        anchors.fill: parent
                        radius: 10
                        color: Theme.accent.bg
                        visible: rowWrap.activeRow && !rowWrap.isHeading && rowWrap.highlighted
                    }

                    // Prominent Calculator hero row (large answer + expression)
                    Item {
                        visible: rowWrap.isCalcHero
                        anchors.fill: parent

                        AppTile {
                        iconStyle: Settings.iconStyle
                        accentColor: Theme.accent.bg
                            id: calcIcon
                            anchors { left: parent.left; leftMargin: Theme.space.s2; verticalCenter: parent.verticalCenter }
                            width: 34
                            height: 34
                            tiled: true
                            IconImage {
                                visible: rowWrap.isCalcHero && !(rowWrap.item && rowWrap.item.swatch)
                                anchors.fill: parent
                                source: (rowWrap.isCalcHero && rowWrap.item && !rowWrap.item.swatch)
                                    ? Quickshell.iconPath(Apps.iconName(rowWrap.item.icon ? rowWrap.item.icon : "accessories-calculator"), "accessories-calculator-symbolic")
                                    : ""
                            }
                            Rectangle {
                                visible: Boolean(rowWrap.isCalcHero && rowWrap.item && rowWrap.item.swatch)
                                anchors.centerIn: parent
                                width: 28
                                height: 28
                                radius: 8
                                color: (rowWrap.isCalcHero && rowWrap.item && rowWrap.item.swatch) ? rowWrap.item.swatch : "transparent"
                                border.width: 1
                                border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.42) : Qt.rgba(0, 0, 0, 0.20)
                            }
                        }
                        Label {
                            anchors { left: calcIcon.right; leftMargin: 12; right: calcExpr.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                            elide: Text.ElideRight
                            text: (rowWrap.isCalcHero && rowWrap.item) ? ((rowWrap.item.category === "Calculator" || rowWrap.item.category === "Conversion" ? "= " : "") + rowWrap.item.name) : ""
                            font.pixelSize: (rowWrap.isCalcHero && rowWrap.item && rowWrap.item.name.length > 22) ? 19 : 26
                            font.weight: Font.Normal
                            color: rowWrap.highlighted ? Theme.accent.fg : Theme.color.label.primary
                        }
                        Label {
                            id: calcExpr
                            anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                            text: (rowWrap.isCalcHero && rowWrap.item) ? Tr.fmt("%1 · ↩ Copy", rowWrap.item.expr) : ""
                            style: Theme.text.caption
                            color: rowWrap.highlighted ? Theme.accent.fg : Theme.color.label.secondary
                            opacity: rowWrap.highlighted ? 0.85 : 1
                        }
                    }

                    // Standard result row
                    AppTile {
                        iconStyle: Settings.iconStyle
                        accentColor: Theme.accent.bg
                        id: appIcon
                        visible: rowWrap.activeRow && !rowWrap.isHeading && !rowWrap.isCalcHero
                        anchors { left: parent.left; leftMargin: Theme.space.s2; verticalCenter: parent.verticalCenter }
                        width: 30
                        height: 30
                        tiled: !rowWrap.item || !rowWrap.item.app || Theme.tileIcons.includes(rowWrap.item.icon)
                        IconImage {
                            anchors.fill: parent
                            source: (!rowWrap.activeRow || rowWrap.isHeading || rowWrap.isCalcHero || !rowWrap.item) ? ""
                                : rowWrap.item.picture ? FileKinds.url(rowWrap.item.picture)
                                : Quickshell.iconPath(Apps.iconName(rowWrap.item.icon), rowWrap.item.fallback
                                    ?? (rowWrap.item.icon === "accessories-calculator" ? "accessories-calculator-symbolic" : "application-x-executable"))
                        }
                    }

                    Column {
                        visible: !rowWrap.isHeading && !rowWrap.isCalcHero
                        anchors {
                            left: appIcon.right
                            right: quickKeyBadge.visible ? quickKeyBadge.left : parent.right
                            leftMargin: Theme.space.s3
                            rightMargin: Theme.space.s3
                            verticalCenter: parent.verticalCenter
                        }

                        Label {
                            width: parent.width
                            horizontalAlignment: Text.AlignLeft
                            text: rowWrap.item ? rowWrap.item.name : ""
                            style: Theme.text.body
                            color: rowWrap.highlighted ? Theme.accent.fg : Theme.color.label.primary
                            elide: Text.ElideRight
                        }
                        Label {
                            width: parent.width
                            horizontalAlignment: Text.AlignLeft
                            visible: text !== ""
                            text: rowWrap.item ? rowWrap.item.detail : ""
                            style: Theme.text.caption
                            color: rowWrap.highlighted ? Theme.accent.fg : Theme.color.label.secondary
                            opacity: rowWrap.highlighted ? 0.8 : 1
                            elide: Text.ElideRight
                        }
                    }

                    Rectangle {
                        id: quickKeyBadge
                        visible: !rowWrap.isHeading && !rowWrap.isCalcHero && Boolean(rowWrap.item && rowWrap.item.quickKey)
                        anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                        width: Math.max(24, qkLabel.implicitWidth + 10)
                        height: 18
                        radius: 5
                        color: rowWrap.highlighted
                            ? Qt.rgba(1, 1, 1, 0.22)
                            : (Theme.dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.06))
                        border.width: 0.5
                        border.color: rowWrap.highlighted
                            ? Qt.rgba(1, 1, 1, 0.32)
                            : (Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.12))
                        Label {
                            id: qkLabel
                            anchors.centerIn: parent
                            text: (rowWrap.item && rowWrap.item.quickKey) ? rowWrap.item.quickKey : ""
                            font.pixelSize: 10
                            font.weight: Font.Medium
                            color: rowWrap.highlighted ? Theme.accent.fg : Theme.color.label.secondary
                        }
                    }

                    MouseArea {
                        visible: rowWrap.activeRow && !rowWrap.isHeading
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        function point() {
                            if (!rowWrap.modelData) return;
                            const at = mapToItem(null, mouseX, mouseY);
                            const moved = search.pointer !== undefined && (at.x !== search.pointer.x || at.y !== search.pointer.y);
                            search.pointer = at;
                            if (moved) search.current = rowWrap.modelData.resultIndex;
                        }
                        onEntered: point()
                        onPositionChanged: point()
                        onClicked: mouse => {
                            if (mouse.button === Qt.RightButton) {
                                const hit = rowWrap.item;
                                if (!hit) return;
                                search.current = rowWrap.modelData.resultIndex;
                                const items = [
                                    { text: hit.calc ? Tr.t("Copy Result") : Tr.t("Open"), action: () => search.launch(hit, false) },
                                ];
                                if (hit.path) {
                                    if (!hit.dir)
                                        items.push({ text: Tr.t("Quick Look"), shortcut: "⌘Y", action: () => { search.noteQuery(search.query); Popups.searchOpen = false; Session.quickLook(hit.path); } });
                                    items.push({ text: Tr.t("Show in Files"), shortcut: "⌘R", action: () => search.launch(hit, true) });
                                    items.push({ text: Tr.t("Get Info"), shortcut: "⌘I", action: () => { search.noteQuery(search.query); Popups.searchOpen = false; Session.info([hit.path]); } });
                                    if (!hit.dir) {
                                        items.push({ text: Tr.t("Share"), submenu: () => FileKinds.shareEntries(hit.path, "", () => { Session.copyText(hit.path); search.noteQuery(search.query); Popups.searchOpen = false; }) });
                                        const qa = FileKinds.quickActionEntries([hit.path], "", () => { search.noteQuery(search.query); Popups.searchOpen = false; });
                                        if (qa.length > 0)
                                            items.push({ text: Tr.t("Quick Actions"), submenu: () => qa });
                                    }
                                    items.push({ separator: true });
                                    items.push({ text: Tr.t("Copy Pathname"), shortcut: "⌥⌘C", action: () => { Session.copyText(hit.path); search.noteQuery(search.query); Popups.searchOpen = false; } });
                                } else {
                                    const toCopy = hit.copyValue ?? hit.name;
                                    if (toCopy)
                                        items.push({ text: Tr.t("Copy"), shortcut: "⌘C", action: () => { Session.copyText(String(toCopy)); search.noteQuery(search.query); Popups.searchOpen = false; } });
                                }
                                const pt = mapToItem(null, mouse.x, mouse.y);
                                Popups.openMenu(search.home, "spotlight", items, pt.x, Math.max(8, pt.y - Settings.menuBarHeight));
                                return;
                            }
                            search.launch(rowWrap.item, (mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0);
                        }
                    }
                }
            }
        }
    }

    // macOS 27 Spotlight floating circular Liquid Glass scope buttons
    // (Applications ⌘1, Files ⌘2, Actions ⌘3, Clipboard ⌘4) alongside the search bar.
    component ScopeCircle: Item {
        id: sc
        required property string mode
        required property string title
        required property string shortcut
        required property string glyph
        readonly property bool active: search.scopeMode === mode
        readonly property Region blurArea: Region { item: sc; radius: sc.width / 2 }
        width: 48
        height: 48
        Accessible.role: Accessible.Button
        Accessible.name: sc.title + " (" + sc.shortcut + ")"

        Glass {
            anchors.fill: parent
            material: "regular"
            tint: sc.active
                ? Qt.rgba(Theme.accent.bg.r, Theme.accent.bg.g, Theme.accent.bg.b, Theme.dark ? 0.92 : 0.94)
                : (Theme.dark ? Qt.rgba(0.15, 0.15, 0.16, 0.96) : Qt.rgba(0.96, 0.96, 0.97, 0.97))
            rimColor: Qt.rgba(1, 1, 1, sc.active ? 0.44 : (Theme.dark ? 0.24 : 0.44))
            edgeColor: Theme.dark ? Qt.rgba(0, 0, 0, 0.56) : Qt.rgba(0, 0, 0, 0.24)
            radius: width / 2
            shadow: Theme.color.shadow.popover
            ring: true
        }

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: sc.active
                ? Qt.rgba(Theme.accent.bg.r, Theme.accent.bg.g, Theme.accent.bg.b, Theme.dark ? 0.86 : 0.90)
                : scArea.pressed
                    ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.10))
                    : scArea.containsMouse
                        ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.05))
                        : "transparent"
        }

        Icon {
            anchors.centerIn: parent
            name: sc.glyph
            size: 21
            weight: 1.65
            color: sc.active ? Theme.accent.fg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.88) : Qt.rgba(0, 0, 0, 0.72))
        }

        // Hover tooltip badge directly underneath the circle.
        Rectangle {
            visible: scArea.containsMouse
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height + 8
            width: tipLabel.implicitWidth + 16
            height: 22
            radius: 11
            color: Theme.dark ? Qt.rgba(0.14, 0.14, 0.16, 0.88) : Qt.rgba(0.98, 0.98, 0.99, 0.92)
            border.width: 0.5
            border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.12)

            Label {
                id: tipLabel
                anchors.centerIn: parent
                text: sc.title + " " + sc.shortcut
                font.pixelSize: 11
                font.weight: Font.Medium
                color: Theme.dark ? Qt.rgba(1, 1, 1, 0.92) : Qt.rgba(0, 0, 0, 0.78)
            }
        }

        MouseArea {
            id: scArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                search.toggleScope(sc.mode);
                field.forceActiveFocus();
            }
        }
    }

    Row {
        id: scopeButtons
        x: panel.x + panel.width + 14
        y: panel.y + Math.round((fieldRow.height - 48) / 2)
        spacing: 10

        ScopeCircle { id: scopeApps;      mode: "apps";      title: Tr.t("Applications"); shortcut: "⌘1"; glyph: "appsGrid" }
        ScopeCircle { id: scopeFiles;     mode: "files";     title: Tr.t("Files");        shortcut: "⌘2"; glyph: "folder" }
        ScopeCircle { id: scopeActions;   mode: "actions";   title: Tr.t("Actions");      shortcut: "⌘3"; glyph: "actionsSpark" }
        ScopeCircle { id: scopeClipboard; mode: "clipboard"; title: Tr.t("Clipboard");    shortcut: "⌘4"; glyph: "clipboard" }
    }
}
