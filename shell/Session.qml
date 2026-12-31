pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "desktop_stacks.mjs" as Stacks

// Things the shell asks the system to do. Apps and commands start through
// kstart, so each lands in its own systemd scope rather than in the shell's
// service, and outlives a restart of the shell.
Singleton {
    id: session

    // The person logged in, for "Log Out <name>…".
    property string userName: Quickshell.env("USER") ?? ""
    // Finder Settings › Advanced › "Show warning before emptying the Trash" (live-watched).
    property bool warnEmptyTrash: true
    FileView {
        id: filesConf
        path: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/ambrosia/files.conf"
        watchChanges: true
        printErrors: false
        onLoaded: {
            const raw = text();
            session.warnEmptyTrash = (raw && raw.length <= (1 << 20)) ? Stacks.parseFilesConf(raw).warnEmptyTrash : true;
        }
        onFileChanged: reload()
    }

    function launch(desktopId) {
        if (!desktopId || String(desktopId).startsWith("-")) return;
        Quickshell.execDetached(["kstart", "--application", String(desktopId)]);
    }
    function run(command) {
        if (!command || command.length === 0) return;
        Quickshell.execDetached(["kstart", "--"].concat(command));
    }
    // Opens a file, folder or URL in the app that handles it.
    function open(url) {
        if (!url) return;
        Quickshell.execDetached(["kioclient", "exec", "--", String(url)]);
    }
    // Opens dropped file URLs with a specific desktop application (Dock drag-drop).
    function openWith(desktopId, urls) {
        if (!desktopId || !urls || urls.length === 0) return;
        const cleanId = String(desktopId).replace(/\.desktop$/, "");
        if (!cleanId || cleanId.startsWith("-") || cleanId.includes("/") || cleanId.includes("\\") || cleanId.includes("..")) return;
        const cleanUrls = urls.map(u => String(u ?? "")).filter(u => u !== "" && !u.startsWith("-"));
        if (cleanUrls.length === 0) return;
        Quickshell.execDetached(["sh", "-c",
            'id="$1"; shift; if command -v gtk-launch >/dev/null 2>&1; then exec gtk-launch "$id" "$@"; else exec kstart --application "$id" -- "$@"; fi',
            "sh", cleanId].concat(cleanUrls));
    }
    // Moves or copies dropped file URLs into a target folder (e.g. Dock Downloads stack).
    function dropIntoFolder(urls, folder, copyOnly) {
        if (!folder || !urls || urls.length === 0) return;
        const dest = "file://" + folder.split("/").map(encodeURIComponent).join("/") + "/";
        const op = copyOnly ? "copy" : "move";
        Quickshell.execDetached(["sh", "-c",
            'op="$1"; dest="$2"; sfx="$3"; shift 3; kioclient "$op" -- "$@" "$dest" && { [ "$sfx" = "1" ] && /usr/lib/ambrosia/sound complete || true; }',
            "sh", op, dest, Settings.uiSoundEffects ? "1" : "0"].concat(urls));
    }
    // Shows a file or folder in the folder it's in, selected: in Files,
    // asked by its own name (another file manager may hold FileManager1's),
    // or in whichever file manager answers when Files isn't running.
    function reveal(path) {
        if (!path) return;
        Quickshell.execDetached(["sh", "-c",
            'for name in org.ambrosia.files org.freedesktop.FileManager1; do busctl --user --auto-start="$2" call "$name"'
            + ' /org/freedesktop/FileManager1 org.freedesktop.FileManager1 ShowItems ass 1 "$1" "" >/dev/null 2>&1 && break; set -- "$1" yes; done',
            "sh", "file://" + path.split("/").map(encodeURIComponent).join("/"), "no"]);
    }
    // Resolves an app's .desktop file across user, system, and Flatpak dirs and reveals it in Files.
    function revealDesktop(appId) {
        const clean = String(appId || "").replace(/\.desktop$/, "");
        if (!clean || clean.startsWith("-") || clean.includes("/") || clean.includes("\\") || clean.includes("..")) return;
        Quickshell.execDetached(["sh", "-c",
            'for d in "${XDG_DATA_HOME:-$HOME/.local/share}/applications" /usr/local/share/applications /usr/share/applications /var/lib/flatpak/exports/share/applications; do'
            + ' p="$d/$1.desktop";'
            + ' if [ -f "$p" ]; then'
            + '   u=$(python3 -c "import pathlib,sys; print(pathlib.Path(sys.argv[1]).resolve().as_uri())" "$p" 2>/dev/null || printf "file://%s" "$p");'
            + '   for name in org.ambrosia.files org.freedesktop.FileManager1; do'
            + '     busctl --user --auto-start=yes call "$name" /org/freedesktop/FileManager1 org.freedesktop.FileManager1 ShowItems ass 1 "$u" "" >/dev/null 2>&1 && exit 0;'
            + '   done; exit 0;'
            + ' fi; done',
            "sh", clean]);
    }
    // Opens Get Info (InfoWindow) in Files via FileManager1.ShowItemProperties.
    function info(paths) {
        if (!paths || paths.length === 0) return;
        const urls = paths.map(p => "file://" + p.split("/").map(encodeURIComponent).join("/"));
        Quickshell.execDetached(["sh", "-c",
            'for name in org.ambrosia.files org.freedesktop.FileManager1; do'
            + ' busctl --user --auto-start=yes call "$name" /org/freedesktop/FileManager1'
            + ' org.freedesktop.FileManager1 ShowItemProperties ass "$#" "$@" "" >/dev/null 2>&1 && break; done',
            "sh"].concat(urls));
    }
    // Quick Look preview of a file (Space on the Desktop).
    function quickLook(path) {
        if (!path) return;
        run(["ambrosia-preview", "--", String(path)]);
    }
    // Copies plain text (such as a file pathname) to the Qt & Wayland clipboards.
    function copyText(text) {
        if (!text) return;
        Quickshell.clipboardText = String(text);
        Quickshell.execDetached(["sh", "-c", 'printf "%s" "$1" | wl-copy', "sh", String(text)]);
    }
    // Copies file URLs to the Wayland clipboard as text/uri-list (⌘C on Desktop).
    function copyFiles(paths) {
        if (!paths || paths.length === 0) return;
        const uris = paths.map(p => "file://" + p.split("/").map(encodeURIComponent).join("/")).join("\r\n") + "\r\n";
        Quickshell.execDetached(["sh", "-c", 'printf "%s" "$1" | wl-copy --type text/uri-list', "sh", uris]);
    }
    // Pastes (or moves when moveOnly is true) copied file URLs from the Wayland clipboard into `folder` (⌘V / ⌥⌘V on Desktop).
    function pasteFiles(folder, moveOnly) {
        if (!folder) return;
        const dest = "file://" + folder.split("/").map(encodeURIComponent).join("/") + "/";
        const op = moveOnly ? "move" : "copy";
        Quickshell.execDetached(["sh", "-c",
            'op="$1"; dest="$2"; sfx="$3"; uris=$(wl-paste --type text/uri-list 2>/dev/null || true);'
            + ' [ -n "$uris" ] || exit 0;'
            + ' set --; set -f; IFS=$(printf "\\r\\n."); IFS=${IFS%.};'
            + ' for u in $uris; do case "$u" in file://*) set -- "$@" "$u" ;; esac; done;'
            + ' [ "$#" -gt 0 ] && kioclient "$op" -- "$@" "$dest" && { [ "$sfx" = "1" ] && /usr/lib/ambrosia/sound complete || true; }',
            "sh", op, dest, Settings.uiSoundEffects ? "1" : "0"]);
    }
    // Moves files (URLs) to the trash. While Files runs it does the moving,
    // so Edit > Undo there can put them back; KIO's own move (kioclient)
    // can't be undone. Either way they land with the Trash's thump: Files
    // plays it itself.
    function trash(urls) {
        if (!urls || urls.length === 0) return;
        Quickshell.execDetached(["sh", "-c",
            'sfx="$1"; shift;'
            + ' busctl --user --auto-start=no call org.ambrosia.files /org/ambrosia/files org.ambrosia.Files Trash as "$#" "$@" >/dev/null 2>&1'
            + ' || { kioclient move -- "$@" trash:/ && { [ "$sfx" = "1" ] && exec /usr/lib/ambrosia/sound trash-fill || true; }; }',
            "sh", Settings.uiSoundEffects ? "1" : "0"].concat(urls));
    }
    // System Settings (ambrosia-settings), on one of its panes: general,
    // about, wifi, network, bluetooth, sound, battery, datetime…
    function settings(pane) {
        const clean = String(pane ?? "").trim();
        run(clean && !clean.startsWith("-") ? ["ambrosia-settings", "--pane", clean] : ["ambrosia-settings"]);
    }

    function openTerminal(path) {
        const dir = String(path || Quickshell.env("HOME") || "/");
        Quickshell.execDetached(["sh", "-c",
            'd="$1"; [ -d "$d" ] || d=$(dirname -- "$d"); '
            + 'd=$(cd -- "$d" 2>/dev/null && pwd) || d="${HOME:-/}"; '
            + 'if command -v konsole >/dev/null 2>&1; then exec konsole --workdir "$d"; '
            + 'elif command -v ghostty >/dev/null 2>&1; then exec ghostty --working-directory="$d"; '
            + 'elif command -v alacritty >/dev/null 2>&1; then exec alacritty --working-directory "$d"; '
            + 'elif command -v kitty >/dev/null 2>&1; then exec kitty --directory "$d"; '
            + 'elif command -v foot >/dev/null 2>&1; then exec foot --working-directory "$d"; '
            + 'elif command -v xterm >/dev/null 2>&1; then cd -- "$d" && exec xterm; fi',
            "sh", dir]);
    }

    function emptyTrash(playSound) {
        if (playSound !== false && Settings.uiSoundEffects)
            sound("trash-empty");
        Quickshell.execDetached(["sh", "-c",
            'if command -v ktrash6 >/dev/null 2>&1; then exec ktrash6 --empty; '
            + 'elif command -v gio >/dev/null 2>&1; then exec gio trash --empty; fi']);
    }
    function askEmptyTrash(screen, playSound, skipConfirm) {
        const sfx = playSound !== false;
        if (skipConfirm || !warnEmptyTrash) {
            emptyTrash(sfx);
            return;
        }
        Popups.confirm(screen, {
            title: Tr.t("Are you sure you want to permanently erase the items in the Trash?"),
            text: Tr.t("You can't undo this action."),
            accept: Tr.t("Empty Trash"),
            action: () => emptyTrash(sfx),
        });
    }

    function pickScreenColor() {
        Quickshell.execDetached(["sh", "-c",
            'sfx="$1"; raw=$(qdbus6 org.kde.KWin /ColorPicker org.kde.kwin.ColorPicker.pick 2>/dev/null); [ -n "$raw" ] || exit 0; '
            + 'hex=$(python3 -c "import re,sys; m=re.search(r\\"[0-9]+\\", sys.argv[1]); v=int(m.group(0)) if m else -1; print(f\\"#{(v>>16)&255:02x}{(v>>8)&255:02x}{v&255:02x}\\" if v>=0 else \\"\\")" "$raw" 2>/dev/null); [ -n "$hex" ] || exit 0; '
            + 'printf "%s" "$hex" | wl-copy; [ "$sfx" = "1" ] && /usr/lib/ambrosia/sound complete || true; '
            + 'command -v notify-send >/dev/null 2>&1 && notify-send -a "Color Meter" -- "Copied Color" "$hex"',
            "sh", Settings.uiSoundEffects ? "1" : "0"]);
    }

    // Spoken Content synthesis obeying System Settings › Accessibility › Read & Speak rate.
    function speechParams() {
        const raw = Number(Settings.speechRate);
        const rate = Number.isFinite(raw) ? Math.max(0, Math.min(1, raw)) : 0.5;
        return {
            spdRate: Math.max(-70, Math.min(70, Math.round((rate - 0.5) * 140))),
            wpm: Math.max(100, Math.min(280, Math.round(100 + rate * 180))),
        };
    }

    function speak(text) {
        const clean = String(text ?? "").trim().slice(0, 16384);
        if (!clean) return;
        const p = speechParams();
        Quickshell.execDetached(["sh", "-c",
            'if command -v spd-say >/dev/null 2>&1; then exec spd-say -r "$1" -- "$3"; '
            + 'elif command -v espeak-ng >/dev/null 2>&1; then printf "%s" "$3" | exec espeak-ng -s "$2" --stdin; '
            + 'elif command -v espeak >/dev/null 2>&1; then printf "%s" "$3" | exec espeak -s "$2" --stdin; fi',
            "sh", String(p.spdRate), String(p.wpm), clean]);
    }

    function speakClipboard() {
        const p = speechParams();
        Quickshell.execDetached(["sh", "-c",
            'txt=$(wl-paste --no-newline 2>/dev/null | head -c 16384); [ -n "$txt" ] || exit 0; '
            + 'if command -v spd-say >/dev/null 2>&1; then exec spd-say -r "$1" -- "$txt"; '
            + 'elif command -v espeak-ng >/dev/null 2>&1; then printf "%s" "$txt" | exec espeak-ng -s "$2" --stdin; '
            + 'elif command -v espeak >/dev/null 2>&1; then printf "%s" "$txt" | exec espeak -s "$2" --stdin; fi',
            "sh", String(p.spdRate), String(p.wpm)]);
    }

    function stopSpeaking() {
        Quickshell.execDetached(["sh", "-c",
            'command -v spd-say >/dev/null 2>&1 && spd-say --cancel >/dev/null 2>&1 || true; '
            + 'pkill -x espeak-ng >/dev/null 2>&1 || true; '
            + 'pkill -x espeak >/dev/null 2>&1 || true']);
    }

    function lock() {
        Quickshell.execDetached(["loginctl", "lock-session"]);
    }
    function sleep() {
        Quickshell.execDetached(["systemctl", "suspend"]);
    }
    // Plasma's session manager closes apps (letting them save) before it
    // logs out, restarts or shuts down.
    function logOut() {
        shutdownCall("logout");
    }
    function restart() {
        shutdownCall("logoutAndReboot");
    }
    function shutDown() {
        shutdownCall("logoutAndShutdown");
    }
    // The question before each (the Ambrosia menu's rows, and ⇧⌘Q), as a
    // Mac asks it: left alone for a minute it goes ahead, and a checkbox
    // says whether what is open now is open again after the next login.
    function askLogOut(screen) {
        ask(screen, Tr.t("Are you sure you want to quit all applications and log out now?"),
            left => Tr.fmt("If you do nothing, you will be logged out automatically in %1.", seconds(left)), Tr.t("Log Out"), logOut, "");
    }
    function askRestart(screen) {
        ask(screen, Tr.t("Are you sure you want to restart your computer now?"),
            left => Tr.fmt("If you do nothing, the computer will restart automatically in %1.", seconds(left)), Tr.t("Restart"), restart, "power");
    }
    function askShutDown(screen) {
        ask(screen, Tr.t("Are you sure you want to shut down your computer now?"),
            left => Tr.fmt("If you do nothing, the computer will shut down automatically in %1.", seconds(left)), Tr.t("Shut Down"), shutDown, "power");
    }
    function seconds(left) {
        return left === 1 ? Tr.t("1 second") : Tr.fmt("%1 seconds", left);
    }
    function ask(screen, title, words, accept, action, glyph) {
        const opts = {
            title: title, accept: accept, action: () => action(),
            countdown: { seconds: 60, text: words },
            check: { text: Tr.t("Reopen windows when logging back in"), of: session, property: "reopen" },
        };
        if (glyph) opts.glyph = glyph;
        Popups.confirm(screen, opts);
    }
    // "Reopen windows when logging back in": Plasma starts the apps that
    // were open again at login unless its loginMode says emptySession
    // (ksmserverrc), and our own apps bring back what they had open by
    // the same word (kit/resume.h). Read as the shell starts; written, as
    // the checkbox stands, on the way out.
    property bool reopen: true
    // KWin's kill-window mode: the next window clicked is force-quit. (The
    // menu opens Force Quit Applications instead; ⌥⌘Esc is still this.)
    function forceQuit() {
        Quickshell.execDetached(["dbus-send", "--session", "--type=method_call", "--dest=org.kde.KWin", "/KWin", "org.kde.KWin.killWindow"]);
    }
    // One of the sound theme's sounds by name (design/sounds.ts), for the
    // ones nothing else plays: session/sound finds it in the theme chosen
    // in Settings and plays it as an alert is played. Each macOS Sound Effects
    // toggle gates its exact category:
    //  - startupSound       → "service-login"
    //  - volumeFeedback     → "audio-volume-change" (plasmaparc AudioFeedback)
    //  - uiSoundEffects     → UI feedback effects (trash, screenshot, complete, power)
    property bool volumeFeedback: false
    readonly property var uiEffectSounds: ({
        "screen-capture": true,
        "trash-fill": true,
        "trash-empty": true,
        "complete": true,
        "power-plug": true,
        "message-sent-email": true,
    })
    function parseVolumeFeedback(raw) {
        const m = String(raw || "").match(/^\s*AudioFeedback\s*=\s*(true|false)\s*$/mi);
        return m ? (m[1].toLowerCase() === "true") : false;
    }
    FileView {
        id: plasmaPaRc
        path: (Quickshell.env("XDG_CONFIG_HOME") || ((Quickshell.env("HOME") || "") + "/.config")) + "/plasmaparc"
        watchChanges: true
        printErrors: false
        onLoaded: {
            const raw = text();
            session.volumeFeedback = (raw && raw.length <= (1 << 20)) ? session.parseVolumeFeedback(raw) : false;
        }
        onFileChanged: reload()
        onLoadFailed: session.volumeFeedback = false
    }
    function sound(name) {
        if (name === "service-login" && !Settings.startupSound)
            return;
        if (name === "audio-volume-change" && !session.volumeFeedback)
            return;
        if (Object.prototype.hasOwnProperty.call(uiEffectSounds, name) && !Settings.uiSoundEffects)
            return;
        Quickshell.execDetached(["/usr/lib/ambrosia/sound", name]);
    }
    // Slides all windows off to reveal the Desktop (or brings them back),
    // matching macOS "Click wallpaper to reveal desktop".
    function showDesktop() {
        Quickshell.execDetached(["busctl", "--user", "call", "org.kde.kglobalaccel", "/component/kwin",
            "org.kde.kglobalaccel.Component", "invokeShortcut", "s", "Ambrosia Show Desktop"]);
    }
    function screenshot() {
        Quickshell.execDetached(["spectacle", "--region"]);
    }

    // Shared POSIX shell fragment resolving English + current locale tesseract
    // language pack (mirroring kit/livetext.h) and recognizing text from "$img".
    readonly property string ocrRunScript:
        'langs=""; avail=$(tesseract --list-langs 2>/dev/null | awk \'NR>1 && /^[A-Za-z0-9_]+$/ {print}\'); '
        + 'loc=$(printf "%s" "${LC_ALL:-${LANG:-}}" | cut -d. -f1); extra=""; '
        + 'case "$loc" in ko*) extra=kor;; ja*) extra=jpn;; zh_TW*|zh_HK*|zh_Hant*) extra=chi_tra;; zh*) extra=chi_sim;; '
        + 'fr*) extra=fra;; de*) extra=deu;; es*) extra=spa;; it*) extra=ita;; pt*) extra=por;; ru*) extra=rus;; '
        + 'ar*) extra=ara;; nl*) extra=nld;; pl*) extra=pol;; sv*) extra=swe;; tr*) extra=tur;; vi*) extra=vie;; '
        + 'th*) extra=tha;; hi*) extra=hin;; uk*) extra=ukr;; esac; '
        + 'printf "%s\\n" "$avail" | grep -qx eng && langs=eng; '
        + 'if [ -n "$extra" ] && printf "%s\\n" "$avail" | grep -qx "$extra"; then langs="${langs:+$langs+}$extra"; fi; '
        + 'if [ -n "$langs" ]; then txt=$(tesseract "$img" stdout -l "$langs" --psm 3 2>/dev/null | sed -e "s/^[[:space:]]*//" -e "s/[[:space:]]*$//"); '
        + 'else txt=$(tesseract "$img" stdout --psm 3 2>/dev/null | sed -e "s/^[[:space:]]*//" -e "s/[[:space:]]*$//"); fi; '

    function extractTextFromScreen() {
        Quickshell.execDetached(["sh", "-c",
            'umask 077; sfx="$1"; dir="${XDG_RUNTIME_DIR:-/tmp}"; img=$(mktemp "$dir/ambrosia-ocr-XXXXXX.png") || exit 1; trap \'rm -f -- "$img"\' EXIT; '
            + 'spectacle --background --nonotify --region --output "$img" >/dev/null 2>&1; [ -s "$img" ] || exit 0; '
            + session.ocrRunScript
            + 'if [ -n "$txt" ]; then printf "%s" "$txt" | wl-copy; [ "$sfx" = "1" ] && /usr/lib/ambrosia/sound complete || true; command -v notify-send >/dev/null 2>&1 && notify-send -a "Live Text" -- "Copied Text from Screen" "$(printf "%s" "$txt" | cut -c1-120)"; '
            + 'else command -v notify-send >/dev/null 2>&1 && notify-send -a "Live Text" -- "No Text Found" "Could not recognize text in the selected region."; fi',
            "sh", Settings.uiSoundEffects ? "1" : "0"]);
    }

    function extractTextFromImage(path, appName) {
        if (!path)
            return;
        Quickshell.execDetached(["sh", "-c",
            'img=$(readlink -f -- "$1" 2>/dev/null || printf "%s" "$1"); sfx="$2"; app="$3"; [ -f "$img" ] || exit 0; '
            + session.ocrRunScript
            + 'if [ -n "$txt" ]; then printf "%s" "$txt" | wl-copy; [ "$sfx" = "1" ] && /usr/lib/ambrosia/sound complete || true; command -v notify-send >/dev/null 2>&1 && notify-send -a "$app" -- "Copied Live Text" "$(printf "%s" "$txt" | cut -c1-120)"; '
            + 'else command -v notify-send >/dev/null 2>&1 && notify-send -a "$app" -- "Live Text" "No text found in image."; fi',
            "sh", String(path), Settings.uiSoundEffects ? "1" : "0", String(appName || "Live Text")]);
    }

    // What was last asked for, for the words when it doesn't happen.
    property string leavingBy: "logout"
    // A log out that an app held up (a document it asks about, left
    // unanswered) is called off (NotificationStore), and this says so in
    // a Mac's words: which app, and what to do.
    function timedOut(apps) {
        if (!Quickshell.screens || Quickshell.screens.length === 0) return;
        const hasApp = apps.length > 0;
        let title, text;
        if (leavingBy === "logoutAndReboot") {
            title = hasApp
                ? Tr.fmt("Restart has timed out because the application “%1” failed to quit.", apps[0])
                : Tr.t("Restart has timed out because an application failed to quit.");
            text = hasApp
                ? Tr.fmt("To continue restarting, quit the application “%1”, and try restarting again.", apps[0])
                : Tr.t("To continue restarting, quit the application, and try restarting again.");
        } else if (leavingBy === "logoutAndShutdown") {
            title = hasApp
                ? Tr.fmt("Shut down has timed out because the application “%1” failed to quit.", apps[0])
                : Tr.t("Shut down has timed out because an application failed to quit.");
            text = hasApp
                ? Tr.fmt("To continue shutting down, quit the application “%1”, and try shutting down again.", apps[0])
                : Tr.t("To continue shutting down, quit the application, and try shutting down again.");
        } else {
            title = hasApp
                ? Tr.fmt("Logout has timed out because the application “%1” failed to quit.", apps[0])
                : Tr.t("Logout has timed out because an application failed to quit.");
            text = hasApp
                ? Tr.fmt("To continue logging out, quit the application “%1”, and try logging out again.", apps[0])
                : Tr.t("To continue logging out, quit the application, and try logging out again.");
        }
        Popups.confirm(Quickshell.screens[0], {
            title: title,
            text: text,
            accept: Tr.t("OK"), alone: true, action: () => {} });
    }

    function shutdownCall(method) {
        if (method !== "logout" && method !== "logoutAndReboot" && method !== "logoutAndShutdown") return;
        leavingBy = method;
        Quickshell.execDetached(["sh", "-c",
            'kwriteconfig6 --file ksmserverrc --group General --key loginMode "$1";'
            + ' exec dbus-send --session --type=method_call --dest=org.kde.Shutdown /Shutdown "org.kde.Shutdown.$2"',
            "sh", reopen ? "restorePreviousLogout" : "emptySession", method]);
    }

    Process {
        running: true
        command: ["kreadconfig6", "--file", "ksmserverrc", "--group", "General", "--key", "loginMode"]
        stdout: StdioCollector {
            onStreamFinished: session.reopen = text.trim() !== "emptySession"
        }
    }

    property string minimizeEffect: "genie"
    function setMinimizeEffect(effect) {
        const genie = effect === "genie";
        minimizeEffect = genie ? "genie" : "scale";
        Quickshell.execDetached(["sh", "-c",
            'kwriteconfig6 --file kwinrc --group Plugins --key magiclampEnabled "$1";'
            + ' kwriteconfig6 --file kwinrc --group Plugins --key squashEnabled "$2";'
            + ' busctl --user call org.kde.KWin /Effects org.kde.kwin.Effects unloadEffect s "$3" 2>/dev/null || true;'
            + ' busctl --user call org.kde.KWin /Effects org.kde.kwin.Effects loadEffect s "$4" 2>/dev/null || true',
            "sh", genie ? "true" : "false", genie ? "false" : "true",
            genie ? "squash" : "magiclamp", genie ? "magiclamp" : "squash"]);
    }

    Process {
        running: true
        command: ["kreadconfig6", "--file", "kwinrc", "--group", "Plugins", "--key", "magiclampEnabled", "--default", "true"]
        stdout: StdioCollector {
            onStreamFinished: session.minimizeEffect = text.trim() === "false" ? "scale" : "genie"
        }
    }

    Process {
        running: true
        command: ["getent", "passwd", Quickshell.env("USER") ?? ""]
        stdout: StdioCollector {
            onStreamFinished: {
                const gecos = ((text.split(":")[4] ?? "").split(",")[0] ?? "").trim();
                if (gecos) session.userName = gecos;
            }
        }
    }
}
