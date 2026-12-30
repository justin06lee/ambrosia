import { describe, expect, test } from "bun:test";
import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { spawnSync } from "node:child_process";

const ROOT = resolve(import.meta.dir, "../..");
const INSTALL = join(ROOT, "iso/airootfs/usr/local/bin/ambrosia-install");
const INSTALL_SYS = join(ROOT, "iso/airootfs/usr/local/bin/ambrosia-install-system");

describe("ISO installer safety & refusal guards (Round ADP)", () => {
  test("both installer scripts pass bash -n syntax check", () => {
    for (const file of [INSTALL, INSTALL_SYS]) {
      const res = spawnSync("bash", ["-n", file], { encoding: "utf8" });
      expect(res.status, `${file}: ${res.stderr}`).toBe(0);
    }
  });

  test("ambrosia-install-system refuses wrong/system/mounted/read-only/too-small disks BEFORE wipefs or sgdisk", () => {
    const src = readFileSync(INSTALL_SYS, "utf8");
    const wipeIdx = src.indexOf('wipefs --all --force "$disk"');
    const zapIdx = src.indexOf('sgdisk --zap-all "$disk"');
    expect(wipeIdx).toBeGreaterThan(0);
    expect(zapIdx).toBeGreaterThan(wipeIdx);

    // All safety checks must execute strictly BEFORE wipefs/sgdisk.
    const preWipe = src.slice(0, wipeIdx);
    expect(preWipe).toContain('dev_type=$(lsblk -dno TYPE "$canon_disk"');
    expect(preWipe).toContain('refusing to erase non-disk device');
    expect(preWipe).toContain('dev_ro=$(lsblk -dno RO "$canon_disk"');
    expect(preWipe).toContain('refusing to erase read-only disk');
    expect(preWipe).toContain('root_disk=$(parent_disk_of_mount /)');
    expect(preWipe).toContain('live_disk=$(parent_disk_of_mount /run/archiso/bootmnt)');
    expect(preWipe).toContain('refusing to erase the running system disk');
    expect(preWipe).toContain('refusing to erase the live installer disk');
    expect(preWipe).toContain('refusing to erase disk with mounted partitions');
    expect(preWipe).toContain('min_bytes=${AMBROSIA_INSTALL_MIN_BYTES:-8589934592}');
    expect(preWipe).toContain('blockdev --getsize64 "$canon_disk"');
    expect(preWipe).toContain('disk %s is too small');

    // Clean unmount & active child termination on EXIT/INT/TERM interruption.
    expect(src).toContain("trap cleanup EXIT");
    expect(src).toContain("trap 'exit 130' INT");
    expect(src).toContain("trap 'exit 143' TERM");
    expect(src).toContain("kill_tree TERM");
    expect(src).toContain("kill_tree KILL");
    expect(src).toContain("kill_mnt_holders");
    expect(src).toContain('setsid "$@" &');
    expect(src).toContain('wipefs --all --force "$boot" "$root"');
    expect(src).toContain("umount -R /mnt");
    expect(src).toContain('run_interruptible pacstrap "${pacstrap_args[@]}" /mnt');
    // lspci guarded under set -euo pipefail.
    expect(src).toContain("(lspci -mm -d ::0300; lspci -mm -d ::0302) 2>/dev/null || true");
  });

  test("Round AEC: shell/Installer.qml resets cleanly to intro when reopened after a failed install", () => {
    const qml = readFileSync(join(ROOT, "shell/Installer.qml"), "utf8");
    expect(qml).toContain('if (page !== "installing" && (page !== "end" || failed))');
    expect(qml).toContain("failed = false;");
    expect(qml).toContain('page = "intro";');
  });

  test("ambrosia-install disks() excludes running root disk, live disk, mounted disks, and under-minimum disks", () => {
    const src = readFileSync(INSTALL, "utf8");
    const disksStart = src.indexOf("disks() {");
    const disksEnd = src.indexOf("\n}\n", disksStart);
    expect(disksStart).toBeGreaterThan(0);
    const body = src.slice(disksStart, disksEnd);
    expect(body).toContain("parent_disk_of_mount /run/archiso/bootmnt");
    expect(body).toContain("parent_disk_of_mount /");
    expect(body).toContain("lsblk -nlo MOUNTPOINT");
    expect(body).toContain("AMBROSIA_INSTALL_MIN_BYTES:-8589934592");
  });

  test("ambrosia-install run refuses invalid inputs (missing disk, bad username, traversal timezone) without invoking sudo", () => {
    const badInputs = [
      "disk=/tmp/does-not-exist-block\nfullname=A\nuser=tester\nhostname=box\ntimezone=UTC\npassword=pw\nstart\n",
      "disk=/dev/null\nfullname=A\nuser=BAD USER\nhostname=box\ntimezone=UTC\npassword=pw\nstart\n",
      "disk=/dev/null\nfullname=A\nuser=tester\nhostname=box\ntimezone=../etc/passwd\npassword=pw\nstart\n",
      "disk=/dev/null\nfullname=A\nuser=tester\nhostname=box\ntimezone=UTC\npassword=\nstart\n",
    ];
    for (const input of badInputs) {
      const res = spawnSync("bash", [INSTALL, "run"], { input, encoding: "utf8" });
      expect(res.status).toBe(2);
      expect(res.stdout.trim()).toBe("failed");
    }
  });

  test("Round AEL: kill_mnt_holders checks /proc/{cwd,root,exe,fd} only — never /proc/*/cmdline", () => {
    const src = readFileSync(INSTALL_SYS, "utf8");
    const fnStart = src.indexOf("kill_mnt_holders() {");
    const fnEnd = src.indexOf("\n}\n", fnStart);
    expect(fnStart).toBeGreaterThan(0);
    expect(fnEnd).toBeGreaterThan(fnStart);
    const body = src.slice(fnStart, fnEnd + 3);
    const codeOnly = body.split("\n").filter((l) => !l.trim().startsWith("#")).join("\n");
    expect(codeOnly).not.toContain("cmdline");
    expect(codeOnly).toContain("/proc/[0-9]*/cwd");
    expect(codeOnly).toContain("/proc/[0-9]*/root");
    expect(codeOnly).toContain("/proc/[0-9]*/exe");
    expect(codeOnly).toContain("/proc/[0-9]*/fd");
    expect(codeOnly).toContain("-lname");
  });

  test("Round AEM: refuses aarch64 non-UEFI installs BEFORE wipefs/sgdisk outside explicit test opt-in", () => {
    const src = readFileSync(INSTALL_SYS, "utf8");
    const wipeIdx = src.indexOf('wipefs --all --force "$disk"');
    expect(wipeIdx).toBeGreaterThan(0);
    const preWipe = src.slice(0, wipeIdx);
    expect(preWipe).toContain('arch=$(uname -m)');
    expect(preWipe).toContain('[[ "$arch" == aarch64 && "$firmware" != uefi && "${AMBROSIA_INSTALL_ALLOW_NO_BOOTLOADER:-0}" != 1 ]]');
    expect(preWipe).toContain("refusing to install on aarch64 without UEFI firmware");
    const postWipe = src.slice(wipeIdx);
    expect(postWipe).toContain('if [[ "${AMBROSIA_INSTALL_ALLOW_NO_BOOTLOADER:-0}" != 1 ]]; then');
  });

  test("ambrosia-install progress() translates real installer output into monotonic 0..1 progress lines", () => {
    const src = readFileSync(INSTALL, "utf8");
    const start = src.indexOf("progress() {");
    const end = src.indexOf("\n}\n", start) + 3;
    const sample = [
      "\x1b[1mErasing /dev/vdb\x1b[0m",
      "\x1b[1mInstalling Ambrosia\x1b[0m",
      "Packages (2) base-3-2  ambrosia-desktop-0.1.0-1",
      " base-3-2-x86_64 downloading...",
      " ambrosia-desktop-0.1.0-1-any downloading...",
      "(1/2) installing base",
      "(2/2) installing ambrosia-desktop",
      ":: Running post-transaction hooks...",
      "\x1b[1mSetting up ambrosia\x1b[0m",
      "\x1b[1mMaking it bootable\x1b[0m",
      "\x1b[1mDone\x1b[0m",
    ].join("\n") + "\n";

    const res = spawnSync("bash", ["-c", `${src.slice(start, end)}\nprogress`], {
      input: sample,
      encoding: "utf8",
    });
    expect(res.status, res.stderr).toBe(0);
    const lines = res.stdout.trim().split("\n");
    expect(lines.length).toBeGreaterThanOrEqual(9);
    const fracs = lines.map((l) => Number(l.split(" ")[1]));
    for (let i = 1; i < fracs.length; i++) {
      expect(fracs[i]).toBeGreaterThanOrEqual(fracs[i - 1]!);
    }
    expect(fracs[0]).toBeCloseTo(0.01, 2);
    expect(fracs[fracs.length - 1]).toBe(1);
  });
});
