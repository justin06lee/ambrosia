// Pure parser for freedesktop ~/.local/share/recently-used.xbel bookmarks,
// used by the Ambrosia menu's Recent Items ▸ Documents section.

function decodeXmlEntities(str) {
    return str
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
    return entries.slice(0, Math.max(0, limit));
}
