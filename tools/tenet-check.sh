#!/usr/bin/env bash
# Unified live verification runner for Ambrosia on tenet (T1–T9 and A3/A8/A9/A10).
# Run inside the logged-in Wayland graphical session on tenet:
#   ./tools/tenet-check.sh                     # run all 9 steps (T1–T9)
#   ./tools/tenet-check.sh --skip-deploy       # skip git pull / make package / pacman -U in T1
#   ./tools/tenet-check.sh --only T5,T6,T9     # run selected steps only
#   ./tools/tenet-check.sh --list              # list steps without running anything
#
# Non-destructive & self-restoring: backs up ~/.config/ambrosia/settings.json (and whether it
# existed) plus kwinrc [Effect-zoom] into a persistent directory under
# ${XDG_STATE_HOME:-~/.local/state}/ambrosia/tenet-check-backup/ (so backups survive a power
# cut or reboot and are auto-restored on the next run; backups are deleted ONLY after a
# verified restore). Uses isolated scratch directories and deletes disposable nmcli/CUPS test
# objects on exit. Never touches real disks, personal accounts, or running app windows (if a
# single-instance Ambrosia app is already open, that step fails cleanly and asks you to close
# it rather than killing your window).
#
# Caveat (T6): T6 replaces the current Wayland clipboard with test text and temporarily sets
# searchClipboard=true. If searchClipboard was previously false, restoring settings.json sets
# it back to false (which clears T6's test clips from shell ClipboardHistory). If you already
# had searchClipboard=true, restoring settings.json leaves it true so your existing clipboard
# history is kept, with T6's test clips added to it.
# Visual / eye checks are paired with docs/TENET-CHECKLIST.md (nothing is auto-marked passed).

set -euo pipefail

ORIG_ARGS=("$@")
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
SCRIPT_PATH="$SCRIPT_DIR/$(basename "${BASH_SOURCE[0]}")"
REPO_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)
OUT_DIR="$REPO_ROOT/out/tenet-live"
SKIP_DEPLOY=0
ONLY_STEPS=""
LIST_ONLY=0
START_EPOCH=$(date +%s)
SLEEP_SCALE="${AMBROSIA_TENET_SLEEP_SCALE:-1}"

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
  T1  Deploy & verify packages (out/pkg/*.pkg.tar.zst, wl-clipboard, noto-fonts-emoji) + restart & check ambrosia-shell.service
  T2  A3 — Files (Finder) window chrome screenshots (Light & Dark) + runtime error check
  T3  A8 — System Settings window screenshots beside Files (Light & Dark) + runtime error check
  T4  A9 — KDecoration3 (Konsole), KWin scripts/effects check & desktop capture
  T5  A10 — 13 native apps 3s launch sweep + live glass tinting across 2 wallpapers + Emoji Picker
  T6  Clipboard History positive controls + multi-MIME x-kde-passwordManagerHint fail-closed check
  T7  Accessibility Zoom (PointerAxisGestureModifiers, UsePatternUpscaler, PixelGridEnabled cleanup)
  T8  KF6 Files & Settings isolated positive write, read-only (chmod 555) & RLIMIT_FSIZE=64 refusal checks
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

# Pull BEFORE running any steps and re-exec self so bash never reads mid-flight
# from a script file modified by git pull.
if should_run T1 && [ "$SKIP_DEPLOY" -eq 0 ] && [ "${AMBROSIA_TENET_REEXEC:-0}" != "1" ]; then
    printf '[0s] Pre-step: git pull --ff-only then re-exec %s\n' "$SCRIPT_PATH"
    git -C "$REPO_ROOT" pull --ff-only
    exec env AMBROSIA_TENET_REEXEC=1 bash "$SCRIPT_PATH" "${ORIG_ARGS[@]}"
fi

# Ensure graphical session env vars have sensible defaults when invoked over SSH on tenet.
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=${XDG_RUNTIME_DIR}/bus}"
export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-1}"
export QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-wayland}"
export LC_ALL="${LC_ALL:-C.UTF-8}"

SETTINGS_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/ambrosia/settings.json"
BACKUP_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/ambrosia/tenet-check-backup"
SETTINGS_BACKUP="$BACKUP_DIR/settings.json.bak"
SETTINGS_JOURNAL="$BACKUP_DIR/settings-keys.json"
KWIN_ZOOM_BACKUP="$BACKUP_DIR/kwin-zoom.bak"
KWIN_ZOOM_LAST="$BACKUP_DIR/kwin-zoom.last"
SCRATCH_DIR=$(mktemp -d /tmp/ambrosia-tenet-check.XXXXXX)
CREATED_NM_CONNS=()
CREATED_CUPS_QUEUES=()
PIDS_TO_STOP=()
PASS_COUNT=0
FAIL_COUNT=0
MANUAL_COUNT=0
RESULTS=()

pause() {
    local secs="$1"
    if [ "$SLEEP_SCALE" = "0" ]; then
        return 0
    fi
    sleep "$secs"
}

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

stop_tracked_pids() {
    local pid
    for pid in "${PIDS_TO_STOP[@]:-}"; do
        if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
            kill "$pid" 2>/dev/null || true
            pause 0.2
            kill -9 "$pid" 2>/dev/null || true
            wait "$pid" 2>/dev/null || true
        fi
    done
    PIDS_TO_STOP=()
}

restore_backups() {
    local restore_ok=1
    if [ -f "$SETTINGS_JOURNAL" ]; then
        if ! python3 - "$SETTINGS_FILE" "$SETTINGS_JOURNAL" "$SETTINGS_BACKUP" <<'PY'
import json, pathlib, sys

settings_path = pathlib.Path(sys.argv[1])
journal_path = pathlib.Path(sys.argv[2])
backup_path = pathlib.Path(sys.argv[3])

try:
    journal = json.loads(journal_path.read_text("utf-8"))
    if not isinstance(journal, dict) or not isinstance(journal.get("keys"), dict):
        raise ValueError("invalid journal schema")
except Exception as err:
    sys.stderr.write(f"tenet-check: ERROR: unreadable settings journal {journal_path}: {err} — keeping backup\n")
    sys.exit(1)

existed = bool(journal.get("existed", False))
tracked = journal["keys"]

if not settings_path.exists():
    if not existed or not tracked:
        journal_path.unlink(missing_ok=True)
        backup_path.unlink(missing_ok=True)
        sys.exit(0)
    sys.stderr.write(
        f"tenet-check: REFUSED to recreate deleted {settings_path} — keeping backup at {backup_path}.\n"
        f"  Backup file: {backup_path}\n"
        f"  To keep it deleted: rm -f {journal_path} {backup_path}\n"
        f"  To restore backup:  cp -f {backup_path} {settings_path} && rm -f {journal_path} {backup_path}\n"
    )
    sys.exit(1)

try:
    data = json.loads(settings_path.read_text("utf-8"))
    if not isinstance(data, dict):
        raise ValueError("settings.json root is not a JSON object")
except Exception as err:
    sys.stderr.write(f"tenet-check: ERROR: could not parse {settings_path} ({err}) — keeping backup at {backup_path}\n")
    sys.exit(1)

changed = False
conflicts = {}
expected_after = {}

for k, entry in tracked.items():
    if not isinstance(entry, dict):
        continue
    had_old = bool(entry.get("hadOld", False))
    old_val = entry.get("old")
    last_val = entry.get("last")
    has_pending_prev = "pendingPrev" in entry
    pending_prev = entry.get("pendingPrev")
    cur_present = k in data
    cur_val = data.get(k)

    # Already back to pre-run state?
    if (not had_old and not cur_present) or (had_old and cur_present and cur_val == old_val):
        continue
    # Still holds a value tenet-check itself wrote (committed `last`, or `pendingPrev`
    # if killed between updating the journal and replacing settings.json) -> safe to restore!
    if cur_present and (cur_val == last_val or (has_pending_prev and cur_val == pending_prev)):
        if had_old:
            data[k] = old_val
            expected_after[k] = (True, old_val)
        else:
            data.pop(k, None)
            expected_after[k] = (False, None)
        changed = True
    else:
        # Externally changed by the user or another app: leave this key untouched!
        conflicts[k] = entry

# Remove created file ONLY if it did not exist before, had no conflicts, and has no user/shell keys left.
if not existed and not conflicts and len(data) == 0:
    try:
        settings_path.unlink(missing_ok=True)
        if settings_path.exists():
            raise OSError("file still exists after unlink")
    except OSError as err:
        sys.stderr.write(f"tenet-check: ERROR: could not remove created {settings_path}: {err} — keeping backup\n")
        sys.exit(1)
    journal_path.unlink(missing_ok=True)
    backup_path.unlink(missing_ok=True)
    sys.exit(0)

if changed:
    tmp = settings_path.with_suffix(".json.tenet-restore-tmp")
    try:
        rendered = json.dumps(data, indent=2) + "\n"
        tmp.write_text(rendered, "utf-8")
        tmp.replace(settings_path)
        verify = json.loads(settings_path.read_text("utf-8"))
        for k, (should_exist, want_val) in expected_after.items():
            if should_exist:
                if k not in verify or verify[k] != want_val:
                    raise OSError(f"verification mismatch for key {k}")
            else:
                if k in verify:
                    raise OSError(f"verification failed: key {k} still present")
    except Exception as err:
        tmp.unlink(missing_ok=True)
        sys.stderr.write(f"tenet-check: ERROR: could not restore {settings_path} ({err}) — keeping backup at {backup_path}\n")
        sys.exit(1)

if conflicts:
    # Keep ONLY unresolved conflicted keys in the journal so restored keys stay done.
    try:
        jtmp = journal_path.with_suffix(".json.tmp")
        jtmp.write_text(json.dumps({"existed": existed, "keys": conflicts}, indent=2) + "\n", "utf-8")
        jtmp.replace(journal_path)
    except OSError:
        pass
    names = ", ".join(sorted(conflicts.keys()))
    sys.stderr.write(
        f"tenet-check: REFUSED to overwrite externally changed key(s) in {settings_path}: {names}\n"
        f"  Current file: {settings_path}\n"
        f"  Backup file:  {backup_path if backup_path.exists() else journal_path}\n"
    )
    for k in sorted(conflicts.keys()):
        e = conflicts[k]
        old_desc = repr(e.get("old")) if e.get("hadOld") else "<unset>"
        sys.stderr.write(f"  Key {k!r}: current={data.get(k)!r}, script-last={e.get('last')!r}, pre-run={old_desc}\n")
    sys.stderr.write(
        f"  To keep your current values: rm -f {journal_path} {backup_path}\n"
        f"  To restore pre-run values:   inspect {backup_path if backup_path.exists() else journal_path} and update {settings_path}, then rm -f {journal_path} {backup_path}\n"
    )
    sys.exit(1)

journal_path.unlink(missing_ok=True)
backup_path.unlink(missing_ok=True)
sys.exit(0)
PY
        then
            restore_ok=0
        fi
    fi

    if [ -f "$KWIN_ZOOM_BACKUP" ]; then
        local kwin_ok=1
        local kwin_conflict=0
        if command -v kwriteconfig6 >/dev/null 2>&1 && command -v kreadconfig6 >/dev/null 2>&1; then
            local k v got expected_last
            # First pass: verify every key still matches either its original backup OR what this script wrote.
            while IFS='=' read -r k v; do
                [ -n "$k" ] || continue
                got=$(kreadconfig6 --file kwinrc --group Effect-zoom --key "$k" 2>/dev/null || true)
                if [ "$v" = "__UNSET__" ] && [ -z "$got" ]; then
                    continue
                elif [ "$v" != "__UNSET__" ] && [ "$got" = "$v" ]; then
                    continue
                fi
                expected_last=""
                if [ -f "$KWIN_ZOOM_LAST" ]; then
                    expected_last=$(grep -m1 "^${k}=" "$KWIN_ZOOM_LAST" 2>/dev/null | cut -d= -f2- || true)
                fi
                if [ -z "$expected_last" ] || [ "$got" != "$expected_last" ]; then
                    printf 'tenet-check: REFUSED to overwrite kwinrc [Effect-zoom] %s (current=%q, script-last=%q, backup=%q).\n' "$k" "$got" "$expected_last" "$v" >&2
                    printf '  Live config: kwinrc [Effect-zoom] %s\n  Backup file: %s\n' "$k" "$KWIN_ZOOM_BACKUP" >&2
                    printf '  To keep current kwinrc: rm -f %q %q\n' "$KWIN_ZOOM_BACKUP" "$KWIN_ZOOM_LAST" >&2
                    printf '  To restore backup value manually: inspect %q and apply with kwriteconfig6, then remove %q %q\n' "$KWIN_ZOOM_BACKUP" "$KWIN_ZOOM_BACKUP" "$KWIN_ZOOM_LAST" >&2
                    kwin_conflict=1
                    kwin_ok=0
                fi
            done < "$KWIN_ZOOM_BACKUP"

            if [ "$kwin_conflict" -eq 0 ]; then
                while IFS='=' read -r k v; do
                    [ -n "$k" ] || continue
                    if [ "$v" = "__UNSET__" ]; then
                        if ! kwriteconfig6 --file kwinrc --group Effect-zoom --key "$k" --delete 2>/dev/null; then
                            kwin_ok=0
                        else
                            got=$(kreadconfig6 --file kwinrc --group Effect-zoom --key "$k" 2>/dev/null || true)
                            [ -z "$got" ] || kwin_ok=0
                        fi
                    else
                        if ! kwriteconfig6 --file kwinrc --group Effect-zoom --key "$k" "$v" 2>/dev/null; then
                            kwin_ok=0
                        else
                            got=$(kreadconfig6 --file kwinrc --group Effect-zoom --key "$k" 2>/dev/null || true)
                            [ "$got" = "$v" ] || kwin_ok=0
                        fi
                    fi
                done < "$KWIN_ZOOM_BACKUP"
                qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
            fi
        else
            kwin_ok=0
        fi
        if [ "$kwin_ok" -eq 1 ]; then
            rm -f -- "$KWIN_ZOOM_BACKUP" "$KWIN_ZOOM_LAST"
        else
            if [ "$kwin_conflict" -eq 0 ]; then
                printf 'tenet-check: ERROR: could not verify restored kwinrc [Effect-zoom] — keeping backup at %s\n' "$KWIN_ZOOM_BACKUP" >&2
            fi
            restore_ok=0
        fi
    fi

    if [ -d "$BACKUP_DIR" ]; then
        rmdir "$BACKUP_DIR" 2>/dev/null || true
    fi
    [ "$restore_ok" -eq 1 ]
}

# shellcheck disable=SC2329 # invoked via trap cleanup EXIT
cleanup() {
    stop_tracked_pids
    restore_backups || true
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

# If a previous run was interrupted by a crash, SIGKILL, or reboot, restore its
# persistent backup BEFORE any step mutates settings.json or kwinrc.
if [ -f "$SETTINGS_JOURNAL" ] || [ -f "$KWIN_ZOOM_BACKUP" ]; then
    log "Found leftover backup in $BACKUP_DIR from an interrupted run — restoring first..."
    if ! restore_backups; then
        log "Aborting so leftover backup in $BACKUP_DIR is not overwritten."
        exit 1
    fi
    log "Restored leftover backup cleanly."
fi

patch_settings() {
    mkdir -p "$BACKUP_DIR" || return 1
    python3 - "$SETTINGS_FILE" "$SETTINGS_JOURNAL" "$SETTINGS_BACKUP" "$@" <<'PY' || return 1
import json, os, pathlib, shutil, sys

path = pathlib.Path(sys.argv[1])
journal_path = pathlib.Path(sys.argv[2])
backup_path = pathlib.Path(sys.argv[3])
pairs = sys.argv[4:]

if path.exists():
    data = json.loads(path.read_text("utf-8"))
    if not isinstance(data, dict):
        raise ValueError("settings.json root is not a JSON object")
else:
    data = {}

if journal_path.exists():
    journal = json.loads(journal_path.read_text("utf-8"))
    if not isinstance(journal, dict) or not isinstance(journal.get("keys"), dict):
        raise ValueError("settings journal is corrupt")
else:
    existed = path.exists()
    if existed:
        btmp = backup_path.with_suffix(".bak.tmp")
        shutil.copyfile(path, btmp)
        btmp.replace(backup_path)
    journal = {"existed": existed, "keys": {}}

keys = journal["keys"]
updates = []
for pair in pairs:
    k, raw_v = pair.split("=", 1)
    val = True if raw_v == "true" else (False if raw_v == "false" else raw_v)
    if k in keys:
        expected_vals = [keys[k].get("last")]
        if "pendingPrev" in keys[k]:
            expected_vals.append(keys[k]["pendingPrev"])
        if k not in data or data[k] not in expected_vals:
            sys.stderr.write(
                f"tenet-check: REFUSED to patch key {k!r} in {path}: "
                f"changed externally (current={data.get(k)!r}, script-last={keys[k].get('last')!r}).\n"
            )
            sys.exit(1)
    updates.append((k, val))

for k, val in updates:
    if k not in keys:
        if k in data:
            keys[k] = {"hadOld": True, "old": data[k], "last": val}
        else:
            keys[k] = {"hadOld": False, "last": val}
    else:
        keys[k]["pendingPrev"] = data[k]
        keys[k]["last"] = val
    data[k] = val

path.parent.mkdir(parents=True, exist_ok=True)
jtmp = journal_path.with_suffix(".json.tmp")
jtmp.write_text(json.dumps(journal, indent=2) + "\n", "utf-8")
jtmp.replace(journal_path)

stop_mode = os.environ.get("AMBROSIA_TENET_TEST_STOP_BEFORE_WRITE", "")
if stop_mode == "1" or (stop_mode == "pending" and any("pendingPrev" in keys[k] for k, _ in updates)):
    sys.exit(99)

tmp = path.with_suffix(".json.tenet-tmp")
tmp.write_text(json.dumps(data, indent=2) + "\n", "utf-8")
tmp.replace(path)

dropped_pending = False
for k, _ in updates:
    if "pendingPrev" in keys[k]:
        del keys[k]["pendingPrev"]
        dropped_pending = True
if dropped_pending:
    jtmp2 = journal_path.with_suffix(".json.tmp")
    jtmp2.write_text(json.dumps(journal, indent=2) + "\n", "utf-8")
    jtmp2.replace(journal_path)
PY
    pause 1.4
    return 0
}

dbus_service_for_app() {
    case "$1" in
        ambrosia-files)            printf '%s\n' "org.ambrosia.files" ;;
        ambrosia-settings)         printf '%s\n' "org.ambrosia.settings" ;;
        ambrosia-notes)            printf '%s\n' "org.ambrosia.notes" ;;
        ambrosia-textedit)         printf '%s\n' "org.ambrosia.textedit" ;;
        ambrosia-preview)          printf '%s\n' "org.ambrosia.preview" ;;
        ambrosia-calculator)       printf '%s\n' "org.ambrosia.calculator" ;;
        ambrosia-calendar)         printf '%s\n' "org.ambrosia.calendar" ;;
        ambrosia-reminders)        printf '%s\n' "org.ambrosia.reminders" ;;
        ambrosia-mail)             printf '%s\n' "org.ambrosia.mail" ;;
        ambrosia-messages)         printf '%s\n' "org.ambrosia.messages" ;;
        ambrosia-music)            printf '%s\n' "org.ambrosia.music" ;;
        ambrosia-photos)           printf '%s\n' "org.ambrosia.photos" ;;
        ambrosia-activity-monitor) printf '%s\n' "org.ambrosia.activitymonitor" ;;
        ambrosia-disk-utility)     printf '%s\n' "org.ambrosia.diskutility" ;;
        ambrosia-fontbook)         printf '%s\n' "org.ambrosia.fontbook" ;;
        *)                         return 1 ;;
    esac
}

# Returns 0 if a single-instance Ambrosia app is already running in this user session.
# Checked via D-Bus NameHasOwner (exact mechanism main.cpp uses) plus pgrep fallback so
# we never misreport an existing window's hand-off exit as a crash and never kill it.
app_already_running() {
    local app="$1"
    local svc=""
    svc=$(dbus_service_for_app "$app" 2>/dev/null || true)
    if [ -n "$svc" ] && command -v qdbus6 >/dev/null 2>&1; then
        local owned=""
        owned=$(qdbus6 org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus.NameHasOwner "$svc" 2>/dev/null || true)
        if [ "$owned" = "true" ]; then
            return 0
        fi
    fi
    if command -v pgrep >/dev/null 2>&1; then
        local pids=""
        pids=$(pgrep -u "$(id -u)" -x "$app" 2>/dev/null || true)
        if [ -z "$pids" ] && [ "${#app}" -gt 15 ]; then
            pids=$(pgrep -u "$(id -u)" -f "(^|/)${app}([[:space:]]|\$)" 2>/dev/null || true)
        fi
        if [ -n "$pids" ]; then
            local p args
            for p in $pids; do
                args=$(ps -o args= -p "$p" 2>/dev/null || true)
                # Ignore headless login watch/background daemons (e.g. ambrosia-calendar --watch,
                # ambrosia-reminders --watch, ambrosia-files --background); if ps can't inspect
                # a synthetic/mock PID, conservatively treat it as running.
                if [ -z "$args" ]; then
                    return 0
                fi
                case " $args " in
                    *" --watch "*|*" --background "*) continue ;;
                    *) return 0 ;;
                esac
            done
        fi
    fi
    return 1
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
    log "  error: spectacle could not save $dest"
    return 1
}

check_qml_log_clean() {
    local logfile="$1"
    ! grep -Eq 'ReferenceError|TypeError|Cannot assign|is not installed|module ".*" is not installed' "$logfile"
}

run_step_t1() {
    log "[1/9] T1 — Deploy & verify packages + restart & verify ambrosia-shell.service"
    local journal_since="2 min ago"
    if [ "$SKIP_DEPLOY" -eq 0 ]; then
        log "  building packages via make package (output -> out/pkg/)..."
        if ! (cd "$REPO_ROOT" && make package); then
            record_fail "T1-build" "make package failed"
            return
        fi
        shopt -s nullglob
        local pkgs=( "$REPO_ROOT"/out/pkg/*.pkg.tar.zst )
        shopt -u nullglob
        if [ "${#pkgs[@]}" -eq 0 ]; then
            record_fail "T1-pkgs-glob" "no package archives found under $REPO_ROOT/out/pkg/*.pkg.tar.zst"
            return
        fi
        log "  installing ${#pkgs[@]} built package(s) from out/pkg/ via pacman -U..."
        if ! sudo pacman -U --noconfirm "${pkgs[@]}"; then
            record_fail "T1-install" "sudo pacman -U failed"
            return
        fi
        journal_since=$(date '+%F %T')
        log "  restarting ambrosia-shell.service to load newly installed shell..."
        if ! systemctl --user restart ambrosia-shell.service; then
            record_fail "T1-restart" "systemctl --user restart ambrosia-shell.service failed"
            return
        fi
        pause 2.0
    else
        log "  --skip-deploy set; skipping make package / pacman -U / service restart"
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
    journalctl --user -u ambrosia-shell.service --since "$journal_since" --no-pager >"$jlog" 2>&1 || true
    if check_qml_log_clean "$jlog"; then
        record_pass "T1-journal" "0 QML runtime errors in ambrosia-shell.service journal (since $journal_since)"
    else
        record_fail "T1-journal" "QML runtime errors found in ambrosia-shell.service journal (see $OUT_DIR/t1-journal.log)"
        mkdir -p "$OUT_DIR"
        cp -f "$jlog" "$OUT_DIR/t1-journal.log"
    fi
}

run_step_t2() {
    log "[2/9] T2 (A3) — Files window chrome live capture (Light & Dark)"
    if app_already_running ambrosia-files; then
        record_fail "T2-files-open" "ambrosia-files is already open — close it first and re-run (script will not kill your window)"
        return
    fi
    local mode dark_val
    for mode in light dark; do
        dark_val=$([ "$mode" = "dark" ] && echo true || echo false)
        if ! patch_settings "appearance=$mode" "dark=$dark_val"; then
            record_fail "T2-files-$mode" "could not update $SETTINGS_FILE (corrupt or unwritable)"
            continue
        fi
        local flog="$SCRATCH_DIR/t2-files-$mode.log"
        if ! command -v ambrosia-files >/dev/null 2>&1; then
            record_fail "T2-files-$mode" "ambrosia-files not found on PATH"
            continue
        fi
        ambrosia-files >"$flog" 2>&1 &
        local pid=$!
        PIDS_TO_STOP+=("$pid")
        pause 2.5
        if ! kill -0 "$pid" 2>/dev/null || ! check_qml_log_clean "$flog"; then
            record_fail "T2-files-$mode" "ambrosia-files crashed or logged QML errors in $mode mode"
            mkdir -p "$OUT_DIR" && cp -f "$flog" "$OUT_DIR/t2-files-$mode.log"
        elif ! capture_screen "t2-a3-files-$mode"; then
            record_fail "T2-files-$mode" "screenshot capture failed for t2-a3-files-$mode"
        else
            record_pass "T2-files-$mode" "ambrosia-files clean and screenshot saved in $mode mode"
        fi
        stop_tracked_pids
    done
    record_manual "T2-A3-eye" "Inspect out/tenet-live/t2-a3-files-{light,dark}.png (r=14 right corners, capsule glass rims) and hover green light for TilePopover + Left snap (docs/TENET-CHECKLIST.md)"
}

run_step_t3() {
    log "[3/9] T3 (A8) — System Settings live capture beside Files (Light & Dark)"
    local already_open=()
    local a
    for a in ambrosia-files ambrosia-settings; do
        if app_already_running "$a"; then
            already_open+=("$a")
        fi
    done
    if [ "${#already_open[@]}" -gt 0 ]; then
        record_fail "T3-settings-open" "${already_open[*]} already open — close it first and re-run (script will not kill your window)"
        return
    fi
    local mode dark_val
    for mode in light dark; do
        dark_val=$([ "$mode" = "dark" ] && echo true || echo false)
        if ! patch_settings "appearance=$mode" "dark=$dark_val"; then
            record_fail "T3-settings-$mode" "could not update $SETTINGS_FILE (corrupt or unwritable)"
            continue
        fi
        local slog="$SCRATCH_DIR/t3-settings-$mode.log"
        if ! command -v ambrosia-settings >/dev/null 2>&1 || ! command -v ambrosia-files >/dev/null 2>&1; then
            record_fail "T3-settings-$mode" "ambrosia-settings or ambrosia-files not found on PATH"
            continue
        fi
        ambrosia-files >/dev/null 2>&1 &
        local fpid=$!
        ambrosia-settings >"$slog" 2>&1 &
        local spid=$!
        PIDS_TO_STOP+=("$fpid" "$spid")
        pause 2.8
        if ! kill -0 "$spid" 2>/dev/null || ! check_qml_log_clean "$slog"; then
            record_fail "T3-settings-$mode" "ambrosia-settings crashed or logged QML errors in $mode mode"
            mkdir -p "$OUT_DIR" && cp -f "$slog" "$OUT_DIR/t3-settings-$mode.log"
        elif ! capture_screen "t3-a8-settings-$mode"; then
            record_fail "T3-settings-$mode" "screenshot capture failed for t3-a8-settings-$mode"
        else
            record_pass "T3-settings-$mode" "ambrosia-settings clean beside Files and screenshot saved in $mode mode"
        fi
        stop_tracked_pids
    done
    record_manual "T3-A8-eye" "Inspect out/tenet-live/t3-a8-settings-{light,dark}.png; verify inactive dimming on unfocus, Clear<->Tinted card, and live Sidebar size / Folder color broadcast to open Files (docs/TENET-CHECKLIST.md)"
}

run_step_t4() {
    log "[4/9] T4 (A9) — KDecoration3 (Konsole), KWin switcher & Mission Control"
    if ! patch_settings "appearance=light" "dark=false"; then
        record_fail "T4-konsole" "could not update $SETTINGS_FILE (corrupt or unwritable)"
        return
    fi
    if ! command -v konsole >/dev/null 2>&1; then
        record_fail "T4-konsole" "konsole binary not found on PATH"
        return
    fi
    konsole >/dev/null 2>&1 &
    local kpid=$!
    PIDS_TO_STOP+=("$kpid")
    pause 2.0
    if ! kill -0 "$kpid" 2>/dev/null; then
        record_fail "T4-konsole" "konsole exited unexpectedly before screenshot"
    elif ! capture_screen "t4-a9-konsole-light"; then
        record_fail "T4-konsole" "screenshot capture failed for t4-a9-konsole-light"
    else
        record_pass "T4-konsole" "Konsole running and screenshot captured with KDecoration3"
    fi
    stop_tracked_pids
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
    local open_apps=()
    if ! patch_settings "appearance=light" "dark=false"; then
        record_fail "T5-apps" "could not update $SETTINGS_FILE (corrupt or unwritable)"
        return
    fi
    for app in "${apps[@]}"; do
        idx=$((idx + 1))
        log "  [$idx/$total] launching $app for 3s..."
        if ! command -v "$app" >/dev/null 2>&1; then
            failed_apps+=("$app(missing)")
            continue
        fi
        if app_already_running "$app"; then
            log "    $app is already open — close it first and re-run (script will not kill your window)"
            open_apps+=("$app")
            continue
        fi
        local alog="$SCRATCH_DIR/t5-$app.log"
        "$app" >"$alog" 2>&1 &
        local apid=$!
        PIDS_TO_STOP+=("$apid")
        pause 3
        if ! kill -0 "$apid" 2>/dev/null; then
            failed_apps+=("$app(exited)")
            mkdir -p "$OUT_DIR" && cp -f "$alog" "$OUT_DIR/t5-$app.log"
        elif ! check_qml_log_clean "$alog"; then
            failed_apps+=("$app(qml-err)")
            mkdir -p "$OUT_DIR" && cp -f "$alog" "$OUT_DIR/t5-$app.log"
        fi
        stop_tracked_pids
    done
    if [ "${#open_apps[@]}" -gt 0 ]; then
        record_fail "T5-apps-open" "already open — close these first and re-run (script will not kill your windows): ${open_apps[*]}"
    fi
    if [ "${#failed_apps[@]}" -eq 0 ] && [ "${#open_apps[@]}" -eq 0 ]; then
        record_pass "T5-apps" "all $total native apps stayed alive 3s with 0 QML runtime errors"
    elif [ "${#failed_apps[@]}" -gt 0 ]; then
        record_fail "T5-apps" "native app failures: ${failed_apps[*]}"
    fi

    # Capture live glass across 2 wallpapers (warm nectar vs cool #2a5b8c) in Light & Dark
    local wp label mode dark_val
    local shot_failures=0
    for wp_pair in "nectar:nectar" "#2a5b8c:cool"; do
        wp="${wp_pair%%:*}"
        label="${wp_pair##*:}"
        for mode in light dark; do
            dark_val=$([ "$mode" = "dark" ] && echo true || echo false)
            if ! patch_settings "appearance=$mode" "dark=$dark_val" "wallpaper=$wp"; then
                shot_failures=$((shot_failures + 1))
                continue
            fi
            if command -v ambrosia >/dev/null 2>&1; then
                ambrosia search >/dev/null 2>&1 || true
                pause 0.7
                capture_screen "t5-a10-glass-${label}-search-${mode}" || shot_failures=$((shot_failures + 1))
                ambrosia search >/dev/null 2>&1 || true
                pause 0.3
                ambrosia control-center >/dev/null 2>&1 || true
                pause 0.7
                capture_screen "t5-a10-glass-${label}-cc-${mode}" || shot_failures=$((shot_failures + 1))
                ambrosia control-center >/dev/null 2>&1 || true
                pause 0.3
            fi
        done
    done
    if command -v ambrosia >/dev/null 2>&1; then
        if patch_settings "appearance=light" "dark=false" "wallpaper=nectar"; then
            ambrosia emoji >/dev/null 2>&1 || true
            pause 0.8
            capture_screen "t5-a10-emoji-light" || shot_failures=$((shot_failures + 1))
            ambrosia emoji >/dev/null 2>&1 || true
        else
            shot_failures=$((shot_failures + 1))
        fi
    fi
    if [ "$shot_failures" -gt 0 ]; then
        record_fail "T5-shots" "$shot_failures glass/emoji screenshot(s) failed"
    else
        record_pass "T5-shots" "captured glass tinting (nectar + #2a5b8c, Light + Dark) and Emoji Picker screenshots"
    fi
    record_manual "T5-A10-eye" "Inspect glass RGB on nectar vs #2a5b8c (t5-a10-glass-*) and color Noto emoji glyphs in t5-a10-emoji-light.png (docs/TENET-CHECKLIST.md)"
}

run_step_t6() {
    log "[6/9] T6 — Clipboard History positive controls & multi-MIME x-kde-passwordManagerHint check"
    log "  note: T6 replaces the current Wayland clipboard and temporarily sets searchClipboard=true (restored on exit)."
    if ! command -v wl-copy >/dev/null 2>&1 || ! command -v wl-paste >/dev/null 2>&1; then
        record_fail "T6-wlclip" "wl-copy or wl-paste not installed"
        return
    fi
    if ! patch_settings "searchClipboard=true"; then
        record_fail "T6-settings" "could not update $SETTINGS_FILE (corrupt or unwritable)"
        return
    fi
    if ! printf 'hello-ambrosia' | wl-copy; then
        record_fail "T6-wlclip" "wl-copy failed for first test clip"
        return
    fi
    pause 0.5
    if ! printf 'line-with-nl\n\n' | wl-copy; then
        record_fail "T6-wlclip" "wl-copy failed for second test clip"
        return
    fi
    pause 0.7

    # Real multi-MIME secret selection (text/plain + x-kde-passwordManagerHint on same selection)
    local mime_ok=0
    local qpid=""
    if python3 -c 'import PyQt6.QtGui' 2>/dev/null; then
        python3 - <<'PY' &
import sys
from PyQt6.QtCore import QMimeData, QTimer
from PyQt6.QtGui import QColor, QGuiApplication, QPainter, QRasterWindow
app = QGuiApplication(sys.argv)
class W(QRasterWindow):
    def paintEvent(self, ev):
        QPainter(self).fillRect(0, 0, self.width(), self.height(), QColor(0, 0, 0, 1))
win = W()
win.resize(32, 32)
win.show()
def publish():
    md = QMimeData()
    md.setText("s3cr3t-pass")
    md.setData("x-kde-passwordManagerHint", b"secret")
    app.clipboard().setMimeData(md)
QTimer.singleShot(350, publish)
QTimer.singleShot(3000, app.quit)
app.exec()
PY
        qpid=$!
    elif command -v g++ >/dev/null 2>&1 && pkg-config --exists Qt6Gui 2>/dev/null; then
        local cpp="$SCRATCH_DIR/t6_secret_clip.cpp"
        local bin="$SCRATCH_DIR/t6_secret_clip"
        cat >"$cpp" <<'CPP'
#include <QClipboard>
#include <QColor>
#include <QGuiApplication>
#include <QMimeData>
#include <QPainter>
#include <QRasterWindow>
#include <QTimer>
struct TinyWin : QRasterWindow {
    void paintEvent(QPaintEvent *) override {
        QPainter p(this);
        p.fillRect(0, 0, width(), height(), QColor(0, 0, 0, 1));
    }
};
int main(int argc, char **argv) {
    QGuiApplication app(argc, argv);
    TinyWin win;
    win.resize(32, 32);
    win.show();
    QTimer::singleShot(350, &app, []() {
        auto *md = new QMimeData();
        md->setText(QStringLiteral("s3cr3t-pass"));
        md->setData(QStringLiteral("x-kde-passwordManagerHint"), QByteArrayLiteral("secret"));
        QGuiApplication::clipboard()->setMimeData(md);
    });
    QTimer::singleShot(3000, &app, &QCoreApplication::quit);
    return app.exec();
}
CPP
        # shellcheck disable=SC2046
        if g++ -std=c++17 -O1 "$cpp" $(pkg-config --cflags --libs Qt6Gui) -o "$bin" 2>/dev/null; then
            "$bin" &
            qpid=$!
        fi
    fi

    if [ -n "$qpid" ]; then
        PIDS_TO_STOP+=("$qpid")
        pause 1.1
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
        record_fail "T6-multimime-setup" "PyQt6 not installed and Qt6Gui C++ helper unavailable (install python-pyqt6 or qt6-base + gcc)"
    fi

    if [ "$mime_ok" -eq 1 ]; then
        pause 0.8
        if command -v ambrosia >/dev/null 2>&1; then
            ambrosia search >/dev/null 2>&1 || true
            pause 0.7
            capture_screen "t6-clipboard-history" || record_fail "T6-shot" "screenshot capture failed for t6-clipboard-history"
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
    if ! mkdir -p "$BACKUP_DIR"; then
        record_fail "T7-kconfig" "could not create persistent backup dir $BACKUP_DIR"
        return
    fi
    local ktmp="$KWIN_ZOOM_BACKUP.tmp"
    : > "$ktmp"
    local k cur
    for k in PointerAxisGestureModifiers UsePatternUpscaler PixelGridEnabled EnableTextCaretTracking; do
        cur=$(kreadconfig6 --file kwinrc --group Effect-zoom --key "$k" 2>/dev/null || true)
        if [ -z "$cur" ]; then
            printf '%s=__UNSET__\n' "$k" >> "$ktmp"
        else
            printf '%s=%s\n' "$k" "$cur" >> "$ktmp"
        fi
    done
    if ! mv -f "$ktmp" "$KWIN_ZOOM_BACKUP"; then
        rm -f "$ktmp" 2>/dev/null || true
        record_fail "T7-kconfig" "could not persist kwinrc backup at $KWIN_ZOOM_BACKUP"
        return
    fi

    local kltmp="$KWIN_ZOOM_LAST.tmp"
    printf 'PointerAxisGestureModifiers=Control\n' > "$kltmp"
    if ! mv -f "$kltmp" "$KWIN_ZOOM_LAST"; then
        rm -f "$kltmp" 2>/dev/null || true
        record_fail "T7-kconfig" "could not persist kwinrc last-write record at $KWIN_ZOOM_LAST"
        return
    fi
    if ! kwriteconfig6 --file kwinrc --group Effect-zoom --key PointerAxisGestureModifiers Control; then
        record_fail "T7-kwinrc" "kwriteconfig6 failed writing PointerAxisGestureModifiers=Control"
        return
    fi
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
    log "[8/9] T8 — KF6 Settings isolated positive write, read-only (chmod 555) & RLIMIT_FSIZE=64 refusal checks"
    if ! command -v ambrosia-settings >/dev/null 2>&1; then
        record_fail "T8-settings-bin" "ambrosia-settings not found on PATH"
        return
    fi
    local cfg_root="$SCRATCH_DIR/t8-cfg"
    mkdir -p "$cfg_root/ambrosia"
    local sfile="$cfg_root/ambrosia/settings.json"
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

    local seed_copy="$SCRATCH_DIR/t8-seed.json"
    cp -f "$sfile" "$seed_copy"

    # 1. Positive control: real ambrosia-settings --probe-write MUST succeed and mutate settings.json!
    local pos_out=""
    local pos_rc=0
    pos_out=$(XDG_CONFIG_HOME="$cfg_root" ambrosia-settings --probe-write 2>&1) || pos_rc=$?
    if [ "$pos_rc" -eq 0 ] && grep -q 'WRITE_OK' <<<"$pos_out" && ! cmp -s "$sfile" "$seed_copy"; then
        record_pass "T8-settings-write-ok" "ambrosia-settings --probe-write mutated isolated settings.json (positive control)"
    else
        record_fail "T8-settings-write-ok" "positive control failed (rc=$pos_rc, out=$pos_out); settings.json was not written"
        return
    fi

    local before="$SCRATCH_DIR/t8-before.json"
    cp -f "$sfile" "$before"

    # 2. Read-only directory: real ambrosia-settings --probe-write MUST attempt write, exit 2 with WRITE_REFUSED, and leave settings.json byte-identical!
    chmod 555 "$cfg_root/ambrosia"
    local ro_out=""
    local ro_rc=0
    ro_out=$(XDG_CONFIG_HOME="$cfg_root" ambrosia-settings --probe-write 2>&1) || ro_rc=$?
    chmod 755 "$cfg_root/ambrosia"
    if [ "$ro_rc" -eq 2 ] && grep -q 'WRITE_REFUSED' <<<"$ro_out" && cmp -s "$sfile" "$before"; then
        record_pass "T8-settings-ro" "read-only dir write attempted, refused with WRITE_REFUSED, and settings.json stayed byte-identical"
    else
        record_fail "T8-settings-ro" "read-only dir check failed (rc=$ro_rc, out=$ro_out)"
    fi

    # 3. Full-disk RLIMIT_FSIZE=64 (< settings.json size): MUST attempt write, hit EFBIG, exit 2 with WRITE_REFUSED, and leave settings.json byte-identical valid JSON!
    local fs_out=""
    local fs_rc=0
    fs_out=$(python3 - "$cfg_root" 2>&1 <<'PY'
import os, resource, sys
os.environ["XDG_CONFIG_HOME"] = sys.argv[1]
resource.setrlimit(resource.RLIMIT_FSIZE, (64, 64))
os.execvp("ambrosia-settings", ["ambrosia-settings", "--probe-write"])
PY
    ) || fs_rc=$?
    if [ "$fs_rc" -eq 2 ] && grep -q 'WRITE_REFUSED' <<<"$fs_out" && cmp -s "$sfile" "$before" && python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$sfile" 2>/dev/null; then
        record_pass "T8-settings-fsize" "RLIMIT_FSIZE=64 write attempted, refused with WRITE_REFUSED, and settings.json stayed byte-identical valid JSON"
    else
        record_fail "T8-settings-fsize" "RLIMIT_FSIZE=64 check failed (rc=$fs_rc, out=$fs_out)"
    fi

    record_manual "T8-eye" "Run interactive Files KIO Undo/Redo (Cmd+Z/Shift+Cmd+Z) + chmod 555 read-only AlertWindow, and verify Settings UI toggle revert banner in a live window (docs/TENET-CHECKLIST.md)"
}

run_step_t9() {
    log "[9/9] T9 — Linux external CLI checks (nmcli uuid modify, lpadmin/lpstat, espeak-ng/spd-say, bluetoothctl)"
    # 1. nmcli exact `connection modify uuid <uuid> connection.autoconnect-priority <N>` form.
    # Track EACH disposable profile immediately after its own `nmcli connection add` so cleanup
    # always removes profile A even if adding profile B fails.
    if command -v nmcli >/dev/null 2>&1; then
        local c_a="amb-t9-a-$$"
        local c_b="amb-t9-b-$$"
        local nm_added_both=0
        if nmcli connection add type dummy con-name "$c_a" ifname "dum9a$$" >/dev/null 2>&1; then
            CREATED_NM_CONNS+=("$c_a")
            if nmcli connection add type dummy con-name "$c_b" ifname "dum9b$$" >/dev/null 2>&1; then
                CREATED_NM_CONNS+=("$c_b")
                nm_added_both=1
            fi
        fi
        if [ "$nm_added_both" -eq 1 ]; then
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
if should_run T1; then run_step_t1; fi
if should_run T2; then run_step_t2; fi
if should_run T3; then run_step_t3; fi
if should_run T4; then run_step_t4; fi
if should_run T5; then run_step_t5; fi
if should_run T6; then run_step_t6; fi
if should_run T7; then run_step_t7; fi
if should_run T8; then run_step_t8; fi
if should_run T9; then run_step_t9; fi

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
