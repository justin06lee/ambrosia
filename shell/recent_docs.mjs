// Pure parser for freedesktop ~/.local/share/recently-used.xbel bookmarks,
// used by the Ambrosia menu's Recent Items ▸ Documents section.

function decodeXmlEntities(str) {
    return str
        .replace(/&#x([0-9a-fA-F]+);/g, (_, hex) => {
            const cp = parseInt(hex, 16);
            return Number.isFinite(cp) && cp > 0 && cp <= 0x10FFFF ? String.fromCodePoint(cp) : _;
        })
        .replace(/&#(\d+);/g, (_, dec) => {
            const cp = parseInt(dec, 10);
            return Number.isFinite(cp) && cp > 0 && cp <= 0x10FFFF ? String.fromCodePoint(cp) : _;
        })
        .replace(/&amp;/g, "&")
        .replace(/&lt;/g, "<")
        .replace(/&gt;/g, ">")
        .replace(/&quot;/g, "\"")
        .replace(/&apos;/g, "'");
}

function fileUriToPath(uri) {
    if (!uri || !uri.startsWith("file://")) return "";
    try {
        return decodeURIComponent(uri.slice(7));
    } catch (_) {
        return uri.slice(7);
    }
}

export function parseRecentXbel(xml, limit = 10) {
    if (!xml || typeof xml !== "string") return [];
    const entries = [];
    const seen = new Set();
    const re = /<bookmark\b([^>]*)>/gi;
    let m;
    while ((m = re.exec(xml)) !== null) {
        const attrs = m[1];
        const hrefM = /\bhref="([^"]+)"/.exec(attrs);
        if (!hrefM) continue;
        const uri = decodeXmlEntities(hrefM[1]);
        const path = fileUriToPath(uri);
        if (!path || seen.has(path)) continue;
        seen.add(path);

        const modM = /\bmodified="([^"]+)"/.exec(attrs);
        const visM = /\bvisited="([^"]+)"/.exec(attrs);
        const addM = /\badded="([^"]+)"/.exec(attrs);
        const tsStr = (visM && visM[1]) || (modM && modM[1]) || (addM && addM[1]) || "";
        const ts = tsStr ? Date.parse(tsStr) || 0 : 0;

        const cleanPath = path.replace(/\/+$/, "");
        const slash = cleanPath.lastIndexOf("/");
        const name = slash >= 0 ? cleanPath.slice(slash + 1) : cleanPath;
        if (!name) continue;
        entries.push({ name, path, uri, ts });
    }
    entries.sort((a, b) => b.ts - a.ts);
    const sliced = entries.slice(0, Math.max(0, limit));
    // Disambiguate duplicate basenames with their parent folder name (matching macOS Recent Items).
    const counts = new Map();
    for (const e of sliced)
        counts.set(e.name, (counts.get(e.name) || 0) + 1);
    return sliced.map(e => {
        if ((counts.get(e.name) || 0) <= 1) return e;
        const clean = e.path.replace(/\/+$/, "");
        const lastSlash = clean.lastIndexOf("/");
        const dirPath = lastSlash > 0 ? clean.slice(0, lastSlash) : "";
        const parentSlash = dirPath.lastIndexOf("/");
        const parentName = parentSlash >= 0 ? dirPath.slice(parentSlash + 1) : dirPath;
        return parentName ? Object.assign({}, e, { name: `${e.name} — ${parentName}` }) : e;
    });
}
