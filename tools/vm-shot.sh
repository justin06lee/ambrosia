#!/usr/bin/env bash
# tools/vm-shot.sh — Start Ambrosia's real KWin/Plasma Wayland session through
# `startambrosia` on the Linux KWin VM (tty1 / logind / systemd --user / DRM),
# drive it with real mouse & keyboard input (ydotool + /dev/uinput absolute
# pointer), and capture screenshots with Spectacle.
#
# Proof kind: "kwin vm" (proves KWin decorations, shadows, effects, window list,
# shortcuts, popups, login, packages and hooks; does NOT prove real-GPU speed,
# smoothness, or real-laptop hardware).
#
# Modes:
#   Default (installed /): uses /usr/bin/startambrosia & installed packages.
#   --stage DIR:           stages units temporarily into ~/.config/systemd/user
#                          and runs DIR/usr/bin/startambrosia (cleaned on exit).
#   --attach:              attaches to an already-running KWin/Ambrosia session
#                          (e.g. after SDDM login) without starting/stopping it.
#
# Examples:
#   tools/vm-shot.sh --no-welcome --dark --out /tmp/desktop.png
#   tools/vm-shot.sh --no-welcome --dark --out /tmp/menu.png --script '
#     vm_click 22 14; sleep 0.8; vm_shot "$OUT"
#   '
#   tools/vm-shot.sh --attach --out /tmp/sddm-logged-in.png
set -euo pipefail

STAGE=""
ATTACH=0
OUT=""
WAIT_SEC="2.5"
SCRIPT=""
NO_WELCOME=0
THEME_MODE=""
LOG_FILE=""
KEEP_SETTINGS=0
APP_CMD=()

usage() {
  cat <<'EOF'
usage: vm-shot.sh [options] [-- <app command...>]
  --stage DIR        Run from staged prefix DIR instead of installed /
  --attach           Attach to an already-running graphical session (no start/stop)
  --out FILE.png     Output PNG path (captured at end unless --script wrote it)
  --wait SEC         Seconds to wait after launch before spectacle (default: 2.5)
  --no-welcome       Pre-seed settings.json with welcome=false
  --dark | --light   Pre-seed appearance dark=true / dark=false
  --keep-settings    Do not restore prior ~/.config/ambrosia/settings.json on exit
  --script CMD       Shell commands to run inside the live KWin Wayland session
                     Helpers available: vm_shot, vm_move, vm_click, vm_rclick,
                     vm_dclick, vm_drag, vm_key, vm_type, vm_wheel
  --log FILE         Write ambrosia-shell + KWin journal log to FILE
EOF
  exit 2
}

while [ $# -gt 0 ]; do
  case "$1" in
    --stage) STAGE="$2"; shift 2 ;;
    --attach) ATTACH=1; shift ;;
    --out) OUT="$2"; shift 2 ;;
    --wait) WAIT_SEC="$2"; shift 2 ;;
    --no-welcome) NO_WELCOME=1; shift ;;
    --dark) THEME_MODE="dark"; shift ;;
    --light) THEME_MODE="light"; shift ;;
    --keep-settings) KEEP_SETTINGS=1; shift ;;
    --script) SCRIPT="$2"; shift 2 ;;
    --log) LOG_FILE="$2"; shift 2 ;;
    -h|--help) usage ;;
    --) shift; APP_CMD=("$@"); break ;;
    *) echo "vm-shot: unknown option: $1" >&2; usage ;;
  esac
done

if [ -z "$OUT" ] && [ -z "$SCRIPT" ]; then
  echo "vm-shot: specify --out FILE.png or --script CMD" >&2
  exit 2
fi

UID_NUM="$(id -u)"
USER_NAME="$(id -un)"
export XDG_RUNTIME_DIR="/run/user/$UID_NUM"
export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"
export YDOTOOL_SOCKET="/run/ydotoold.sock"
export VM_PTR_SOCK="/run/vm-ptr.sock"
export KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1
export LANG="${AMBROSIA_LANG:-en_US.UTF-8}"
export LC_ALL="${AMBROSIA_LANG:-en_US.UTF-8}"
export LC_MESSAGES="${AMBROSIA_LANG:-en_US.UTF-8}"

# Decide installed vs staged mode
if [ -z "$STAGE" ] && [ "$ATTACH" = "0" ] && [ ! -x /usr/bin/startambrosia ]; then
  if [ -x "$HOME/stage/usr/bin/startambrosia" ]; then
    STAGE="$HOME/stage"
  else
    echo "vm-shot: /usr/bin/startambrosia not installed and no --stage DIR given" >&2
    exit 1
  fi
fi

# Temp helper directory
TMP_DIR="$(mktemp -d /tmp/ambrosia-vm-shot.XXXXXX)"
SETTINGS_PATH="$HOME/.config/ambrosia/settings.json"
SETTINGS_BAK=""
STAGED_UNITS=0
STARTED_YDOTOOL=0
STARTED_PTR=0
STARTED_SESSION=0
CLEANED=0
START_TS="$(date '+%Y-%m-%d %H:%M:%S')"

cleanup() {
  local rc=$?
  [ "$CLEANED" = "1" ] && return "$rc"
  CLEANED=1
  set +e
  if [ "$STARTED_SESSION" = "1" ]; then
    systemctl --user stop --job-mode=replace-irreversibly graphical-session.target plasma-workspace.target plasma-workspace-wayland.target ambrosia-shell.service plasma-kwin_wayland.service ambrosia-menuview.service 2>/dev/null || true
    systemctl --user unset-environment WAYLAND_DISPLAY DISPLAY LANG LC_ALL LC_MESSAGES 2>/dev/null || true
    sudo systemctl stop ambrosia-vm-session.service 2>/dev/null || true
    sudo systemctl reset-failed ambrosia-vm-session.service 2>/dev/null || true
    systemctl --user reset-failed 2>/dev/null || true
    if [ -x /usr/lib/ambrosia/prune-quickshell-logs ]; then
      /usr/lib/ambrosia/prune-quickshell-logs 2>/dev/null || true
    elif [ -x "$(dirname "$0")/../session/prune-quickshell-logs" ]; then
      "$(dirname "$0")/../session/prune-quickshell-logs" 2>/dev/null || true
    fi
  fi
  if [ "$STARTED_PTR" = "1" ]; then
    sudo systemctl stop ambrosia-vm-ptr.service 2>/dev/null || true
    sudo rm -f "$VM_PTR_SOCK" 2>/dev/null || true
  fi
  if [ "$STARTED_YDOTOOL" = "1" ]; then
    sudo systemctl stop ambrosia-ydotoold.service 2>/dev/null || true
    sudo rm -f "$YDOTOOL_SOCKET" 2>/dev/null || true
  fi
  if [ "$STAGED_UNITS" = "1" ]; then
    rm -f "$HOME/.config/systemd/user/ambrosia-shell.service" \
          "$HOME/.config/systemd/user/plasma-core.target.wants/ambrosia-shell.service" \
          "$HOME/.config/systemd/user/plasma-plasmashell.service.d/ambrosia.conf" \
          "$HOME/.config/systemd/user/plasma-polkit-agent.service.d/ambrosia.conf" \
          "$HOME/.config/systemd/user/plasma-ksplash.service.d/ambrosia.conf"
    systemctl --user unset-environment QT_PLUGIN_PATH QML_IMPORT_PATH QML2_IMPORT_PATH AMBROSIA_SHELL AMBROSIA_WALLPAPERS 2>/dev/null || true
    systemctl --user daemon-reload 2>/dev/null || true
  fi
  if [ -n "$SETTINGS_BAK" ] && [ -f "$SETTINGS_BAK" ]; then
    mv -f "$SETTINGS_BAK" "$SETTINGS_PATH"
  fi
  if [ -n "${TMP_DIR:-}" ] && [ -d "$TMP_DIR" ]; then
    rm -rf -- "$TMP_DIR"
  fi
  return "$rc"
}
trap cleanup EXIT
trap 'cleanup; exit 130' INT
trap 'cleanup; exit 143' TERM
trap 'cleanup; exit 129' HUP

# Back up existing settings.json if we are modifying it
if [ "$ATTACH" = "0" ] && { [ "$NO_WELCOME" = "1" ] || [ -n "$THEME_MODE" ]; }; then
  mkdir -p "$HOME/.config/ambrosia"
  if [ "$KEEP_SETTINGS" = "0" ] && [ -f "$SETTINGS_PATH" ]; then
    SETTINGS_BAK="$TMP_DIR/settings.json.bak"
    cp -a "$SETTINGS_PATH" "$SETTINGS_BAK"
  fi
  python3 - "$SETTINGS_PATH" "$NO_WELCOME" "$THEME_MODE" <<'PY'
import json, os, sys
p, nw, tm = sys.argv[1], sys.argv[2] == "1", sys.argv[3]
data = {}
if os.path.exists(p):
    try:
        data = json.load(open(p))
    except Exception:
        data = {}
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

# Absolute /dev/uinput pointer daemon (ydotoold 1.0.4 exposes rel-only abs=0,
# which libinput scales; an EV_ABS uinput tablet gives exact 1-pixel coords).
cat >"$TMP_DIR/vm-ptr-daemon.py" <<'PY'
import fcntl, os, socket, struct, sys, time

SOCK_PATH = sys.argv[1]
WIDTH = int(sys.argv[2])
HEIGHT = int(sys.argv[3])

# Linux input / uinput constants (aarch64/x86_64 identical for these ioctls)
EV_SYN, EV_KEY, EV_ABS = 0x00, 0x01, 0x03
SYN_REPORT = 0
BTN_LEFT, BTN_RIGHT, BTN_MIDDLE = 0x110, 0x111, 0x112
ABS_X, ABS_Y = 0x00, 0x01
UI_SET_EVBIT = 0x40045564
UI_SET_KEYBIT = 0x40045565
UI_SET_ABSBIT = 0x40045567
UI_SET_PROPBIT = 0x4004556e
INPUT_PROP_DIRECT = 0x01
UI_DEV_SETUP = 0x405c5503
UI_ABS_SETUP = 0x401c5504
UI_DEV_CREATE = 0x5501
UI_DEV_DESTROY = 0x5502
BUS_VIRTUAL = 0x06

fd = os.open("/dev/uinput", os.O_WRONLY | os.O_NONBLOCK)
fcntl.ioctl(fd, UI_SET_EVBIT, EV_KEY)
fcntl.ioctl(fd, UI_SET_EVBIT, EV_ABS)
fcntl.ioctl(fd, UI_SET_EVBIT, EV_SYN)
for b in (BTN_LEFT, BTN_RIGHT, BTN_MIDDLE):
    fcntl.ioctl(fd, UI_SET_KEYBIT, b)
fcntl.ioctl(fd, UI_SET_ABSBIT, ABS_X)
fcntl.ioctl(fd, UI_SET_ABSBIT, ABS_Y)
fcntl.ioctl(fd, UI_SET_PROPBIT, INPUT_PROP_DIRECT)

# struct uinput_abs_setup { __u16 code; __u16 pad; struct input_absinfo { __s32 val,min,max,fuzz,flat,res; }; }
fcntl.ioctl(fd, UI_ABS_SETUP, struct.pack("HH6i", ABS_X, 0, 0, 0, WIDTH - 1, 0, 0, 1))
fcntl.ioctl(fd, UI_ABS_SETUP, struct.pack("HH6i", ABS_Y, 0, 0, 0, HEIGHT - 1, 0, 0, 1))
# struct uinput_setup { struct input_id {4H}; char name[80]; __u32 ff_effects_max; }
name = b"ambrosia-vm-pointer".ljust(80, b"\x00")
fcntl.ioctl(fd, UI_DEV_SETUP, struct.pack("4H80sI", BUS_VIRTUAL, 0x1234, 0x5678, 1, name, 0))
fcntl.ioctl(fd, UI_DEV_CREATE)

def emit(typ, code, val):
    t = time.time()
    sec = int(t)
    usec = int((t - sec) * 1_000_000)
    os.write(fd, struct.pack("llHHi", sec, usec, typ, code, val))

def sync():
    emit(EV_SYN, SYN_REPORT, 0)

def move(x, y):
    x = max(0, min(WIDTH - 1, int(round(x))))
    y = max(0, min(HEIGHT - 1, int(round(y))))
    emit(EV_ABS, ABS_X, x)
    emit(EV_ABS, ABS_Y, y)
    sync()

def btn(code, down):
    emit(EV_KEY, code, 1 if down else 0)
    sync()

if os.path.exists(SOCK_PATH):
    os.unlink(SOCK_PATH)
srv = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
srv.bind(SOCK_PATH)
os.chmod(SOCK_PATH, 0o666)
srv.listen(8)

try:
    while True:
        conn, _ = srv.accept()
        with conn:
            cmd = conn.recv(1024).decode("utf-8", "replace").strip()
            parts = cmd.split()
            if not parts:
                continue
            op = parts[0]
            if op == "move" and len(parts) >= 3:
                move(float(parts[1]), float(parts[2]))
            elif op == "down" and len(parts) >= 2:
                b = BTN_RIGHT if parts[1] == "right" else (BTN_MIDDLE if parts[1] == "middle" else BTN_LEFT)
                btn(b, True)
            elif op == "up" and len(parts) >= 2:
                b = BTN_RIGHT if parts[1] == "right" else (BTN_MIDDLE if parts[1] == "middle" else BTN_LEFT)
                btn(b, False)
            elif op == "click" and len(parts) >= 3:
                b = BTN_RIGHT if (len(parts) >= 4 and parts[3] == "right") else (BTN_MIDDLE if (len(parts) >= 4 and parts[3] == "middle") else BTN_LEFT)
                move(float(parts[1]), float(parts[2]))
                time.sleep(0.06)
                btn(b, True)
                time.sleep(0.05)
                btn(b, False)
            elif op == "dclick" and len(parts) >= 3:
                move(float(parts[1]), float(parts[2]))
                time.sleep(0.06)
                for _ in range(2):
                    btn(BTN_LEFT, True)
                    time.sleep(0.04)
                    btn(BTN_LEFT, False)
                    time.sleep(0.06)
            elif op == "drag" and len(parts) >= 5:
                x1, y1, x2, y2 = map(float, parts[1:5])
                steps = int(parts[5]) if len(parts) >= 6 else 16
                move(x1, y1)
                time.sleep(0.08)
                btn(BTN_LEFT, True)
                time.sleep(0.08)
                for s in range(1, steps + 1):
                    t = s / steps
                    move(x1 + (x2 - x1) * t, y1 + (y2 - y1) * t)
                    time.sleep(0.015)
                time.sleep(0.06)
                btn(BTN_LEFT, False)
            elif op == "quit":
                conn.sendall(b"ok\n")
                break
            conn.sendall(b"ok\n")
finally:
    srv.close()
    if os.path.exists(SOCK_PATH):
        os.unlink(SOCK_PATH)
    try:
        fcntl.ioctl(fd, UI_DEV_DESTROY)
    except Exception:
        pass
    os.close(fd)
PY

# Fast KWin ScreenShot2 D-Bus capture (~200 ms vs ~8 s spectacle cold start on software GL).
cat >"$TMP_DIR/vm-kwin-shot.py" <<'PY'
import os, struct, sys, threading, zlib
from gi.repository import Gio, GLib

dst = sys.argv[1]
bus = Gio.bus_get_sync(Gio.BusType.SESSION, None)
rfd, wfd = os.pipe()
chunks = []
read_err = []

def drain():
    try:
        while True:
            buf = os.read(rfd, 1 << 20)
            if not buf:
                break
            chunks.append(buf)
    except Exception as e:
        read_err.append(e)

reader = threading.Thread(target=drain, daemon=True)
reader.start()
try:
    fd_list = Gio.UnixFDList.new()
    idx = fd_list.append(wfd)
    os.close(wfd)
    wfd = -1
    opts = {
        "include-cursor": GLib.Variant("b", False),
        "native-resolution": GLib.Variant("b", True),
    }
    res, _ = bus.call_with_unix_fd_list_sync(
        "org.kde.KWin",
        "/org/kde/KWin/ScreenShot2",
        "org.kde.KWin.ScreenShot2",
        "CaptureWorkspace",
        GLib.Variant("(a{sv}h)", (opts, idx)),
        GLib.VariantType("(a{sv})"),
        Gio.DBusCallFlags.NONE,
        10000,
        fd_list,
        None,
    )
    meta = res.unpack()[0]
    del fd_list
    w = int(meta["width"])
    h = int(meta["height"])
    stride = int(meta["stride"])
    fmt = int(meta["format"])
    reader.join(timeout=10)
    if read_err:
        raise read_err[0]
    raw = b"".join(chunks)
finally:
    if wfd >= 0:
        os.close(wfd)
    if rfd >= 0:
        os.close(rfd)

if len(raw) < stride * h:
    raise RuntimeError(f"short screenshot buffer: {len(raw)} < {stride * h}")

# QImage::Format_RGB32 (4) / ARGB32 (5) / ARGB32_Premultiplied (6) are BGRA in memory on little-endian.
# QImage::Format_RGBX8888 (16) / RGBA8888 (17) / RGBA8888_Premultiplied (18) are RGBA in memory.
is_bgra = fmt in (4, 5, 6)
rows = bytearray()
row_bytes = w * 4
for y in range(h):
    row = memoryview(raw)[y * stride : y * stride + row_bytes]
    rows.append(0)
    if is_bgra:
        # Convert BGRA -> RGB (opaque desktop)
        out = bytearray(w * 3)
        out[0::3] = row[2::4]
        out[1::3] = row[1::4]
        out[2::3] = row[0::4]
        rows.extend(out)
    else:
        out = bytearray(w * 3)
        out[0::3] = row[0::4]
        out[1::3] = row[1::4]
        out[2::3] = row[2::4]
        rows.extend(out)

def png_chunk(tag, data):
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

ihdr = struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)
png = b"\x89PNG\r\n\x1a\n" + png_chunk(b"IHDR", ihdr) + png_chunk(b"IDAT", zlib.compress(bytes(rows), 3)) + png_chunk(b"IEND", b"")
tmp = dst + ".tmp"
with open(tmp, "wb") as f:
    f.write(png)
os.replace(tmp, dst)
PY

# Helper script sourced inside the session script
cat >"$TMP_DIR/vm-helpers.sh" <<EOF
VM_KWIN_SHOT="$TMP_DIR/vm-kwin-shot.py"
EOF
cat >>"$TMP_DIR/vm-helpers.sh" <<'EOF'
vm_shot() {
  local dst="$1"
  if python3 "$VM_KWIN_SHOT" "$dst" 2>/dev/null; then
    return 0
  fi
  QT_QPA_PLATFORM=wayland spectacle -b -n -f -o "$dst" >/dev/null 2>&1
}
_vm_ptr() {
  python3 - "$VM_PTR_SOCK" "$*" <<'PY'
import socket, sys
s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
s.connect(sys.argv[1])
s.sendall((sys.argv[2] + "\n").encode())
s.recv(64)
s.close()
PY
}
vm_move()   { _vm_ptr "move $1 $2"; }
vm_click()  { _vm_ptr "click $1 $2 left"; }
vm_mclick() { _vm_ptr "click $1 $2 middle"; }
vm_rclick() { _vm_ptr "click $1 $2 right"; }
vm_dclick() { _vm_ptr "dclick $1 $2"; }
vm_drag()   { _vm_ptr "drag $1 $2 $3 $4 ${5:-16}"; }
vm_down()   { _vm_ptr "down ${1:-left}"; }
vm_up()     { _vm_ptr "up ${1:-left}"; }
vm_key()    { YDOTOOL_SOCKET="$YDOTOOL_SOCKET" ydotool key "$@"; }
vm_type()   { YDOTOOL_SOCKET="$YDOTOOL_SOCKET" ydotool type --key-delay 25 -- "$1"; }
vm_wheel()  { YDOTOOL_SOCKET="$YDOTOOL_SOCKET" ydotool mousemove -w -x 0 -y "$1"; }
EOF

# Start input daemons (ydotoold for keyboard/wheel, vm-ptr-daemon for exact pixel mouse)
if ! sudo systemctl is-active --quiet ambrosia-ydotoold.service; then
  sudo systemctl stop ambrosia-ydotoold.service 2>/dev/null || true
  sudo pkill -x ydotoold 2>/dev/null || true
  sudo rm -f "$YDOTOOL_SOCKET"
  sudo systemd-run --unit=ambrosia-ydotoold --collect \
    /usr/bin/ydotoold --socket-path="$YDOTOOL_SOCKET" --socket-perm=0666 >/dev/null
  STARTED_YDOTOOL=1
  for _ in $(seq 1 20); do [ -S "$YDOTOOL_SOCKET" ] && break; sleep 0.1; done
fi

# Determine DRM preferred screen size for absolute pointer calibration
DRM_SIZE="$(head -n1 /sys/class/drm/card0-*/modes 2>/dev/null | head -n1 || echo 1440x900)"
SCR_W="${DRM_SIZE%x*}"
SCR_H="${DRM_SIZE#*x}"
[ -n "$SCR_W" ] && [ "$SCR_W" -gt 0 ] 2>/dev/null || SCR_W=1440
[ -n "$SCR_H" ] && [ "$SCR_H" -gt 0 ] 2>/dev/null || SCR_H=900

if ! sudo systemctl is-active --quiet ambrosia-vm-ptr.service; then
  sudo systemctl stop ambrosia-vm-ptr.service 2>/dev/null || true
  sudo rm -f "$VM_PTR_SOCK"
  sudo systemd-run --unit=ambrosia-vm-ptr --collect \
    /usr/bin/python3 "$TMP_DIR/vm-ptr-daemon.py" "$VM_PTR_SOCK" "$SCR_W" "$SCR_H" >/dev/null
  STARTED_PTR=1
  for _ in $(seq 1 20); do [ -S "$VM_PTR_SOCK" ] && break; sleep 0.1; done
fi

if [ -n "$STAGE" ]; then
  QS_BIN="$STAGE/usr/bin/quickshell"
  SHELL_PATH="$STAGE/usr/share/ambrosia/shell"
  START_BIN="$STAGE/usr/bin/startambrosia"
  export PATH="$STAGE/usr/bin:$STAGE/usr/lib/ambrosia:$PATH"
  export QT_PLUGIN_PATH="$STAGE/usr/lib/qt6/plugins:/usr/lib/qt6/plugins"
  export QML_IMPORT_PATH="$STAGE/usr/lib/qt6/qml:/usr/lib/qt6/qml"
  export QML2_IMPORT_PATH="$QML_IMPORT_PATH"
  export XDG_DATA_DIRS="$STAGE/usr/share:/usr/local/share:/usr/share"
  export XDG_CONFIG_DIRS="$STAGE/etc/xdg/ambrosia:/etc/xdg"
  export AMBROSIA_SHELL="$SHELL_PATH"
  export AMBROSIA_WALLPAPERS="$STAGE/usr/share/ambrosia/wallpapers"
else
  QS_BIN="/usr/bin/quickshell"
  SHELL_PATH="/usr/share/ambrosia/shell"
  START_BIN="/usr/bin/startambrosia"
  export AMBROSIA_SHELL="$SHELL_PATH"
fi

if [ "$ATTACH" = "0" ]; then
  if [ -n "$STAGE" ]; then
    # Stage systemd user units temporarily so startplasma-wayland launches our staged ambrosia-shell
    REPO_SESSION="$HOME/ambrosia/session"
    mkdir -p "$HOME/.config/systemd/user/plasma-core.target.wants" \
             "$HOME/.config/systemd/user/plasma-plasmashell.service.d" \
             "$HOME/.config/systemd/user/plasma-polkit-agent.service.d" \
             "$HOME/.config/systemd/user/plasma-ksplash.service.d"
    sed "s|/usr/bin/quickshell|$QS_BIN|g; s|/usr/share/ambrosia/shell|$SHELL_PATH|g" \
      "$REPO_SESSION/ambrosia-shell.service" > "$HOME/.config/systemd/user/ambrosia-shell.service"
    ln -sfn ../ambrosia-shell.service "$HOME/.config/systemd/user/plasma-core.target.wants/ambrosia-shell.service"
    cp -f "$REPO_SESSION/plasmashell.conf" "$HOME/.config/systemd/user/plasma-plasmashell.service.d/ambrosia.conf"
    cp -f "$REPO_SESSION/plasma-polkit-agent.conf" "$HOME/.config/systemd/user/plasma-polkit-agent.service.d/ambrosia.conf"
    cp -f "$REPO_SESSION/ksplash.conf" "$HOME/.config/systemd/user/plasma-ksplash.service.d/ambrosia.conf"
    STAGED_UNITS=1
    systemctl --user daemon-reload
    systemctl --user set-environment \
      "PATH=$PATH" \
      "QT_PLUGIN_PATH=$QT_PLUGIN_PATH" \
      "QML_IMPORT_PATH=$QML_IMPORT_PATH" \
      "QML2_IMPORT_PATH=$QML2_IMPORT_PATH" \
      "XDG_DATA_DIRS=$XDG_DATA_DIRS" \
      "XDG_CONFIG_DIRS=$XDG_CONFIG_DIRS" \
      "AMBROSIA_SHELL=$AMBROSIA_SHELL" \
      "AMBROSIA_WALLPAPERS=$AMBROSIA_WALLPAPERS" \
      "KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1" \
      "QT_FORCE_STDERR_LOGGING=1" \
      "LANG=$LANG" "LC_ALL=$LC_ALL" "LC_MESSAGES=$LC_MESSAGES"
  else
    systemctl --user set-environment \
      "KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1" \
      "QT_FORCE_STDERR_LOGGING=1" \
      "LANG=$LANG" "LC_ALL=$LC_ALL" "LC_MESSAGES=$LC_MESSAGES"
  fi

  sudo systemctl stop ambrosia-vm-session.service getty@tty1.service 2>/dev/null || true
  sudo systemctl reset-failed ambrosia-vm-session.service 2>/dev/null || true
  systemctl --user stop --job-mode=replace-irreversibly graphical-session.target plasma-workspace.target plasma-workspace-wayland.target ambrosia-shell.service plasma-kwin_wayland.service ambrosia-menuview.service 2>/dev/null || true
  systemctl --user unset-environment WAYLAND_DISPLAY DISPLAY 2>/dev/null || true
  systemctl --user reset-failed 2>/dev/null || true
  # Wait for logind to release the previous tty1 session so KWin gets DRM master.
  for _ in $(seq 1 25); do
    loginctl list-sessions --no-legend 2>/dev/null | grep -q 'tty1' || break
    sleep 0.2
  done
  sudo chvt 1 2>/dev/null || true
  sleep 0.4

  echo "[vm-shot] starting real Ambrosia session via $START_BIN on tty1 (${SCR_W}x${SCR_H})"
  UNIT_ARGS=(
    --unit=ambrosia-vm-session
    -p "User=$USER_NAME"
    -p PAMName=login
    -p TTYPath=/dev/tty1
    -p StandardInput=tty
    -p StandardOutput=journal
    -p StandardError=journal
    -p UtmpIdentifier=tty1
    -p Environment=XDG_SESSION_TYPE=wayland
    -p Environment=XDG_SEAT=seat0
    -p Environment=XDG_VTNR=1
    -p "Environment=LANG=$LANG"
    -p "Environment=LC_ALL=$LC_ALL"
    -p "Environment=LC_MESSAGES=$LC_MESSAGES"
    -p Environment=KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1
  )
  if [ -n "$STAGE" ]; then
    UNIT_ARGS+=(
      -p "Environment=PATH=$PATH"
      -p "Environment=XDG_CONFIG_DIRS=$XDG_CONFIG_DIRS"
      -p "Environment=XDG_DATA_DIRS=$XDG_DATA_DIRS"
    )
  fi
  sudo systemd-run "${UNIT_ARGS[@]}" /bin/sh "$START_BIN" >/dev/null
  STARTED_SESSION=1
else
  echo "[vm-shot] attaching to running KWin/Ambrosia session (${SCR_W}x${SCR_H})"
fi

# Wait for KWin Wayland socket + ambrosia-shell Quickshell IPC
WAYLAND_DISPLAY=""
READY=0
for i in $(seq 1 45); do
  WD="$(systemctl --user show-environment 2>/dev/null | awk -F= '/^WAYLAND_DISPLAY=/{print $2}' | head -n1 || true)"
  if [ -z "$WD" ]; then
    WD="$(ls "$XDG_RUNTIME_DIR"/wayland-* 2>/dev/null | grep -v '\.lock$' | head -n1 | xargs -r basename || true)"
  fi
  if [ -n "$WD" ] && [ -S "$XDG_RUNTIME_DIR/$WD" ]; then
    if WAYLAND_DISPLAY="$WD" "$QS_BIN" ipc --path "$SHELL_PATH" show >/dev/null 2>&1; then
      WAYLAND_DISPLAY="$WD"
      READY=1
      echo "[vm-shot] KWin ($WAYLAND_DISPLAY) + ambrosia-shell ready in ${i}s"
      break
    fi
  fi
  sleep 1
done

if [ "$READY" != "1" ]; then
  echo "[vm-shot] ERROR: KWin/ambrosia-shell did not become ready within 45s" >&2
  journalctl --user -u plasma-kwin_wayland.service -u ambrosia-shell.service --since "$START_TS" --no-pager -n 40 >&2 || true
  exit 1
fi

export WAYLAND_DISPLAY
export QT_QPA_PLATFORM=wayland
export QT_QPA_PLATFORMTHEME=kde
export XDG_CURRENT_DESKTOP=KDE
export XDG_SESSION_DESKTOP=ambrosia
export OUT

APP_PID=""
if [ ${#APP_CMD[@]} -gt 0 ]; then
  "${APP_CMD[@]}" >"$TMP_DIR/app.log" 2>&1 &
  APP_PID=$!
fi

# Source helper functions & run user script or wait
# shellcheck source=/dev/null
source "$TMP_DIR/vm-helpers.sh"
if [ -n "$SCRIPT" ]; then
  eval "$SCRIPT"
else
  sleep "$WAIT_SEC"
fi

if [ -n "$OUT" ] && [ ! -s "$OUT" ]; then
  vm_shot "$OUT"
fi

[ -n "$APP_PID" ] && kill "$APP_PID" 2>/dev/null || true

if [ -n "$OUT" ] && [ -f "$OUT" ]; then
  echo "[vm-shot] saved $OUT ($(stat -c%s "$OUT") bytes)"
fi

if [ -n "$LOG_FILE" ]; then
  {
    echo "=== KWin supportInformation ==="
    qdbus6 org.kde.KWin /KWin supportInformation 2>&1 | grep -iE "Compositing|OpenGL|Renderer|plugin:|theme:" | head -n 20 || true
    echo "=== KWin loadedEffects ==="
    qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.loadedEffects 2>&1 | tr '\n' ' '; echo ""
    echo "=== ambrosia-shell.service journal ==="
    journalctl --user -u ambrosia-shell.service --since "$START_TS" --no-pager || true
    if [ -s "$TMP_DIR/app.log" ]; then
      echo "=== app stderr ==="
      cat "$TMP_DIR/app.log"
    fi
  } > "$LOG_FILE"
fi
