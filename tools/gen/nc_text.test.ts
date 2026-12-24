import { describe, expect, test } from "bun:test";
// @ts-expect-error .mjs shell helper
import { sanitizeNotificationBody, plainNotificationText } from "../../shell/nc_text.mjs";

describe("Notification Center body sanitizer (shell/nc_text.mjs)", () => {
    test("strips KDE/systemd <html> and <tt> wrapper tags cleanly", () => {
        const raw = "<html>The background service <tt>ollama.service</tt> has been terminated by the Linux kernel because the system is low on memory.</html>";
        expect(sanitizeNotificationBody(raw)).toBe(
            "The background service ollama.service has been terminated by the Linux kernel because the system is low on memory."
        );
        expect(plainNotificationText(raw)).toBe(
            "The background service ollama.service has been terminated by the Linux kernel because the system is low on memory."
        );
    });

    test("preserves safe Freedesktop inline tags and normalizes strong/em/br", () => {
        const raw = "<b>Build</b> <strong>succeeded</strong> in <em>2.4s</em><br/>Line <u>two</u>";
        expect(sanitizeNotificationBody(raw)).toBe("<b>Build</b> <b>succeeded</b> in <i>2.4s</i><br>Line <u>two</u>");
        expect(plainNotificationText(raw)).toBe("Build succeeded in 2.4s Line two");
    });

    test("blocks XSS payloads (script, style, img, a href) without printing raw tags", () => {
        const raw = "<script>alert(1)</script><style>body{color:red}</style><img src=x onerror=alert(1)><a href='javascript:evil()'>Open link</a>";
        expect(sanitizeNotificationBody(raw)).toBe("Open link");
        expect(plainNotificationText(raw)).toBe("Open link");
    });

    test("preserves literal comparisons and decodes entities without double-escaping", () => {
        const raw = "<html>CPU &gt; 90% &amp; temp < 85C &quot;ok&quot;</html>";
        expect(sanitizeNotificationBody(raw)).toBe("CPU &gt; 90% &amp; temp &lt; 85C \"ok\"");
        expect(plainNotificationText(raw)).toBe("CPU > 90% & temp < 85C \"ok\"");
    });

    test("converts paragraph blocks to line breaks and trims whitespace", () => {
        const raw = "<html><body><p>First line.</p><p>Second line.</p></body></html>";
        expect(sanitizeNotificationBody(raw)).toBe("First line.<br>Second line.");
    });
});
