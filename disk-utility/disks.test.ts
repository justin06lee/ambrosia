import { describe, expect, test } from "bun:test";
import * as Disks from "./qml/disks.mjs";

const B = "/org/freedesktop/UDisks2/block_devices/";
const D = "/org/freedesktop/UDisks2/drives/";

const block = (name: string, more: object = {}) => ({
    path: B + name, device: "/dev/" + name, drive: "", size: 0, usage: "", type: "", version: "", label: "", uuid: "",
    readOnly: false, hintIgnore: false, backing: "", mounts: [] as string[], total: 0, free: 0, available: 0,
    partitioned: false, table: "", partition: false, number: 0, partName: "", partType: "", partTable: "", offset: 0, container: false,
    loop: false, backingFile: "", encrypted: false, cleartext: "", swapActive: false, held: false, ...more,
});
const drive = (name: string, more: object = {}) => ({
    path: D + name, model: name, vendor: "", serial: "", revision: "", size: 0, bus: "", removable: false, mediaRemovable: false,
    ejectable: false, canPowerOff: false, optical: false, rotation: -1, mediaAvailable: true, smart: "unsupported", ...more,
});

// The test VM's own disk (read from UDisks2 there), a USB stick with one
// FAT volume mounted, a disk image holding an ISO, an encrypted stick
// (locked), and an empty optical drive.
const drives = [
    drive("VirtIO_Disk", { model: "VirtIO Disk", size: 42949672960 }),
    drive("stick", { vendor: "SanDisk", model: "Ultra", size: 32e9, bus: "usb", removable: true, mediaRemovable: true, canPowerOff: true, serial: "4C53" }),
    drive("vault", { vendor: "Kingston", model: "DataTraveler", size: 16e9, bus: "usb", removable: true, canPowerOff: true }),
    drive("dvd", { model: "QEMU DVD-ROM", optical: true, mediaAvailable: false, mediaRemovable: true }),
];
const blocks = [
    block("sr0", { drive: D + "dvd", size: 0 }),
    block("vda", { drive: D + "VirtIO_Disk", size: 42949672960, partitioned: true, table: "gpt" }),
    block("vda1", { drive: D + "VirtIO_Disk", size: 1073741824, usage: "filesystem", type: "vfat", version: "FAT32", label: "EFI", hintIgnore: true,
                    mounts: ["/boot"], total: 1071624192, free: 900e6, available: 900e6, partition: true, number: 1, partName: "EFI", partTable: B + "vda", offset: 1048576 }),
    block("vda2", { drive: D + "VirtIO_Disk", size: 41874882560, usage: "filesystem", type: "ext4", version: "1.0", label: "Ambrosia", uuid: "0bb60301",
                    mounts: ["/"], total: 41e9, free: 30e9, available: 28e9, partition: true, number: 2, partTable: B + "vda", offset: 1074790400 }),
    block("sdb", { drive: D + "stick", size: 32e9, partitioned: true, table: "dos" }),
    block("sdb1", { drive: D + "stick", size: 31.9e9, usage: "filesystem", type: "vfat", version: "FAT32", label: "PHOTOS",
                    mounts: ["/run/media/mina/PHOTOS"], total: 31.8e9, free: 20e9, available: 20e9, partition: true, number: 1, partTable: B + "sdb", offset: 1048576 }),
    block("sdc", { drive: D + "vault", size: 16e9, usage: "crypto", type: "crypto_LUKS", encrypted: true }),
    block("loop0", { size: 2.5e9, usage: "filesystem", type: "iso9660", label: "ARCH_202611", readOnly: true, loop: true, backingFile: "/home/mina/Downloads/arch.iso",
                     mounts: ["/run/media/mina/ARCH_202611"], total: 2.5e9, free: 0, available: 0 }),
    block("loop1", { size: 0, loop: true }),
    block("zram0", { size: 4e9, usage: "other", type: "swap", swapActive: true }),
];
const all = Disks.model(blocks, drives);

describe("sizes", () => {
    test("as a Mac writes them", () => {
        expect(Disks.sizeText(245107195904)).toBe("245.11 GB");
        expect(Disks.sizeText(999995129856)).toBe("1 TB");
        expect(Disks.sizeText(251000193024)).toBe("251 GB");
        expect(Disks.sizeText(524288000)).toBe("524.3 MB");
        expect(Disks.sizeText(207100000)).toBe("207.1 MB");
        expect(Disks.sizeText(5368709120)).toBe("5.37 GB");
        expect(Disks.sizeText(4096)).toBe("4 KB");
        expect(Disks.sizeText(0)).toBe("Zero KB");
        expect(Disks.sizeText(512)).toBe("512 bytes");
    });
    test("bytes with their thousands", () => {
        expect(Disks.bytesText(999995129856)).toBe("999,995,129,856");
        expect(Disks.bytesText(0)).toBe("0");
        expect(Disks.bytesText(1000)).toBe("1,000");
    });
});

describe("the model", () => {
    test("disks in order: internal, external, images; no empty drive, no unused loop", () => {
        expect(all.disks.map(disk => [disk.section, disk.name])).toEqual([
            ["internal", "VirtIO Disk Media"],
            ["external", "SanDisk Ultra Media"],
            ["external", "Kingston DataTraveler Media"],
            ["image", "Disk Image Media"],
        ]);
    });
    test("the EFI partition is a part, not a listed volume", () => {
        const disk = all.disks[0];
        expect(disk.parts.map(part => part.name)).toEqual(["EFI", "Ambrosia"]);
        expect(disk.volumes.map(part => part.name)).toEqual(["Ambrosia"]);
        expect(disk.system).toBe(true);
    });
    test("a disk with no partition map is one volume, under its own key", () => {
        const image = all.disks[3];
        expect(image.volumes.length).toBe(1);
        expect(image.volumes[0].key).toBe(B + "loop0#whole");
        expect(Disks.find(all, B + "loop0").kind).toBe("disk");
        expect(Disks.find(all, B + "loop0#whole").kind).toBe("volume");
    });
    test("an encrypted volume: locked until its inside is there", () => {
        const locked = Disks.find(all, B + "sdc#whole");
        expect(locked.locked).toBe(true);
        expect(locked.name).toBe("Untitled");
        const opened = Disks.model(blocks.concat([block("dm-0", { size: 15.9e9, usage: "filesystem", type: "ext4", label: "Vault", backing: B + "sdc", mounts: ["/run/media/mina/Vault"], total: 15e9, free: 14e9, available: 13e9 })]), drives);
        const vault = Disks.find(opened, B + "sdc#whole");
        expect(vault.locked).toBe(false);
        expect(vault.name).toBe("Vault");
        expect(vault.fs.path).toBe(B + "dm-0");
        expect(vault.mounted).toBe(true);
        expect(Disks.page(opened, vault, "").subtitle).toBe("USB External Physical Volume • ext4 (Encrypted)");
        expect(Disks.unlockedOn(opened, vault)).toEqual([B + "sdc"]);
        expect(Disks.mountedOn(opened, vault)).toEqual([B + "dm-0"]);
        // The inside is not a disk of its own.
        expect(opened.disks.length).toBe(4);
    });
    test("a logical volume stands alone among the internal ones", () => {
        const lvm = Disks.model([block("dm-3", { size: 100e9, usage: "filesystem", type: "xfs", label: "data", mounts: ["/srv"], total: 99e9, free: 50e9, available: 50e9 })], []);
        expect(Disks.sidebar(lvm, true, [])).toEqual([{ key: "internal", title: "Internal", rows: [
            { key: B + "dm-3", level: 0, name: "data", glyph: "volume", dim: false, eject: false, children: false, shut: false }] }]);
        expect(Disks.page(lvm, Disks.find(lvm, B + "dm-3"), "").subtitle).toBe("Logical Volume • XFS");
    });
    test("Thunderbolt external drives and ZFS/Bcachefs/RAID names are recognized", () => {
        const tb = drive("tb_ssd", { vendor: "OWC", model: "Envoy Pro", size: 2e12, bus: "thunderbolt", canPowerOff: true });
        const tbModel = Disks.model([block("nvme1n1", { drive: D + "tb_ssd", size: 2e12, usage: "filesystem", type: "bcachefs", label: "Scratch" })], [tb]);
        expect(tbModel.disks[0].section).toBe("external");
        expect(Disks.connection(tb, "/dev/nvme1n1")).toBe("Thunderbolt");
        expect(Disks.connection(null, "/dev/md0")).toBe("RAID");
        expect(Disks.fsName("zfs_member", "")).toBe("ZFS");
        expect(Disks.fsName("bcachefs", "")).toBe("Bcachefs");
    });
});

describe("the sidebar", () => {
    test("only volumes", () => {
        const sections = Disks.sidebar(all, false, []);
        expect(sections.map(section => section.title)).toEqual(["Internal", "External", "Disk Images"]);
        expect(sections[0].rows.map(row => [row.level, row.name])).toEqual([[0, "Ambrosia"]]);
        expect(sections[1].rows.map(row => [row.level, row.name, row.dim, row.eject, row.glyph])).toEqual([
            [0, "PHOTOS", false, true, "volume"], [0, "Untitled", true, false, "volumeLocked"]]);
        expect(sections[2].rows.map(row => [row.level, row.name, row.eject])).toEqual([[0, "ARCH_202611", true]]);
    });
    test("all devices, and one shut", () => {
        const sections = Disks.sidebar(all, true, [B + "sdb"]);
        expect(sections[0].rows.map(row => [row.level, row.name, row.eject])).toEqual([[0, "VirtIO Disk Media", false], [1, "Ambrosia", false]]);
        expect(sections[1].rows.map(row => [row.level, row.name, row.shut])).toEqual([
            [0, "SanDisk Ultra Media", true], [0, "Kingston DataTraveler Media", false], [1, "Untitled", false]]);
    });
    test("a disk with nothing on it is listed itself", () => {
        const blank = Disks.model([block("sdd", { drive: D + "stick", size: 32e9 })], drives);
        const sections = Disks.sidebar(blank, false, []);
        expect(sections[0].rows.map(row => row.name)).toEqual(["SanDisk Ultra Media"]);
        expect(Disks.page(blank, blank.disks[0], "").subtitle).toBe("USB External Physical Disk • Uninitialized");
        expect(Disks.page(blank, blank.disks[0], "").bar.map(part => part.name)).toEqual(["Uninitialized"]);
    });
    test("what is chosen first: the volume the system runs from", () => {
        expect(Disks.first(all, false)).toBe(B + "vda2");
        expect(Disks.first(Disks.model([], []), false)).toBe("");
    });
});

describe("a page", () => {
    test("the system's volume", () => {
        const page = Disks.page(all, Disks.find(all, B + "vda2"), "Arch Linux");
        expect(page.title).toBe("Ambrosia");
        expect(page.subtitle).toBe("VirtIO Internal Physical Volume • ext4");
        expect(page.third).toBe("Arch Linux");
        expect(page.capacity).toBe("41.87 GB");
        expect(page.bar.map(part => [part.name, part.text])).toEqual([["Used", "11.87 GB"], ["Free", "30 GB"]]);
        expect(page.left).toEqual([["Mount Point:", "/"], ["Capacity:", "41.87 GB"], ["Available:", "28 GB"], ["Used:", "11.87 GB"]]);
        expect(page.right).toEqual([["Type:", "VirtIO Internal Physical Volume"], ["Owners:", "Enabled"], ["Connection:", "VirtIO"], ["Device:", "vda2"]]);
    });
    test("a disk: its parts along the bar", () => {
        const page = Disks.page(all, Disks.find(all, B + "vda"), "");
        expect(page.title).toBe("VirtIO Disk Media");
        expect(page.subtitle).toBe("VirtIO Internal Physical Disk • GUID Partition Map");
        expect(page.bar.map(part => [part.name, part.color, part.text])).toEqual([["EFI", "blue", "1.07 GB"], ["Ambrosia", "red", "41.87 GB"]]);
        expect(page.left[2]).toEqual(["Partition Map:", "GUID Partition Map"]);
        expect(page.right).toEqual([["Capacity:", "42.95 GB"], ["Child count:", "2"], ["Type:", "Disk"], ["Device:", "vda"]]);
    });
    test("a read-only image and a volume not mounted", () => {
        const image = Disks.page(all, Disks.find(all, B + "loop0#whole"), "");
        expect(image.subtitle).toBe("Disk Image Volume • ISO 9660");
        expect(image.left[0]).toEqual(["Mount Point (Read-Only):", "/run/media/mina/ARCH_202611"]);
        expect(image.right[1]).toEqual(["Owners:", "Disabled"]);
        const locked = Disks.page(all, Disks.find(all, B + "sdc#whole"), "");
        expect(locked.subtitle).toBe("USB External Physical Volume • Encrypted");
        expect(locked.left).toEqual([["Mount Point:", "Not Mounted"], ["Capacity:", "16 GB"], ["Available:", "Zero KB"], ["Used:", "--"]]);
        expect(Disks.page(all, Disks.find(all, B + "loop0"), "").left[3]).toEqual(["Image Path:", "/home/mina/Downloads/arch.iso"]);
    });
});

describe("what may be done", () => {
    const checkable = ["ext4", "vfat"];
    test("nothing to what the system runs from", () => {
        expect(Disks.can(all, Disks.find(all, B + "vda2"), checkable)).toEqual({ firstAid: false, erase: false, mount: false, mountLabel: "Unmount", eject: false, info: true, rename: false });
        expect(Disks.can(all, Disks.find(all, B + "vda"), checkable).erase).toBe(false);
    });
    test("a stick's volume: all of it", () => {
        expect(Disks.can(all, Disks.find(all, B + "sdb1"), checkable)).toEqual({ firstAid: true, erase: true, mount: true, mountLabel: "Unmount", eject: true, info: true, rename: false });
        expect(Disks.can(all, Disks.find(all, B + "sdb"), checkable)).toEqual({ firstAid: false, erase: true, mount: true, mountLabel: "Unmount", eject: true, info: true, rename: false });
    });
    test("no First Aid without a checker, none for a locked volume; a read-only image isn't erased", () => {
        expect(Disks.can(all, Disks.find(all, B + "sdb1"), ["ext4"]).firstAid).toBe(false);
        expect(Disks.can(all, Disks.find(all, B + "sdc#whole"), checkable).firstAid).toBe(false);
        expect(Disks.can(all, Disks.find(all, B + "sdc#whole"), checkable).mountLabel).toBe("Mount");
        expect(Disks.can(all, Disks.find(all, B + "loop0#whole"), checkable).erase).toBe(false);
        expect(Disks.can(all, null, checkable).info).toBe(false);
    });
    test("nothing to a disk something else stands on, though it shows no mount point", () => {
        const checkable = ["ext4", "btrfs"];
        const second = drive("second", { model: "Data", size: 500e9 });
        // LVM: a partition and a whole disk as physical volumes, the logical volume mounted at /home.
        const lvm = Disks.model([
            block("sdb", { drive: D + "second", size: 500e9, partitioned: true, table: "gpt" }),
            block("sdb1", { drive: D + "second", size: 499e9, usage: "raid", type: "LVM2_member", partition: true, number: 1, partTable: B + "sdb", offset: 1048576, held: true }),
            block("sdc", { drive: D + "stick", size: 32e9, usage: "raid", type: "LVM2_member", held: true }),
            block("dm-1", { size: 400e9, usage: "filesystem", type: "ext4", label: "home", mounts: ["/home"], total: 399e9, free: 100e9, available: 100e9 }),
        ], drives.concat([second]));
        expect(Disks.can(lvm, Disks.find(lvm, B + "sdb"), checkable).erase).toBe(false);
        expect(Disks.can(lvm, Disks.find(lvm, B + "sdc"), checkable)).toEqual({ firstAid: false, erase: false, mount: false, mountLabel: "Mount", eject: false, info: true, rename: false });
        // The same physical volume with nothing standing on it may go.
        const stale = Disks.model([block("sdb", { drive: D + "second", size: 500e9, partitioned: true, table: "gpt" }),
            block("sdb1", { drive: D + "second", size: 499e9, usage: "raid", type: "LVM2_member", partition: true, number: 1, partTable: B + "sdb", offset: 1048576 })], [second]);
        expect(Disks.can(stale, Disks.find(stale, B + "sdb"), checkable).erase).toBe(true);
        // An encrypted partition opened, a physical volume inside it.
        const sealed = Disks.model([
            block("sdb", { drive: D + "second", size: 500e9, partitioned: true, table: "gpt" }),
            block("sdb1", { drive: D + "second", size: 499e9, usage: "crypto", type: "crypto_LUKS", encrypted: true, partition: true, number: 1, partTable: B + "sdb", offset: 1048576, held: true }),
            block("dm-0", { size: 499e9, usage: "raid", type: "LVM2_member", backing: B + "sdb1", held: true }),
        ], [second]);
        expect(Disks.find(sealed, B + "sdb1").system).toBe(true);
        expect(Disks.can(sealed, Disks.find(sealed, B + "sdb1"), checkable).erase).toBe(false);
        // Btrfs over two disks, mounted from the first; a ZFS pool's member.
        const many = Disks.model([
            block("vda", { drive: D + "VirtIO_Disk", size: 40e9, usage: "filesystem", type: "btrfs", uuid: "aa-bb", label: "pool", mounts: ["/"], total: 80e9, free: 40e9, available: 40e9 }),
            block("sdb", { drive: D + "second", size: 40e9, usage: "filesystem", type: "btrfs", uuid: "aa-bb", label: "pool" }),
            block("sdc", { drive: D + "stick", size: 32e9, partitioned: true, table: "gpt" }),
            block("sdc1", { drive: D + "stick", size: 31e9, usage: "filesystem", type: "zfs_member", label: "tank", partition: true, number: 1, partTable: B + "sdc", offset: 1048576 }),
        ], drives.concat([second]));
        expect(Disks.can(many, Disks.find(many, B + "sdb#whole"), checkable)).toEqual({ firstAid: false, erase: false, mount: false, mountLabel: "Mount", eject: false, info: true, rename: false });
        expect(Disks.can(many, Disks.find(many, B + "sdb"), checkable).erase).toBe(false);
        expect(Disks.can(many, Disks.find(many, B + "sdc1"), checkable).erase).toBe(false);
        expect(Disks.can(many, Disks.find(many, B + "sdc"), checkable).eject).toBe(false);
    });
    test("where a system mount is", () => {
        expect(Disks.systemMount("/")).toBe(true);
        expect(Disks.systemMount("/home")).toBe(true);
        expect(Disks.systemMount("/run/media/mina/T7")).toBe(false);
        expect(Disks.systemMount("/mnt/usb")).toBe(false);
    });
});

describe("erasing", () => {
    test("the formats this computer can make, in order", () => {
        expect(Disks.eraseFormats(["vfat", "ext4", "ext2", "nilfs2"]).map(format => format.name)).toEqual(["ext4", "MS-DOS (FAT)"]);
    });
    test("a name each file system can carry", () => {
        expect(Disks.labelFor("vfat", "My Photos 2026")).toBe("MY PHOTOS 2");
        expect(Disks.labelFor("vfat", "a.b:c")).toBe("ABC");
        expect(Disks.labelFor("ext4", "A name far too long for it")).toBe("A name far too l");
        expect(Disks.labelFor("exfat", "  Untitled ")).toBe("Untitled");
        expect(Disks.labelFor("ext4", "ééééééééé")).toBe("éééééééé");
    });
});

describe("the Info window", () => {
    test("a volume's rows", () => {
        const rows = Disks.info(all, Disks.find(all, B + "sdb1"));
        const told = Object.fromEntries(rows);
        expect(rows[0]).toEqual(["Volume name", "PHOTOS"]);
        expect(told["Volume type"]).toBe("USB External Physical Volume");
        expect(told["Device node"]).toBe("/dev/sdb1");
        expect(told["File system"]).toBe("MS-DOS (FAT32)");
        expect(told["Volume capacity"]).toBe("31,900,000,000");
        expect(told["Owners enabled"]).toBe("No");
        expect(told["Ejectable"]).toBe("Yes");
        expect(told["Parent disks"]).toBe("sdb");
    });
    test("a disk's rows", () => {
        const told = Object.fromEntries(Disks.info(all, Disks.find(all, B + "sdb")));
        expect(told["Media name"]).toBe("SanDisk Ultra Media");
        expect(told["Partition map"]).toBe("Master Boot Record");
        expect(told["Serial number"]).toBe("4C53");
    });
});

describe("a new blank image", () => {
    const sectors = (bytes: number) => Math.ceil(bytes / 512) * 512;
    test("a size as typed, in a Mac's units", () => {
        expect(Disks.parseSize("100 MB")).toBe(sectors(100e6));
        expect(Disks.parseSize("100")).toBe(sectors(100e6));
        expect(Disks.parseSize("1.5 gb")).toBe(sectors(1.5e9));
        expect(Disks.parseSize("1,5G")).toBe(sectors(1.5e9));
        expect(Disks.parseSize("512k")).toBe(sectors(512e3));
        expect(Disks.parseSize("2 TB")).toBe(sectors(2e12));
        expect(Disks.parseSize(" 64MiB ")).toBe(sectors(64e6));
        // Whole sectors.
        expect(Disks.parseSize("0.0001 MB")).toBe(512);
        expect(Disks.parseSize("")).toBe(0);
        expect(Disks.parseSize("big")).toBe(0);
        expect(Disks.parseSize("0")).toBe(0);
        expect(Disks.parseSize("-5 MB")).toBe(0);
    });
    test("the file it is saved as", () => {
        expect(Disks.imageFile("Untitled")).toBe("Untitled.img");
        expect(Disks.imageFile(" Backup.IMG ")).toBe("Backup.IMG");
        expect(Disks.imageFile("a/b")).toBe("a:b.img");
        expect(Disks.imageFile("old.dmg")).toBe("old.dmg");
        expect(Disks.imageFile("  ")).toBe("");
        expect(Disks.imageFile("..")).toBe("");
    });
    test("what stands in the way", () => {
        expect(Disks.imageTrouble("ext4", "gpt", 100e6, 5e9)).toBe("");
        expect(Disks.imageTrouble("ext4", "gpt", 0, 5e9)).toBe("Enter a size, such as 100 MB.");
        expect(Disks.imageTrouble("xfs", "", 100e6, 5e9)).toBe("XFS needs at least 310 MB.");
        expect(Disks.imageTrouble("btrfs", "gpt", 100e6, 5e9)).toBe("Btrfs needs at least 123 MB.");
        expect(Disks.imageTrouble("vfat", "", 2e6, 5e9)).toBe("");
        expect(Disks.imageTrouble("exfat", "", 10e9, 5e9)).toBe("There isn’t enough room there: 5 GB available.");
        // Room not known: nothing said of it.
        expect(Disks.imageTrouble("exfat", "", 10e9, -1)).toBe("");
    });
});

describe("renaming", () => {
    const named = (more: object) => Disks.model([
        block("sdb", { drive: D + "stick", size: 32e9, partitioned: true, table: "dos" }),
        block("sdb1", { drive: D + "stick", size: 31.9e9, usage: "filesystem", type: "vfat", label: "PHOTOS", filesystem: true,
                        mounts: ["/run/media/mina/PHOTOS"], partition: true, number: 1, partTable: B + "sdb", ...more }),
    ], drives);
    const may = (more: object = {}) => {
        const made = named(more);
        return Disks.can(made, Disks.find(made, B + "sdb1"), []).rename;
    };
    test("a volume that is ours to write", () => {
        expect(may()).toBe(true);
        expect(may({ mounts: [] })).toBe(true);
    });
    test("not the system's, a read-only one, or one whose name is part of it", () => {
        expect(may({ mounts: ["/boot"] })).toBe(false);
        expect(may({ readOnly: true })).toBe(false);
        expect(may({ mountedReadOnly: true })).toBe(false);
        expect(may({ type: "iso9660" })).toBe(false);
        expect(may({ filesystem: false })).toBe(false);
    });
    test("not a disk, and not a volume still locked", () => {
        const made = named({});
        expect(Disks.can(made, Disks.find(made, B + "sdb"), []).rename).toBe(false);
        expect(Disks.can(all, Disks.find(all, B + "sdc#whole"), []).rename).toBe(false);
    });
});

describe("image from folder, resize, and convert helpers", () => {
    test("computes default output paths by format and mode", () => {
        expect(Disks.imageOutputPath("/home/mina/Project/", "read-only", false)).toBe("/home/mina/Project.iso");
        expect(Disks.imageOutputPath("/home/mina/Project", "compressed", false)).toBe("/home/mina/Project.sqsh");
        expect(Disks.imageOutputPath("/home/mina/Project", "read/write", false)).toBe("/home/mina/Project.img");
        expect(Disks.imageOutputPath("/home/mina/Backup.img", "compressed", true)).toBe("/home/mina/Backup-converted.img.zst");
        expect(Disks.imageOutputPath("/home/mina/Backup.img.zst", "read/write", true)).toBe("/home/mina/Backup-converted.img");
    });
    test("converts resize sizes to sector-aligned bytes and resolves loop backing paths", () => {
        expect(Disks.resizeBytes(2, "GB")).toBe(2000000000);
        expect(Disks.resizeBytes(10, "MB")).toBe(10000384);
        expect(Disks.resizeBytes(-1, "GB")).toBe(0);
        expect(Disks.backingPathOf(all, Disks.find(all, B + "loop0#whole"))).toBe("/home/mina/Downloads/arch.iso");
        expect(Disks.bytesText(NaN)).toBe("0");
        expect(Disks.deviceImagePath("/home/u", "..")).toBe("/home/u/Disk.img");
        expect(Disks.backingPathOf(all, Disks.find(all, B + "sdb1"))).toBe("");

        // Round XA: Partitioned attached loop image — volume's `.disk` resolves to loop backingFile,
        // and blocksOverlap works cleanly on real Disks.model() items!
        const loopModel = Disks.model(blocks.concat([
            block("loop1", { size: 4e9, loop: true, backingFile: "/home/mina/disk.img", partitioned: true, table: "gpt" }),
            block("loop1p1", { size: 2e9, usage: "filesystem", type: "ext4", label: "ImgPart1", filesystem: true, partition: true, number: 1, offset: 1048576, partTable: B + "loop1" }),
            block("loop1p2", { size: 1.9e9, usage: "filesystem", type: "ext4", label: "ImgPart2", filesystem: true, partition: true, number: 2, offset: 2001048576, partTable: B + "loop1" }),
            block("loop2", { size: 4e9, loop: true, backingFile: "/home/mina/disk.img", usage: "filesystem", type: "ext4", label: "DupLoop", filesystem: true }),
        ]), drives);
        const loopDisk = Disks.find(loopModel, B + "loop1");
        const loopP1 = Disks.find(loopModel, B + "loop1p1");
        const loopP2 = Disks.find(loopModel, B + "loop1p2");
        const dupLoopVol = Disks.find(loopModel, B + "loop2#whole");
        const stickVol = Disks.find(loopModel, B + "sdb1");
        expect(Disks.backingPathOf(loopModel, loopP1)).toBe("/home/mina/disk.img");
        expect(Disks.backingPathOf(loopModel, loopP2)).toBe("/home/mina/disk.img");
        expect(Disks.blocksOverlap(loopModel, loopP1, loopDisk)).toBe(true);
        expect(Disks.blocksOverlap(loopModel, loopP1, loopP1)).toBe(true);
        expect(Disks.blocksOverlap(loopModel, loopP1, loopP2)).toBe(false);
        expect(Disks.blocksOverlap(loopModel, loopP1, dupLoopVol)).toBe(true);
        expect(Disks.blocksOverlap(loopModel, loopP1, stickVol)).toBe(false);
    });
    test("computes encrypted erase formats, 1 MiB-aligned partition specs, and device image paths", () => {
        const fmts = Disks.eraseFormatsWithEncrypted(["ext4", "vfat", "btrfs"]);
        expect(fmts.map((f: any) => f.name)).toEqual(["ext4", "ext4 (Encrypted)", "MS-DOS (FAT)", "Btrfs", "Btrfs (Encrypted)"]);
        expect(Disks.normalizeEraseFormat("ext4 (Encrypted)", ["ext4", "vfat"])).toEqual({ format: "ext4", encrypted: true });
        expect(Disks.normalizeEraseFormat("MS-DOS (FAT32)", ["ext4", "vfat"])).toEqual({ format: "vfat", encrypted: false });

        const specs = Disks.partitionSpecs([
            { name: "Linux Root", format: "ext4", sizeGB: 20 },
            { name: "Shared FAT", format: "MS-DOS (FAT32)", sizeGB: 12 },
        ], 32e9, "gpt");
        expect(specs.length).toBe(2);
        expect(specs[0].offset).toBe(1048576);
        expect(specs[0].size % 1048576).toBe(0);
        expect(specs[0].format).toBe("ext4");
        expect(specs[1].offset).toBe(specs[0].offset + specs[0].size);
        expect(specs[1].size).toBe(0);
        expect(specs[1].format).toBe("vfat");
        expect(specs[1].name).toBe("SHARED FAT");
        expect(Disks.deviceImagePath("/home/mina/Backups/", "Backup / 2026")).toBe("/home/mina/Backups/Backup - 2026.img");
        expect(Disks.imageFile(NaN as any)).toBe("");
        expect(Disks.systemMount(null as any)).toBe(true);
        expect(Disks.model(null as any, null as any)).toEqual({ disks: [] });
        expect(Disks.find(null as any, "k")).toBeNull();
        expect(Disks.sidebar(null as any, true, [])).toEqual([]);
        expect(Disks.keys(null as any)).toEqual([]);
        expect(Disks.first(null as any, false)).toBe("");
        expect(Disks.keyOf(null as any, "sda", false)).toBe("");
        expect(Disks.eraseFormats(null as any)).toEqual([]);
        expect(Disks.encryptedBlockPath(null)).toBe("");
        expect(Disks.encryptedBlockPath(Disks.find(all, B + "sdb1"))).toBe("");
        expect(Disks.encryptedBlockPath(Disks.find(all, B + "sdc#whole"))).toBe(B + "sdc");
        const opened = Disks.model(blocks.concat([block("dm-0", { size: 15.9e9, usage: "filesystem", type: "ext4", label: "Vault", backing: B + "sdc", mounts: ["/run/media/mina/Vault"] })]), drives);
        expect(Disks.encryptedBlockPath(Disks.find(opened, B + "sdc#whole"))).toBe(B + "sdc");
    });
});
