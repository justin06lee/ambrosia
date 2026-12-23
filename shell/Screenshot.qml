import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import Ambrosia

// Screenshots as a Mac takes them:
// - ⇧⌘3 (`ambrosia screenshot screen`) captures the full screen straight to the Desktop
// - ⇧⌘4 (`ambrosia screenshot region`) captures a dragged-out region (or `window` for a window)
// - ⇧⌘5 (`ambrosia screenshot bar`) opens the macOS 26 floating Liquid Glass Screenshot
//   & Screen Recording bar (`ScreenshotBar.qml`) with Save-to, Timer, Floating Thumbnail,
//   and Show Mouse Pointer options.
Scope {
    id: screenshot

    // The file last taken, and whether its thumbnail is up.
    property string file: ""
    property bool up: false

    // Floating ⇧⌘5 Screenshot Bar state & persisted preferences.
    property bool barOpen: false
    readonly property bool isRecording: shoot.running && shoot.kind.startsWith("record-")
    onIsRecordingChanged: {
        Popups.recordingActive = isRecording;
        if (isRecording) {
            Popups.recordingSeconds = 0;
            recordingTimer.restart();
        } else {
            recordingTimer.stop();
        }
    }
    Timer {
        id: recordingTimer
        interval: 1000
        repeat: true
        onTriggered: Popups.recordingSeconds += 1
    }
    Connections {
        target: Popups
        function onStopRecordingRequested() {
            if (screenshot.isRecording)
                Quickshell.execDetached(["pkill", "-INT", "-x", "spectacle"]);
        }
    }
    property string mode: Settings.screenshotRemember ? Settings.screenshotMode : "screen"
    readonly property string saveTo: Settings.screenshotSaveTo
    readonly property int timerSeconds: Settings.screenshotTimer
    readonly property bool showThumbnail: Settings.screenshotThumbnail
    readonly property bool showPointer: Settings.screenshotPointer
    readonly property bool rememberLastSelection: Settings.screenshotRemember
    property int countdown: 0
    property string pendingMode: ""

    onModeChanged: {
        if (rememberLastSelection && Settings.screenshotMode !== mode)
            Settings.screenshotMode = mode;
    }

    function take(kind) {
        if (kind === "bar") {
            countdownTimer.stop();
            countdown = 0;
            if (!barOpen && !rememberLastSelection)
                mode = "screen";
            barOpen = !barOpen;
            return;
        }
        if (shoot.running) return;
        barOpen = false;
        // The thumbnail of the last one stays out of the next.
        up = false;
        const req = kind || "screen";
        if (req.endsWith("-clipboard")) {
            runCapture(req.slice(0, -10), "clipboard");
            return;
        }
        runCapture(req, saveTo);
    }

    function startBarCapture(chosenMode) {
        mode = chosenMode;
        if (timerSeconds > 0) {
            pendingMode = chosenMode;
            countdown = timerSeconds;
            countdownTimer.restart();
        } else {
            barOpen = false;
            up = false;
            runCapture(chosenMode, saveTo);
        }
    }

    function runCapture(kind, destOverride) {
        if (shoot.running) return;
        shoot.kind = kind;
        shoot.dest = destOverride !== undefined ? destOverride : saveTo;
        shoot.pointer = showPointer;
        shoot.running = true;
    }

    function mailShot(path) {
        if (!path) return;
        screenshot.up = false;
        const fileUri = "file://" + path.split("/").map(encodeURIComponent).join("/");
        const mailto = "mailto:?subject=Screenshot&body=" + encodeURIComponent(fileUri);
        Quickshell.execDetached(["sh", "-c",
            'p="$1"; m="$2"; if command -v ambrosia-mail >/dev/null 2>&1; then ambrosia-mail "$m" >/dev/null 2>&1 & '
            + 'elif command -v xdg-email >/dev/null 2>&1; then xdg-email --attach "$p" >/dev/null 2>&1 & fi',
            "sh", path, mailto]);
    }

    function messagesShot(path) {
        if (!path) return;
        screenshot.up = false;
        Quickshell.execDetached(["sh", "-c",
            'p="$1"; wl-copy --type image/png < "$p" 2>/dev/null || true; ambrosia-messages --new >/dev/null 2>&1 &',
            "sh", path]);
    }

    function notesShot(path) {
        if (!path) return;
        screenshot.up = false;
        Session.run(["ambrosia-notes", path]);
    }

    function photosShot(path) {
        if (!path) return;
        screenshot.up = false;
        Quickshell.execDetached(["sh", "-c",
            'p="$1"; dir=$(xdg-user-dir PICTURES 2>/dev/null); [ -d "$dir" ] || dir="$HOME/Pictures";'
            + ' out="$dir/Screenshots"; mkdir -p "$out"; base=$(basename -- "$p");'
            + ' case "$base" in ?*.*) stem="${base%.*}"; ext=".${base##*.}";; *) stem="$base"; ext="";; esac;'
            + ' dst="$out/$base"; n=2;'
            + ' while [ -e "$dst" ] || [ -L "$dst" ]; do [ "$n" -ge 10000 ] && exit 1; dst="$out/${stem} ${n}${ext}"; n=$((n + 1)); done;'
            + ' cp -n -- "$p" "$dst" 2>/dev/null || true;'
            + ' ambrosia-photos >/dev/null 2>&1 &',
            "sh", path]);
    }

    function deleteShotImmediately(path) {
        if (!path || path === "/" || !path.startsWith("/") || !Quickshell.screens || Quickshell.screens.length === 0) return;
        screenshot.up = false;
        const name = path.slice(path.lastIndexOf("/") + 1);
        Popups.confirm(Quickshell.screens[0], {
            title: `Are you sure you want to delete “${name}”?`,
            text: "This screenshot will be deleted immediately. You can’t undo this action.",
            accept: "Delete",
            action: () => {
                Quickshell.execDetached(["rm", "-f", "--", path]);
                if (Settings.uiSoundEffects) Session.sound("trash-empty");
            },
        });
    }

    function show(path) {
        // The shutter, once there is a picture.
        if (Settings.uiSoundEffects) Session.sound("screen-capture");
        const dest = shoot.dest;
        if (dest === "preview" && path) {
            Session.run(["ambrosia-preview", path]);
            return;
        }
        if (dest === "mail" && path) {
            mailShot(path);
            return;
        }
        if (dest === "messages" && path) {
            messagesShot(path);
            return;
        }
        if (dest === "notes" && path) {
            notesShot(path);
            return;
        }
        if (dest === "photos" && path) {
            photosShot(path);
            return;
        }
        if (!showThumbnail || !path) return;
        file = path;
        up = true;
        linger.restart();
    }

    Process {
        id: pickSaveFolder
        command: ["sh", "-c", 'dir=$(xdg-user-dir DESKTOP 2>/dev/null); [ -d "$dir" ] || dir="$HOME/Desktop"; kdialog --getexistingdirectory "$dir" --title "Choose Screenshot Folder" 2>/dev/null']
        stdout: StdioCollector {
            onStreamFinished: {
                const chosen = text.trim();
                if (chosen.startsWith("/") && !/[\r\n\0]/.test(chosen))
                    Settings.screenshotSaveTo = chosen;
            }
        }
    }

    function optionsEntries() {
        const dest = (label, key) => ({ text: label, checked: saveTo === key, action: () => Settings.screenshotSaveTo = key });
        const tm = (label, sec) => ({ text: label, checked: timerSeconds === sec, action: () => Settings.screenshotTimer = sec });
        const customPath = saveTo.startsWith("/") ? saveTo : "";
        const customName = customPath ? (customPath.replace(/\/+$/, "").split("/").pop() || "/") : "";
        const rows = [
            { text: "Save to", heading: true },
            dest("Desktop", "desktop"),
            dest("Documents", "documents"),
            dest("Downloads", "downloads"),
            dest("Pictures", "pictures"),
            dest("Clipboard", "clipboard"),
            dest("Mail", "mail"),
            dest("Messages", "messages"),
            dest("Notes", "notes"),
            dest("Photos", "photos"),
            dest("Preview", "preview"),
        ];
        if (customPath)
            rows.push(dest(customName, customPath));
        rows.push(
            { text: "Other Location…", action: () => { if (!pickSaveFolder.running) pickSaveFolder.running = true; } },
            { separator: true },
            { text: "Timer", heading: true },
            tm("None", 0),
            tm("5 Seconds", 5),
            tm("10 Seconds", 10),
            { separator: true },
            { text: "Options", heading: true },
            { text: "Show Floating Thumbnail", checked: showThumbnail, action: () => Settings.screenshotThumbnail = !Settings.screenshotThumbnail },
            { text: "Remember Last Selection", checked: rememberLastSelection, action: () => Settings.screenshotRemember = !Settings.screenshotRemember },
            { text: "Show Mouse Pointer", checked: showPointer, action: () => Settings.screenshotPointer = !Settings.screenshotPointer }
        );
        return rows;
    }

    function moveShot(path, xdgName, fallbackSub) {
        if (!path) return;
        screenshot.up = false;
        Quickshell.execDetached(["sh", "-c",
            'src="$1"; dir=$(xdg-user-dir "$2" 2>/dev/null); [ -d "$dir" ] || dir="$HOME/$3";'
            + ' mkdir -p "$dir"; base=$(basename -- "$src");'
            + ' dst="$dir/$base"; n=2;'
            + ' case "$base" in ?*.*) stem="${base%.*}"; ext=".${base##*.}";; *) stem="$base"; ext="";; esac;'
            + ' while [ -e "$dst" ] || [ -L "$dst" ]; do [ "$n" -ge 10000 ] && exit 1; dst="$dir/${stem} ${n}${ext}"; n=$((n + 1)); done;'
            + ' mv -n -- "$src" "$dst"',
            "sh", path, xdgName, fallbackSub]);
    }

    function thumbMenu() {
        const p = screenshot.file;
        if (!p) return [];
        const alt = Popups.optionHeld;
        return [
            { text: "Open in Preview Markup", action: () => { screenshot.up = false; Session.run(["ambrosia-preview", "--markup", p]); } },
            { text: "Open in Preview", action: () => { screenshot.up = false; Session.run(["ambrosia-preview", p]); } },
            { text: "Show in Files", action: () => { screenshot.up = false; Session.reveal(p); } },
            { separator: true },
            { text: "Save to Desktop", action: () => screenshot.moveShot(p, "DESKTOP", "Desktop") },
            { text: "Save to Documents", action: () => screenshot.moveShot(p, "DOCUMENTS", "Documents") },
            { text: "Save to Downloads", action: () => screenshot.moveShot(p, "DOWNLOAD", "Downloads") },
            { text: "Save to Pictures", action: () => screenshot.moveShot(p, "PICTURES", "Pictures") },
            { separator: true },
            { text: "Share", submenu: () => [
                { text: "Mail", action: () => screenshot.mailShot(p) },
                { text: "Messages", action: () => screenshot.messagesShot(p) },
                { text: "Notes", action: () => screenshot.notesShot(p) },
                { separator: true },
                { text: "Add to Photos", action: () => screenshot.photosShot(p) },
            ] },
            { text: "Set Desktop Picture", action: () => { screenshot.up = false; FileKinds.setDesktopPicture(p); } },
            { separator: true },
            alt
                ? { text: "Copy Pathname", action: () => { screenshot.up = false; Session.copyText(p); } }
                : { text: "Copy", action: () => { screenshot.up = false; Quickshell.execDetached(["sh", "-c", 'wl-copy --type image/png < "$1"', "sh", p]); } },
            { text: "Copy Text (Live Text)", action: () => {
                screenshot.up = false;
                Quickshell.execDetached(["sh", "-c",
                    'sfx="$2"; txt=$(tesseract "$1" stdout --psm 3 2>/dev/null | sed -e "s/^[[:space:]]*//" -e "s/[[:space:]]*$//");'
                    + ' if [ -n "$txt" ]; then printf "%s" "$txt" | wl-copy; [ "$sfx" = "1" ] && /usr/lib/ambrosia/sound complete || true; command -v notify-send >/dev/null 2>&1 && notify-send -a "Screenshot" -- "Copied Live Text" "$(printf "%s" "$txt" | cut -c1-120)";'
                    + ' else command -v notify-send >/dev/null 2>&1 && notify-send -a "Screenshot" -- "Live Text" "No text found in screenshot."; fi',
                    "sh", p, Settings.uiSoundEffects ? "1" : "0"]);
            } },
            { text: "Copy Subject", action: () => { screenshot.up = false; FileKinds.runFilesQuickAction("copySubject", [p]); } },
            { text: "Remove Background", action: () => { screenshot.up = false; FileKinds.runFilesQuickAction("removeBackground", [p]); } },
            { separator: true },
            alt
                ? { text: "Delete Immediately…", action: () => screenshot.deleteShotImmediately(p) }
                : { text: "Move to Trash", action: () => { screenshot.up = false; Session.trash([FileKinds.url(p)]); } },
        ];
    }

    Timer {
        id: countdownTimer
        interval: 1000
        repeat: true
        onTriggered: {
            screenshot.countdown -= 1;
            if (screenshot.countdown <= 0) {
                stop();
                screenshot.barOpen = false;
                screenshot.up = false;
                screenshot.runCapture(screenshot.pendingMode, screenshot.saveTo);
            }
        }
    }

    Process {
        id: shoot

        property string kind: "screen"
        property string dest: "desktop"
        property bool pointer: false

        // "Screenshot 2026-11-23 at 10.31.22.png" or "Screen Recording ...webm",
        // honoring Save to (Desktop/Documents/Downloads/Pictures/custom/clipboard)
        // and Show Mouse Pointer (--pointer).
        command: ["sh", "-c",
            'kind="$1"; dest="$2"; ptr="$3";'
            + ' ptrflag=""; [ "$ptr" = "1" ] && ptrflag="--pointer";'
            + ' if [ "$dest" = "documents" ]; then'
            + '   dir=$(xdg-user-dir DOCUMENTS 2>/dev/null); [ -d "$dir" ] || dir="$HOME/Documents";'
            + ' elif [ "$dest" = "downloads" ]; then'
            + '   dir=$(xdg-user-dir DOWNLOAD 2>/dev/null); [ -d "$dir" ] || dir="$HOME/Downloads";'
            + ' elif [ "$dest" = "pictures" ]; then'
            + '   dir=$(xdg-user-dir PICTURES 2>/dev/null); [ -d "$dir" ] || dir="$HOME/Pictures"; dir="$dir/Screenshots";'
            + ' elif [ "${dest#/}" != "$dest" ]; then'
            + '   dir="$dest";'
            + ' else'
            + '   dir=$(xdg-user-dir DESKTOP 2>/dev/null); [ -d "$dir" ] || dir="$HOME/Desktop";'
            + ' fi;'
            + ' mkdir -p "$dir";'
            + ' case "$kind" in'
            + '   record-screen|record-window|record-region)'
            + '     rmode="s"; [ "$kind" = "record-window" ] && rmode="w"; [ "$kind" = "record-region" ] && rmode="r";'
            + '     stamp=$(date "+%Y-%m-%d at %H.%M.%S");'
            + '     rfile="$dir/Screen Recording $stamp.webm"; n=2;'
            + '     while [ -e "$rfile" ] || [ -L "$rfile" ]; do [ "$n" -ge 1000 ] && exit 1; rfile="$dir/Screen Recording $stamp ($n).webm"; n=$((n + 1)); done;'
            + '     spectacle --background --nonotify --record "$rmode" $ptrflag --output "$rfile" >/dev/null 2>&1;'
            + '     [ -s "$rfile" ] && printf "RECORDING\\t%s" "$rfile";'
            + '     exit 0 ;;'
            + ' esac;'
            + ' flag="--fullscreen";'
            + ' [ "$kind" = "region" ] && flag="--region";'
            + ' [ "$kind" = "window" ] && flag="--windowundercursor";'
            + ' if [ "$dest" = "clipboard" ]; then'
            + '   spectacle --background --nonotify "$flag" $ptrflag --copy-image >/dev/null 2>&1 && printf CLIPBOARD;'
            + '   exit 0;'
            + ' fi;'
            + ' stamp=$(date "+%Y-%m-%d at %H.%M.%S");'
            + ' file="$dir/Screenshot $stamp.png"; n=2;'
            + ' while [ -e "$file" ] || [ -L "$file" ]; do [ "$n" -ge 1000 ] && exit 1; file="$dir/Screenshot $stamp ($n).png"; n=$((n + 1)); done;'
            + ' spectacle --background --nonotify "$flag" $ptrflag --output "$file" >/dev/null 2>&1;'
            + ' [ -s "$file" ] && printf %s "$file"',
            "sh", kind, dest, pointer ? "1" : "0"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text === "CLIPBOARD") {
                    if (Settings.uiSoundEffects) Session.sound("screen-capture");
                } else if (text.startsWith("RECORDING\t")) {
                    const recPath = text.slice(10).trim();
                    if (Settings.uiSoundEffects) Session.sound("complete");
                    if (recPath !== "")
                        Session.reveal(recPath);
                } else if (text) {
                    screenshot.show(text);
                }
            }
        }
    }
    Timer {
        id: linger
        interval: Theme.choreography.screenshot.linger
        onTriggered: screenshot.up = false
    }

    // ⇧⌘5 floating Liquid Glass Screenshot toolbar, centered above the Dock.
    Variants {
        model: Quickshell.screens.slice(0, 1)

        PanelWindow {
            id: barWin
            required property ShellScreen modelData
            readonly property int room: 28

            screen: modelData
            visible: screenshot.barOpen
            anchors { bottom: true }
            margins.bottom: 92
            implicitWidth: barItem.width + 2 * room
            implicitHeight: barItem.height + 2 * room
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "ambrosia-screenshot-bar"
            WlrLayershell.keyboardFocus: screenshot.barOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
            BackgroundEffect.blurRegion: barItem.blurArea
            mask: Region { item: barItem }

            Item {
                anchors.fill: parent
                focus: screenshot.barOpen
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape
                            || ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period)) {
                        countdownTimer.stop();
                        screenshot.countdown = 0;
                        screenshot.barOpen = false;
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        if (screenshot.countdown > 0) {
                            countdownTimer.stop();
                            screenshot.countdown = 0;
                            screenshot.barOpen = false;
                            screenshot.up = false;
                            screenshot.runCapture(screenshot.pendingMode || screenshot.mode, screenshot.saveTo);
                        } else {
                            screenshot.startBarCapture(screenshot.mode);
                        }
                        event.accepted = true;
                    } else if (event.key === Qt.Key_O && !(event.modifiers & (Qt.ControlModifier | Qt.MetaModifier))) {
                        const barLeft = (barWin.modelData.width - barItem.width) / 2;
                        const menuX = Math.round(barLeft + 384);
                        const menuY = Math.round(barWin.modelData.height - Settings.menuBarHeight - 92 - barItem.height - 314);
                        Popups.openMenu(barWin.modelData, "screenshot", () => screenshot.optionsEntries(), menuX, Math.max(8, menuY));
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Space) {
                        if (screenshot.mode === "region") screenshot.mode = "window";
                        else if (screenshot.mode === "window") screenshot.mode = "region";
                        else if (screenshot.mode === "record-region") screenshot.mode = "record-window";
                        else if (screenshot.mode === "record-window") screenshot.mode = "record-region";
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Right) {
                        const modes = ["screen", "window", "region", "record-screen", "record-window", "record-region"];
                        const idx = Math.max(0, modes.indexOf(screenshot.mode));
                        const step = event.key === Qt.Key_Right ? 1 : -1;
                        screenshot.mode = modes[(idx + step + modes.length) % modes.length];
                        event.accepted = true;
                    } else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_6) {
                        const modes = ["screen", "window", "region", "record-screen", "record-window", "record-region"];
                        screenshot.mode = modes[event.key - Qt.Key_1];
                        event.accepted = true;
                    }
                }
            }

            ScreenshotBar {
                id: barItem
                anchors.centerIn: parent
                screen: barWin.modelData
                mode: screenshot.mode
                saveTo: screenshot.saveTo
                timerSeconds: screenshot.timerSeconds
                showThumbnail: screenshot.showThumbnail
                showPointer: screenshot.showPointer
                countdown: screenshot.countdown

                onModeChanged: screenshot.mode = mode
                onDismissed: {
                    countdownTimer.stop();
                    screenshot.countdown = 0;
                    screenshot.barOpen = false;
                }
                onTriggered: chosen => screenshot.startBarCapture(chosen)
                onOptionsRequested: (gx, gy) => {
                    const barLeft = (barWin.modelData.width - barItem.width) / 2;
                    const menuX = Math.round(barLeft + 384);
                    const menuY = Math.round(barWin.modelData.height - Settings.menuBarHeight - 92 - barItem.height - 290);
                    Popups.openMenu(barWin.modelData, "screenshot", () => screenshot.optionsEntries(), menuX, Math.max(8, menuY));
                }
            }
        }
    }

    // Floating corner thumbnail after a capture.
    Variants {
        model: Quickshell.screens.slice(0, 1)

        PanelWindow {
            id: surface

            required property ShellScreen modelData
            // Room for the shadow round the picture.
            readonly property int room: Theme.space.s8

            screen: modelData
            visible: screenshot.up || thumb.x < width
            anchors { bottom: true; right: true }
            implicitWidth: Theme.size.screenshot.width + Theme.size.screenshot.margin + room
            implicitHeight: Theme.size.screenshot.height + Theme.size.screenshot.margin + room
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "ambrosia-screenshot"
            // Only the picture takes the pointer.
            mask: Region { item: thumb }

            ScreenshotThumb {
                id: thumb

                property real dragX: 0
                property bool dragging: false

                source: screenshot.file ? FileKinds.url(screenshot.file) : ""
                hovered: thumbArea.containsMouse && !dragging
                y: parent.height - height - Theme.size.screenshot.margin
                // In from the screen's edge, and back out to it (or swiped right).
                x: (screenshot.up ? parent.width - width - Theme.size.screenshot.margin : parent.width) + dragX
                opacity: dragging ? Math.max(0.25, 1 - dragX / 140) : 1

                Behavior on x {
                    enabled: !thumb.dragging && !Settings.reduceMotion
                    NumberAnimation {
                        duration: Theme.choreography.screenshot.slide
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on dragX {
                    enabled: !thumb.dragging && !Settings.reduceMotion
                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                }

                Item {
                    id: dragCarrier
                    width: thumb.width
                    height: thumb.height
                    Drag.dragType: Drag.Automatic
                    Drag.supportedActions: Qt.CopyAction | Qt.MoveAction
                    Drag.mimeData: ({ "text/uri-list": thumb.source.toString() })
                    Drag.hotSpot.x: thumb.width / 2
                    Drag.hotSpot.y: thumb.height / 2
                    Drag.onDragFinished: dropAction => {
                        Drag.active = false;
                        if (dropAction !== Qt.IgnoreAction)
                            screenshot.up = false;
                        else if (screenshot.up && !thumbArea.containsMouse)
                            linger.restart();
                    }
                }

                MouseArea {
                    id: thumbArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    property real pressX: 0
                    property real pressY: 0
                    property bool moved: false
                    // It waits while the pointer is on it.
                    onContainsMouseChanged: containsMouse ? linger.stop() : screenshot.up && linger.restart()
                    onWheel: wheel => {
                        if (wheel.angleDelta.x < -30) {
                            screenshot.up = false;
                            wheel.accepted = true;
                        }
                    }
                    onPressed: mouse => {
                        if (mouse.button === Qt.MiddleButton) {
                            screenshot.up = false;
                            return;
                        }
                        if (mouse.button === Qt.RightButton) {
                            linger.stop();
                            const sx = surface.modelData.width - surface.implicitWidth + thumb.x + mouse.x;
                            const sy = surface.modelData.height - surface.implicitHeight + thumb.y + mouse.y - Settings.menuBarHeight;
                            Popups.openMenu(surface.modelData, "screenshot-thumb", () => screenshot.thumbMenu(), sx - 160, Math.max(8, sy - 160));
                            return;
                        }
                        pressX = mouse.x;
                        pressY = mouse.y;
                        moved = false;
                        linger.stop();
                        thumb.grabToImage(res => dragCarrier.Drag.imageSource = res.url);
                    }
                    onPositionChanged: mouse => {
                        if (!(mouse.buttons & Qt.LeftButton)) return;
                        const dx = mouse.x - pressX;
                        const dy = mouse.y - pressY;
                        // Dragging left or up pulls the screenshot out into an app window.
                        if (!thumb.dragging && (dx < -12 || dy < -12)) {
                            moved = true;
                            dragCarrier.Drag.active = true;
                            return;
                        }
                        if (!moved && Math.abs(dx) > 5) moved = true;
                        if (moved && dx > 0) {
                            thumb.dragging = true;
                            thumb.dragX = dx;
                        }
                    }
                    onReleased: mouse => {
                        if (mouse.button !== Qt.LeftButton) return;
                        if (thumb.dragging) {
                            const dismiss = thumb.dragX >= 40;
                            thumb.dragging = false;
                            thumb.dragX = 0;
                            if (dismiss) {
                                screenshot.up = false;
                            } else if (screenshot.up && !containsMouse) {
                                linger.restart();
                            }
                            return;
                        }
                        if (!moved) {
                            screenshot.up = false;
                            Session.run(["ambrosia-preview", "--markup", screenshot.file]);
                        }
                    }
                }
            }
        }
    }
}
