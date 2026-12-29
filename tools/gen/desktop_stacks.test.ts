import { describe, expect, test } from "bun:test";
// @ts-ignore: plain JS helper shared with shell/DesktopIcons.qml
import * as Stacks from "../../shell/desktop_stacks.mjs";

describe("Desktop Stacks & Mounted External Drives", () => {
    test("classifies files into macOS Stack categories and leaves folders/drives unstacked", () => {
        expect(Stacks.stackCategory({ name: "Screenshot 2026-12-22.png", kind: "image/png" })).toBe("Screenshots");
        expect(Stacks.stackCategory({ name: "photo.jpg", kind: "image/jpeg" })).toBe("Images");
        expect(Stacks.stackCategory({ name: "report.pdf", kind: "application/pdf" })).toBe("PDF Documents");
        expect(Stacks.stackCategory({ name: "notes.txt", kind: "text/plain" })).toBe("Documents");
        expect(Stacks.stackCategory({ name: "budget.xlsx", kind: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" })).toBe("Spreadsheets");
        expect(Stacks.stackCategory({ name: "deck.key", kind: "" })).toBe("Presentations");
        expect(Stacks.stackCategory({ name: "main.ts", kind: "text/plain" })).toBe("Developer");
        expect(Stacks.stackCategory({ name: "clip.mp4", kind: "video/mp4" })).toBe("Movies");
        expect(Stacks.stackCategory({ name: "archive.zip", kind: "application/zip" })).toBe("Archives");
        expect(Stacks.stackCategory({ name: "Projects", kind: "inode/directory" })).toBe("");
        expect(Stacks.stackCategory({ name: "USB", kind: "inode/directory", isDrive: true })).toBe("");
    });

    test("groups 2+ files of the same kind into collapsible stacks while keeping drives & singletons flat", () => {
        const drives = [{ name: "Backup", path: "/run/media/u/Backup", kind: "inode/directory", isDrive: true }];
        const files = [
            { name: "Work", path: "/d/Work", kind: "inode/directory", modified: 10 },
            { name: "a.png", path: "/d/a.png", kind: "image/png", modified: 20, icon: "i1" },
            { name: "b.jpg", path: "/d/b.jpg", kind: "image/jpeg", modified: 30, icon: "i2" },
            { name: "solo.pdf", path: "/d/solo.pdf", kind: "application/pdf", modified: 40, icon: "i3" },
        ];
        const collapsed = Stacks.buildDesktopItems(drives, files, true, {});
        expect(collapsed.map((x: any) => x.name)).toEqual(["Backup", "Work", "Images", "solo.pdf"]);
        expect(collapsed[2].isStack).toBe(true);
        expect(collapsed[2].stackCount).toBe(2);

        const expanded = Stacks.buildDesktopItems(drives, files, true, { Images: true });
        expect(expanded.map((x: any) => x.name)).toEqual(["Backup", "Work", "Images", "a.png", "b.jpg", "solo.pdf"]);
    });

    test("groups Desktop Stacks by Date Modified into chronological buckets", () => {
        const now = new Date(2026, 11, 22, 15, 0, 0).getTime();
        const today1 = new Date(2026, 11, 22, 10, 0, 0).getTime();
        const today2 = new Date(2026, 11, 22, 12, 0, 0).getTime();
        const yest = new Date(2026, 11, 21, 14, 0, 0).getTime();
        const week1 = new Date(2026, 11, 18, 9, 0, 0).getTime();
        const week2 = new Date(2026, 11, 17, 9, 0, 0).getTime();
        const old = new Date(2025, 4, 1, 9, 0, 0).getTime();
        expect(Stacks.stackDateBucket(today1, now)).toBe("Today");
        expect(Stacks.stackDateBucket(yest, now)).toBe("Yesterday");
        expect(Stacks.stackDateBucket(week1, now)).toBe("Previous 7 Days");
        expect(Stacks.stackDateBucket(old, now)).toBe("2025");

        const files = [
            { name: "old.txt", path: "/d/old.txt", kind: "text/plain", modified: old },
            { name: "w1.pdf", path: "/d/w1.pdf", kind: "application/pdf", modified: week1 },
            { name: "w2.png", path: "/d/w2.png", kind: "image/png", modified: week2 },
            { name: "t1.txt", path: "/d/t1.txt", kind: "text/plain", modified: today1 },
            { name: "t2.jpg", path: "/d/t2.jpg", kind: "image/jpeg", modified: today2 },
        ];
        const grouped = Stacks.buildDesktopItems([], files, true, {}, "date", now);
        expect(grouped.map((x: any) => x.name)).toEqual(["Today", "Previous 7 Days", "old.txt"]);
        expect(grouped[0].isStack).toBe(true);
        expect(grouped[0].stackCount).toBe(2);
        expect(grouped[1].isStack).toBe(true);
        expect(grouped[1].stackCount).toBe(2);

        // Round AAO regression: MenuBar's "modified"/"added"/"created"/"opened" aliases must
        // normalize to date grouping rather than silently falling back to Kind, while invalid
        // group keys refuse cleanly by falling back to "kind".
        expect(Stacks.normalizeStackGroup("modified")).toBe("date");
        expect(Stacks.normalizeStackGroup("added")).toBe("date");
        expect(Stacks.normalizeStackGroup("created")).toBe("date");
        expect(Stacks.normalizeStackGroup("opened")).toBe("date");
        expect(Stacks.normalizeStackGroup("tags")).toBe("tags");
        expect(Stacks.normalizeStackGroup("bogus")).toBe("kind");
        expect(Stacks.normalizeStackGroup("")).toBe("kind");
        expect(Stacks.normalizeStackGroup(null)).toBe("kind");
        const groupedViaMenuBar = Stacks.buildDesktopItems([], files, true, {}, "modified", now);
        expect(groupedViaMenuBar.map((x: any) => x.name)).toEqual(["Today", "Previous 7 Days", "old.txt"]);
        const groupedFallback = Stacks.buildDesktopItems([], files, true, {}, "not-a-group", now);
        expect(groupedFallback.map((x: any) => x.name)).toEqual(["Documents", "w1.pdf", "Images"]);
    });

    test("extracts mounted external drives from lsblk JSON and excludes system partitions", () => {
        const sample = JSON.stringify({
            blockdevices: [
                { name: "nvme0n1", rm: false, tran: "nvme", children: [
                    { name: "nvme0n1p1", mountpoint: "/boot/efi", label: "EFI" },
                    { name: "nvme0n1p2", mountpoint: "/", label: "arch" },
                ]},
                { name: "sda", rm: true, tran: "usb", children: [
                    { name: "sda1", mountpoint: "/run/media/justin/Sandisk", label: "Sandisk", size: "128G" },
                ]},
            ],
        });
        const out = Stacks.parseExternalDrives(sample);
        expect(out.length).toBe(1);
        expect(out[0].name).toBe("Sandisk");
        expect(out[0].device).toBe("/dev/sda1");
        expect(out[0].isDrive).toBe(true);

        const withHard = Stacks.parseExternalDrives(sample, { hardDisks: true, externalDisks: false });
        expect(withHard.length).toBe(1);
        expect(withHard[0].name).toBe("arch");
        expect(withHard[0].path).toBe("/");
        expect(withHard[0].ejectable).toBe(false);

        const tbSample = JSON.stringify({
            blockdevices: [
                { name: "nvme1n1", rm: false, tran: "thunderbolt", children: [
                    { name: "nvme1n1p1", mountpoint: "/run/media/justin/StudioSSD", label: "StudioSSD", size: "2T" },
                ]},
                { name: "mmcblk0", rm: true, tran: "mmc", children: [
                    { name: "mmcblk0p1", mountpoint: "/run/media/justin/EOS_DIGITAL", label: "EOS_DIGITAL", size: "128G" },
                ]},
            ],
        });
        const tbOut = Stacks.parseExternalDrives(tbSample);
        expect(tbOut.map((d: any) => [d.name, d.icon])).toEqual([
            ["StudioSSD", "image://icon/drive-thunderbolt"],
            ["EOS_DIGITAL", "image://icon/media-flash-sd-mmc"],
        ]);
    });

    test("parseFilesConf reads Finder Desktop preferences with macOS defaults", () => {
        expect(Stacks.parseFilesConf("")).toEqual({
            hardDisks: false,
            externalDisks: true,
            optical: true,
            servers: false,
            foldersFirstDesktop: false,
            warnEmptyTrash: true,
        });
        expect(Stacks.parseFilesConf("[General]\ndesktopHardDisks=true\ndesktopExternalDisks=false\ndesktopOptical=false\ndesktopServers=true\nfoldersFirstDesktop=true\nwarnEmptyTrash=false\n")).toEqual({
            hardDisks: true,
            externalDisks: false,
            optical: false,
            servers: true,
            foldersFirstDesktop: true,
            warnEmptyTrash: false,
        });
    });

    test("parseNetworkMounts lists SMB/NFS/SSHFS shares only when desktopServers is enabled", () => {
        const sample = [
            "/dev/nvme0n1p2 / ext4 rw,relatime 0 0",
            "gvfsd-fuse /run/user/1000/gvfs fuse.gvfsd-fuse rw,nosuid 0 0",
            "//nas.local/Media\\040Share /mnt/Media\\040Share cifs rw,vers=3.0 0 0",
            "nas.local:/export/backups /mnt/Backups nfs4 rw 0 0",
            "user@studio:/srv/assets /home/u/Studio fuse.sshfs rw 0 0",
            "//nas.local/Media\\040Share /mnt/Media\\040Share cifs rw,vers=3.0 0 0",
        ].join("\n");
        expect(Stacks.parseNetworkMounts(sample, { servers: false })).toEqual([]);
        const mounts = Stacks.parseNetworkMounts(sample, { servers: true });
        expect(mounts.map((m: any) => [m.name, m.path, m.icon, m.isServer, m.device])).toEqual([
            ["Media Share", "/mnt/Media Share", "image://icon/network-server", true, ""],
            ["Backups", "/mnt/Backups", "image://icon/network-server", true, ""],
            ["Studio", "/home/u/Studio", "image://icon/network-server", true, ""],
        ]);
    });

    test("parses Finder tags, resolves tag colors, and stacks Desktop files by Tags", () => {
        expect(Stacks.parseTagList("Red, Blue, red, Work")).toEqual(["Red", "Blue", "Work"]);
        expect(Stacks.tagColor("Red")).toBe("#ff3b30");
        expect(Stacks.tagColor("Blue")).toBe("#007aff");
        const files = [
            { name: "a.pdf", path: "/d/a.pdf", kind: "application/pdf", tags: ["Red"] },
            { name: "b.png", path: "/d/b.png", kind: "image/png", tags: ["Red", "Work"] },
            { name: "c.txt", path: "/d/c.txt", kind: "text/plain", tags: [] },
            { name: "d.txt", path: "/d/d.txt", kind: "text/plain", tags: [] },
        ];
        const stacked = Stacks.buildDesktopItems([], files, true, {}, "tags");
        expect(stacked.map((x: any) => x.name)).toEqual(["Red", "No Tags"]);
        expect(stacked[0].isStack).toBe(true);
        expect(stacked[0].stackCount).toBe(2);
        expect(stacked[1].isStack).toBe(true);
        expect(stacked[1].stackCount).toBe(2);
    });

    test("groups same-year older files by month name and parses lsblk mountpoints arrays", () => {
        const now = new Date(2026, 11, 22, 15, 0, 0).getTime();
        const mar = new Date(2026, 2, 15, 10, 0, 0).getTime();
        const aug = new Date(2026, 7, 10, 10, 0, 0).getTime();
        expect(Stacks.stackDateBucket(mar, now)).toBe("March");
        expect(Stacks.stackDateBucket(aug, now)).toBe("August");
        const grouped = Stacks.buildDesktopItems([], [
            { name: "m1.txt", path: "/d/m1.txt", kind: "text/plain", modified: mar },
            { name: "m2.txt", path: "/d/m2.txt", kind: "text/plain", modified: mar },
            { name: "a1.txt", path: "/d/a1.txt", kind: "text/plain", modified: aug },
            { name: "a2.txt", path: "/d/a2.txt", kind: "text/plain", modified: aug },
        ], true, {}, "date", now);
        expect(grouped.map((x: any) => x.name)).toEqual(["August", "March"]);

        expect(Stacks.stackCategory({ name: "notebook.ipynb", kind: "" })).toBe("Developer");
        expect(Stacks.stackCategory({ name: "album.alac", kind: "" })).toBe("Music");
        expect(Stacks.stackCategory({ name: "book.epub", kind: "" })).toBe("Documents");

        const mpArr = JSON.stringify({
            blockdevices: [{ name: "sdb", rm: true, tran: "usb", children: [
                { name: "sdb1", mountpoints: ["/run/media/u/Thumb"], label: "Thumb", size: "64G" },
                { name: "sdb2", mountpoint: "[SWAP]", label: "USB_SWAP", size: "4G" },
            ]}],
        });
        expect(Stacks.parseExternalDrives(mpArr).map((d: any) => d.name)).toEqual(["Thumb"]);
    });

    test("handles prototype-key tags safely and caps deep lsblk nesting", () => {
        expect(Stacks.tagColor("toString")).toBe("#8e8e93");
        expect(Stacks.tagColor("constructor")).toBe("#8e8e93");
        expect(Stacks.tagColor("__proto__")).toBe("#8e8e93");

        const protoFiles = [
            { name: "a.txt", path: "/d/a.txt", kind: "text/plain", tags: ["toString"] },
            { name: "b.txt", path: "/d/b.txt", kind: "text/plain", tags: ["toString"] },
        ];
        // Passing plain {} as openStacks must not treat inherited Object.prototype.toString as expanded
        const collapsed = Stacks.buildDesktopItems([], protoFiles, true, {}, "tags");
        expect(collapsed.map((x: any) => x.name)).toEqual(["toString"]);
        expect(collapsed[0].isStack).toBe(true);
        expect(collapsed[0].stackOpen).toBe(false);

        // Deeply nested lsblk children (depth > 32) terminate cleanly without stack overflow
        let leaf: any = { name: "sdz1", mountpoint: "/run/media/u/Deep", label: "Deep" };
        for (let i = 0; i < 40; i++) leaf = { name: `d${i}`, rm: true, tran: "usb", children: [leaf] };
        expect(Stacks.parseExternalDrives(JSON.stringify({ blockdevices: [leaf] }))).toEqual([]);
        // NaN nowMs or out-of-range timestamps must degrade safely
        expect(Stacks.stackDateBucket(1e20, Date.now())).toBe("Earlier");
        expect(Stacks.stackDateBucket(Date.now(), Number.NaN)).toBe("Today");
    });
});
