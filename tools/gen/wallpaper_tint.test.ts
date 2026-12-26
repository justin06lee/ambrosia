import { describe, expect, test } from "bun:test";
import { readFileSync } from "node:fs";

type RGBA = { r: number; g: number; b: number; a: number };

function parseHex(hex: string): RGBA {
    const h = hex.replace(/^#/, "");
    return {
        r: parseInt(h.slice(0, 2), 16) / 255,
        g: parseInt(h.slice(2, 4), 16) / 255,
        b: parseInt(h.slice(4, 6), 16) / 255,
        a: 1,
    };
}

function makeQtStub() {
    return {
        color: (v: string | RGBA) => (typeof v === "string" ? parseHex(v) : v),
        rgba: (r: number, g: number, b: number, a: number): RGBA => ({ r, g, b, a }),
    };
}

describe("Dark window wallpaper tinting (Theme.tintGround)", () => {
    const themeQml = readFileSync("dist/qml/Ambrosia/Theme.qml", "utf8");

    function loadTintGround(state: {
        dark: boolean;
        wallpaperTint: boolean;
        wallpaperColor: string;
        reduceTransparency?: boolean;
        increaseContrast?: boolean;
    }) {
        const m = themeQml.match(/function tintGround\(base, strength, darkOverride\)\s*\{([\s\S]*?)\n\s*\}/);
        expect(m).not.toBeNull();
        const fn = new Function(
            "base", "strength", "darkOverride",
            "Qt", "dark", "wallpaperTint", "wallpaperColor", "reduceTransparency", "increaseContrast",
            m?.[1] ?? "",
        );
        return (base: string, strength?: number, darkOverride?: boolean): RGBA =>
            fn(
                base, strength, darkOverride,
                makeQtStub(),
                state.dark,
                state.wallpaperTint,
                state.wallpaperColor,
                state.reduceTransparency ?? false,
                state.increaseContrast ?? false,
            );
    }

    test("returns exact neutral ground when wallpaperTint is off, Light mode, or accessibility overrides are active", () => {
        const neutral = parseHex("#242323");
        for (const state of [
            { dark: true, wallpaperTint: false, wallpaperColor: "#9e6c38" },
            { dark: false, wallpaperTint: true, wallpaperColor: "#9e6c38" },
            { dark: true, wallpaperTint: true, wallpaperColor: "#9e6c38", reduceTransparency: true },
            { dark: true, wallpaperTint: true, wallpaperColor: "#9e6c38", increaseContrast: true },
        ]) {
            const tint = loadTintGround(state);
            const got = tint("#242323");
            expect(got.r).toBeCloseTo(neutral.r, 5);
            expect(got.g).toBeCloseTo(neutral.g, 5);
            expect(got.b).toBeCloseTo(neutral.b, 5);
        }
    });

    test("subtly shifts Dark neutral ground toward warm and cool wallpaper colors when enabled", () => {
        const warm = loadTintGround({ dark: true, wallpaperTint: true, wallpaperColor: "#b86820" })("#242323", 0.022);
        expect(Math.round(warm.r * 255)).toBe(39);
        expect(Math.round(warm.g * 255)).toBe(37);
        expect(Math.round(warm.b * 255)).toBe(35);

        const cool = loadTintGround({ dark: true, wallpaperTint: true, wallpaperColor: "#2060b8" })("#242323", 0.022);
        expect(Math.round(cool.b * 255)).toBeGreaterThan(Math.round(cool.r * 255));
    });

    test("wallpaperColorFor passes through #rrggbb solid wallpapers and defaults nectar to #b86820", () => {
        const m = themeQml.match(/function wallpaperColorFor\(spec\)\s*\{([\s\S]*?)\n\s*\}/);
        expect(m).not.toBeNull();
        const fn = new Function("spec", m?.[1] ?? "") as (s: string) => string;
        expect(fn("nectar")).toBe("#b86820");
        expect(fn("#2060b8")).toBe("#2060b8");
        expect(fn("")).toBe("#b86820");
    });

    test("Appearance.qml binds Theme.wallpaperTint to Preferences.all.wallpaperTint", () => {
        const src = readFileSync("settings/qml/Appearance.qml", "utf8");
        expect(src).toContain('property: "wallpaperTint"');
        expect(src).toContain('Preferences.all.wallpaperTint');
        expect(src).toContain('property: "wallpaperColor"');
    });
});
