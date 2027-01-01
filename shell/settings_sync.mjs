// Content-based echo detection & 3-way merge for shell/Settings.qml.
// Replaces blind time-window skipping so an external edit (System Settings,
// `ambrosia` CLI, or hand edit) arriving milliseconds after a shell write is
// never silently dropped or overwritten, while the shell's own write echoes
// and rapid multi-property updates never clobber in-flight local edits.

export const MAX_JSON_BYTES = 8 << 20;
export const MAX_RECENT_WRITES = 8;

const FORBIDDEN_KEYS = new Set(["__proto__", "constructor", "prototype"]);

export function toPlainValue(v) {
    if (v !== null && typeof v === "object" && typeof v.length === "number") {
        const arr = [];
        for (let i = 0; i < v.length; i++)
            arr.push(toPlainValue(v[i]));
        return arr;
    }
    return v;
}

export function valuesEqual(a, b) {
    if (a === b) return true;
    if (a === null || b === null || typeof a !== typeof b) return false;
    if (Array.isArray(a) && Array.isArray(b)) {
        if (a.length !== b.length) return false;
        for (let i = 0; i < a.length; i++) {
            if (!valuesEqual(a[i], b[i])) return false;
        }
        return true;
    }
    if (typeof a === "object" && !Array.isArray(a) && !Array.isArray(b)) {
        const ka = Object.keys(a);
        const kb = Object.keys(b);
        if (ka.length !== kb.length) return false;
        for (let i = 0; i < ka.length; i++) {
            const k = ka[i];
            if (!Object.prototype.hasOwnProperty.call(b, k) || !valuesEqual(a[k], b[k]))
                return false;
        }
        return true;
    }
    return false;
}

export function parseJsonObject(rawText) {
    if (typeof rawText !== "string" || rawText.trim() === "" || rawText.length > MAX_JSON_BYTES)
        return { ok: false, obj: null };
    try {
        const parsed = JSON.parse(rawText);
        if (!parsed || typeof parsed !== "object" || Array.isArray(parsed))
            return { ok: false, obj: null };
        const clean = Object.create(null);
        for (const key of Object.keys(parsed)) {
            if (FORBIDDEN_KEYS.has(key)) continue;
            clean[key] = parsed[key];
        }
        return { ok: true, obj: clean };
    } catch (_) {
        return { ok: false, obj: null };
    }
}

export function isCorruptDiskText(rawText) {
    if (typeof rawText !== "string" || rawText.trim() === "")
        return false;
    return !parseJsonObject(rawText).ok;
}

export function corruptBackupName(now) {
    const d = now instanceof Date && Number.isFinite(now.getTime()) ? now : new Date();
    const pad = n => String(n).padStart(2, "0");
    return "settings.json.corrupt-"
        + String(d.getFullYear())
        + pad(d.getMonth() + 1)
        + pad(d.getDate())
        + "-"
        + pad(d.getHours())
        + pad(d.getMinutes())
        + pad(d.getSeconds());
}

export function corruptRecoveryNotification(backupName, restoredLastGood, tr = null) {
    const t = (s) => (tr && typeof tr.t === "function") ? tr.t(s) : s;
    const fmt = (s, a) => (tr && typeof tr.fmt === "function") ? tr.fmt(s, a) : String(s).replace("%1", String(a));
    const name = String(backupName || "settings.json.corrupt");
    if (restoredLastGood) {
        return {
            title: t("Settings Restored"),
            body: fmt("Your settings file was damaged and moved aside as %1. Your previous settings were restored and changes will continue to save.", name),
        };
    }
    return {
        title: t("Settings Reset to Defaults"),
        body: fmt("Your settings file was damaged and moved aside as %1. Default settings are now in use and changes will continue to save.", name),
    };
}

export function unreadableCorruptNotification(tr = null) {
    const t = (s) => (tr && typeof tr.t === "function") ? tr.t(s) : s;
    return {
        title: t("Settings Couldn’t Be Opened"),
        body: t("Your settings file couldn’t be read or moved, so changes aren’t being saved right now."),
    };
}

export function extractExtras(parsed, managedKeys) {
    const kept = Object.create(null);
    if (!parsed || typeof parsed !== "object")
        return kept;
    const known = new Set(managedKeys || []);
    for (const key of Object.keys(parsed)) {
        if (FORBIDDEN_KEYS.has(key) || known.has(key)) continue;
        kept[key] = parsed[key];
    }
    return kept;
}

export function rememberWrite(recentWrites, json) {
    const list = Array.isArray(recentWrites) ? recentWrites.slice() : [];
    const idx = list.indexOf(json);
    if (idx >= 0)
        list.splice(idx, 1);
    list.push(json);
    while (list.length > MAX_RECENT_WRITES)
        list.shift();
    return list;
}

export function snapshotManaged(adapter, managedKeys) {
    const snap = Object.create(null);
    for (let i = 0; i < managedKeys.length; i++) {
        const key = managedKeys[i];
        snap[key] = toPlainValue(adapter[key]);
    }
    return snap;
}

// Reconciles an on-disk settings.json string observed on FileView.fileChanged
// against our current in-memory state and our last synced snapshot.
// Returns:
//   - { action: "echo" }                   -> exact match of our latest write
//   - { action: "stale-echo" }             -> match of an earlier write in our burst
//   - { action: "ignore", reason }         -> empty or invalid JSON (do not clobber)
//   - { action: "merge", updates, extraKeys, hasExplicitSaveHistory, mergedManaged, needsWriteBack }
export function reconcileExternalDisk(rawDisk, currentManaged, syncedManaged, recentWrites, managedKeys, allowStaleEcho) {
    if (typeof rawDisk !== "string" || rawDisk.trim() === "")
        return { action: "ignore", reason: "empty" };

    const writes = Array.isArray(recentWrites) ? recentWrites : [];
    const staleAllowed = allowStaleEcho === undefined ? true : Boolean(allowStaleEcho);
    if (writes.length > 0 && rawDisk === writes[writes.length - 1])
        return { action: "echo" };
    if (staleAllowed && writes.length > 1 && writes.indexOf(rawDisk) >= 0)
        return { action: "stale-echo" };

    const parsedRes = parseJsonObject(rawDisk);
    if (!parsedRes.ok)
        return { action: "ignore", reason: "invalid-json" };

    const disk = parsedRes.obj;
    const extraKeys = extractExtras(disk, managedKeys);
    const hasExplicitSaveHistory = Object.prototype.hasOwnProperty.call(disk, "searchSaveHistory");
    const updates = Object.create(null);
    const mergedManaged = Object.create(null);
    let needsWriteBack = false;

    for (let i = 0; i < managedKeys.length; i++) {
        const key = managedKeys[i];
        const hasDisk = Object.prototype.hasOwnProperty.call(disk, key);
        const diskVal = hasDisk ? toPlainValue(disk[key]) : undefined;
        const curVal = toPlainValue(currentManaged[key]);
        const hasBase = syncedManaged !== null && syncedManaged !== undefined
            && Object.prototype.hasOwnProperty.call(syncedManaged, key);
        const baseVal = hasBase ? toPlainValue(syncedManaged[key]) : undefined;

        const diskChanged = hasDisk && (!hasBase || !valuesEqual(diskVal, baseVal));
        const localChanged = hasBase && !valuesEqual(curVal, baseVal);

        if (diskChanged && !localChanged) {
            if (!valuesEqual(diskVal, curVal))
                updates[key] = diskVal;
            mergedManaged[key] = diskVal;
        } else if (diskChanged && localChanged) {
            // Both sides modified the same key concurrently: prefer the latest
            // persisted external edit on disk unless identical to local.
            if (!valuesEqual(diskVal, curVal))
                updates[key] = diskVal;
            mergedManaged[key] = diskVal;
        } else if (localChanged) {
            // Only the shell modified this key since the last synced snapshot
            // (external writer read before our write landed): preserve local
            // edit and write the merged document back to disk.
            mergedManaged[key] = curVal;
            if (!hasDisk || !valuesEqual(diskVal, curVal))
                needsWriteBack = true;
        } else {
            // Neither changed (or disk omitted key): adopt disk if present, else keep local.
            if (hasDisk && !valuesEqual(diskVal, curVal)) {
                updates[key] = diskVal;
                mergedManaged[key] = diskVal;
            } else {
                mergedManaged[key] = curVal;
            }
        }
    }

    return {
        action: "merge",
        updates,
        extraKeys,
        hasExplicitSaveHistory,
        mergedManaged,
        needsWriteBack,
    };
}
