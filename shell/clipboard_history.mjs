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

// Event-driven helper invoked by `wl-paste --watch sh -c "$CLIPBOARD_WATCH_HELPER"`.
// Captures files (text/uri-list), images (png/jpeg/webp <= 10 MiB), and UTF-8 text
// even when the shell does not hold Wayland keyboard focus. Fails CLOSED on
// x-kde-passwordManagerHint ("secret" or empty) checked both BEFORE and AFTER reading.
export const CLIPBOARD_WATCH_HELPER =
    'if ! command -v wl-paste >/dev/null 2>&1; then exit 0; fi; '
    + 'check_secret() { '
    + '  t=$(wl-paste --list-types 2>/dev/null) || return 2; '
    + '  hint_type=$(printf "%s\\n" "$t" | grep -im1 "^\\(application/\\)\\?x-kde-passwordManagerHint$" || true); '
    + '  if [ -n "$hint_type" ]; then '
    + '    v=$(wl-paste --no-newline --type "$hint_type" 2>/dev/null | tr "[:upper:]" "[:lower:]" | tr -d "[:space:]"); '
    + '    if [ -z "$v" ] || [ "$v" = "secret" ]; then return 1; fi; '
    + '  fi; '
    + '  return 0; '
    + '}; '
    + 'check_secret || exit 0; '
    + 'types=$(wl-paste --list-types 2>/dev/null) || exit 0; '
    + 'if printf "%s\\n" "$types" | grep -qx "text/uri-list"; then '
    + '  b64=$(wl-paste --no-newline --type text/uri-list 2>/dev/null | head -c 65536 | base64 | tr -d "\\n") || exit 0; '
    + '  [ -n "$b64" ] || exit 0; '
    + '  check_secret || exit 0; '
    + '  printf "FILES\\t%s\\n" "$b64"; exit 0; '
    + 'fi; '
    + 'img_mime=$(printf "%s\\n" "$types" | grep -m1 -E "^image/(png|jpeg|webp)$" || true); '
    + 'if [ -n "$img_mime" ]; then '
    + '  ext=${img_mime#image/}; '
    + '  dir="${XDG_RUNTIME_DIR:-/tmp}/ambrosia-clip"; '
    + '  mkdir -p "$dir" && chmod 700 "$dir" 2>/dev/null || true; '
    + '  out=$(mktemp "$dir/clip-XXXXXX.$ext") || exit 0; '
    + '  chmod 600 "$out" 2>/dev/null || true; '
    + '  if ! wl-paste --type "$img_mime" 2>/dev/null | head -c 10485761 >"$out"; then rm -f -- "$out"; exit 0; fi; '
    + '  sz=$(wc -c <"$out" 2>/dev/null | tr -d " "); '
    + '  if [ -z "$sz" ] || [ "$sz" -le 0 ] || [ "$sz" -gt 10485760 ]; then rm -f -- "$out"; exit 0; fi; '
    + '  if ! check_secret; then rm -f -- "$out"; exit 0; fi; '
    + '  printf "IMAGE\\t%s\\t%s\\t%s\\n" "$img_mime" "$sz" "$out"; exit 0; '
    + 'fi; '
    + 'if printf "%s\\n" "$types" | grep -qE "^text/plain(;charset=utf-8)?$|^UTF8_STRING$"; then '
    + '  b64=$(wl-paste --no-newline 2>/dev/null | head -c 65536 | base64 | tr -d "\\n") || exit 0; '
    + '  [ -n "$b64" ] || exit 0; '
    + '  check_secret || exit 0; '
    + '  printf "TEXT\\t%s\\n" "$b64"; exit 0; '
    + 'fi';

export function formatBytes(n) {
    const bytes = Number(n || 0);
    if (!Number.isFinite(bytes) || bytes <= 0) return "0 B";
    if (bytes < 1024) return `${Math.round(bytes)} B`;
    if (bytes < 1024 * 1024) return `${Math.round(bytes / 1024)} KB`;
    return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
}

// Pure RFC 4648 base64 -> UTF-8 string decoder (avoids deprecated Qt.atob which
// differs from the Web API and corrupts multi-byte UTF-8 such as Korean Hangul).
const B64_ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
export function decodeBase64Utf8(b64) {
    const s = String(b64 ?? "").replace(/[^A-Za-z0-9+/=]/g, "");
    if (!s) return "";
    const bytes = [];
    for (let i = 0; i < s.length; i += 4) {
        const c0 = B64_ALPHABET.indexOf(s[i]);
        const c1 = i + 1 < s.length ? B64_ALPHABET.indexOf(s[i + 1]) : -1;
        const c2 = i + 2 < s.length && s[i + 2] !== "=" ? B64_ALPHABET.indexOf(s[i + 2]) : -1;
        const c3 = i + 3 < s.length && s[i + 3] !== "=" ? B64_ALPHABET.indexOf(s[i + 3]) : -1;
        if (c0 < 0 || c1 < 0) break;
        bytes.push((c0 << 2) | (c1 >> 4));
        if (c2 >= 0) {
            bytes.push(((c1 & 0x0f) << 4) | (c2 >> 2));
            if (c3 >= 0)
                bytes.push(((c2 & 0x03) << 6) | c3);
        }
    }
    let out = "";
    for (let i = 0; i < bytes.length; ) {
        const b0 = bytes[i++];
        if (b0 < 0x80) {
            out += String.fromCharCode(b0);
        } else if ((b0 & 0xe0) === 0xc0 && i < bytes.length) {
            const b1 = bytes[i++];
            out += String.fromCharCode(((b0 & 0x1f) << 6) | (b1 & 0x3f));
        } else if ((b0 & 0xf0) === 0xe0 && i + 1 < bytes.length) {
            const b1 = bytes[i++], b2 = bytes[i++];
            out += String.fromCharCode(((b0 & 0x0f) << 12) | ((b1 & 0x3f) << 6) | (b2 & 0x3f));
        } else if ((b0 & 0xf8) === 0xf0 && i + 2 < bytes.length) {
            const b1 = bytes[i++], b2 = bytes[i++], b3 = bytes[i++];
            const cp = (((b0 & 0x07) << 18) | ((b1 & 0x3f) << 12) | ((b2 & 0x3f) << 6) | (b3 & 0x3f)) - 0x10000;
            out += String.fromCharCode(0xd800 + (cp >> 10), 0xdc00 + (cp & 0x3ff));
        } else {
            out += "\ufffd";
        }
    }
    return out;
}

export function parseUriList(raw) {
    const out = [];
    const lines = String(raw ?? "").split(/\r?\n/);
    for (let i = 0; i < lines.length; ++i) {
        const s = lines[i].trim();
        if (s === "" || s.startsWith("#")) continue;
        out.push(s);
    }
    return out;
}

export function pushRichClip(entries, item, nowMs = Date.now(), opts = {}) {
    const cfg = opts && typeof opts === "object" ? opts : {};
    const now = Number.isFinite(Number(nowMs)) ? Number(nowMs) : Date.now();
    const maxItems = Math.max(0, Math.floor(Number.isFinite(Number(cfg.maxItems)) ? Number(cfg.maxItems) : DEFAULT_MAX_ITEMS));
    const maxAgeMs = Number.isFinite(Number(cfg.maxAgeMs)) ? Number(cfg.maxAgeMs) : DEFAULT_MAX_AGE_MS;
    const prev = Array.isArray(entries) ? entries : [];
    const fresh = pruneClips(prev, now, maxAgeMs);
    const expiredPaths = prev
        .filter(e => e && e.imagePath && !fresh.includes(e))
        .map(e => e.imagePath);

    if (!item || typeof item !== "object")
        return { entries: fresh, evictedPaths: expiredPaths };

    let nextEntry = null;
    if (item.kind === "Image") {
        const imgPath = String(item.imagePath ?? "").trim();
        if (!imgPath)
            return { entries: fresh, evictedPaths: expiredPaths };
        const mime = String(item.mime ?? "image/png");
        const fmt = mime.replace(/^image\//i, "").toUpperCase() || "IMAGE";
        const sz = formatBytes(item.byteSize);
        nextEntry = {
            text: "image:" + imgPath,
            kind: "Image",
            mime: mime,
            byteSize: Number(item.byteSize || 0),
            imagePath: imgPath,
            preview: `Image (${fmt} · ${sz})`,
            meta: `Image · ${fmt} · ${sz}`,
            ts: now,
        };
    } else if (item.kind === "Files") {
        const uris = Array.isArray(item.uris) ? item.uris.filter(Boolean) : parseUriList(item.text);
        if (uris.length === 0)
            return { entries: fresh, evictedPaths: expiredPaths };
        const names = uris.map(u => {
            try {
                const decoded = decodeURIComponent(String(u).replace(/^file:\/\//i, ""));
                const slash = decoded.lastIndexOf("/");
                return slash >= 0 ? decoded.slice(slash + 1) : decoded;
            } catch (e) {
                return String(u);
            }
        }).filter(Boolean);
        const rawText = uris.join("\r\n");
        const preview = names.length === 1
            ? names[0]
            : `${names.length} files (${names.slice(0, 2).join(", ")}${names.length > 2 ? "…" : ""})`;
        nextEntry = {
            text: rawText,
            kind: "Files",
            mime: "text/uri-list",
            preview: makePreview(preview),
            meta: `Files · ${uris.length} ${uris.length === 1 ? "item" : "items"}`,
            ts: now,
        };
    } else {
        const nextList = pushClip(fresh, item.text, now, opts);
        return { entries: nextList, evictedPaths: expiredPaths };
    }

    const dedup = fresh.filter(e => e.text !== nextEntry.text);
    const combined = [nextEntry].concat(dedup);
    const kept = combined.slice(0, maxItems);
    const overflow = combined.slice(maxItems)
        .filter(e => e && e.imagePath)
        .map(e => e.imagePath);
    return { entries: kept, evictedPaths: expiredPaths.concat(overflow) };
}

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

function _tr(tr, s) {
    return (tr && typeof tr.t === "function") ? tr.t(s) : s;
}
function _fmt(tr, s, ...args) {
    if (tr && typeof tr.fmt === "function")
        return tr.fmt(s, ...args);
    let out = String(s);
    for (let i = 0; i < args.length; ++i)
        out = out.replace("%" + (i + 1), String(args[i]));
    return out;
}

export function makeMeta(text, tr = null) {
    const s = String(text ?? "");
    const lines = s.split(/\r?\n/).length;
    if (lines > 1)
        return _fmt(tr, "%1 lines · %2 chars", lines, s.length);
    const kind = clipKind(s);
    const lenLabel = s.length === 1 ? _fmt(tr, "%1 char", s.length) : _fmt(tr, "%1 chars", s.length);
    return kind ? `${_tr(tr, kind)} · ${lenLabel}` : lenLabel;
}

export function formatClipAge(ts, nowMs = Date.now(), tr = null) {
    const nTs = Number(ts || 0);
    const nNow = Number(nowMs);
    if (!Number.isFinite(nTs) || !Number.isFinite(nNow))
        return _tr(tr, "Just now");
    const diffSec = Math.max(0, Math.floor((nNow - nTs) / 1000));
    if (diffSec < 60)
        return _tr(tr, "Just now");
    const mins = Math.floor(diffSec / 60);
    if (mins < 60)
        return _fmt(tr, "%1m ago", mins);
    const hours = Math.floor(mins / 60);
    return _fmt(tr, "%1h ago", hours);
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

function formatEntryMeta(e, tr) {
    if (!tr) return e.meta || makeMeta(e.text);
    if (e.kind === "Image") {
        const mime = String(e.mime || "image/png");
        const fmtName = mime.replace(/^image\//i, "").toUpperCase() || "IMAGE";
        return _fmt(tr, "Image · %1 · %2", fmtName, formatBytes(e.byteSize));
    }
    if (e.kind === "Files") {
        const cnt = parseUriList(e.text).length || 1;
        return cnt === 1 ? _fmt(tr, "Files · %1 item", cnt) : _fmt(tr, "Files · %1 items", cnt);
    }
    return makeMeta(e.text, tr);
}

function formatEntryPreview(e, tr) {
    if (tr && e.kind === "Image") {
        const mime = String(e.mime || "image/png");
        const fmtName = mime.replace(/^image\//i, "").toUpperCase() || "IMAGE";
        return _fmt(tr, "Image (%1 · %2)", fmtName, formatBytes(e.byteSize));
    }
    return e.preview || makePreview(e.text);
}

export function searchClips(entries, query, nowMs = Date.now(), maxAgeMs = DEFAULT_MAX_AGE_MS, tr = null) {
    const { explicit, filter } = parseClipboardQuery(query);
    const live = pruneClips(entries, nowMs, maxAgeMs);
    if (live.length === 0)
        return { explicit, items: [] };
    if (explicit) {
        const terms = filter === "" ? [] : filter.split(/\s+/).filter(Boolean);
        const matched = terms.length === 0
            ? live
            : live.filter(e => {
                const lower = `${e.text} ${e.preview || ""} ${e.meta || ""}`.toLowerCase();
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
                kind: e.kind || "",
                mime: e.mime || "",
                byteSize: Number(e.byteSize || 0),
                imagePath: e.imagePath || "",
                preview: formatEntryPreview(e, tr),
                detail: `${formatClipAge(e.ts, nowMs, tr)} · ${formatEntryMeta(e, tr)}`,
                rank: 9.2 - i * 0.01,
            })),
        };
    }
    if (filter.length < 3)
        return { explicit: false, items: [] };
    const matched = live.filter(e => `${e.text} ${e.preview || ""}`.toLowerCase().includes(filter));
    return {
        explicit: false,
        items: matched.slice(0, 3).map((e, i) => ({
            text: e.text,
            kind: e.kind || "",
            mime: e.mime || "",
            imagePath: e.imagePath || "",
            preview: formatEntryPreview(e, tr),
            detail: _fmt(tr, "Clipboard · %1", formatClipAge(e.ts, nowMs, tr)),
            rank: 1.8 - i * 0.05,
        })),
    };
}
