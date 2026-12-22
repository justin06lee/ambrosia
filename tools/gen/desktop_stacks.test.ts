import { describe, expect, test } from "bun:test";
// @ts-ignore: plain JS helper shared with shell/DesktopIcons.qml
import * as Stacks from "../../shell/desktop_stacks.mjs";

describe("Desktop Stacks & Mounted External Drives", () => {
    test("classifies files into macOS Stack categories and leaves folders/drives unstacked", () => {
        expect(Stacks.stackCategory({ name: "Screenshot 2026-12-22.png", kind: "image/png" })).toBe("Screenshots");
        expect(Stacks.stackCategory({ name: "photo.jpg", kind: "image/jpeg" })).toBe("Images");
        expect(Stacks.stackCategory({ name: "report.pdf", kind: "application/pdf" })).toBe("PDF Documents");
        expect(Stacks.stackCategory({ name: "notes.txt", kind: "text/plain" })).toBe("Documents");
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
    });
});
