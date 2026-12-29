import { describe, expect, test } from "bun:test";
import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";
// @ts-expect-error .mjs shell helper
import { hexLuminance, rgbaStripLuminance, useLightInk } from "../../shell/menubar_ink.mjs";

const ROOT = resolve(import.meta.dir, "../..");

describe("Menu Bar adaptive ink (macOS 27.3)", () => {
    test("computes WCAG sRGB luminance for hex colors and RGBA strips", () => {
        expect(hexLuminance("#ffffff")).toBeCloseTo(1, 4);
        expect(hexLuminance("#000000")).toBeCloseTo(0, 4);
        expect(hexLuminance("#f6c364")).toBeCloseTo(0.780, 2);
        expect(hexLuminance("bad")).toBe(-1);

        const whiteStrip = new Uint8ClampedArray([255, 255, 255, 255, 240, 240, 240, 255]);
        expect(rgbaStripLuminance(whiteStrip)).toBeGreaterThan(0.95);
        const darkStrip = new Uint8ClampedArray([30, 40, 80, 255, 20, 25, 50, 255]);
        expect(rgbaStripLuminance(darkStrip)).toBeLessThan(0.2);
        expect(rgbaStripLuminance([])).toBe(-1);
    });

    test("adapts transparent Light menu bar ink to wallpaper luminance behind it", () => {
        // Dark mode always uses white ink.
        expect(useLightInk({ dark: true, menuBarBackground: false, reduceTransparency: false, wallpaper: "#ffffff" })).toBe(true);
        // Light mode with bar background or Reduce Transparency uses dark ink.
        expect(useLightInk({ dark: false, menuBarBackground: true, reduceTransparency: false, wallpaper: "nectar" })).toBe(false);
        expect(useLightInk({ dark: false, menuBarBackground: false, reduceTransparency: true, wallpaper: "nectar" })).toBe(false);
        // Transparent Light over Nectar Day (pale cream top strip ~0.85) uses dark ink for legibility.
        expect(useLightInk({ dark: false, menuBarBackground: false, reduceTransparency: false, wallpaper: "nectar" })).toBe(false);
        // Transparent Light over saturated golden wallpaper (~0.775) uses white ink.
        expect(useLightInk({ dark: false, menuBarBackground: false, reduceTransparency: false, wallpaper: "#f6c161" })).toBe(true);
        // Transparent Light over white / very pale solid wallpaper flips to dark ink.
        expect(useLightInk({ dark: false, menuBarBackground: false, reduceTransparency: false, wallpaper: "#ffffff" })).toBe(false);
        expect(useLightInk({ dark: false, menuBarBackground: false, reduceTransparency: false, wallpaper: "#ececec" })).toBe(false);
        // Transparent Light over rich/dark solid wallpaper uses white ink.
        expect(useLightInk({ dark: false, menuBarBackground: false, reduceTransparency: false, wallpaper: "#3a5fcd" })).toBe(true);
        // Custom photo wallpaper follows sampled top-strip luminance.
        expect(useLightInk({ dark: false, menuBarBackground: false, reduceTransparency: false, wallpaper: "/tmp/snow.png", sampledLuminance: 0.92 })).toBe(false);
        expect(useLightInk({ dark: false, menuBarBackground: false, reduceTransparency: false, wallpaper: "/tmp/sunset.png", sampledLuminance: 0.55 })).toBe(true);
    });

    test("Round ADI: Control Center Light disabled Pill keeps full-opacity glass scrim and readable white-window contrast", () => {
        const cc = readFileSync(join(ROOT, "shell/ControlCenter.qml"), "utf8");
        const pillIdx = cc.indexOf("component Pill: Module {");
        expect(pillIdx).toBeGreaterThan(0);
        const pillBlock = cc.slice(pillIdx, pillIdx + 1200);
        // Must NOT dim the entire Pill Module container (which thins Glass + scrim over #ffffff).
        expect(pillBlock).not.toContain("opacity: enabled ? 1 : 0.5");
        // Must dim inner toggle & label column instead.
        expect(pillBlock).toContain("opacity: pill.enabled ? 1 :");
        // Light mode scrim + tint pull pure #ffffff down enough for white ink legibility.
        expect(cc).toMatch(/Theme\.increaseContrast \? 0\.44 : 0\.30/);
    });
});
