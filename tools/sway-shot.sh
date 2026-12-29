#!/usr/bin/env bash
# tools/sway-shot.sh — Run Ambrosia's shell (and optionally an app or drive script)
# inside a headless software Wayland session (sway + pixman + grim) using the
# staged packaging/PKGBUILD layout, and capture a screenshot + shell stderr log.
#
# Proof kind: "sway container" (proves shell layout, behaviour, IPC and Wayland
# apps; does NOT prove KWin decorations/shadows/effects/window-list/shortcuts,
# Liquid Glass/blur behind windows, or real-hardware speed).
#
# Examples:
#   tools/sway-shot.sh --sync-stage ~/ambrosia --out /tmp/shell.png
#   tools/sway-shot.sh --no-welcome --out /tmp/calc.png -- ambrosia-calculator
#   tools/sway-shot.sh --no-welcome --script 'ambrosia search; sleep 1.5; grim "$OUT"' --out /tmp/search.png
set -euo pipefail

STAGE="${AMBROSIA_STAGE:-$HOME/stage}"
BUILD_ROOT="${AMBROSIA_BUILD_ROOT:-$HOME/build}"
SYNC_SRC=""
OUT=""
SCRATCH_HOME=""
WAIT_SEC="5"
SIZE="1440x900"
SCRIPT=""
NO_WELCOME=0
THEME_MODE=""
LOG_FILE=""
APP_CMD=()

usage() {
  cat <<'EOF'
usage: sway-shot.sh [options] [-- <app command...>]
  --stage DIR        Staged PKGBUILD prefix (default: $AMBROSIA_STAGE or ~/stage)
  --build-root DIR   CMake build root for --sync-stage (default: ~/build)
  --sync-stage DIR   Refresh staged shell/theme/apps from repo checkout DIR first
  --out FILE.png     Output PNG path (captured at end unless --script wrote it)
  --home DIR         Scratch HOME (default: temporary directory, cleaned on exit)
  --wait SEC         Seconds to wait after launch before grim (default: 5)
  --size WxH         Headless output resolution (default: 1440x900)
  --no-welcome       Pre-seed settings.json with welcome=false
  --dark | --light   Pre-seed appearance dark=true / dark=false
  --script CMD       Shell commands to run inside the live Wayland session
  --log FILE         Write Quickshell stderr log to FILE
EOF
  exit 2
}

while [ $# -gt 0 ]; do
  case "$1" in
    --stage) STAGE="$2"; shift 2 ;;
    --build-root) BUILD_ROOT="$2"; shift 2 ;;
    --sync-stage) SYNC_SRC="$2"; shift 2 ;;
    --out) OUT="$2"; shift 2 ;;
    --home) SCRATCH_HOME="$2"; shift 2 ;;
    --wait) WAIT_SEC="$2"; shift 2 ;;
    --size) SIZE="$2"; shift 2 ;;
    --no-welcome) NO_WELCOME=1; shift ;;
    --dark) THEME_MODE="dark"; shift ;;
    --light) THEME_MODE="light"; shift ;;
    --script) SCRIPT="$2"; shift 2 ;;
    --log) LOG_FILE="$2"; shift 2 ;;
    -h|--help) usage ;;
    --) shift; APP_CMD=("$@"); break ;;
    *) echo "sway-shot: unknown option: $1" >&2; usage ;;
  esac
done

sync_stage() {
  local root="$1"
  echo "[sway-shot] staging PKGBUILD layout from $root -> $STAGE"
  mkdir -p \
    "$STAGE/etc/xdg/ambrosia" \
    "$STAGE/usr/bin" \
    "$STAGE/usr/lib/ambrosia" \
    "$STAGE/usr/lib/qt6/qml/Ambrosia" \
    "$STAGE/usr/share/ambrosia/shell" \
    "$STAGE/usr/share/ambrosia/wallpapers" \
    "$STAGE/usr/share/ambrosia/gtk-3.0/assets" \
    "$STAGE/usr/share/ambrosia/gtk-4.0/assets" \
    "$STAGE/usr/share/ambrosia/environment.d" \
    "$STAGE/usr/share/applications" \
    "$STAGE/usr/share/color-schemes" \
    "$STAGE/usr/share/icons/hicolor/scalable/apps" \
    "$STAGE/usr/share/icons/hicolor/scalable/places" \
    "$STAGE/usr/share/icons/hicolor/scalable/mimetypes" \
    "$STAGE/usr/share/sounds" \
    "$STAGE/usr/share/plasma/look-and-feel" \
    "$STAGE/usr/share/plasma/shells"

  # 1. Theme tokens, QML module, icons, sounds, color-schemes
  if [ -d "$root/dist/qml/Ambrosia" ]; then
    cp -a "$root/dist/qml/Ambrosia/." "$STAGE/usr/lib/qt6/qml/Ambrosia/"
  fi
  if [ -d "$root/dist/kde" ]; then
    cp -f "$root/dist/kde/"*.colors "$STAGE/usr/share/color-schemes/" 2>/dev/null || true
    cp -f "$root/dist/kde/kdeglobals" "$STAGE/etc/xdg/ambrosia/" 2>/dev/null || true
  fi
  if [ -d "$root/session/xdg" ]; then
    cp -f "$root/session/xdg/"* "$STAGE/etc/xdg/ambrosia/" 2>/dev/null || true
  fi
  if [ -d "$root/dist/icons/Ambrosia" ]; then
    rm -rf "$STAGE/usr/share/icons/Ambrosia"
    cp -a "$root/dist/icons/Ambrosia" "$STAGE/usr/share/icons/Ambrosia"
  fi
  if [ -d "$root/dist/sounds" ]; then
    cp -a "$root/dist/sounds/." "$STAGE/usr/share/sounds/"
  fi
  cp -f "$root/assets/icons/"*.svg "$STAGE/usr/share/icons/hicolor/scalable/apps/" 2>/dev/null || true
  cp -f "$root/files/art/folder.svg" "$STAGE/usr/share/icons/hicolor/scalable/places/ambrosia-folder.svg" 2>/dev/null || true
  cp -f "$root/files/art/document.svg" "$STAGE/usr/share/icons/hicolor/scalable/mimetypes/ambrosia-document.svg" 2>/dev/null || true

  # 2. Wallpapers (SVGs + rendered PNGs matching packaging/PKGBUILD)
  cp -f "$root/assets/wallpapers/"*.svg "$STAGE/usr/share/ambrosia/wallpapers/"
  for w in nectar-day nectar-night; do
    if [ ! -f "$STAGE/usr/share/ambrosia/wallpapers/$w.png" ] || [ "$root/assets/wallpapers/$w.svg" -nt "$STAGE/usr/share/ambrosia/wallpapers/$w.png" ]; then
      if command -v rsvg-convert >/dev/null 2>&1; then
        rsvg-convert -w 1920 -h 1200 "$root/assets/wallpapers/$w.svg" -o "$STAGE/usr/share/ambrosia/wallpapers/$w.png"
      else
        python3 - "$root/assets/wallpapers/$w.svg" "$STAGE/usr/share/ambrosia/wallpapers/$w.png" <<'PY'
import sys, struct, zlib
# Minimal Qt-free fallback if rsvg-convert is absent: render via Qt6 if available, else solid gradient PNG
try:
    import subprocess
    subprocess.run(["magick", "-background", "none", sys.argv[1], "-resize", "1920x1200!", sys.argv[2]], check=True)
    sys.exit(0)
except Exception:
    pass
# Fallback gradient matching nectar-day / nectar-night
dark = "night" in sys.argv[1]
w, h = 1440, 900
rows = bytearray()
for y in range(h):
    t = y / max(1, h - 1)
    if dark:
        r, g, b = int(20 + 28 * t), int(26 + 34 * t), int(48 + 44 * t)
    else:
        r, g, b = int(112 + 92 * t), int(164 + 46 * t), int(218 - 18 * t)
    rows.append(0)
    rows.extend(bytes([r, g, b]) * w)
def chunk(tag, data):
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xffffffff)
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(bytes(rows), 1)) + chunk(b"IEND", b"")
open(sys.argv[2], "wb").write(png)
PY
      fi
    fi
  done

  # 3. Shell QML & session helpers
  rm -rf "$STAGE/usr/share/ambrosia/shell"
  mkdir -p "$STAGE/usr/share/ambrosia/shell"
  cp -r "$root/shell/." "$STAGE/usr/share/ambrosia/shell/"
  rm -rf "$STAGE/usr/share/ambrosia/shell/__pycache__"
  install -m755 "$root/session/ambrosia" "$root/session/startambrosia" "$STAGE/usr/bin/"
  install -m755 "$root/session/sound" "$root/session/gtk-appearance" "$STAGE/usr/lib/ambrosia/"
  cp -f "$root/session/"org.ambrosia.*.desktop "$STAGE/usr/share/applications/" 2>/dev/null || true
  cp -rL "$root/session/look-and-feel/." "$STAGE/usr/share/plasma/look-and-feel/" 2>/dev/null || true
  cp -rL "$root/session/plasma-shell/." "$STAGE/usr/share/plasma/shells/" 2>/dev/null || true

  # 4. Built binaries & plugins from $BUILD_ROOT (install any built target)
  for target in decoration style glass input files settings activity-monitor photos music preview-app calculator calendar reminders mail messages fontbook disk-utility notes textedit; do
    if [ -f "$BUILD_ROOT/$target/cmake_install.cmake" ]; then
      DESTDIR="$STAGE" cmake --install "$BUILD_ROOT/$target" >/dev/null 2>&1 || true
    fi
  done
  if [ -x "$BUILD_ROOT/input/ambrosia-input" ]; then
    install -m755 "$BUILD_ROOT/input/ambrosia-input" "$STAGE/usr/lib/ambrosia/ambrosia-input"
  fi
  # Ensure all app desktop files are present
  for d in "$root"/*/org.ambrosia.*.desktop; do
    [ -f "$d" ] && cp -f "$d" "$STAGE/usr/share/applications/"
  done
  if [ -x "$STAGE/usr/bin/quickshell" ]; then
    ln -sfn quickshell "$STAGE/usr/bin/qs"
  fi
  echo "[sway-shot] stage ready at $STAGE"
}

if [ -n "$SYNC_SRC" ]; then
  sync_stage "$SYNC_SRC"
  if [ -z "$OUT" ] && [ -z "$SCRIPT" ] && [ ${#APP_CMD[@]} -eq 0 ]; then
    exit 0
  fi
fi

if [ -z "$OUT" ] && [ -z "$SCRIPT" ]; then
  echo "sway-shot: specify --out FILE.png or --script CMD (or --sync-stage DIR alone)" >&2
  exit 2
fi

CLEAN_HOME=0
if [ -z "$SCRATCH_HOME" ]; then
  SCRATCH_HOME="$(mktemp -d /tmp/ambrosia-sway-home.XXXXXX)"
  CLEAN_HOME=1
else
  mkdir -p "$SCRATCH_HOME"
fi
RUNTIME_DIR="$(mktemp -d /tmp/ambrosia-sway-rt.XXXXXX)"
chmod 700 "$RUNTIME_DIR"
SWAY_CFG="$(mktemp /tmp/ambrosia-sway-cfg.XXXXXX)"
SHELL_LOG="${LOG_FILE:-$RUNTIME_DIR/shell.log}"
SWAY_LOG="$RUNTIME_DIR/sway.log"

cleanup() {
  rm -rf "$RUNTIME_DIR" "$SWAY_CFG"
  if [ "$CLEAN_HOME" = "1" ]; then
    rm -rf "$SCRATCH_HOME"
  fi
}
trap cleanup EXIT

mkdir -p \
  "$SCRATCH_HOME/.config/ambrosia" \
  "$SCRATCH_HOME/.local/share" \
  "$SCRATCH_HOME/.cache" \
  "$SCRATCH_HOME/Desktop" \
  "$SCRATCH_HOME/Documents" \
  "$SCRATCH_HOME/Downloads"

# Optional settings.json pre-seed (never touches any real user home)
if [ "$NO_WELCOME" = "1" ] || [ -n "$THEME_MODE" ]; then
  python3 - "$SCRATCH_HOME/.config/ambrosia/settings.json" "$NO_WELCOME" "$THEME_MODE" <<'PY'
import json, os, sys
p, nw, tm = sys.argv[1], sys.argv[2] == "1", sys.argv[3]
data = {}
if os.path.exists(p):
    try: data = json.load(open(p))
    except Exception: data = {}
if nw:
    data["welcome"] = False
if tm == "dark":
    data["dark"] = True
    data["appearance"] = "dark"
elif tm == "light":
    data["dark"] = False
    data["appearance"] = "light"
json.dump(data, open(p, "w"), indent=2)
PY
fi

# Seed Ambrosia icon theme & Qt widget style in scratch kdeglobals (as startambrosia/look-and-feel does)
if [ ! -f "$SCRATCH_HOME/.config/kdeglobals" ]; then
  cat >"$SCRATCH_HOME/.config/kdeglobals" <<'KCFG'
[Icons]
Theme=Ambrosia

[KDE]
widgetStyle=ambrosia
KCFG
fi

cat >"$SWAY_CFG" <<EOF
output HEADLESS-1 resolution $SIZE bg #1e2430 solid_color
default_border none
default_floating_border none
for_window [app_id=".*"] floating enable
focus_follows_mouse no
xwayland disable
EOF

QS_BIN="$STAGE/usr/bin/quickshell"
[ -x "$QS_BIN" ] || QS_BIN="$STAGE/usr/bin/qs"
[ -x "$QS_BIN" ] || QS_BIN="$(command -v quickshell || command -v qs)"
SHELL_PATH="$STAGE/usr/share/ambrosia/shell"

export LANG="${AMBROSIA_LANG:-C.UTF-8}"
export LC_ALL="${AMBROSIA_LANG:-C.UTF-8}"
export HOME="$SCRATCH_HOME"
export XDG_CONFIG_HOME="$SCRATCH_HOME/.config"
export XDG_DATA_HOME="$SCRATCH_HOME/.local/share"
export XDG_STATE_HOME="$SCRATCH_HOME/.local/state"
export XDG_CACHE_HOME="$SCRATCH_HOME/.cache"
export XDG_RUNTIME_DIR="$RUNTIME_DIR"
export XDG_CURRENT_DESKTOP=KDE
export XDG_CONFIG_DIRS="$STAGE/etc/xdg/ambrosia:/etc/xdg"
export XDG_DATA_DIRS="$STAGE/usr/share:/usr/local/share:/usr/share"
export PATH="$STAGE/usr/bin:$STAGE/usr/lib/ambrosia:$PATH"
export QML_IMPORT_PATH="$STAGE/usr/lib/qt6/qml:/usr/lib/qt6/qml"
export QML2_IMPORT_PATH="$QML_IMPORT_PATH"
export QT_PLUGIN_PATH="$STAGE/usr/lib/qt6/plugins:/usr/lib/qt6/plugins"
export QT_QPA_PLATFORMTHEME=kde
export LIBGL_ALWAYS_SOFTWARE=1
export QT_QPA_PLATFORM=wayland
export QT_FORCE_STDERR_LOGGING=1
export WLR_BACKENDS=headless
export WLR_RENDERER=pixman
export WLR_LIBINPUT_NO_DEVICES=1
export AMBROSIA_SHELL="$SHELL_PATH"
export AMBROSIA_WALLPAPERS="$STAGE/usr/share/ambrosia/wallpapers"
export OUT WAIT_SEC SCRIPT SHELL_LOG SWAY_LOG QS_BIN SHELL_PATH SWAY_CFG

echo "[sway-shot] starting headless sway ($SIZE) with $QS_BIN -> $SHELL_PATH"
dbus-run-session -- bash -c '
  set -u
  sway -c "$SWAY_CFG" >"$SWAY_LOG" 2>&1 &
  SWAY_PID=$!
  for _ in $(seq 1 40); do
    sock=$(ls "$XDG_RUNTIME_DIR"/sway-ipc.*.sock 2>/dev/null | head -n1 || true)
    [ -S "$XDG_RUNTIME_DIR/wayland-1" ] && [ -n "$sock" ] && break
    sleep 0.1
  done
  export WAYLAND_DISPLAY=wayland-1
  export SWAYSOCK="$(ls "$XDG_RUNTIME_DIR"/sway-ipc.*.sock 2>/dev/null | head -n1 || true)"
  if command -v dbus-update-activation-environment >/dev/null 2>&1; then
    dbus-update-activation-environment WAYLAND_DISPLAY SWAYSOCK XDG_CURRENT_DESKTOP QT_QPA_PLATFORM QT_QPA_PLATFORMTHEME LIBGL_ALWAYS_SOFTWARE XDG_DATA_DIRS XDG_CONFIG_DIRS >/dev/null 2>&1 || true
  fi

  SEAT_PID=""
  if command -v sway-seat-hold >/dev/null 2>&1; then
    sway-seat-hold >/dev/null 2>&1 &
    SEAT_PID=$!
    sleep 0.2
  fi

  "$QS_BIN" -p "$SHELL_PATH" >"$SHELL_LOG" 2>&1 &
  QS_PID=$!

  # Wait briefly for Quickshell IPC to come up
  for _ in $(seq 1 50); do
    if "$QS_BIN" ipc --path "$SHELL_PATH" show >/dev/null 2>&1; then
      break
    fi
    sleep 0.1
  done

  APP_PID=""
  if [ $# -gt 0 ]; then
    "$@" >>"$SHELL_LOG" 2>&1 &
    APP_PID=$!
  fi

  if [ -n "$SCRIPT" ]; then
    eval "$SCRIPT"
  else
    sleep "$WAIT_SEC"
  fi

  if [ -n "$OUT" ] && [ ! -s "$OUT" ]; then
    grim - >/dev/null 2>&1 || true
    sleep 0.15
    grim "$OUT"
  fi

  [ -n "$APP_PID" ] && kill "$APP_PID" 2>/dev/null || true
  kill "$QS_PID" 2>/dev/null || true
  [ -n "$SEAT_PID" ] && kill "$SEAT_PID" 2>/dev/null || true
  sleep 0.3
  kill "$SWAY_PID" 2>/dev/null || true
  wait "$QS_PID" 2>/dev/null || true
  wait "$SWAY_PID" 2>/dev/null || true
' sway-shot-inner "${APP_CMD[@]}"

if [ -n "$OUT" ] && [ -f "$OUT" ]; then
  echo "[sway-shot] saved $OUT ($(stat -c%s "$OUT" 2>/dev/null || stat -f%z "$OUT") bytes)"
fi
if [ -s "$SHELL_LOG" ]; then
  echo "[sway-shot] shell stderr ($(wc -l < "$SHELL_LOG") lines):"
  cat "$SHELL_LOG"
fi
