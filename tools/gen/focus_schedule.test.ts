import { describe, expect, test } from "bun:test";
// @ts-ignore JS module without declaration file
import * as Focus from "../../shell/focus_schedule.mjs";

describe("Focus modes & schedule engine", () => {
    test("activeFocusLabel maps built-in and custom Focus modes", () => {
        const custom = JSON.stringify([{ id: "work", name: "Work", glyph: "focus", tint: "blue" }]);
        expect(Focus.activeFocusLabel(false, "sleep", custom)).toBe("");
        expect(Focus.activeFocusLabel(true, "", custom)).toBe("Do Not Disturb");
        expect(Focus.activeFocusLabel(true, "dnd", custom)).toBe("Do Not Disturb");
        expect(Focus.activeFocusLabel(true, "reduce", custom)).toBe("Reduce Interruptions");
        expect(Focus.activeFocusLabel(true, "sleep", custom)).toBe("Sleep");
        expect(Focus.activeFocusLabel(true, "custom:work", custom)).toBe("Work");
    });

    test("isWithinSchedule handles daytime and overnight windows", () => {
        const at = (h: number, m: number) => new Date(2026, 11, 22, h, m, 0);
        // Same-day 09:00–17:00
        expect(Focus.isWithinSchedule(at(8, 59), "09:00", "17:00")).toBe(false);
        expect(Focus.isWithinSchedule(at(9, 0), "09:00", "17:00")).toBe(true);
        expect(Focus.isWithinSchedule(at(16, 59), "09:00", "17:00")).toBe(true);
        expect(Focus.isWithinSchedule(at(17, 0), "09:00", "17:00")).toBe(false);
        // Overnight Sleep 22:00–07:00
        expect(Focus.isWithinSchedule(at(21, 59), "22:00", "07:00")).toBe(false);
        expect(Focus.isWithinSchedule(at(22, 0), "22:00", "07:00")).toBe(true);
        expect(Focus.isWithinSchedule(at(2, 30), "22:00", "07:00")).toBe(true);
        expect(Focus.isWithinSchedule(at(6, 59), "22:00", "07:00")).toBe(true);
        expect(Focus.isWithinSchedule(at(7, 0), "22:00", "07:00")).toBe(false);
    });

    test("scheduledFocus selects active enabled schedule and skips disabled ones", () => {
        const schedules = JSON.stringify({
            reduce: { enabled: false, from: "09:00", to: "17:00" },
            sleep: { enabled: true, from: "22:00", to: "07:00" },
        });
        expect(Focus.hasEnabledSchedule(schedules)).toBe(true);
        expect(Focus.scheduledFocus(new Date(2026, 11, 22, 12, 0), schedules)).toBe("");
        expect(Focus.scheduledFocus(new Date(2026, 11, 22, 23, 15), schedules)).toBe("sleep");
    });
});
