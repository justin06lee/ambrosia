import { describe, expect, test } from "bun:test";
// @ts-ignore — QML ES module without TypeScript declarations
import { worldClocksFor, formatHourDelta, formatDigitalTime, resolveCities, pureZonedParts, CITY_PRESETS } from "../../shell/nc_worldclock.mjs";

describe("Notification Center World Clock widget", () => {
    test("computes DST-aware hours, angles, day/night state, and relative offsets", () => {
        // 2026-12-22T15:30:00Z -> UTC 15:30 (London 15:30 day, NYC 10:30 day, Cupertino 07:30 day, Tokyo 00:30 night)
        const now = new Date("2026-12-22T15:30:00Z");
        const clocks = worldClocksFor(now, undefined, "UTC");
        expect(clocks.length).toBe(4);

        const byLabel: Record<string, any> = {};
        for (const c of clocks) byLabel[c.label] = c;

        expect(byLabel.LON.hour).toBe(15);
        expect(byLabel.LON.minute).toBe(30);
        expect(byLabel.LON.night).toBe(false);
        expect(byLabel.LON.offset).toBe("+0HRS");
        expect(byLabel.LON.minuteAngle).toBe(180);
        expect(byLabel.LON.hourAngle).toBe(105);

        expect(byLabel.NYC.hour).toBe(10);
        expect(byLabel.NYC.night).toBe(false);
        expect(byLabel.NYC.offset).toBe("-5HRS");

        expect(byLabel.CUP.hour).toBe(7);
        expect(byLabel.CUP.night).toBe(false);
        expect(byLabel.CUP.offset).toBe("-8HRS");

        expect(byLabel.TYO.hour).toBe(0);
        expect(byLabel.TYO.night).toBe(true);
        expect(byLabel.TYO.offset).toBe("+9HRS");
    });

    test("formats positive, negative, zero, singular, and half-hour deltas cleanly", () => {
        expect(formatHourDelta(0)).toBe("+0HRS");
        expect(formatHourDelta(60)).toBe("+1HR");
        expect(formatHourDelta(-60)).toBe("-1HR");
        expect(formatHourDelta(540)).toBe("+9HRS");
        expect(formatHourDelta(-960)).toBe("-16HRS");
        expect(formatHourDelta(330)).toBe("+5:30");
        expect(formatHourDelta(-210)).toBe("-3:30");
    });

    test("resolves custom city codes with deduplication, 30 presets, and dayRel (Today/Tomorrow/Yesterday)", () => {
        const custom = resolveCities(["SEL", "PAR", "SYD", "UTC"]);
        expect(custom.map((c: any) => c.label)).toEqual(["SEL", "PAR", "SYD", "UTC"]);
        const partial = resolveCities(["sel", "sel", "INVALID"]);
        expect(partial.length).toBe(4);
        expect(partial[0].label).toBe("SEL");
        expect(CITY_PRESETS.length).toBeGreaterThanOrEqual(50);
        expect(resolveCities(["DUB", "KUL", "MEL", "BUE"]).map((c: any) => c.label)).toEqual(["DUB", "KUL", "MEL", "BUE"]);
        expect(resolveCities(["Seoul", "New York", "tokyo", "London"]).map((c: any) => c.label)).toEqual(["SEL", "NYC", "TYO", "LON"]);
        expect(formatDigitalTime(0, 5, false)).toBe("12:05 AM");
        expect(formatDigitalTime(15, 30, false)).toBe("3:30 PM");
        expect(formatDigitalTime(15, 30, true)).toBe("15:30");

        const now = new Date("2026-12-22T15:30:00Z");
        const rel = worldClocksFor(now, resolveCities(["LON", "TYO", "BOM", "HNL"]), "UTC");
        const by = Object.fromEntries(rel.map((c: any) => [c.label, c]));
        expect(by.LON.dayRel).toBe("Today");
        expect(by.TYO.dayRel).toBe("Tomorrow");
        expect(by.BOM.offset).toBe("+5:30");
    });

    test("falls back gracefully on invalid localTz or invalid date input without throwing", () => {
        const clocks = worldClocksFor(new Date("invalid"), resolveCities(["UTC"]), "Mars/Olympus_Mons");
        expect(clocks.length).toBe(4);
        expect(clocks[0].label).toBe("UTC");
        expect(Number.isFinite(clocks[0].hour)).toBe(true);
    });

    test("pureZonedParts (Qt QML V4 fallback without Intl) matches Intl.DateTimeFormat for all 50 presets in winter and summer", () => {
        for (const iso of ["2026-12-24T08:30:00Z", "2026-07-15T15:30:00Z"]) {
            const d = new Date(iso);
            for (const city of CITY_PRESETS) {
                const pure = pureZonedParts(d, city.tz);
                const fmt = new Intl.DateTimeFormat("en-US", {
                    timeZone: city.tz,
                    year: "numeric",
                    month: "2-digit",
                    day: "2-digit",
                    hour: "2-digit",
                    minute: "2-digit",
                    hour12: false,
                });
                const parts: Record<string, number> = {};
                for (const p of fmt.formatToParts(d)) {
                    if (p.type !== "literal") parts[p.type] = Number(p.value);
                }
                const expectedHour = parts.hour === 24 ? 0 : parts.hour;
                expect(pure).toEqual({
                    year: parts.year,
                    month: parts.month,
                    day: parts.day,
                    hour: expectedHour,
                    minute: parts.minute,
                });
            }
        }
    });
});
