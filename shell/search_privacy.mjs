// Pure path-prefix privacy filter shared between Spotlight Search and tests.
// Matches an excluded folder itself or any descendant inside it, using an exact
// "/" boundary so "/home/u/Private" never hides "/home/u/Private2".
export function normalizePath(raw) {
    let s = String(raw || "").trim();
    if (!s) return "";
    if (s.startsWith("file://"))
        s = decodeURIComponent(s.slice(7));
    while (s.length > 1 && s.endsWith("/"))
        s = s.slice(0, -1);
    return s;
}

export function isExcludedPath(filePath, excludedPaths) {
    if (!filePath || !excludedPaths || excludedPaths.length === 0)
        return false;
    const p = normalizePath(filePath);
    if (!p) return false;
    for (let i = 0; i < excludedPaths.length; ++i) {
        const ex = normalizePath(excludedPaths[i]);
        if (!ex) continue;
        if (ex === "/")
            return true;
        if (p === ex || p.startsWith(ex + "/"))
            return true;
    }
    return false;
}
