// Pure parser for freedesktop ~/.local/share/recently-used.xbel bookmarks,
// used by the Ambrosia menu's Recent Items ▸ Documents section.

const XML_ENTITIES = Object.assign(Object.create(null), { amp: "&", lt: "<", gt: ">", quot: "\"", apos: "'" });

function decodeXmlEntities(str) {
    return str.replace(/&(#[xX][0-9a-fA-F]+|#\d+|amp|lt|gt|quot|apos);/g, (all, name) => {
        if (name[0] === "#") {
            const cp = name[1] === "x" || name[1] === "X" ? parseInt(name.slice(2), 16) : parseInt(name.slice(1), 10);
            if (!Number.isFinite(cp) || cp < 0x20 || cp > 0x10FFFF || (cp >= 0xD800 && cp <= 0xDFFF))
                return all;
            return String.fromCodePoint(cp);
        }
        return XML_ENTITIES[name] ?? all;
    });
}

function fileUriToPath(uri) {
    if (!uri) return "";
    let rest = "";
    if (uri.startsWith("file://localhost/"))
        rest = uri.slice("file://localhost".length);
    else if (uri.startsWith("file:///"))
        rest = uri.slice("file://".length);
    else
        return "";
    let decoded = rest;
    try {
        decoded = decodeURIComponent(rest);
    } catch (_) {
        decoded = rest;
    }
    if (/[\r\n\0]/.test(decoded))
        return "";
    return decoded;
}

function readAttr(attrs, name) {
    const re = new RegExp(`\\b${name}\\s*=\\s*(?:"([^"]*)"|'([^']*)')`);
    const m = re.exec(attrs);
    return m ? (m[1] !== undefined ? m[1] : m[2]) : "";
}

export function parseRecentXbel(xml, limit = 10) {
    if (!xml || typeof xml !== "string") return [];
    const byPath = new Map();
    const re = /<bookmark\b([^>]*)>/gi;
    let m;
    while ((m = re.exec(xml)) !== null) {
        const attrs = m[1];
        const rawHref = readAttr(attrs, "href");
        if (!rawHref) continue;
        const uri = decodeXmlEntities(rawHref);
        const path = fileUriToPath(uri);
        if (!path) continue;

        const tsStr = readAttr(attrs, "visited") || readAttr(attrs, "modified") || readAttr(attrs, "added");
        const ts = tsStr ? Date.parse(tsStr) || 0 : 0;

        const cleanPath = path.replace(/\/+$/, "");
        const slash = cleanPath.lastIndexOf("/");
        const name = slash >= 0 ? cleanPath.slice(slash + 1) : cleanPath;
        if (!name) continue;
        const prev = byPath.get(cleanPath);
        if (!prev || ts > prev.ts)
            byPath.set(cleanPath, { name, path: cleanPath, uri, ts });
    }
    const entries = Array.from(byPath.values());
    entries.sort((a, b) => b.ts - a.ts);
    const maxItems = Number.isFinite(limit) ? Math.max(0, Math.floor(limit)) : 10;
    const sliced = entries.slice(0, maxItems);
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
