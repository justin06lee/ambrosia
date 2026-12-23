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
    });
});
