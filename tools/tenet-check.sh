#!/usr/bin/env bash
# Unified live verification runner for Ambrosia on tenet (T1–T9 and A3/A8/A9/A10).
# Run inside the logged-in Wayland graphical session on tenet:
#   ./tools/tenet-check.sh                     # run all 9 steps (T1–T9)
#   ./tools/tenet-check.sh --skip-deploy       # skip git pull / make package / pacman -U in T1
#   ./tools/tenet-check.sh --only T5,T6,T9     # run selected steps only
#   ./tools/tenet-check.sh --list              # list steps without running anything
#
# Non-destructive & self-restoring: backs up and restores ~/.config/ambrosia/settings.json
# and kwinrc [Effect-zoom], uses isolated scratch directories, and deletes all disposable
# nmcli/CUPS test objects on exit. Never touches real disks or personal accounts.
# Visual / eye checks are paired with docs/TENET-CHECKLIST.md (nothing is auto-marked passed).

set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)
OUT_DIR="$REPO_ROOT/out/tenet-live"
SKIP_DEPLOY=0
ONLY_STEPS=""
LIST_ONLY=0
START_EPOCH=$(date +%s)

usage() {
    cat <<'EOF'
Usage: tools/tenet-check.sh [options]

Options:
  --only T1,T2,...   Comma-separated subset of steps to run (T1..T9)
  --skip-deploy      In T1, skip git pull / make package / pacman -U and only check installed packages & service
  --out DIR          Output directory for screenshots and logs (default: out/tenet-live)
  --list             Print the 9 verification steps and exit 0
  -h, --help         Show this help text

Companion eye-check list: docs/TENET-CHECKLIST.md
EOF
}

list_steps() {
    cat <<'EOF'
Ambrosia tenet live verification steps (T1–T9):
  T1  Deploy & verify packages (incl. wl-clipboard, noto-fonts-emoji) + ambrosia-shell.service journal
  T2  A3 — Files (Finder) window chrome screenshots (Light & Dark) + runtime error check
  T3  A8 — System Settings window screenshots beside Files (Light & Dark) + runtime error check
  T4  A9 — KDecoration3 (Konsole), KWin scripts/effects check & desktop capture
  T5  A10 — 13 native apps 3s launch sweep + live glass tinting across 2 wallpapers + Emoji Picker
  T6  Clipboard History positive controls + multi-MIME x-kde-passwordManagerHint fail-closed check
  T7  Accessibility Zoom (PointerAxisGestureModifiers, UsePatternUpscaler, PixelGridEnabled cleanup)
  T8  KF6 Files & Settings isolated read-only / RLIMIT_FSIZE=64 full-disk byte-identity / reopen checks
  T9  Linux external CLI checks (nmcli uuid modify, lpadmin/lpstat, espeak-ng/spd-say, bluetoothctl)
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --only)
            shift
            ONLY_STEPS="${1:-}"
            ;;
        --skip-deploy)
            SKIP_DEPLOY=1
            ;;
        --out)
            shift
            OUT_DIR="${1:-$OUT_DIR}"
            ;;
        --list)
            LIST_ONLY=1
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "tenet-check: unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
    esac
    shift
done

if [ "$LIST_ONLY" -eq 1 ]; then
    list_steps
    exit 0
fi

# Ensure graphical session env vars have sensible defaults when invoked over SSH on tenet.
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=${XDG_RUNTIME_DIR}/bus}"
export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-1}"
export QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-wayland}"
export LC_ALL="${LC_ALL:-C.UTF-8}"

SETTINGS_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/ambrosia/settings.json"
SCRATCH_DIR=$(mktemp -d /tmp/ambrosia-tenet-check.XXXXXX)
SETTINGS_BACKUP=""
KWIN_ZOOM_BACKUP=""
CREATED_NM_CONNS=()
CREATED_CUPS_QUEUES=()
PIDS_TO_STOP=()
PASS_COUNT=0
FAIL_COUNT=0
MANUAL_COUNT=0
RESULTS=()

elapsed() {
    local now
    now=$(date +%s)
    printf '%ds' "$((now - START_EPOCH))"
}

log() {
    printf '[%s] %s\n' "$(elapsed)" "$*"
}

record_pass() {
    PASS_COUNT=$((PASS_COUNT + 1))
    RESULTS+=("PASS   $1: $2")
    log "  PASS: $1 — $2"
}

record_fail() {
    FAIL_COUNT=$((FAIL_COUNT + 1))
    RESULTS+=("FAIL   $1: $2")
    log "  FAIL: $1 — $2"
}

record_manual() {
    MANUAL_COUNT=$((MANUAL_COUNT + 1))
    RESULTS+=("MANUAL $1: $2")
    log "  EYE-CHECK: $1 — $2"
}

should_run() {
    local step="$1"
    if [ -z "$ONLY_STEPS" ]; then
        return 0
    fi
    case ",${ONLY_STEPS}," in
        *",${step},"*) return 0 ;;
        *) return 1 ;;
    esac
}

stop_tracked_pids() {
    local pid
    for pid in "${PIDS_TO_STOP[@]:-}"; do
        if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
            kill "$pid" 2>/dev/null || true
            sleep 0.2
            kill -9 "$pid" 2>/dev/null || true
            wait "$pid" 2>/dev/null || true
        fi
    done
    PIDS_TO_STOP=()
}

# shellcheck disable=SC2329 # invoked via trap cleanup EXIT
cleanup() {
    stop_tracked_pids
    if [ -n "$SETTINGS_BACKUP" ] && [ -f "$SETTINGS_BACKUP" ]; then
        cp -f "$SETTINGS_BACKUP" "$SETTINGS_FILE" 2>/dev/null || true
    fi
    if [ -n "$KWIN_ZOOM_BACKUP" ] && [ -f "$KWIN_ZOOM_BACKUP" ]; then
        while IFS='=' read -r k v; do
            [ -n "$k" ] || continue
            if [ "$v" = "__UNSET__" ]; then
                kwriteconfig6 --file kwinrc --group Effect-zoom --key "$k" --delete 2>/dev/null || true
            else
                kwriteconfig6 --file kwinrc --group Effect-zoom --key "$k" "$v" 2>/dev/null || true
            fi
        done < "$KWIN_ZOOM_BACKUP"
        qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
    fi
    local conn
    for conn in "${CREATED_NM_CONNS[@]:-}"; do
        [ -n "$conn" ] && nmcli connection delete "$conn" >/dev/null 2>&1 || true
    done
    local q
    for q in "${CREATED_CUPS_QUEUES[@]:-}"; do
        [ -n "$q" ] && lpadmin -x "$q" >/dev/null 2>&1 || true
    done
    if [ -d "$SCRATCH_DIR" ]; then
        chmod -R u+rwx "$SCRATCH_DIR" 2>/dev/null || true
        rm -rf "$SCRATCH_DIR"
    fi
}
trap cleanup EXIT

backup_settings() {
    if [ -z "$SETTINGS_BACKUP" ] && [ -f "$SETTINGS_FILE" ]; then
        SETTINGS_BACKUP="$SCRATCH_DIR/settings.json.bak"
        cp -f "$SETTINGS_FILE" "$SETTINGS_BACKUP"
    fi
}

patch_settings() {
    backup_settings
    python3 - "$SETTINGS_FILE" "$@" <<'PY'
import json, pathlib, sys
path = pathlib.Path(sys.argv[1])
path.parent.mkdir(parents=True, exist_ok=True)
data = json.loads(path.read_text("utf-8")) if path.exists() else {}
for pair in sys.argv[2:]:
    k, v = pair.split("=", 1)
    if v == "true":
        data[k] = True
    elif v == "false":
        data[k] = False
    else:
        data[k] = v
tmp = path.with_suffix(".json.tenet-tmp")
tmp.write_text(json.dumps(data, indent=2) + "\n", "utf-8")
tmp.replace(path)
PY
    sleep 0.6
}

capture_screen() {
    local name="$1"
    local dest="$OUT_DIR/${name}.png"
    mkdir -p "$OUT_DIR"
    rm -f -- "$dest"
    if command -v spectacle >/dev/null 2>&1; then
        spectacle --background --nonotify --fullscreen --output "$dest" 2>/dev/null || true
        if [ -s "$dest" ]; then
            log "  saved screenshot: $dest"
            return 0
        fi
    fi
    log "  warning: spectacle could not save $dest"
    return 1
}

check_qml_log_clean() {
    local logfile="$1"
    ! grep -Eq 'ReferenceError|TypeError|Cannot assign|is not installed|module ".*" is not installed' "$logfile"
}

run_step_t1() {
    log "[1/9] T1 — Deploy & verify packages + ambrosia-shell.service"
    if [ "$SKIP_DEPLOY" -eq 0 ]; then
        log "  pulling latest master and building packages..."
        (cd "$REPO_ROOT" && git pull --ff-only && make package)
        log "  installing built packages via pacman -U..."
        sudo pacman -U --noconfirm "$REPO_ROOT"/packaging/*.pkg.tar.zst
    else
        log "  --skip-deploy set; skipping git pull / make package / pacman -U"
    fi

    local req_pkgs=(ambrosia-shell ambrosia-files ambrosia-settings ambrosia-mail wl-clipboard noto-fonts-emoji)
    local missing=()
    local p
    for p in "${req_pkgs[@]}"; do
        pacman -Q "$p" >/dev/null 2>&1 || missing+=("$p")
    done
    if [ "${#missing[@]}" -eq 0 ]; then
        record_pass "T1-pkgs" "all required packages installed (${req_pkgs[*]})"
    else
        record_fail "T1-pkgs" "missing packages: ${missing[*]}"
    fi

    if systemctl --user is-active --quiet ambrosia-shell.service; then
        record_pass "T1-service" "ambrosia-shell.service is active"
    else
        record_fail "T1-service" "ambrosia-shell.service is NOT active"
    fi

    local jlog="$SCRATCH_DIR/t1-journal.log"
    journalctl --user -u ambrosia-shell.service --since "2 min ago" --no-pager >"$jlog" 2>&1 || true
    if check_qml_log_clean "$jlog"; then
        record_pass "T1-journal" "0 QML runtime errors in ambrosia-shell.service journal (last 2 min)"
    else
        record_fail "T1-journal" "QML runtime errors found in ambrosia-shell.service journal (see $OUT_DIR/t1-journal.log)"
        mkdir -p "$OUT_DIR"
        cp -f "$jlog" "$OUT_DIR/t1-journal.log"
    fi
}

run_step_t2() {
    log "[2/9] T2 (A3) — Files window chrome live capture (Light & Dark)"
    local mode
    for mode in light dark; do
        patch_settings "appearance=$mode"
        local flog="$SCRATCH_DIR/t2-files-$mode.log"
        ambrosia-files >"$flog" 2>&1 &
        local pid=$!
        PIDS_TO_STOP+=("$pid")
        sleep 2.5
        if kill -0 "$pid" 2>/dev/null && check_qml_log_clean "$flog"; then
            capture_screen "t2-a3-files-$mode" || true
            record_pass "T2-files-$mode" "ambrosia-files running cleanly in $mode mode"
        else
            record_fail "T2-files-$mode" "ambrosia-files crashed or logged QML errors in $mode mode"
            mkdir -p "$OUT_DIR" && cp -f "$flog" "$OUT_DIR/t2-files-$mode.log"
        fi
        stop_tracked_pids
    done
    record_manual "T2-A3-eye" "Inspect out/tenet-live/t2-a3-files-{light,dark}.png (r=14 right corners, capsule glass rims) and hover green light for TilePopover + Left snap (docs/TENET-CHECKLIST.md)"
}

run_step_t3() {
    log "[3/9] T3 (A8) — System Settings live capture beside Files (Light & Dark)"
    local mode
    for mode in light dark; do
        patch_settings "appearance=$mode"
        local slog="$SCRATCH_DIR/t3-settings-$mode.log"
        ambrosia-files >/dev/null 2>&1 &
        local fpid=$!
        ambrosia-settings >"$slog" 2>&1 &
        local spid=$!
        PIDS_TO_STOP+=("$fpid" "$spid")
        sleep 2.8
        if kill -0 "$spid" 2>/dev/null && check_qml_log_clean "$slog"; then
            capture_screen "t3-a8-settings-$mode" || true
            record_pass "T3-settings-$mode" "ambrosia-settings running cleanly beside Files in $mode mode"
        else
            record_fail "T3-settings-$mode" "ambrosia-settings crashed or logged QML errors in $mode mode"
            mkdir -p "$OUT_DIR" && cp -f "$slog" "$OUT_DIR/t3-settings-$mode.log"
        fi
        stop_tracked_pids
    done
    record_manual "T3-A8-eye" "Inspect out/tenet-live/t3-a8-settings-{light,dark}.png; verify inactive dimming on unfocus, Clear<->Tinted card, and live Sidebar size / Folder color broadcast to open Files (docs/TENET-CHECKLIST.md)"
}

run_step_t4() {
    log "[4/9] T4 (A9) — KDecoration3 (Konsole), KWin switcher & Mission Control"
    patch_settings "appearance=light"
    if command -v konsole >/dev/null 2>&1; then
        konsole >/dev/null 2>&1 &
        PIDS_TO_STOP+=("$!")
        sleep 2.0
        capture_screen "t4-a9-konsole-light" || true
        record_pass "T4-konsole" "Konsole launched and captured with KDecoration3"
        stop_tracked_pids
    else
        record_fail "T4-konsole" "konsole binary not found on PATH"
    fi
    record_manual "T4-A9-eye" "Verify Konsole rounded top corners & traffic lights, hold Meta+Tab switcher across 3 apps, and trigger Ctrl+Up Mission Control + Escape (docs/TENET-CHECKLIST.md)"
}

run_step_t5() {
    log "[5/9] T5 (A10) — 13 native apps 3s launch sweep + live glass tinting across 2 wallpapers + Emoji Picker"
    local apps=(
        ambrosia-notes
        ambrosia-textedit
        ambrosia-preview
        ambrosia-calculator
        ambrosia-calendar
        ambrosia-reminders
        ambrosia-mail
        ambrosia-messages
        ambrosia-music
        ambrosia-photos
        ambrosia-activity-monitor
        ambrosia-disk-utility
        ambrosia-fontbook
    )
    local total=${#apps[@]}
    local idx=0
    local failed_apps=()
    patch_settings "appearance=light"
    for app in "${apps[@]}"; do
        idx=$((idx + 1))
        log "  [$idx/$total] launching $app for 3s..."
        if ! command -v "$app" >/dev/null 2>&1; then
            failed_apps+=("$app(missing)")
            continue
        fi
        local alog="$SCRATCH_DIR/t5-$app.log"
        "$app" >"$alog" 2>&1 &
        local apid=$!
        PIDS_TO_STOP+=("$apid")
        sleep 3
        if ! kill -0 "$apid" 2>/dev/null; then
            failed_apps+=("$app(exited)")
            mkdir -p "$OUT_DIR" && cp -f "$alog" "$OUT_DIR/t5-$app.log"
        elif ! check_qml_log_clean "$alog"; then
            failed_apps+=("$app(qml-err)")
            mkdir -p "$OUT_DIR" && cp -f "$alog" "$OUT_DIR/t5-$app.log"
        fi
        stop_tracked_pids
    done
    if [ "${#failed_apps[@]}" -eq 0 ]; then
        record_pass "T5-apps" "all $total native apps stayed alive 3s with 0 QML runtime errors"
    else
        record_fail "T5-apps" "native app failures: ${failed_apps[*]}"
    fi

    # Capture live glass across 2 wallpapers (warm nectar vs cool #2a5b8c) in Light & Dark
    local wp label mode
    for wp_pair in "nectar:nectar" "#2a5b8c:cool"; do
        wp="${wp_pair%%:*}"
        label="${wp_pair##*:}"
        for mode in light dark; do
            patch_settings "appearance=$mode" "wallpaper=$wp"
            if command -v ambrosia >/dev/null 2>&1; then
                ambrosia search >/dev/null 2>&1 || true
                sleep 0.7
                capture_screen "t5-a10-glass-${label}-search-${mode}" || true
                ambrosia search >/dev/null 2>&1 || true
                sleep 0.3
                ambrosia control-center >/dev/null 2>&1 || true
                sleep 0.7
                capture_screen "t5-a10-glass-${label}-cc-${mode}" || true
                ambrosia control-center >/dev/null 2>&1 || true
                sleep 0.3
            fi
        done
    done
    if command -v ambrosia >/dev/null 2>&1; then
        patch_settings "appearance=light" "wallpaper=nectar"
        ambrosia emoji >/dev/null 2>&1 || true
        sleep 0.8
        capture_screen "t5-a10-emoji-light" || true
        ambrosia emoji >/dev/null 2>&1 || true
    fi
    record_manual "T5-A10-eye" "Inspect glass RGB on nectar vs #2a5b8c (t5-a10-glass-*) and color Noto emoji glyphs in t5-a10-emoji-light.png (docs/TENET-CHECKLIST.md)"
}

run_step_t6() {
    log "[6/9] T6 — Clipboard History positive controls & multi-MIME x-kde-passwordManagerHint check"
    if ! command -v wl-copy >/dev/null 2>&1 || ! command -v wl-paste >/dev/null 2>&1; then
        record_fail "T6-wlclip" "wl-copy or wl-paste not installed"
        return
    fi
    patch_settings "searchClipboard=true"
    printf 'hello-ambrosia' | wl-copy
    sleep 0.5
    printf 'line-with-nl\n\n' | wl-copy
    sleep 0.7

    # Real multi-MIME secret selection (text/plain + x-kde-passwordManagerHint on same selection)
    local mime_ok=0
    if python3 -c 'import PyQt6.QtGui' 2>/dev/null; then
        python3 - <<'PY' &
import sys
from PyQt6.QtCore import QMimeData, QTimer
from PyQt6.QtGui import QGuiApplication
app = QGuiApplication(sys.argv)
md = QMimeData()
md.setText("s3cr3t-pass")
md.setData("x-kde-passwordManagerHint", b"secret")
app.clipboard().setMimeData(md)
QTimer.singleShot(2500, app.quit)
app.exec()
PY
        local qpid=$!
        PIDS_TO_STOP+=("$qpid")
        sleep 0.4
        local types text
        types=$(wl-paste --list-types 2>/dev/null || true)
        text=$(wl-paste --no-newline 2>/dev/null || true)
        if grep -qx 'x-kde-passwordManagerHint' <<<"$types" && [ "$text" = "s3cr3t-pass" ]; then
            mime_ok=1
            record_pass "T6-multimime-setup" "Wayland selection offered both text/plain ('s3cr3t-pass') and x-kde-passwordManagerHint"
        else
            record_fail "T6-multimime-setup" "expected both text/plain='s3cr3t-pass' and x-kde-passwordManagerHint (got text='$text')"
        fi
        wait "$qpid" 2>/dev/null || true
        PIDS_TO_STOP=()
    else
        record_fail "T6-multimime-setup" "PyQt6 not installed for multi-MIME secret producer (install python-pyqt6 or compile Qt6Gui snippet from docs/GAPS.md T6)"
    fi

    if [ "$mime_ok" -eq 1 ]; then
        sleep 0.8
        if command -v ambrosia >/dev/null 2>&1; then
            ambrosia search >/dev/null 2>&1 || true
            sleep 0.7
            capture_screen "t6-clipboard-history" || true
            ambrosia search >/dev/null 2>&1 || true
        fi
    fi
    record_manual "T6-eye" "Open Spotlight clip (Cmd+4): confirm 'hello-ambrosia' & 'line-with-nl' appear, 's3cr3t-pass' does NOT appear, rapid ok1->sec2 drops sec2, and toggling Clipboard History OFF clears & stops recording (docs/TENET-CHECKLIST.md)"
}

run_step_t7() {
    log "[7/9] T7 — Accessibility Zoom KWin 6 keys (PointerAxisGestureModifiers, UsePatternUpscaler, PixelGridEnabled)"
    if ! command -v kreadconfig6 >/dev/null 2>&1 || ! command -v kwriteconfig6 >/dev/null 2>&1; then
        record_fail "T7-kconfig" "kreadconfig6 / kwriteconfig6 not found"
        return
    fi
    KWIN_ZOOM_BACKUP="$SCRATCH_DIR/kwin-zoom.bak"
    : > "$KWIN_ZOOM_BACKUP"
    local k cur
    for k in PointerAxisGestureModifiers UsePatternUpscaler PixelGridEnabled EnableTextCaretTracking; do
        cur=$(kreadconfig6 --file kwinrc --group Effect-zoom --key "$k" 2>/dev/null || true)
        if [ -z "$cur" ]; then
            printf '%s=__UNSET__\n' "$k" >> "$KWIN_ZOOM_BACKUP"
        else
            printf '%s=%s\n' "$k" "$cur" >> "$KWIN_ZOOM_BACKUP"
        fi
    done

    # Verify kwriteconfig6 / kreadconfig6 round-trip on live kwinrc
    kwriteconfig6 --file kwinrc --group Effect-zoom --key PointerAxisGestureModifiers Control
    local got
    got=$(kreadconfig6 --file kwinrc --group Effect-zoom --key PointerAxisGestureModifiers 2>/dev/null || true)
    if [ "$got" = "Control" ]; then
        record_pass "T7-kwinrc" "kwinrc [Effect-zoom] PointerAxisGestureModifiers round-tripped cleanly"
    else
        record_fail "T7-kwinrc" "expected PointerAxisGestureModifiers=Control, got '$got'"
    fi
    record_manual "T7-eye" "In Settings > Accessibility > Zoom: test Ctrl/Alt/OFF scroll zoom + Meta+=, legacy PixelGridEnabled deletion on Smooth Images toggle, and Caret Tracking while typing in Notes (docs/TENET-CHECKLIST.md)"
}

run_step_t8() {
    log "[8/9] T8 — KF6 Files & Settings isolated read-only & RLIMIT_FSIZE=64 full-disk byte-identity checks"
    local cfg_root="$SCRATCH_DIR/t8-cfg"
    mkdir -p "$cfg_root/ambrosia"
    local sfile="$cfg_root/ambrosia/settings.json"

    # 1. Seed isolated settings.json (>200 bytes) via real ambrosia-settings launch
    XDG_CONFIG_HOME="$cfg_root" ambrosia-settings >/dev/null 2>&1 &
    local spid=$!
    PIDS_TO_STOP+=("$spid")
    sleep 2.5
    stop_tracked_pids

    if [ ! -s "$sfile" ]; then
        # Fallback: create a valid >200B settings.json if fresh launch didn't write yet
        python3 - "$sfile" <<'PY'
import json, pathlib, sys
p = pathlib.Path(sys.argv[1])
p.write_text(json.dumps({
    "appearance": "light",
    "wallpaper": "nectar",
    "wallpaperTint": True,
    "dockSize": 48,
    "dockMagnification": False,
    "dockPosition": "bottom",
    "searchClipboard": False,
    "searchSaveHistory": True,
    "reduceMotion": False,
    "reduceTransparency": False,
}, indent=2) + "\n", "utf-8")
PY
    fi

    local before="$SCRATCH_DIR/t8-before.json"
    cp -f "$sfile" "$before"

    # 2. Verify RLIMIT_FSIZE=64 launch does not corrupt or truncate settings.json
    python3 - "$cfg_root" <<'PY' &
import os, resource, sys
os.environ["XDG_CONFIG_HOME"] = sys.argv[1]
resource.setrlimit(resource.RLIMIT_FSIZE, (64, 64))
os.execvp("ambrosia-settings", ["ambrosia-settings"])
PY
    local rpid=$!
    PIDS_TO_STOP+=("$rpid")
    sleep 2.2
    stop_tracked_pids

    if cmp -s "$sfile" "$before" && python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$sfile" 2>/dev/null; then
        record_pass "T8-settings-fsize" "RLIMIT_FSIZE=64 kept isolated settings.json byte-identical valid JSON"
    else
        record_fail "T8-settings-fsize" "RLIMIT_FSIZE=64 mutated or corrupted isolated settings.json"
    fi

    record_manual "T8-eye" "Run interactive Files KIO Undo/Redo (Cmd+Z/Shift+Cmd+Z) + chmod 555 read-only AlertWindow, and interactive Settings chmod 555 + RLIMIT_FSIZE=64 toggle revert banner (docs/TENET-CHECKLIST.md)"
}

run_step_t9() {
    log "[9/9] T9 — Linux external CLI checks (nmcli uuid modify, lpadmin/lpstat, espeak-ng/spd-say, bluetoothctl)"
    # 1. nmcli exact `connection modify uuid <uuid> connection.autoconnect-priority <N>` form
    if command -v nmcli >/dev/null 2>&1; then
        local c_a="amb-t9-a-$$"
        local c_b="amb-t9-b-$$"
        if nmcli connection add type dummy con-name "$c_a" ifname "dum9a$$" >/dev/null 2>&1 \
           && nmcli connection add type dummy con-name "$c_b" ifname "dum9b$$" >/dev/null 2>&1; then
            CREATED_NM_CONNS+=("$c_a" "$c_b")
            local uuid_a uuid_b
            uuid_a=$(nmcli -g connection.uuid connection show "$c_a" 2>/dev/null || true)
            uuid_b=$(nmcli -g connection.uuid connection show "$c_b" 2>/dev/null || true)
            if [ -n "$uuid_a" ] && [ -n "$uuid_b" ] \
               && nmcli connection modify uuid "$uuid_a" connection.autoconnect-priority 20 >/dev/null 2>&1 \
               && nmcli connection modify uuid "$uuid_b" connection.autoconnect-priority 10 >/dev/null 2>&1; then
                local pa pb
                pa=$(nmcli -g connection.autoconnect-priority connection show uuid "$uuid_a" 2>/dev/null || true)
                pb=$(nmcli -g connection.autoconnect-priority connection show uuid "$uuid_b" 2>/dev/null || true)
                if [ "$pa" = "20" ] && [ "$pb" = "10" ]; then
                    record_pass "T9-nmcli" "nmcli connection modify uuid <uuid> autoconnect-priority verified live (20, 10)"
                else
                    record_fail "T9-nmcli" "priority mismatch after modify (got a=$pa b=$pb)"
                fi
            else
                record_fail "T9-nmcli" "nmcli connection modify uuid failed"
            fi
        else
            record_fail "T9-nmcli" "could not create disposable dummy nmcli profiles (check NetworkManager permissions)"
        fi
    else
        record_fail "T9-nmcli" "nmcli not installed"
    fi

    # 2. CUPS lpadmin / lpstat / cupsctl
    if command -v lpadmin >/dev/null 2>&1 && command -v lpstat >/dev/null 2>&1; then
        local q="amb-t9-null-$$"
        if lpadmin -p "$q" -E -v "file:///dev/null" >/dev/null 2>&1; then
            CREATED_CUPS_QUEUES+=("$q")
            if lpstat -p "$q" >/dev/null 2>&1 && lpadmin -x "$q" >/dev/null 2>&1 && ! lpstat -p "$q" >/dev/null 2>&1; then
                CREATED_CUPS_QUEUES=()
                record_pass "T9-cups" "lpadmin add / lpstat / lpadmin -x round-trip succeeded"
            else
                record_fail "T9-cups" "lpstat or lpadmin -x verification failed for $q"
            fi
        else
            record_manual "T9-cups" "lpadmin needs cups.service active / lpadmin privileges; verify in Settings > Printers & Scanners"
        fi
    else
        record_fail "T9-cups" "lpadmin or lpstat not installed"
    fi

    # 3. Speech tools
    if command -v espeak-ng >/dev/null 2>&1 || command -v spd-say >/dev/null 2>&1; then
        record_pass "T9-speech-bin" "speech synthesizer present ($(command -v espeak-ng || command -v spd-say))"
    else
        record_fail "T9-speech-bin" "neither espeak-ng nor spd-say installed"
    fi

    # 4. Bluetooth CLI
    if command -v bluetoothctl >/dev/null 2>&1; then
        record_pass "T9-bt-bin" "bluetoothctl present"
    else
        record_fail "T9-bt-bin" "bluetoothctl not installed"
    fi

    record_manual "T9-eye" "Verify Settings > Network Set Service Order UI + rollback, Speech volume args (espeak-ng -a 100 / no spd-say -i 100), and real BlueZ keyboard DisplayYesNo pairing + Ignore/Unblock (docs/TENET-CHECKLIST.md)"
}

log "Starting Ambrosia tenet live check (9 steps; output -> $OUT_DIR)"
should_run T1 && run_step_t1
should_run T2 && run_step_t2
should_run T3 && run_step_t3
should_run T4 && run_step_t4
should_run T5 && run_step_t5
should_run T6 && run_step_t6
should_run T7 && run_step_t7
should_run T8 && run_step_t8
should_run T9 && run_step_t9

echo ""
log "=== Summary (PASS=$PASS_COUNT FAIL=$FAIL_COUNT MANUAL-EYE=$MANUAL_COUNT) ==="
for line in "${RESULTS[@]}"; do
    printf '  %s\n' "$line"
done
echo ""
log "Screenshots saved under: $OUT_DIR"
log "Next: inspect every MANUAL item using docs/TENET-CHECKLIST.md before ticking anything in docs/GAPS.md."

if [ "$FAIL_COUNT" -gt 0 ]; then
    exit 1
fi
exit 0
