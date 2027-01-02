// Activity Monitor's arithmetic and words, apart from the windows so bun can
// test it (activity-monitor/monitor.test.ts): what each tab lists, how a
// number is written as a Mac writes it, which processes a view keeps and in
// what order, and what the panels under the table make of the kernel's
// counters. Plain JavaScript that QML's engine runs too: no object spread,
// no ??=.

// The tabs, in a Mac's order. A column's `width` is its room in points
// (the 17 between two columns included, as measured from macOS 27's); the
// name column takes what the others leave (PID is wider than a Mac's 57:
// Linux's ids run to seven digits). `kind` says how its values are
// written and sorted; `first` is the column a tab opens sorted by.
export const tabs = [
    { key: "cpu", title: "CPU", name: "Process Name", first: "cpu", trailing: 25, columns: [
        { key: "cpu", title: "% CPU", width: 92, kind: "percent" },
        { key: "cpuTime", title: "CPU Time", width: 87, kind: "time" },
        { key: "threads", title: "Threads", width: 77, kind: "count" },
        { key: "wakeups", title: "Idle Wake Ups", width: 115, kind: "count" },
        { key: "kind", title: "Kind", width: 105, kind: "rightText" },
        { key: "gpu", title: "% GPU", width: 92, kind: "percent" },
        { key: "gpuTime", title: "GPU Time", width: 92, kind: "time" },
        { key: "pid", title: "PID", width: 76, kind: "plain" },
        { key: "user", title: "User", width: 94, kind: "text" },
    ] },
    { key: "memory", title: "Memory", name: "Process Name", first: "memory", trailing: 45, columns: [
        { key: "memory", title: "Memory", width: 81, kind: "bytes" },
        { key: "threads", title: "Threads", width: 77, kind: "count" },
        { key: "ports", title: "Ports", width: 65, kind: "count" },
        { key: "pid", title: "PID", width: 76, kind: "plain" },
        { key: "user", title: "User", width: 94, kind: "text" },
    ] },
    { key: "energy", title: "Energy", name: "App Name", first: "energy", columns: [
        { key: "energy", title: "Energy Impact", width: 117, kind: "percent" },
        { key: "sleep", title: "Preventing Sleep", width: 124, kind: "yesNo" },
        { key: "user", title: "User", width: 94, kind: "text" },
    ] },
    { key: "disk", title: "Disk", name: "Process Name", first: "written", columns: [
        { key: "written", title: "Bytes Written", width: 109, kind: "bytes" },
        { key: "read", title: "Bytes Read", width: 109, kind: "bytes" },
        { key: "pid", title: "PID", width: 76, kind: "plain" },
        { key: "user", title: "User", width: 94, kind: "text" },
    ] },
    { key: "network", title: "Network", name: "Process Name", first: "sent", columns: [
        { key: "sent", title: "Sent Bytes", width: 97, kind: "bytes" },
        { key: "received", title: "Rcvd Bytes", width: 97, kind: "bytes" },
        { key: "sentPackets", title: "Sent Packets", width: 97, kind: "count" },
        { key: "receivedPackets", title: "Rcvd Packets", width: 97, kind: "count" },
        { key: "pid", title: "PID", width: 76, kind: "plain" },
        { key: "user", title: "User", width: 94, kind: "text" },
    ] },
];

export function tab(key) {
    return tabs.find(t => t.key === key) || tabs[0];
}

// Which processes a view lists, in the View menu's order and words.
export const categories = [
    { key: "all", title: "All Processes" },
    { key: "hierarchy", title: "All Processes, Hierarchically" },
    { key: "mine", title: "My Processes" },
    { key: "system", title: "System Processes" },
    { key: "others", title: "Other Users’ Processes" },
    { key: "active", title: "Active Processes" },
    { key: "inactive", title: "Inactive Processes" },
    { key: "windowed", title: "Windowed Processes" },
    { key: "gpu", title: "GPU Processes" },
    { key: "selected", title: "Selected Processes" },
];

export const signals = [
    { num: 1, name: "Hangup (SIGHUP)" },
    { num: 2, name: "Interrupt (SIGINT)" },
    { num: 3, name: "Quit (SIGQUIT)" },
    { num: 9, name: "Kill (SIGKILL)" },
    { num: 15, name: "Terminate (SIGTERM)" },
    { num: 19, name: "Stop (SIGSTOP)" },
    { num: 18, name: "Continue (SIGCONT)" },
    { num: 10, name: "User Defined 1 (SIGUSR1)" },
    { num: 12, name: "User Defined 2 (SIGUSR2)" },
];

export function categoryTitle(key) {
    const found = categories.find(c => c.key === key);
    return found ? found.title : "";
}

// 1234567 as 1,234,567.
export function count(n) {
    if (n === undefined || n === null || n < 0 || !isFinite(n))
        return "";
    const digits = String(Math.round(n));
    let out = "";
    for (let i = 0; i < digits.length; ++i) {
        if (i > 0 && (digits.length - i) % 3 === 0)
            out += ",";
        out += digits[i];
    }
    return out;
}

// A size as a Mac writes one: whole bytes and KB, MB to a tenth, GB and
// more to a hundredth, each unit 1024 of the one before.
export function bytes(n) {
    if (n === undefined || n === null || n < 0 || !isFinite(n))
        return "";
    if (n < 1024)
        return n === 1 ? "1 byte" : Math.round(n) + " bytes";
    const units = ["KB", "MB", "GB", "TB", "PB"];
    let value = n / 1024, unit = 0;
    // 1023.96 MB would be written 1024.0 MB: it is 1.00 GB.
    while (unit < units.length - 1 && Number(value.toFixed(unit === 0 ? 0 : unit === 1 ? 1 : 2)) >= 1024) {
        value /= 1024;
        ++unit;
    }
    return value.toFixed(unit === 0 ? 0 : unit === 1 ? 1 : 2) + " " + units[unit];
}

// What goes over the network in a second, in bits as macOS 27 writes it:
// 303.94 kb/s, 9.00 Mb/s.
export function bitRate(bytesPerSecond) {
    if (bytesPerSecond === undefined || bytesPerSecond === null || bytesPerSecond < 0 || !isFinite(bytesPerSecond))
        return "";
    const units = ["kb/s", "Mb/s", "Gb/s"];
    let value = bytesPerSecond * 8 / 1000, unit = 0;
    while (unit < units.length - 1 && Number(value.toFixed(2)) >= 1000) {
        value /= 1000;
        ++unit;
    }
    return value.toFixed(2) + " " + units[unit];
}

// Processor time: 41.47, 1:05.03, 3:18:23.44.
export function cpuTime(seconds) {
    if (seconds === undefined || seconds === null || seconds < 0 || !isFinite(seconds))
        return "";
    const hundredths = Math.round(seconds * 100);
    const h = Math.floor(hundredths / 360000);
    const m = Math.floor(hundredths / 6000) % 60;
    const s = Math.floor(hundredths / 100) % 60;
    const rest = hundredths % 100;
    const two = (v) => (v < 10 ? "0" : "") + v;
    if (h > 0)
        return h + ":" + two(m) + ":" + two(s) + "." + two(rest);
    if (m > 0)
        return m + ":" + two(s) + "." + two(rest);
    return s + "." + two(rest);
}

export function percent(value, digits) {
    if (value === undefined || value === null || value < 0 || !isFinite(value))
        return "";
    return value.toFixed(digits === undefined ? 1 : digits);
}

// A cell's words. A value that isn't known (the first sample has no rates;
// another user's process doesn't say what it read) leaves the cell empty,
// as a Mac's does.
export function cell(process, column) {
    const value = process[column.key];
    switch (column.kind) {
    case "percent": return percent(value, 1);
    case "time": return cpuTime(value);
    case "count": return count(value);
    case "bytes": return bytes(value);
    case "yesNo": return value === undefined || value === null ? "" : value ? "Yes" : "No";
    case "plain": return value === undefined || value === null || value < 0 ? "" : String(value);
    default: return value === undefined || value === null ? "" : String(value);
    }
}

// Whether a column's values are words (set from the left) or numbers (from
// the right); Yes and No sit in the middle.
export function alignment(column) {
    return column.kind === "text" ? "left" : column.kind === "yesNo" ? "center" : "right";
}

// An energy impact as a Mac reckons one: the processor's share plus what
// waking it costs (two ten-thousandths of a second a time).
export function energy(cpuPercent, wakeupsPerSecond) {
    if (cpuPercent === undefined || cpuPercent === null || cpuPercent < 0)
        return -1;
    const wakes = wakeupsPerSecond > 0 ? wakeupsPerSecond : 0;
    return cpuPercent + wakes * 0.02;
}

// The processes a view keeps. `me` is the user's id; `chosen` the process
// ids picked when Selected Processes was asked for.
export function kept(processes, category, me, chosen) {
    switch (category) {
    case "mine": return processes.filter(p => p.uid === me);
    case "system": return processes.filter(p => p.uid === 0);
    case "others": return processes.filter(p => p.uid !== 0 && p.uid !== me);
    case "active": return processes.filter(p => p.active);
    case "inactive": return processes.filter(p => !p.active);
    case "windowed": return processes.filter(p => !!p.windowed || (p.icon && p.icon !== ""));
    case "gpu": return processes.filter(p => !!p.usesGpu || (p.gpu && p.gpu > 0) || (p.gpuTime && p.gpuTime > 0));
    case "selected": return processes.filter(p => (chosen || []).indexOf(p.pid) >= 0);
    default: return processes.slice();
    }
}

// Those matching the search field: supports multi-word/quoted process names,
// numeric PID lookup ("42" or "pid:42"), parent PID ("ppid:1"), user filter
// ("user:root"), kind filter ("kind:64"), and "-" negation ("-user:root").
export function found(processes, text) {
    if (!Array.isArray(processes))
        return [];
    const want = (typeof text === "string" ? text : "").trim().toLowerCase();
    if (want === "")
        return processes;
    const tokens = [];
    let cur = "";
    let inQuotes = false;
    for (let i = 0; i < want.length; ++i) {
        const ch = want[i];
        if (ch === '"') {
            inQuotes = !inQuotes;
            continue;
        }
        if (!inQuotes && /\s/.test(ch)) {
            if (cur !== "") {
                tokens.push(cur);
                cur = "";
            }
            continue;
        }
        cur += ch;
    }
    if (cur !== "")
        tokens.push(cur);
    if (tokens.length === 0)
        return processes;
    return processes.filter(p => {
        const name = String(p.name ?? "").toLowerCase();
        const pidStr = String(p.pid ?? "");
        const ppidStr = String(p.ppid ?? "");
        const userStr = String(p.user ?? "").toLowerCase();
        const kindStr = String(p.kind ?? "").toLowerCase();
        return tokens.every(rawTok => {
            let negate = false;
            let tok = rawTok;
            if (tok.startsWith("-") && tok.length > 1) {
                negate = true;
                tok = tok.slice(1);
            }
            let hit = false;
            if (tok.startsWith("pid:")) {
                const q = tok.slice(4);
                hit = q === "" || pidStr === q || pidStr.indexOf(q) >= 0;
            } else if (tok.startsWith("ppid:")) {
                const q = tok.slice(5);
                hit = q === "" || ppidStr === q;
            } else if (tok.startsWith("user:")) {
                const q = tok.slice(5);
                hit = q === "" || userStr.indexOf(q) >= 0;
            } else if (tok.startsWith("kind:")) {
                const q = tok.slice(5);
                hit = q === "" || kindStr.indexOf(q) >= 0;
            } else if (/^\d+$/.test(tok)) {
                hit = pidStr.indexOf(tok) >= 0 || name.indexOf(tok) >= 0;
            } else {
                hit = name.indexOf(tok) >= 0;
            }
            return negate ? !hit : hit;
        });
    });
}

function unknown(value) {
    return value === undefined || value === null || (typeof value === "number" && (!isFinite(value) || value < 0));
}

// In order by one column. Names and users go by the alphabet in either
// case; what isn't known goes last whichever way the order runs; two alike
// keep to their process ids, so rows don't trade places between samples.
export function sorted(processes, key, descending) {
    const text = key === "name" || key === "user" || key === "kind";
    const out = processes.slice();
    out.sort((a, b) => {
        const x = a[key], y = b[key];
        const ux = unknown(x), uy = unknown(y);
        if (ux !== uy)
            return ux ? 1 : -1;
        let order = 0;
        if (!ux) {
            if (text)
                order = String(x).toLowerCase() < String(y).toLowerCase() ? -1 : String(x).toLowerCase() > String(y).toLowerCase() ? 1 : 0;
            else
                order = (x === y) ? 0 : (x < y ? -1 : 1);
        }
        if (order !== 0)
            return descending ? -order : order;
        return a.pid - b.pid;
    });
    return out;
}

// Build a depth-first process hierarchy ordered by `sortKey` among siblings.
// Each returned row carries `depth`, `hasChildren`, and `collapsed`.
export function hierarchically(processes, sortKey, descending, collapsed) {
    const byPid = Object.create(null);
    const kids = Object.create(null);
    const closed = collapsed || [];
    for (const p of processes) {
        byPid[p.pid] = p;
        kids[p.pid] = [];
    }
    const roots = [];
    for (const p of processes) {
        if (p.ppid !== undefined && p.ppid !== p.pid && byPid[p.ppid] !== undefined)
            kids[p.ppid].push(p);
        else
            roots.push(p);
    }
    const out = [];
    const visited = Object.create(null);
    function markHidden(nodes, depth) {
        if (depth > 128) return;
        for (const p of nodes) {
            if (visited[p.pid])
                continue;
            visited[p.pid] = true;
            if (kids[p.pid] && kids[p.pid].length > 0)
                markHidden(kids[p.pid], depth + 1);
        }
    }
    function walk(nodes, depth) {
        if (depth > 128) return;
        const ordered = sorted(nodes, sortKey, descending);
        for (const p of ordered) {
            if (visited[p.pid])
                continue;
            visited[p.pid] = true;
            const myKids = kids[p.pid] || [];
            const isCollapsed = closed.indexOf(p.pid) >= 0;
            out.push(Object.assign({}, p, { depth: depth, hasChildren: myKids.length > 0, collapsed: isCollapsed }));
            if (myKids.length > 0) {
                if (isCollapsed)
                    markHidden(myKids, depth + 1);
                else
                    walk(myKids, depth + 1);
            }
        }
    }
    walk(roots, 0);
    // Any cycle-disconnected remainder still appears at top level.
    for (const p of sorted(processes, sortKey, descending)) {
        if (!visited[p.pid])
            out.push(Object.assign({}, p, { depth: 0, hasChildren: false, collapsed: false }));
    }
    return out;
}

// What a view lists: kept by its category, then by the search, in order.
export function listed(processes, view) {
    if (view.category === "hierarchy")
        return hierarchically(found(processes, view.search), view.sortKey, view.descending, view.collapsed);
    return sorted(found(kept(processes, view.category, view.me, view.chosen), view.search), view.sortKey, view.descending);
}

// Compute the next multi-row PID selection for plain click, Cmd-click toggle, or Shift-click range.
export function selectRows(rows, currentSelected, anchorPid, clickedPid, cmdHeld, shiftHeld) {
    if (clickedPid < 0)
        return { selected: [], primary: -1, anchor: -1 };
    const cur = Array.isArray(currentSelected) ? currentSelected.slice() : [];
    if (shiftHeld && anchorPid >= 0) {
        const aIdx = rows.findIndex(p => p.pid === anchorPid);
        const cIdx = rows.findIndex(p => p.pid === clickedPid);
        if (aIdx >= 0 && cIdx >= 0) {
            const lo = Math.min(aIdx, cIdx), hi = Math.max(aIdx, cIdx);
            const range = rows.slice(lo, hi + 1).map(p => p.pid);
            if (cmdHeld) {
                const merged = cur.slice();
                for (const pid of range) {
                    if (merged.indexOf(pid) < 0)
                        merged.push(pid);
                }
                return { selected: merged, primary: clickedPid, anchor: anchorPid };
            }
            return { selected: range, primary: clickedPid, anchor: anchorPid };
        }
    }
    if (cmdHeld) {
        const idx = cur.indexOf(clickedPid);
        if (idx >= 0) {
            cur.splice(idx, 1);
            return { selected: cur, primary: cur.length > 0 ? cur[cur.length - 1] : -1, anchor: cur.length > 0 ? cur[cur.length - 1] : -1 };
        }
        cur.push(clickedPid);
        return { selected: cur, primary: clickedPid, anchor: clickedPid };
    }
    return { selected: [clickedPid], primary: clickedPid, anchor: clickedPid };
}

// The processor's shares between two readings of /proc/stat's first line
// (user, nice, system, idle, iowait, irq, softirq, steal): a Mac's User,
// System and Idle, of a hundred.
export function cpuShares(before, now) {
    if (!before || !now || before.length < 4 || now.length < 4)
        return { user: 0, system: 0, idle: 100 };
    const d = (i) => Math.max(0, (now[i] || 0) - (before[i] || 0));
    const user = d(0) + d(1);
    const system = d(2) + d(5) + d(6) + d(7);
    const idle = d(3) + d(4);
    const total = user + system + idle;
    if (total <= 0)
        return { user: 0, system: 0, idle: 100 };
    return { user: 100 * user / total, system: 100 * system / total, idle: 100 * idle / total };
}

// Per-core CPU usage shares (0..1) from /proc/stat's cpu0..cpuN counter arrays.
export function coreShares(beforeCores, nowCores) {
    if (!nowCores || nowCores.length === 0)
        return [];
    const out = [];
    for (let i = 0; i < nowCores.length; ++i) {
        const prev = beforeCores && i < beforeCores.length ? beforeCores[i] : null;
        const s = cpuShares(prev, nowCores[i]);
        const user = Math.max(0, Math.min(1, s.user / 100));
        const system = Math.max(0, Math.min(1 - user, s.system / 100));
        out.push({ user: user, system: system, total: Math.min(1, user + system) });
    }
    return out;
}

// Append one per-core sample tick to each core's rolling history array.
export function pushCoreHistory(histories, shares, limit) {
    const out = [];
    for (let i = 0; i < shares.length; ++i) {
        const prev = histories && i < histories.length ? histories[i] : [];
        out.push(pushed(prev, { user: shares[i].user, sys: shares[i].system }, limit));
    }
    return out;
}

// Append one per-GPU utilization tick (0..1) from sysfs `gpu_busy_percent` or process GPU sum.
export function pushGpuHistory(histories, gpus, processGpuSum, limit) {
    const list = (gpus && gpus.length > 0) ? gpus : [{ name: "GPU 1", busy: -1 }];
    const fallback = Math.max(0, Math.min(1, (processGpuSum || 0) / 100));
    const out = [];
    for (let i = 0; i < list.length; ++i) {
        const prev = histories && i < histories.length ? histories[i] : [];
        const b = list[i].busy;
        const val = (b !== undefined && b >= 0) ? Math.max(0, Math.min(1, b / 100)) : fallback;
        out.push(pushed(prev, { user: val, sys: 0 }, limit));
    }
    return out;
}

// Memory as a Mac's panel has it, from /proc/meminfo's numbers (in kB, the
// kernel's names) and `ZramUsed` (what zram holds, kB). In bytes. Used is
// what couldn't be had back without swapping; of it, wired is the kernel's
// own and what is locked in, compressed what zswap and zram hold, and the
// rest is apps'. Pressure is the share that isn't available, as a Mac
// draws it, and turns to a warning as little is left or the kernel says
// work stalls for memory (`some` and `full`: /proc/pressure/memory's ten
// second averages).
export function memory(info, some, full) {
    const kb = (name) => (info && info[name] > 0 ? info[name] : 0);
    const total = kb("MemTotal");
    const available = Math.min(total, kb("MemAvailable"));
    const used = total - available;
    const compressed = Math.min(used, kb("Zswap") + kb("ZramUsed"));
    const wired = Math.min(used - compressed, kb("SUnreclaim") + kb("KernelStack") + kb("PageTables") + kb("Percpu") + kb("Mlocked"));
    const share = total > 0 ? used / total : 0;
    let level = "normal";
    if (share > 0.95 || full >= 10)
        level = "critical";
    else if (share > 0.85 || some >= 10)
        level = "warning";
    return {
        physical: total * 1024,
        used: used * 1024,
        cached: Math.max(0, kb("Cached") + kb("Buffers") + kb("SReclaimable") - kb("Shmem")) * 1024,
        swapUsed: Math.max(0, kb("SwapTotal") - kb("SwapFree")) * 1024,
        app: (used - wired - compressed) * 1024,
        wired: wired * 1024,
        compressed: compressed * 1024,
        pressure: share,
        level: level,
    };
}

// How fast a counter runs between two readings, never backwards (a disk
// taken out, an interface gone).
export function rate(before, now, seconds) {
    if (before === undefined || before === null || now === undefined || now === null || !(seconds > 0))
        return 0;
    return Math.max(0, (now - before) / seconds);
}

// A history with one more reading, the oldest let go past `limit`.
export function pushed(history, value, limit) {
    const out = history.concat([value]);
    return out.length > limit ? out.slice(out.length - limit) : out;
}

// The top of a graph: the largest reading, but never under `least` (a quiet
// disk's line stays flat rather than drawing its noise tall).
export function ceiling(history, least) {
    let top = least > 0 ? least : 1;
    for (const value of history) {
        const v = typeof value === "number" ? value : Math.max(value.up || 0, value.down || 0);
        if (v > top)
            top = v;
    }
    return top;
}

// Filter idle wait frames from Sample / Spindump output when the user clicks
// "Hide Selected Frame" (restored when "Show hidden frames" is checked).
const idleFrameRe = /\b(futex_wait_queue|ep_poll|do_sys_poll|poll_schedule_timeout|schedule_hrtimeout_range|pipe_read|wait_woken)\b/;

export function filterSampleFrames(text, hideIdle) {
    const raw = String(text ?? "");
    const lines = raw === "" ? [] : raw.split("\n");
    if (!hideIdle)
        return { text: raw, lines: lines.length, hidden: 0 };
    const kept = [];
    let hidden = 0;
    for (const line of lines) {
        if (line.startsWith("    ") && idleFrameRe.test(line)) {
            ++hidden;
            continue;
        }
        kept.push(line);
    }
    return { text: kept.join("\n"), lines: kept.length, hidden };
}

// Format battery time remaining / time until full for the Energy panel.
export function formatBatteryTime(minutes, status, present, acOnline) {
    if (!present)
        return "—";
    if (status === "Full")
        return "Fully Charged";
    if (minutes !== undefined && minutes !== null && isFinite(minutes) && minutes >= 0) {
        const h = Math.floor(minutes / 60);
        const m = String(Math.floor(minutes % 60)).padStart(2, "0");
        return status === "Charging" ? (h + ":" + m + " until full") : (h + ":" + m);
    }
    if (status === "Charging" || acOnline)
        return "Charging";
    return "Calculating…";
}

export function formatWatts(watts) {
    return (watts !== undefined && watts !== null && isFinite(watts) && watts > 0.05) ? (Number(watts).toFixed(1) + " W") : "—";
}

// Fold child helper processes into their top-level app row for the Energy tab
// (matching macOS Activity Monitor, where browsers/Electron apps report total
// app + renderer/helper energy impact as one row).
export function foldAppEnergy(processes) {
    const list = processes || [];
    const byPid = Object.create(null);
    for (const p of list)
        byPid[p.pid] = p;

    function appRootOf(proc) {
        if (!proc || proc.pid <= 1)
            return null;
        let cur = proc;
        let root = null;
        const seen = Object.create(null);
        while (cur && !seen[cur.pid]) {
            seen[cur.pid] = true;
            if (cur.icon && cur.icon !== "" && cur.pid !== proc.pid)
                root = cur;
            const parent = byPid[cur.ppid];
            if (!parent || parent.pid <= 1)
                break;
            cur = parent;
        }
        return root;
    }

    const folded = Object.create(null);
    const order = [];
    const childToRoot = Object.create(null);
    for (const p of list) {
        const root = appRootOf(p);
        if (root) {
            childToRoot[p.pid] = root.pid;
        } else {
            folded[p.pid] = Object.assign({}, p, { helperCount: 0 });
            order.push(p.pid);
        }
    }
    for (const p of list) {
        const rid = childToRoot[p.pid];
        if (rid === undefined)
            continue;
        const target = folded[rid];
        if (!target) {
            folded[p.pid] = Object.assign({}, p, { helperCount: 0 });
            order.push(p.pid);
            continue;
        }
        target.energy = Math.max(0, target.energy || 0) + Math.max(0, p.energy || 0);
        target.cpu = Math.max(0, target.cpu || 0) + Math.max(0, p.cpu || 0);
        if (p.wakeups > 0)
            target.wakeups = Math.max(0, target.wakeups || 0) + p.wakeups;
        if (p.gpu > 0)
            target.gpu = Math.max(0, target.gpu || 0) + p.gpu;
        target.sleep = !!(target.sleep || p.sleep);
        target.helperCount = (target.helperCount || 0) + 1;
    }
    return order.map(pid => folded[pid]);
}

// Export the visible process table as CSV (RFC 4180) or TSV with column headers.
export function formatProcessTable(processes, columns, format, opts) {
    const list = processes || [];
    const cols = columns || [];
    const isCsv = format === "csv";
    const o = opts || {};
    const nameHeader = typeof o.nameHeader === "string" && o.nameHeader !== "" ? o.nameHeader : "Process Name";
    const locHeader = typeof o.localizeHeader === "function" ? o.localizeHeader : (title) => title;
    const locCell = typeof o.localizeCell === "function" ? o.localizeCell : (val) => val;
    const escapeCell = (raw) => {
        const s = String(raw ?? "");
        if (!isCsv)
            return s.replace(/[\t\r\n]+/g, " ");
        if (/[",\r\n]/.test(s))
            return '"' + s.replace(/"/g, '""') + '"';
        return s;
    };
    const sep = isCsv ? "," : "\t";
    const header = [nameHeader].concat(cols.map(c => locHeader(c.title, c))).map(escapeCell).join(sep);
    const lines = [header];
    for (const proc of list) {
        const vals = [proc.name].concat(cols.map(c => locCell(cell(proc, c), c, proc)));
        lines.push(vals.map(escapeCell).join(sep));
    }
    return lines.join("\n") + "\n";
}
