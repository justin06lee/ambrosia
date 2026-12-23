import { describe, expect, test } from "bun:test";
// @ts-ignore — QML ES module without TypeScript declarations
import { worldClocksFor, formatHourDelta, formatDigitalTime, resolveCities, CITY_PRESETS } from "../../shell/nc_worldclock.mjs";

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

    test("formats positive, negative, and zero hour deltas cleanly", () => {
        expect(formatHourDelta(0)).toBe("+0HRS");
        expect(formatHourDelta(540)).toBe("+9HRS");
        expect(formatHourDelta(-960)).toBe("-16HRS");
    });

    test("resolves custom city codes with deduplication and 4-city padding", () => {
        const custom = resolveCities(["SEL", "PAR", "SYD", "SIN"]);
        expect(custom.map((c: any) => c.label)).toEqual(["SEL", "PAR", "SYD", "SIN"]);
        const partial = resolveCities(["sel", "sel", "INVALID"]);
        expect(partial.length).toBe(4);
        expect(partial[0].label).toBe("SEL");
        expect(CITY_PRESETS.length).toBeGreaterThanOrEqual(24);
        expect(formatDigitalTime(0, 5, false)).toBe("12:05 AM");
        expect(formatDigitalTime(15, 30, false)).toBe("3:30 PM");
        expect(formatDigitalTime(15, 30, true)).toBe("15:30");
    });
});
