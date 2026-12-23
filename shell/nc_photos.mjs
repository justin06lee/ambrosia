// Pure parser & daily-featured selector for the Notification Center Photos widget.
// Runs in both QML (.mjs) and Bun unit tests.

const MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

export function cleanPhotoTitle(filename) {
    const base = String(filename || "").replace(/\.[^.]+$/, "");
    const spaced = base.replace(/[_-]+/g, " ").replace(/\s+/g, " ").trim();
    return spaced || "Photo";
}

export function formatPhotoDate(epochSec) {
    const sec = Number(epochSec);
    if (!Number.isFinite(sec) || sec <= 0)
        return "";
    const d = new Date(sec * 1000);
    if (!Number.isFinite(d.getTime()))
        return "";
    return `${MONTHS[d.getMonth()]} ${d.getDate()}, ${d.getFullYear()}`;
}

export function parseFeaturedPhotos(rawText, limit = 12) {
    if (!rawText || typeof rawText !== "string")
        return [];
    const lines = rawText.split(/\r?\n/);
    const out = [];
    for (let i = 0; i < lines.length && out.length < limit; i++) {
        const line = lines[i].trim();
        if (!line) continue;
        const parts = line.split("\t");
        if (parts.length < 4) continue;
        const mt = parseInt(parts[0], 10);
        const folder = parts[1].trim() || "Pictures";
        const name = parts[2].trim();
        const path = parts.slice(3).join("\t").trim();
        if (!path) continue;
        let url = "file://" + path;
        try {
            url = "file://" + encodeURI(path).replace(/#/g, "%23").replace(/\?/g, "%3F");
        } catch (e) {}
        out.push({
            mtime: Number.isFinite(mt) ? mt : 0,
            folder: folder,
            title: cleanPhotoTitle(name),
            date: formatPhotoDate(mt),
            path: path,
            url: url,
        });
    }
    return out;
}

export function dailyFeaturedIndex(count, now = new Date()) {
    if (!count || count <= 0)
        return 0;
    const dayKey = now.getFullYear() * 366 + now.getMonth() * 31 + now.getDate();
    return Math.abs(dayKey) % count;
}
