import { describe, expect, test } from "bun:test";
// @ts-ignore
import { parseRecentNotes, formatShortWhen } from "../../shell/nc_notes.mjs";

describe("Notification Center Notes widget parser", () => {
    test("parses TSV note lines sorted newest-first and formats timestamps", () => {
        const now = new Date(2026, 11, 22, 15, 30, 0).getTime();
        const todaySec = Math.floor(new Date(2026, 11, 22, 9, 5, 0).getTime() / 1000);
        const olderSec = Math.floor(new Date(2026, 10, 14, 18, 0, 0).getTime() / 1000);
        const raw = [
            `${olderSec}\tWork\tDesign Review\tCheck contrast tokens\t/home/u/notes/work/a.md`,
            `${todaySec}\tNotes\tGrocery List\tMilk, eggs, sourdough\t/home/u/notes/b.md`,
            `1000\tNotes\t\tEmpty title ignored\t/home/u/notes/c.md`,
        ].join("\n");

        const parsed = parseRecentNotes(raw, 3, now);
        expect(parsed.length).toBe(2);
        expect(parsed[0].title).toBe("Grocery List");
        expect(parsed[0].when).toBe("9:05 AM");
        expect(parsed[0].folder).toBe("Notes");
        expect(parsed[1].title).toBe("Design Review");
        expect(parsed[1].when).toBe("Nov 14");

        const parsed24 = parseRecentNotes(raw, 3, now, true);
        expect(parsed24[0].when).toBe("09:05");
        expect(formatShortWhen(Math.floor(new Date(2026, 11, 22, 15, 7, 0).getTime() / 1000), now, true)).toBe("15:07");
        const yestSec = Math.floor(new Date(2026, 11, 21, 14, 0, 0).getTime() / 1000);
        expect(formatShortWhen(yestSec, now, false)).toBe("Yesterday");
    });

    test("respects limit and handles invalid dates cleanly", () => {
        expect(formatShortWhen(0, Date.now())).toBe("");
        const raw = [
            "500\tNotes\tA\tfirst\t/a.md",
            "800\tNotes\tB\tsecond\t/b.md",
            "600\tNotes\tC\tthird\t/c.md",
            "900\tNotes\tD\tfourth\t/d.md",
        ].join("\n");
        const titles = parseRecentNotes(raw, 2, 1000000).map((n: { title: string }) => n.title);
        expect(titles).toEqual(["D", "B"]);
        // NaN limit falls back to 3; invalid nowMs falls back to current date cleanly
        expect(parseRecentNotes(raw, Number.NaN, Number.NaN).length).toBe(3);
        expect(formatShortWhen(Math.floor(Date.now() / 1000), Number.NaN, true)).toMatch(/^\d{2}:\d{2}$/);
    });
});
