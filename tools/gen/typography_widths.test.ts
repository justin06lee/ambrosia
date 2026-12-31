import { describe, expect, test } from "bun:test";
import { existsSync, readFileSync, writeFileSync, unlinkSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

// Reference macOS 27.3 Golden Gate (build 26C62) CoreText NSFont.systemFont metrics
// measured directly on charizard for "Capacity: 245.11 GB" (Regular).
const MAC27_CORETEXT = [
    { size: 10, xHeight: 5.26, capHeight: 7.05, width: 96.40 },
    { size: 11, xHeight: 5.79, capHeight: 7.75, width: 104.82 },
    { size: 12, xHeight: 6.32, capHeight: 8.46, width: 113.01 },
    { size: 13, xHeight: 6.84, capHeight: 9.16, width: 120.98 },
] as const;

describe("macOS 27.3 small-text width & optical-size invariants (10–13 pt)", () => {
    test("Theme.trackingFor compensates 10–11 pt caption width (+0.022), returns 0 for 12–18 pt, and zeroes cursive Arabic", () => {
        const themeQml = readFileSync("dist/qml/Ambrosia/Theme.qml", "utf8");
        const am = themeQml.match(/function hasArabicScript\(text\)\s*\{([\s\S]*?)\n\s*\}/);
        const m = themeQml.match(/function trackingFor\(size,\s*text\)\s*\{([\s\S]*?)\n\s*\}/);
        expect(am).not.toBeNull();
        expect(m).not.toBeNull();
        const hasArabicScript = new Function("text", am?.[1] ?? "") as (t: unknown) => boolean;
        const body = m?.[1] ?? "";
        expect(body.length).toBeGreaterThan(0);
        const fn = new Function("size", "text", "hasArabicScript", "isRtl", body) as (s: number, t: string | undefined, h: typeof hasArabicScript, rtl: boolean) => number;
        for (const s of [10, 11]) {
            expect(fn(s, undefined, hasArabicScript, false)).toBeCloseTo(0.022, 4);
            expect(fn(s, "Capacity", hasArabicScript, false)).toBeCloseTo(0.022, 4);
            expect(fn(s, "الألوان", hasArabicScript, false)).toBe(0);
            expect(fn(s, undefined, hasArabicScript, true)).toBe(0);
        }
        for (const s of [12, 13, 14, 16, 18]) {
            expect(fn(s, undefined, hasArabicScript, false)).toBe(0);
        }
        // Large display sizes (> 18 pt) still tighten slightly for Latin, zero for Arabic.
        expect(fn(26, undefined, hasArabicScript, false)).toBeLessThan(0);
        expect(fn(26, "بحث Spotlight", hasArabicScript, false)).toBe(0);
    });

    test("Theme.axesFor applies opsz and weight-aware Light/Dark GRAD (465/560 Regular, 400/450 Medium+)", () => {
        const themeQml = readFileSync("dist/qml/Ambrosia/Theme.qml", "utf8");
        const m = themeQml.match(/function axesFor\(size, darkOverride, weight\)\s*\{([\s\S]*?)\n\s*\}/);
        expect(m).not.toBeNull();
        const fn = new Function("size", "darkOverride", "weight", "dark", m?.[1] ?? "") as (s: number, d?: boolean, w?: number, dk?: boolean) => Record<string, number>;
        expect(fn(13, false, undefined, false)).toEqual({ opsz: 13, GRAD: 465 });
        expect(fn(13, true, undefined, false)).toEqual({ opsz: 13, GRAD: 560 });
        expect(fn(11, undefined, undefined, true)).toEqual({ opsz: 11, GRAD: 560 });
        expect(fn(13, false, 400, false)).toEqual({ opsz: 13, GRAD: 465 });
        expect(fn(13, true, 400, false)).toEqual({ opsz: 13, GRAD: 560 });
        expect(fn(13, false, 500, false)).toEqual({ opsz: 13, GRAD: 400 });
        expect(fn(13, true, 500, false)).toEqual({ opsz: 13, GRAD: 450 });
        expect(fn(11, undefined, 600, true)).toEqual({ opsz: 11, GRAD: 450 });
    });

    test("every Label.qml binds variableAxes opsz and Theme.trackingFor(_opsz) without binding loops", () => {
        const dirs = [
            "shell", "activity-monitor", "calendar", "disk-utility", "files",
            "fontbook", "notes", "photos", "preview-app", "reminders", "settings", "textedit",
        ];
        for (const d of dirs) {
            const p = join(d, d === "shell" ? "Label.qml" : "qml/Label.qml");
            const src = readFileSync(p, "utf8");
            expect(src).toMatch(/(?:readonly )?property int _opsz:/);
            expect(src).toContain("Theme.trackingFor(_opsz)");
            expect(src.includes('"opsz": _opsz') || src.includes("Theme.axesFor(_opsz")).toBe(true);
        }
    });

    test("qmlshot + SFNS.ttf text widths at 10–13 pt match macOS 27.3 CoreText within ±0.8 pt", () => {
        const qmlshot = "out/build/qmlshot/qmlshot";
        const sfns = "/System/Library/Fonts/SFNS.ttf";
        if (!existsSync(qmlshot) || !existsSync(sfns)) return;

        const tmpQml = "/tmp/amb-typo-width-test.qml";
        const tmpPng = "/tmp/amb-typo-width-test.png";
        writeFileSync(tmpQml, `import QtQuick
import Ambrosia
Item {
    width: 320; height: 80
    Component.onCompleted: {
        for (const s of [10, 11, 12, 13]) {
            t.text = "Capacity: 245.11 GB";
            t.font.pixelSize = s;
            t.font.weight = 400;
            t.font.letterSpacing = Theme.trackingFor(s);
            t.font.variableAxes = ({ "opsz": s });
            console.log("W|" + s + "|" + t.implicitWidth.toFixed(2));
        }
    }
    Text { id: t; font.family: Theme.uiFont; renderType: Text.NativeRendering }
}
`);
        try {
            const res = spawnSync(qmlshot, [tmpQml, tmpPng, "--import", "dist/qml", "--ui-font", sfns, "--wait", "80"], {
                env: { ...process.env, QT_QPA_PLATFORM: "cocoa:fontengine=freetype" },
                encoding: "utf8",
            });
            const out = (res.stdout || "") + "\n" + (res.stderr || "");
            const measured = new Map<number, number>();
            for (const line of out.split("\n")) {
                const m = line.match(/W\|(\d+)\|([\d.]+)/);
                if (m) measured.set(Number(m[1]), Number(m[2]));
            }
            for (const ref of MAC27_CORETEXT) {
                const got = measured.get(ref.size);
                expect(got).toBeDefined();
                expect(Math.abs(got! - ref.width)).toBeLessThanOrEqual(0.8);
            }
        } finally {
            try { unlinkSync(tmpQml); } catch {}
            try { unlinkSync(tmpPng); } catch {}
        }
    });
});
