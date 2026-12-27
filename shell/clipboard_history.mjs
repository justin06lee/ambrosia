// Pure engine for macOS 27 Spotlight Clipboard History (8-hour rolling buffer).

export const DEFAULT_MAX_ITEMS = 25;
export const DEFAULT_MAX_CHARS = 8192;
export const DEFAULT_MAX_AGE_MS = 8 * 60 * 60 * 1000;

export function durationToMaxAgeMs(code) {
    const k = String(code ?? "").trim().toLowerCase();
    if (k === "30m") return 30 * 60 * 1000;
    if (k === "8h") return 8 * 60 * 60 * 1000;
    if (k === "7d") return 7 * 24 * 60 * 60 * 1000;
    return DEFAULT_MAX_AGE_MS;
}

// Checks MIME type list & optional hint payload for KDE/Wayland password-manager
// secret marker (`x-kde-passwordManagerHint` = "secret" or empty).
export function hasPasswordManagerHint(mimeTypesText, hintValue = "secret") {
    const lines = String(mimeTypesText ?? "").split(/\r?\n/).map(s => s.trim().toLowerCase()).filter(Boolean);
    const hasType = lines.includes("x-kde-passwordmanagerhint") || lines.includes("application/x-kde-passwordmanagerhint");
    if (!hasType)
        return false;
    const val = String(hintValue ?? "").trim().toLowerCase();
    return val === "" || val === "secret";
}

// Shell probe run by ClipboardHistory.qml via Quickshell.Io.Process (`sh -c`, arg $1 = probe seq).
// Fails CLOSED: emits "OK:<seq>\n<exact clipboard text>" ONLY when wl-paste succeeds,
// neither before nor after reading the text carries x-kde-passwordManagerHint ("secret" or empty),
// and the clipboard bytes were read without error.
export const CLIPBOARD_PROBE_SCRIPT =
    'seq="$1"; '
    + 'if ! command -v wl-paste >/dev/null 2>&1; then printf "NO_TOOL:%s\\n" "$seq"; exit 0; fi; '
    + 'check_secret() { '
    + '  t=$(wl-paste --list-types 2>/dev/null) || return 2; '
    + '  hint_type=$(printf "%s\\n" "$t" | grep -im1 "^\\(application/\\)\\?x-kde-passwordManagerHint$" || true); '
    + '  if [ -n "$hint_type" ]; then '
    + '    v=$(wl-paste --no-newline --type "$hint_type" 2>/dev/null | tr "[:upper:]" "[:lower:]" | tr -d "[:space:]"); '
    + '    if [ -z "$v" ] || [ "$v" = "secret" ]; then return 1; fi; '
    + '  fi; '
    + '  return 0; '
    + '}; '
    + 'check_secret; rc=$?; '
    + 'if [ "$rc" -eq 1 ]; then printf "SECRET:%s\\n" "$seq"; exit 0; fi; '
    + 'if [ "$rc" -ne 0 ]; then printf "ERR:%s\\n" "$seq"; exit 0; fi; '
    + 'body=$(wl-paste --no-newline 2>/dev/null; rc=$?; printf "X"; exit "$rc") || { printf "ERR:%s\\n" "$seq"; exit 0; }; '
    + 'body=${body%X}; '
    + 'check_secret; rc=$?; '
    + 'if [ "$rc" -eq 1 ]; then printf "SECRET:%s\\n" "$seq"; exit 0; fi; '
    + 'if [ "$rc" -ne 0 ]; then printf "ERR:%s\\n" "$seq"; exit 0; fi; '
    + 'printf "OK:%s\\n%s" "$seq" "$body"';

export function isSecretProbeOutput(probeOutput) {
    return String(probeOutput ?? "").trim().toUpperCase().startsWith("SECRET");
}

// Strict fail-closed parser for CLIPBOARD_PROBE_SCRIPT output.
// Accepts ONLY an exact "OK:<expectedSeq>\n<probedText>" response.
// Returns { ok, seq, text }: seq is the parsed integer tag (or -1 if unparseable/empty)
// so callers can distinguish stale/aborted probes from the active probe.
export function parseSafeProbeOutput(probeOutput, expectedSeq) {
    const raw = String(probeOutput ?? "");
    const nl = raw.indexOf("\n");
    const header = (nl >= 0 ? raw.slice(0, nl) : raw).replace(/\r$/, "");
    const body = nl >= 0 ? raw.slice(nl + 1) : "";
    const m = header.match(/^(OK|SECRET|NO_TOOL|ERR):(\d+)$/);
    if (!m)
        return { ok: false, seq: -1, text: "" };
    const seq = Number(m[2]);
    if (m[1] !== "OK" || nl < 0 || seq !== Number(expectedSeq))
        return { ok: false, seq, text: "" };
    return { ok: true, seq, text: body };
}

export function makePreview(text) {
    const clean = String(text ?? "").replace(/\s+/g, " ").trim();
    return clean.length > 96 ? clean.slice(0, 95) + "…" : clean;
}

export function clipKind(text) {
    const trimmed = String(text ?? "").trim();
    if (!trimmed || /[\r\n]/.test(trimmed))
        return "";
    if (/^https?:\/\/\S+$/i.test(trimmed))
        return "URL";
    if (/^#(?:[0-9a-f]{3}|[0-9a-f]{4}|[0-9a-f]{6}|[0-9a-f]{8})$/i.test(trimmed)
        || /^(?:rgba?|hsla?|oklch)\([^)]+\)$/i.test(trimmed))
        return "Color";
    if (/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(trimmed))
        return "Email";
    if (/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(trimmed))
        return "UUID";
    if (/^(?:(?:25[0-5]|2[0-4]\d|1?\d?\d)\.){3}(?:25[0-5]|2[0-4]\d|1?\d?\d)(?::\d{1,5})?$/.test(trimmed))
        return "IP";
    if (/^\+?\d[\d\s().-]{6,18}\d$/.test(trimmed) && (trimmed.match(/\d/g) || []).length >= 7)
        return "Phone";
    if (/^(?:~\/|\/[a-zA-Z0-9._-]+)\S*$/.test(trimmed))
        return "Path";
    if ((trimmed.startsWith("{") && trimmed.endsWith("}")) || (trimmed.startsWith("[") && trimmed.endsWith("]"))) {
        try {
            const parsed = JSON.parse(trimmed);
            if (parsed && typeof parsed === "object")
                return "JSON";
        } catch (e) {}
    }
    return "";
}

export function makeMeta(text) {
    const s = String(text ?? "");
    const lines = s.split(/\r?\n/).length;
    if (lines > 1)
        return `${lines} lines · ${s.length} chars`;
    const kind = clipKind(s);
    const lenLabel = `${s.length} ${s.length === 1 ? "char" : "chars"}`;
    return kind ? `${kind} · ${lenLabel}` : lenLabel;
}

export function formatClipAge(ts, nowMs = Date.now()) {
    const nTs = Number(ts || 0);
    const nNow = Number(nowMs);
    if (!Number.isFinite(nTs) || !Number.isFinite(nNow))
        return "Just now";
    const diffSec = Math.max(0, Math.floor((nNow - nTs) / 1000));
    if (diffSec < 60)
        return "Just now";
    const mins = Math.floor(diffSec / 60);
    if (mins < 60)
        return `${mins}m ago`;
    const hours = Math.floor(mins / 60);
    return `${hours}h ago`;
}

export function pruneClips(entries, nowMs = Date.now(), maxAgeMs = DEFAULT_MAX_AGE_MS) {
    if (!Array.isArray(entries))
        return [];
    const now = Number.isFinite(Number(nowMs)) ? Number(nowMs) : Date.now();
    const limitAge = Number.isFinite(Number(maxAgeMs)) ? Number(maxAgeMs) : DEFAULT_MAX_AGE_MS;
    return entries.filter(e => {
        if (!e || typeof e.text !== "string" || e.text.trim() === "")
            return false;
        const ts = Number(e.ts || 0);
        return Number.isFinite(ts) && (now - ts) <= limitAge;
    });
}

export function isSensitiveClip(text) {
    const s = String(text ?? "");
    if (/-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----/.test(s))
        return true;
    if (/\b(?:AKIA|ASIA)[0-9A-Z]{16}\b/.test(s))
        return true;
    if (/\b(?:gh[pousr]_[A-Za-z0-9_]{20,}|github_pat_[A-Za-z0-9_]{20,})\b/.test(s))
        return true;
    if (/\b(?:sk|rk)_live_[A-Za-z0-9]{16,}\b/.test(s))
        return true;
    if (/\bsk-(?:ant|proj)-[A-Za-z0-9_-]{20,}\b/.test(s))
        return true;
    if (/\bxox[baprs]-[0-9A-Za-z-]{10,}\b/.test(s))
        return true;
    if (/\bAIza[0-9A-Za-z_-]{35}\b/.test(s))
        return true;
    if (/\beyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\b/.test(s))
        return true;
    if (/^\s*Bearer\s+[A-Za-z0-9._~+/=-]{20,}\s*$/i.test(s))
        return true;
    if (/\b[a-z][a-z0-9+.-]*:\/\/[^/\s:@]+:[^/\s@]+@[^\s]+/i.test(s))
        return true;
    return false;
}

export function pushClip(entries, text, nowMs = Date.now(), opts = {}) {
    const cfg = opts && typeof opts === "object" ? opts : {};
    const now = Number.isFinite(Number(nowMs)) ? Number(nowMs) : Date.now();
    const maxItems = Math.max(0, Math.floor(Number.isFinite(Number(cfg.maxItems)) ? Number(cfg.maxItems) : DEFAULT_MAX_ITEMS));
    const maxChars = Math.max(1, Math.floor(Number.isFinite(Number(cfg.maxChars)) ? Number(cfg.maxChars) : DEFAULT_MAX_CHARS));
    const maxAgeMs = Number.isFinite(Number(cfg.maxAgeMs)) ? Number(cfg.maxAgeMs) : DEFAULT_MAX_AGE_MS;
    const raw = typeof text === "string" ? text : String(text ?? "");
    if (raw.trim() === "" || isSensitiveClip(raw))
        return pruneClips(entries, now, maxAgeMs);
    const bounded = raw.length > maxChars ? raw.slice(0, maxChars) : raw;
    const fresh = pruneClips(entries, now, maxAgeMs).filter(e => e.text !== bounded);
    const next = [{
        text: bounded,
        kind: clipKind(bounded),
        preview: makePreview(bounded),
        meta: makeMeta(bounded),
        ts: now,
    }].concat(fresh);
    return next.slice(0, maxItems);
}

export function parseClipboardQuery(query) {
    const raw = String(query ?? "").trim();
    if (!raw)
        return { explicit: false, filter: "" };
    const m = raw.match(/^(?:clip|clipboard|cb)(?:\s+(.*))?$/i);
    if (m)
        return { explicit: true, filter: (m[1] ?? "").trim().toLowerCase() };
    return { explicit: false, filter: raw.toLowerCase() };
}

export function searchClips(entries, query, nowMs = Date.now(), maxAgeMs = DEFAULT_MAX_AGE_MS) {
    const { explicit, filter } = parseClipboardQuery(query);
    const live = pruneClips(entries, nowMs, maxAgeMs);
    if (live.length === 0)
        return { explicit, items: [] };
    if (explicit) {
        const terms = filter === "" ? [] : filter.split(/\s+/).filter(Boolean);
        const matched = terms.length === 0
            ? live
            : live.filter(e => {
                const lower = e.text.toLowerCase();
                const k = (e.kind || clipKind(e.text)).toLowerCase();
                return terms.every(rawTerm => {
                    let neg = false;
                    let term = rawTerm;
                    if (term.startsWith("-") && term.length > 1) {
                        neg = true;
                        term = term.slice(1);
                    }
                    const singular = term.endsWith("s") && term.length > 2 ? term.slice(0, -1) : term;
                    const hit = lower.includes(term) || (k !== "" && (k === term || k === singular));
                    return neg ? !hit : hit;
                });
            });
        return {
            explicit: true,
            items: matched.slice(0, 8).map((e, i) => ({
                text: e.text,
                preview: e.preview || makePreview(e.text),
                detail: `${formatClipAge(e.ts, nowMs)} · ${e.meta || makeMeta(e.text)}`,
                rank: 9.2 - i * 0.01,
            })),
        };
    }
    if (filter.length < 3)
        return { explicit: false, items: [] };
    const matched = live.filter(e => e.text.toLowerCase().includes(filter));
    return {
        explicit: false,
        items: matched.slice(0, 3).map((e, i) => ({
            text: e.text,
            preview: e.preview || makePreview(e.text),
            detail: `Clipboard · ${formatClipAge(e.ts, nowMs)}`,
            rank: 1.8 - i * 0.05,
        })),
    };
}
