// Pure helper for macOS-style Desktop Stacks grouping & mounted drive filtering.
// Shared by shell/DesktopIcons.qml and tested in tools/gen/desktop_stacks.test.ts.

export function stackCategory(item) {
    if (!item) return "Other";
    if (item.isDrive || item.kind === "inode/directory")
        return "";
    const name = String(item.name ?? "");
    const kind = String(item.kind ?? "").toLowerCase();
    if (/^screen ?shot|^screenshot/i.test(name) && (kind.startsWith("image/") || /\.(png|jpe?g|webp|tiff?)$/i.test(name)))
        return "Screenshots";
    if (kind === "application/pdf" || /\.pdf$/i.test(name))
        return "PDF Documents";
    if (kind.startsWith("image/") || /\.(png|jpe?g|gif|webp|svg|bmp|heic|tiff?)$/i.test(name))
        return "Images";
    if (kind.startsWith("video/") || /\.(mp4|mov|m4v|mkv|webm|avi)$/i.test(name))
        return "Movies";
    if (kind.startsWith("audio/") || /\.(mp3|m4a|flac|wav|ogg|aac|opus)$/i.test(name))
        return "Music";
    if (/zip|tar|gzip|bzip|xz|zstd|7z|rar|archive|compressed/.test(kind) || /\.(zip|tar|gz|tgz|bz2|xz|zst|7z|rar|dmg|iso)$/i.test(name))
        return "Archives";
    if (kind.startsWith("text/") || /document|word|spreadsheet|presentation|rtf|opendocument|json|xml/.test(kind)
            || /\.(txt|md|rtf|docx?|xlsx?|pptx?|odt|ods|odp|csv|pages|numbers|key)$/i.test(name))
        return "Documents";
    return "Other";
}

// Build the displayed desktop item list from drives + files.
// Drives always sit first at the top-right column (as on macOS).
// When `useStacks` is true, non-folder files sharing a category with 2+ items
// collapse into a Stack entry (or expand inline with a collapse header when open).
export function buildDesktopItems(drives, files, useStacks, openStacks) {
    const out = (drives ?? []).slice();
    if (!useStacks)
        return out.concat(files ?? []);

    const folders = [];
    const groups = new Map();
    for (const item of (files ?? [])) {
        const cat = stackCategory(item);
        if (!cat) {
            folders.push(item);
            continue;
        }
        if (!groups.has(cat))
            groups.set(cat, []);
        groups.get(cat).push(item);
    }

    for (const folder of folders)
        out.push(folder);

    const open = openStacks ?? {};
    for (const [cat, members] of groups.entries()) {
        if (members.length < 2) {
            out.push(members[0]);
            continue;
        }
        const isOpen = !!open[cat];
        out.push({
            name: cat,
            path: "stack://" + cat,
            kind: "application/x-ambrosia-stack",
            modified: members[0].modified ?? 0,
            icon: members[0].icon ?? "",
            spare: members[0].spare ?? "",
            isStack: true,
            stackCategory: cat,
            stackCount: members.length,
            stackOpen: isOpen,
            stackPreview: members.slice(0, 3).map(m => ({ icon: m.icon, spare: m.spare, kind: m.kind })),
        });
        if (isOpen) {
            for (const m of members)
                out.push(Object.assign({}, m, { inOpenStack: cat }));
        }
    }
    return out;
}

// Parse `lsblk -J -o NAME,LABEL,MOUNTPOINT,RM,HOTPLUG,TRAN,SIZE` JSON output
// into mounted external/removable user drives suitable for the Desktop.
export function parseExternalDrives(lsblkJson) {
    let parsed;
    try {
        parsed = JSON.parse(lsblkJson || "{}");
    } catch (_) {
        return [];
    }
    const drives = [];
    const sysTop = new Set(["boot", "efi", "usr", "var", "etc", "opt", "srv", "tmp", "nix", "run", "proc", "sys", "dev", "root", "home"]);
    function isSystemMount(mp) {
        if (!mp || mp === "/") return true;
        if (mp.startsWith("/run/media/") || mp.startsWith("/mnt/")) return false;
        const top = mp.split("/")[1] || "";
        return top.startsWith(".") || sysTop.has(top);
    }
    function walk(nodes, parentRemovable, parentTran) {
        if (!Array.isArray(nodes)) return;
        for (const node of nodes) {
            const rm = !!(node.rm === true || node.rm === 1 || node.rm === "1" || node.hotplug === true || node.hotplug === 1 || node.hotplug === "1" || parentRemovable);
            const tran = String(node.tran || parentTran || "").toLowerCase();
            const mp = typeof node.mountpoint === "string" ? node.mountpoint : "";
            if (mp && !isSystemMount(mp) && (rm || tran === "usb" || tran === "mmc" || mp.startsWith("/run/media/"))) {
                const label = (node.label && String(node.label).trim())
                    || mp.split("/").filter(Boolean).pop()
                    || String(node.name || "External Drive");
                drives.push({
                    name: label,
                    path: mp,
                    device: "/dev/" + String(node.name || ""),
                    size: String(node.size || ""),
                    kind: "inode/directory",
                    modified: 0,
                    icon: "image://icon/drive-removable-media",
                    spare: "image://icon/drive-harddisk",
                    isDrive: true,
                });
            }
            if (Array.isArray(node.children))
                walk(node.children, rm, tran);
        }
    }
    walk(parsed.blockdevices, false, "");
    return drives;
}
