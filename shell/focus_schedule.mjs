// Focus modes & schedule helpers shared between shell/Settings.qml,
// shell/ControlCenter.qml, shell/StatusPopover.qml, and unit tests.

export function parseJsonSafe(raw, fallback) {
    if (!raw || typeof raw !== "string")
        return fallback;
    try {
        const parsed = JSON.parse(raw);
        return parsed !== null && parsed !== undefined ? parsed : fallback;
    } catch (e) {
        return fallback;
    }
}

export function parseCustomFocusList(raw) {
    const arr = parseJsonSafe(raw, []);
    if (!Array.isArray(arr))
        return [];
    const out = [];
    for (let i = 0; i < arr.length; i++) {
        const item = arr[i];
        if (!item || typeof item !== "object") continue;
        const id = String(item.id || "").trim();
        const name = String(item.name || "").trim();
        if (!id || !name) continue;
        out.push({
            id: id,
            name: name,
            glyph: String(item.glyph || "focus"),
            tint: String(item.tint || "indigo"),
        });
    }
    return out;
}

export function activeFocusLabel(doNotDisturb, focusMode, customListRaw) {
    if (!doNotDisturb)
        return "";
    const key = String(focusMode || "dnd");
    if (key === "" || key === "dnd")
        return "Do Not Disturb";
    if (key === "reduce")
        return "Reduce Interruptions";
    if (key === "sleep")
        return "Sleep";
    const customs = parseCustomFocusList(customListRaw);
    for (let i = 0; i < customs.length; i++) {
        if ("custom:" + customs[i].id === key || customs[i].id === key)
            return customs[i].name;
    }
    return "Do Not Disturb";
}

export function parseMinutes(hhmm) {
    const m = /^(\d{1,2}):(\d{2})$/.exec(String(hhmm || "").trim());
    if (!m) return -1;
    const h = parseInt(m[1], 10);
    const min = parseInt(m[2], 10);
    if (h < 0 || h > 23 || min < 0 || min > 59) return -1;
    return h * 60 + min;
}

// True when nowDate falls within [fromHHMM, toHHMM), handling overnight spans
// such as Sleep 22:00 -> 07:00 and optional weekday filters (days: [0..6] Sun..Sat).
export function isWithinSchedule(nowDate, fromHHMM, toHHMM, days) {
    if (!(nowDate instanceof Date) || !Number.isFinite(nowDate.getTime()))
        return false;
    const from = parseMinutes(fromHHMM);
    const to = parseMinutes(toHHMM);
    if (from < 0 || to < 0 || from === to)
        return false;
    const cur = nowDate.getHours() * 60 + nowDate.getMinutes();
    const hasDays = Array.isArray(days) && days.length > 0;
    const dow = nowDate.getDay();
    if (from < to) {
        if (hasDays && !days.includes(dow))
            return false;
        return cur >= from && cur < to;
    }
    if (cur >= from)
        return !hasDays || days.includes(dow);
    if (cur < to)
        return !hasDays || days.includes((dow + 6) % 7);
    return false;
}

// Returns the first enabled scheduled focus key active at nowDate, or "".
export function scheduledFocus(nowDate, schedulesRaw) {
    const map = parseJsonSafe(schedulesRaw, {});
    if (!map || typeof map !== "object" || Array.isArray(map))
        return "";
    const keys = Object.keys(map);
    for (let i = 0; i < keys.length; i++) {
        const k = keys[i];
        const cfg = map[k];
        if (!cfg || !cfg.enabled) continue;
        if (isWithinSchedule(nowDate, cfg.from, cfg.to, cfg.days))
            return k;
    }
    return "";
}

export function hasEnabledSchedule(schedulesRaw) {
    const map = parseJsonSafe(schedulesRaw, {});
    if (!map || typeof map !== "object" || Array.isArray(map))
        return false;
    const keys = Object.keys(map);
    for (let i = 0; i < keys.length; i++) {
        if (map[keys[i]] && map[keys[i]].enabled)
            return true;
    }
    return false;
}
