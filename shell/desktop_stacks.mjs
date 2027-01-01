// Pure helper for macOS-style Desktop Stacks grouping & mounted drive filtering.
// Shared by shell/DesktopIcons.qml and tested in tools/gen/desktop_stacks.test.ts.

// Standard macOS Finder tag colors (matching Files & kit/SavePanel.qml).
export const TAG_COLORS = {
    red: "#ff3b30",
    orange: "#ff9500",
    yellow: "#ffcc00",
    green: "#34c759",
    blue: "#007aff",
    purple: "#af52de",
    gray: "#8e8e93",
};

export function tagColor(tagName) {
    const key = String(tagName ?? "").trim().toLowerCase();
    return Object.prototype.hasOwnProperty.call(TAG_COLORS, key) ? TAG_COLORS[key] : "#8e8e93";
}

export function parseTagList(raw) {
    const s = String(raw ?? "").trim();
    if (!s) return [];
    const seen = new Set();
    const out = [];
    for (const part of s.split(",")) {
        const clean = part.trim();
        if (clean && !seen.has(clean.toLowerCase())) {
            seen.add(clean.toLowerCase());
            out.push(clean);
        }
    }
    return out;
}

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
    if (kind.startsWith("image/") || /\.(png|jpe?g|gif|webp|svg|bmp|heic|heif|avif|jxl|tiff?|raw|dng|cr2|cr3|nef|arw|raf|orf|rw2|pef|srw|3fr|rwl)$/i.test(name))
        return "Images";
    if (kind.startsWith("video/") || /\.(mp4|mov|m4v|mkv|webm|avi|3gp|mts|m2ts|mpg|mpeg|ogv)$/i.test(name))
        return "Movies";
    if (kind.startsWith("audio/") || /\.(mp3|m4a|m4b|flac|alac|wav|ogg|oga|aac|opus|aiff?|wv|ape|dsf|dff)$/i.test(name))
        return "Music";
    if (/zip|tar|gzip|bzip|xz|zstd|7z|rar|archive|compressed/.test(kind) || /\.(zip|tar|gz|tgz|bz2|xz|zst|7z|rar|dmg|iso|img|pkg|deb|rpm|cab|cpio|lha)$/i.test(name))
        return "Archives";
    if (/spreadsheet|excel|opendocument\.spreadsheet/.test(kind) || /\.(xlsx?|ods|numbers|csv|tsv)$/i.test(name))
        return "Spreadsheets";
    if (/presentation|powerpoint|opendocument\.presentation/.test(kind) || /\.(pptx?|odp|key)$/i.test(name))
        return "Presentations";
    if (/\.(ts|tsx|js|jsx|mjs|cjs|py|cpp|cc|cxx|c|h|hpp|rs|go|qml|sh|bash|zsh|json|yaml|yml|toml|ini|xml|html?|css|scss|sql|swift|kt|java|rb|php|lua|zig|nim|ex|exs|hs|dart|vue|svelte|ipynb|cmake)$/i.test(name))
        return "Developer";
    if (kind.startsWith("text/") || /document|word|rtf|opendocument/.test(kind)
            || /\.(txt|md|rtf|docx?|odt|pages|epub|mobi|tex|org|rst)$/i.test(name))
        return "Documents";
    return "Other";
}

const STACK_MONTHS = [
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December",
];

export function stackDateBucket(modifiedMs, nowMs = Date.now()) {
    const ms = Number(modifiedMs || 0);
    if (!Number.isFinite(ms) || ms <= 0)
        return "Earlier";
    const d = new Date(ms);
    if (!Number.isFinite(d.getTime()))
        return "Earlier";
    const parsedNow = Number.isFinite(Number(nowMs)) ? new Date(Number(nowMs)) : new Date();
    const now = Number.isFinite(parsedNow.getTime()) ? parsedNow : new Date();
    const startToday = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();
    const dayMs = 86400000;
    if (ms >= startToday)
        return "Today";
    if (ms >= startToday - dayMs)
        return "Yesterday";
    if (ms >= startToday - 7 * dayMs)
        return "Previous 7 Days";
    if (ms >= startToday - 30 * dayMs)
        return "Previous 30 Days";
    if (d.getFullYear() === now.getFullYear()) {
        if (typeof Qt !== "undefined" && Qt && typeof Qt.locale === "function") {
            const lm = Qt.locale().monthName(d.getMonth(), 0);
            if (lm && lm.length > 0) return lm;
        }
        return STACK_MONTHS[d.getMonth()] || "Earlier";
    }
    return d.getFullYear() < now.getFullYear() ? String(d.getFullYear()) : "Earlier";
}

export function normalizeStackGroup(groupBy) {
    const key = String(groupBy ?? "").trim().toLowerCase();
    if (key === "date" || key === "modified" || key === "added" || key === "created" || key === "opened")
        return "date";
    if (key === "tags")
        return "tags";
    return "kind";
}

// Build the displayed desktop item list from drives + files.
// Drives always sit first at the top-right column (as on macOS).
// When `useStacks` is true, non-folder files sharing a group with 2+ items
// collapse into a Stack entry (or expand inline with a collapse header when open).
// `groupBy`: "kind" (default), "date" (or "modified"/"added"/"created"/"opened"), or "tags".
export function buildDesktopItems(drives, files, useStacks, openStacks, groupBy = "kind", nowMs = Date.now(), tr = null) {
    const out = (drives ?? []).slice();
    if (!useStacks)
        return out.concat(files ?? []);

    const mode = normalizeStackGroup(groupBy);
    const folders = [];
    const groups = new Map();
    for (const item of (files ?? [])) {
        if (!item || item.isDrive || item.kind === "inode/directory") {
            if (item) folders.push(item);
            continue;
        }
        const cat = mode === "date"
            ? stackDateBucket(item.modified, nowMs)
            : mode === "tags"
                ? ((Array.isArray(item.tags) && item.tags.length > 0) ? String(item.tags[0]) : "No Tags")
                : stackCategory(item);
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
    const entries = Array.from(groups.entries());
    if (mode === "date") {
        const rank = (label) => {
            if (label === "Today") return 0;
            if (label === "Yesterday") return 1;
            if (label === "Previous 7 Days") return 2;
            if (label === "Previous 30 Days") return 3;
            const mIdx = STACK_MONTHS.indexOf(label);
            if (mIdx >= 0) return 10 + (11 - mIdx);
            const y = parseInt(label, 10);
            if (Number.isFinite(y)) return 5000 - y;
            if (label === "Earlier") return 9000;
            return 9999;
        };
        entries.sort((a, b) => rank(a[0]) - rank(b[0]));
    } else if (mode === "tags") {
        entries.sort((a, b) => {
            if (a[0] === "No Tags") return 1;
            if (b[0] === "No Tags") return -1;
            return a[0].localeCompare(b[0]);
        });
    }
    for (const [cat, members] of entries) {
        if (members.length < 2) {
            out.push(members[0]);
            continue;
        }
        const isOpen = Object.prototype.hasOwnProperty.call(open, cat) && !!open[cat];
        const displayName = (tr && typeof tr.t === "function") ? tr.t(cat) : cat;
        out.push({
            name: cat,
            displayName,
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

// Parse ~/.config/ambrosia/files.conf (QSettings INI) for Desktop-relevant Finder prefs.
export function parseFilesConf(iniText) {
    const out = {
        hardDisks: false,
        externalDisks: true,
        optical: true,
        servers: false,
        foldersFirstDesktop: false,
        warnEmptyTrash: true,
    };
    if (!iniText || typeof iniText !== "string")
        return out;
    const parseBool = (val, fallback) => {
        const v = String(val ?? "").trim().toLowerCase();
        if (v === "true" || v === "1") return true;
        if (v === "false" || v === "0") return false;
        return fallback;
    };
    for (const line of iniText.split(/\r?\n/)) {
        const trimmed = line.trim();
        if (!trimmed || trimmed.startsWith("#") || trimmed.startsWith(";") || trimmed.startsWith("["))
            continue;
        const eq = trimmed.indexOf("=");
        if (eq <= 0) continue;
        const key = trimmed.slice(0, eq).trim();
        const val = trimmed.slice(eq + 1).trim();
        if (key === "desktopHardDisks") out.hardDisks = parseBool(val, out.hardDisks);
        else if (key === "desktopExternalDisks") out.externalDisks = parseBool(val, out.externalDisks);
        else if (key === "desktopOptical") out.optical = parseBool(val, out.optical);
        else if (key === "desktopServers") out.servers = parseBool(val, out.servers);
        else if (key === "foldersFirstDesktop") out.foldersFirstDesktop = parseBool(val, out.foldersFirstDesktop);
        else if (key === "warnEmptyTrash") out.warnEmptyTrash = parseBool(val, out.warnEmptyTrash);
    }
    return out;
}

// Parse `lsblk -J -o NAME,LABEL,MOUNTPOINT,RM,HOTPLUG,TRAN,SIZE,TYPE` JSON output
// into mounted drives honoring Finder Settings (Hard disks, External disks, Optical).
export function parseExternalDrives(lsblkJson, opts = {}, tr = null) {
    const trFn = (s) => (tr && typeof tr.t === "function") ? tr.t(s) : s;
    let parsed;
    try {
        parsed = JSON.parse(lsblkJson || "{}");
    } catch (e) {
        return [];
    }
    const showHard = Boolean(opts.hardDisks);
    const showExternal = opts.externalDisks !== false;
    const showOptical = opts.optical !== false;
    const drives = [];
    const sysTop = new Set(["boot", "efi", "usr", "var", "etc", "opt", "srv", "tmp", "nix", "run", "proc", "sys", "dev", "root", "home"]);
    function isSystemMount(mp) {
        if (!mp || mp === "/" || !mp.startsWith("/")) return true;
        if (mp.startsWith("/run/media/") || mp.startsWith("/mnt/")) return false;
        const top = mp.split("/")[1] || "";
        return top.startsWith(".") || sysTop.has(top);
    }
    function walk(nodes, parentRemovable, parentTran, depth) {
        if (!Array.isArray(nodes) || depth > 32) return;
        for (const node of nodes) {
            if (!node || typeof node !== "object") continue;
            const rm = !!(node.rm === true || node.rm === 1 || node.rm === "1" || node.hotplug === true || node.hotplug === 1 || node.hotplug === "1" || parentRemovable);
            const tran = String(node.tran || parentTran || "").toLowerCase();
            const type = String(node.type || "").toLowerCase();
            const nameStr = String(node.name || "");
            const mp = typeof node.mountpoint === "string"
                ? node.mountpoint
                : (Array.isArray(node.mountpoints) ? (node.mountpoints.find(p => typeof p === "string" && p) || "") : "");
            const isOptical = type === "rom" || /^sr\d+$/i.test(nameStr);
            if (mp === "/" && showHard) {
                const label = (node.label && String(node.label).trim()) || "Ambrosia HD";
                drives.push({
                    name: label,
                    path: "/",
                    device: "/dev/" + nameStr,
                    size: String(node.size || ""),
                    kind: "inode/directory",
                    modified: 0,
                    icon: "image://icon/drive-harddisk",
                    spare: "image://icon/drive-harddisk",
                    isDrive: true,
                    ejectable: false,
                });
            } else if (mp && !isSystemMount(mp)) {
                if (isOptical && showOptical) {
                    const label = (node.label && String(node.label).trim())
                        || mp.split("/").filter(Boolean).pop()
                        || trFn("Optical Disc");
                    drives.push({
                        name: label,
                        path: mp,
                        device: "/dev/" + nameStr,
                        size: String(node.size || ""),
                        kind: "inode/directory",
                        modified: 0,
                        icon: "image://icon/drive-optical",
                        spare: "image://icon/drive-harddisk",
                        isDrive: true,
                        ejectable: true,
                    });
                } else if (!isOptical && showExternal && (rm || tran === "usb" || tran === "thunderbolt" || tran === "ieee1394" || tran === "mmc" || mp.startsWith("/run/media/"))) {
                    const label = (node.label && String(node.label).trim())
                        || mp.split("/").filter(Boolean).pop()
                        || String(node.name || trFn("External Drive"));
                    const iconName = tran === "thunderbolt" || tran === "ieee1394"
                        ? "drive-thunderbolt"
                        : tran === "mmc"
                            ? "media-flash-sd-mmc"
                            : "drive-removable-media";
                    drives.push({
                        name: label,
                        path: mp,
                        device: "/dev/" + nameStr,
                        size: String(node.size || ""),
                        kind: "inode/directory",
                        modified: 0,
                        icon: "image://icon/" + iconName,
                        spare: "image://icon/drive-harddisk",
                        isDrive: true,
                        ejectable: true,
                    });
                }
            }
            if (Array.isArray(node.children))
                walk(node.children, rm, tran, depth + 1);
        }
    }
    walk(parsed.blockdevices, false, "", 0);
    return drives;
}

// Parse /proc/mounts into connected network server volumes when Finder Settings
// "Connected servers" (desktopServers) is enabled.
export function parseNetworkMounts(mountsText, opts = {}, tr = null) {
    if (!opts.servers || !mountsText || typeof mountsText !== "string")
        return [];
    const trFn = (s) => (tr && typeof tr.t === "function") ? tr.t(s) : s;
    const netFs = new Set([
        "cifs", "smb3", "nfs", "nfs4",
        "fuse.sshfs", "fuse.rclone", "fuse.davfs", "fuse.afpfs",
        "afpfs", "9p",
    ]);
    const unescapeMount = (raw) => String(raw || "").replace(/\\([0-7]{3})/g, (_, oct) => String.fromCharCode(parseInt(oct, 8)));
    const seen = new Set();
    const out = [];
    for (const line of mountsText.split(/\r?\n/)) {
        const trimmed = line.trim();
        if (!trimmed) continue;
        const cols = trimmed.split(/\s+/);
        if (cols.length < 3) continue;
        const src = unescapeMount(cols[0]);
        const mp = unescapeMount(cols[1]);
        const fstype = cols[2].toLowerCase();
        if (!netFs.has(fstype)) continue;
        if (!mp.startsWith("/") || mp === "/" || seen.has(mp)) continue;
        seen.add(mp);
        const parts = mp.split("/").filter(Boolean);
        const srcParts = src.replace(/^\/+/, "").split(/[/:]/).filter(Boolean);
        const label = parts[parts.length - 1] || srcParts[srcParts.length - 1] || trFn("Network Volume");
        out.push({
            name: label,
            path: mp,
            device: "",
            size: fstype.replace(/^fuse\./, "").toUpperCase(),
            kind: "inode/directory",
            modified: 0,
            icon: "image://icon/network-server",
            spare: "image://icon/folder-remote",
            isDrive: true,
            isServer: true,
            ejectable: true,
        });
    }
    return out;
}
