import { describe, expect, test } from "bun:test";
import { resolve } from "node:path";
import { scanReachability } from "../reachability";

const ROOT = resolve(import.meta.dir, "../..");

// High-water marks for unreachable QML files per app/area (recorded at Round SY).
// As surfaces are wired in (or approved removals happen), tighten these numbers down;
// this test fails immediately if any commit introduces new unreachable QML files.
const MAX_UNREACHABLE: Record<string, number> = {
    settings: 1945,
    mail: 75,
    calculator: 58,
    "preview-app": 55,
    files: 53,
    photos: 46,
    notes: 44,
    "activity-monitor": 39,
    "disk-utility": 25,
    textedit: 25,
    calendar: 19,
    music: 17,
    kit: 16,
    reminders: 14,
    messages: 7,
    fontbook: 2,
    packaging: 0,
    session: 0,
    shell: 0,
};

const MAX_TOTAL_UNREACHABLE = 2440;

describe("QML reachability non-regression", () => {
    test("no app or area increases its unreachable QML count", () => {
        const report = scanReachability(ROOT);
        expect(report.totalFiles).toBeGreaterThan(3000);
        expect(report.unreachableFiles).toBeLessThanOrEqual(MAX_TOTAL_UNREACHABLE);

        for (const app of report.apps) {
            const limit = MAX_UNREACHABLE[app.app];
            expect(limit).toBeDefined();
            if (limit !== undefined) {
                expect(app.unreachableCount).toBeLessThanOrEqual(limit);
            }
        }
    });

    test("shell, session, and packaging remain 100% reachable", () => {
        const report = scanReachability(ROOT);
        for (const name of ["shell", "session", "packaging"]) {
            const app = report.apps.find((a) => a.app === name);
            expect(app).toBeDefined();
            expect(app?.unreachableCount).toBe(0);
        }
    });
});
