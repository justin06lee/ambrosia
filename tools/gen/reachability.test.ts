import { describe, expect, test } from "bun:test";
import { resolve } from "node:path";
import { scanReachability } from "../reachability";

const ROOT = resolve(import.meta.dir, "../..");

// High-water marks for unreachable QML files per app/area (recorded at Round SY).
// As surfaces are wired in (or approved removals happen), tighten these numbers down;
// this test fails immediately if any commit introduces new unreachable QML files.
const MAX_UNREACHABLE: Record<string, number> = {
    settings: 1969,
    mail: 77,
    calculator: 58,
    "preview-app": 57,
    files: 54,
    photos: 48,
    notes: 47,
    "activity-monitor": 39,
    "disk-utility": 25,
    textedit: 25,
    calendar: 20,
    music: 19,
    kit: 17,
    reminders: 16,
    messages: 8,
    fontbook: 3,
    packaging: 0,
    session: 0,
    shell: 0,
};

const MAX_TOTAL_UNREACHABLE = 2482;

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
