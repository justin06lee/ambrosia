#!/usr/bin/env bash
# Runs the newest installer image (out/iso/) in a headless QEMU VM, for
# testing without a spare machine. State lives in out/vm/.
#
#   tools/vm.sh live          boot the image into the live desktop
#   tools/vm.sh install       erase the VM's disk and install unattended
#                             (ambrosia.autoinstall); the VM powers off when done
#   tools/vm.sh installed     boot what the VM installed (more QEMU options may follow)
#   tools/vm.sh shot out.png  screenshot the running VM
#   tools/vm.sh key ctrl-alt-f2 ...   press keys (QEMU sendkey names)
#   tools/vm.sh type 'ls ~'   type text (US layout); end with a newline to press enter
#   tools/vm.sh stop          power the VM off
# VM_FIRMWARE=bios makes it a BIOS machine (SeaBIOS) instead of a UEFI one
# (OVMF), with a disk of its own (disk-bios.qcow2): `live` then shows the
# image's BIOS boot menu, `install` installs the BIOS way and `installed`
# boots that.
# The VM's SSH port is forwarded to port 10022 on this machine (2222 is makima's).
# Needs qemu-base, qemu-hw-display-virtio-vga and -virtio-gpu (without it
# virtio-vga segfaults), edk2-ovmf and socat. VM_MEM, VM_CPUS and VM_DISK size it
# down or point it at an overlay, on a host with other work to protect.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
vm="$root/out/vm"
monitor="$vm/monitor.sock"
firmware=${VM_FIRMWARE:-uefi}
case $firmware in
  uefi) own_disk=$vm/disk.qcow2 ;;
  bios) own_disk=$vm/disk-bios.qcow2 ;;
  *) echo "vm: VM_FIRMWARE is uefi or bios" >&2; exit 1 ;;
esac
disk=${VM_DISK:-$own_disk}
mkdir -p "$vm"

hmp() { printf '%s\n' "$*" | socat - "UNIX-CONNECT:$monitor" >/dev/null; }
running() { [[ -S "$monitor" ]] && hmp info status 2>/dev/null; }

boot() {
  running && { echo "vm: already running (tools/vm.sh stop)" >&2; exit 1; }
  [[ -f "$disk" ]] || qemu-img create -q -f qcow2 "$disk" 40G
  local flash=()
  if [[ $firmware == uefi ]]; then
    [[ -f "$vm/vars.fd" ]] || cp /usr/share/edk2/x64/OVMF_VARS.4m.fd "$vm/vars.fd"
    flash=(-drive "if=pflash,format=raw,readonly=on,file=/usr/share/edk2/x64/OVMF_CODE.4m.fd"
      -drive "if=pflash,format=raw,file=$vm/vars.fd")
  fi
  rm -f "$monitor"
  qemu-system-x86_64 -enable-kvm -machine q35 -cpu host -smp "${VM_CPUS:-4}" -m "${VM_MEM:-6G}" \
    "${flash[@]}" \
    -drive file="$disk",if=virtio,format=qcow2 \
    -device virtio-vga,xres=1920,yres=1200 -display none \
    -nic user,model=virtio-net-pci,hostfwd=tcp::10022-:22 \
    -monitor unix:"$monitor",server,nowait \
    -daemonize -pidfile "$vm/qemu.pid" "$@"
}

iso() {
  local f newest=""
  shopt -s nullglob
  for f in "$root"/out/iso/*.iso; do
    if [[ -z "$newest" || "$f" -nt "$newest" ]]; then
      newest=$f
    fi
  done
  shopt -u nullglob
  [[ -n "$newest" ]] || { echo "vm: no image in out/iso (sudo make iso)" >&2; exit 1; }
  echo "$newest"
}

case "${1:-}" in
  live) boot -cdrom "$(iso)" -boot d ;;
  install)
    image=$(iso)
    rm -f "$disk"
    [[ $firmware == bios ]] || rm -f "$vm/vars.fd"
    # Boot the image's kernel directly, to add ambrosia.autoinstall.
    bsdtar -xf "$image" -C "$vm" --strip-components 3 arch/boot/x86_64/vmlinuz-linux arch/boot/x86_64/initramfs-linux.img
    boot -cdrom "$image" -kernel "$vm/vmlinuz-linux" -initrd "$vm/initramfs-linux.img" \
      -append "archisobasedir=arch archisosearchuuid=$(blkid -s UUID -o value "$image") cow_spacesize=4G ambrosia.autoinstall"
    ;;
  installed) shift; boot "$@" ;;
  shot)
    out_path=$(realpath "${2:?usage: tools/vm.sh shot out.png}")
    [[ "$out_path" != *[[:space:]]* ]] || { echo "vm: shot path cannot contain whitespace" >&2; exit 1; }
    hmp "screendump $out_path -f png"
    sleep 1
    ;;
  key) shift; for k in "$@"; do hmp "sendkey $k"; sleep 0.1; done ;;
  type)
    declare -A named=([' ']=spc [$'\n']=ret ['/']=slash ['.']=dot ['-']=minus [',']=comma [';']=semicolon
      ['=']=equal ["'"]=apostrophe ['`']=grave_accent ['\\']=backslash ['[']=bracket_left [']']=bracket_right)
    declare -A shifted=(['_']=minus ['~']=grave_accent ['|']=backslash ['>']=dot ['<']=comma [':']=semicolon
      ['"']=apostrophe ['+']=equal ['?']=slash ['!']=1 ['@']=2 ['#']=3 ['$']=4 ['%']=5 ['^']=6 ['&']=7
      ['*']=8 ['(']=9 [')']=0 ['{']=bracket_left ['}']=bracket_right)
    text=${2:?usage: tools/vm.sh type 'text'}
    for ((i = 0; i < ${#text}; i++)); do
      c=${text:i:1}
      if [[ -n "${named[$c]:-}" ]]; then k=${named[$c]}
      elif [[ -n "${shifted[$c]:-}" ]]; then k=shift-${shifted[$c]}
      elif [[ "$c" =~ [A-Z] ]]; then k=shift-${c,,}
      else k=$c; fi
      hmp "sendkey $k"
      sleep 0.03
    done
    ;;
  stop) hmp quit || true; rm -f "$monitor" ;;
  *) sed -n '2,15p' "$0" >&2; exit 1 ;;
esac
