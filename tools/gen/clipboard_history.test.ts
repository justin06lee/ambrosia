import { describe, expect, test } from "bun:test";
// @ts-ignore JS module imported by Quickshell QML
import * as ClipHist from "../../shell/clipboard_history.mjs";

describe("Spotlight Clipboard History", () => {
    test("pushes, deduplicates, truncates, and expires entries older than 8 hours", () => {
        const t0 = 1_700_000_000_000;
        let list: any[] = [];
        list = ClipHist.pushClip(list, "   ", t0);
        expect(list).toEqual([]);

        list = ClipHist.pushClip(list, "hello world", t0);
        list = ClipHist.pushClip(list, "line one\nline two", t0 + 60_000);
        list = ClipHist.pushClip(list, "hello world", t0 + 120_000);
        expect(list.length).toBe(2);
        expect(list[0].text).toBe("hello world");
        expect(list[1].meta).toBe("2 lines · 17 chars");

        const expired = ClipHist.pruneClips(list, t0 + 9 * 3600 * 1000);
        expect(expired).toEqual([]);
    });

    test("supports explicit clip/cb queries and general substring search", () => {
        const now = 1_700_000_600_000;
        let list: any[] = [];
        list = ClipHist.pushClip(list, "https://ambrosia.os/docs", now - 300_000);
        list = ClipHist.pushClip(list, "npm run dev", now - 30_000);

        const all = ClipHist.searchClips(list, "clip", now);
        expect(all.explicit).toBe(true);
        expect(all.items.length).toBe(2);
        expect(all.items[0].detail).toContain("Just now");
        expect(all.items[1].detail).toContain("5m ago");

        const filtered = ClipHist.searchClips(list, "cb docs", now);
        expect(filtered.explicit).toBe(true);
        expect(filtered.items.length).toBe(1);
        expect(filtered.items[0].text).toBe("https://ambrosia.os/docs");

        const implicit = ClipHist.searchClips(list, "ambrosia.os", now);
        expect(implicit.explicit).toBe(false);
        expect(implicit.items.length).toBe(1);
        expect(implicit.items[0].detail).toContain("Clipboard");

        const tooShort = ClipHist.searchClips(list, "ab", now);
        expect(tooShort.items).toEqual([]);
    });

    test("classifies URL, Color, Email, and Path clips and filters by kind via clip <kind>", () => {
        const now = 1_700_000_900_000;
        let list: any[] = [];
        list = ClipHist.pushClip(list, "https://ambrosia.os", now - 60_000);
        list = ClipHist.pushClip(list, "#007aff", now - 40_000);
        list = ClipHist.pushClip(list, "hi@ambrosia.os", now - 20_000);
        list = ClipHist.pushClip(list, "~/Documents/Spec.md", now - 10_000);

        expect(list[0].kind).toBe("Path");
        expect(list[0].meta).toContain("Path ·");
        expect(list[1].kind).toBe("Email");
        expect(list[2].kind).toBe("Color");
        expect(list[3].kind).toBe("URL");

        const colors = ClipHist.searchClips(list, "clip color", now);
        expect(colors.items.map((i: any) => i.text)).toEqual(["#007aff"]);
        const urls = ClipHist.searchClips(list, "cb url", now);
        expect(urls.items.map((i: any) => i.text)).toEqual(["https://ambrosia.os"]);

        list = ClipHist.pushClip(list, "oklch(0.65 0.22 255)", now - 5_000);
        list = ClipHist.pushClip(list, "550e8400-e29b-41d4-a716-446655440000", now - 4_000);
        list = ClipHist.pushClip(list, "192.168.1.42:8080", now - 3_000);
        list = ClipHist.pushClip(list, "+1 (415) 555-0199", now - 2_000);
        expect(list[0].kind).toBe("Phone");
        expect(list[1].kind).toBe("IP");
        expect(list[2].kind).toBe("UUID");
        expect(list[3].kind).toBe("Color");
        expect(ClipHist.searchClips(list, "clip colors", now).items.length).toBe(2);
        expect(ClipHist.searchClips(list, "clip phones", now).items.map((i: any) => i.text)).toEqual(["+1 (415) 555-0199"]);
    });

    test("skips PEM private keys, API tokens, JWTs, and credential URLs and supports multi-token/JSON clip search", () => {
        const now = 1_700_000_900_000;
        const secrets = [
            "-----BEGIN OPENSSH PRIVATE KEY-----\nb3BlbnNzaC1rZXktdjE=\n-----END OPENSSH PRIVATE KEY-----",
            "AKIAIOSFODNN7EXAMPLE",
            "ghp_1234567890abcdefghij1234567890abcd",
            "sk_live_51H1234567890abcdef1234",
            "sk-ant-api03-1234567890abcdefghij1234567890",
            "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.abc123def456ghi789",
            "Bearer supersecretapitokenvalue1234567890",
            "https://alice:hunter2@db.example.com/app",
        ];
        for (const sec of secrets) {
            expect(ClipHist.isSensitiveClip(sec)).toBe(true);
            expect(ClipHist.pushClip([], sec, now)).toEqual([]);
        }
        const safe = ClipHist.pushClip([], "hello", Number.NaN, null as any);
        expect(safe.length).toBe(1);
        expect(Number.isFinite(safe[0].ts)).toBe(true);

        let list: any[] = [];
        list = ClipHist.pushClip(list, '{"theme":"dark","accent":"blue"}', now - 20_000);
        list = ClipHist.pushClip(list, "https://github.com/justin06lee/ambrosia", now - 10_000);
        list = ClipHist.pushClip(list, "https://example.com/docs", now - 5_000);
        expect(list[2].kind).toBe("JSON");
        expect(ClipHist.searchClips(list, "clip json accent", now).items.length).toBe(1);
        expect(ClipHist.searchClips(list, "clip url github", now).items.map((i: any) => i.text)).toEqual([
            "https://github.com/justin06lee/ambrosia",
        ]);
        expect(ClipHist.searchClips(list, "clip url -example", now).items.map((i: any) => i.text)).toEqual([
            "https://github.com/justin06lee/ambrosia",
        ]);
    });
});
