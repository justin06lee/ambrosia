// Sanitize and normalize Freedesktop / KDE notification bodies for Qt Text.StyledText
// and plain text consumers (Accessible.name, clipboard copy, stacked summaries).
// Strips harmless structural/formatting HTML tags (<html>, <tt>, <p>, <div>, <code>,
// <span>, <font>, <a>, <img>, etc.) keeping their inner text so real KDE/systemd
// notifications like "<html>The background service <tt>ollama.service</tt>..." never
// display raw tags, while preserving safe inline markup (<b>, <i>, <u>, <br>) and
// blocking script/style/XSS payloads.

function decodeEntity(match, numDec, numHex, named) {
    if (numDec !== undefined) {
        const cp = parseInt(numDec, 10);
        if (isNaN(cp) || cp < 0x20 || cp > 0x10ffff || (cp >= 0xd800 && cp <= 0xdfff)) {
            return (cp === 0x09 || cp === 0x0a) ? String.fromCodePoint(cp) : "";
        }
        return String.fromCodePoint(cp);
    }
    if (numHex !== undefined) {
        const cp = parseInt(numHex, 16);
        if (isNaN(cp) || cp < 0x20 || cp > 0x10ffff || (cp >= 0xd800 && cp <= 0xdfff)) {
            return (cp === 0x09 || cp === 0x0a) ? String.fromCodePoint(cp) : "";
        }
        return String.fromCodePoint(cp);
    }
    const key = String(named || "").toLowerCase();
    if (key === "amp") return "&";
    if (key === "lt") return "<";
    if (key === "gt") return ">";
    if (key === "quot") return "\"";
    if (key === "apos") return "'";
    if (key === "nbsp") return " ";
    if (key === "ndash") return "\u2013";
    if (key === "mdash") return "\u2014";
    if (key === "hellip") return "\u2026";
    return match;
}

function decodeHtmlEntities(s) {
    return s.replace(/&(?:#(\d{1,7})|#[xX]([0-9a-fA-F]{1,6})|([a-zA-Z]{2,10}));/g, decodeEntity);
}

function escapeStyled(s) {
    return s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
}

function stripDangerousBlocks(s) {
    return s
        .replace(/<!--[\s\S]*?-->/g, "")
        .replace(/<\s*(script|style|head)\b[^>]*>[\s\S]*?<\s*\/\s*\1\s*>/gi, "");
}

function normalizeBreaks(s) {
    return s
        .replace(/\r\n?/g, "\n")
        .replace(/<\s*br\s*\/?\s*>/gi, "\n")
        .replace(/<\s*\/\s*(?:p|div|li|tr|h[1-6]|blockquote)\s*>/gi, "\n")
        .replace(/<\s*li(?:\s[^<>]*)?>/gi, "\n\u2022 ");
}

export function sanitizeNotificationBody(raw) {
    let s = String(raw ?? "").replace(/\0/g, "");
    if (!s) return "";
    s = stripDangerousBlocks(s);
    s = normalizeBreaks(s);

    // Protect safe Freedesktop inline tags (<b>, <i>, <u>, plus <strong>/<em> mapped to b/i).
    const tokens = [];
    s = s.replace(/<\s*(\/?)\s*(b|strong|i|em|u)(?:\s+[^<>]*)?\s*>/gi, (_, slash, tag) => {
        const lower = tag.toLowerCase();
        const canonical = lower === "strong" ? "b" : lower === "em" ? "i" : lower;
        const idx = tokens.length;
        tokens.push("<" + (slash ? "/" : "") + canonical + ">");
        return "\u0000" + idx + "\u0000";
    });

    // Strip all other HTML tags (<html>, <tt>, <p>, <code>, <a>, <img>, <font>, etc.),
    // preserving inner text and leaving non-tag math like "a < b && c > d" intact.
    s = s.replace(/<\/?[a-zA-Z][a-zA-Z0-9:-]*(?:\s+[^<>]*)?\/?>/g, "");

    // Decode HTML entities once, normalize newlines, and escape for Qt StyledText.
    s = decodeHtmlEntities(s);
    s = s.replace(/[ \t]+\n/g, "\n").replace(/\n[ \t]+/g, "\n").replace(/\n{3,}/g, "\n\n").trim();
    if (!s) return "";

    const escaped = escapeStyled(s).replace(/\n/g, "<br>");
    return escaped.replace(/\u0000(\d+)\u0000/g, (_, idx) => tokens[Number(idx)] ?? "");
}

export function plainNotificationText(raw) {
    let s = String(raw ?? "").replace(/\0/g, "");
    if (!s) return "";
    s = stripDangerousBlocks(s);
    s = normalizeBreaks(s);
    s = s.replace(/<\/?[a-zA-Z][a-zA-Z0-9:-]*(?:\s+[^<>]*)?\/?>/g, "");
    s = decodeHtmlEntities(s);
    return s.replace(/\s+/g, " ").trim();
}
