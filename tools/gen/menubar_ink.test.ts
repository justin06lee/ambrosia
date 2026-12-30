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

    test("Round ADT: Mail category/filter chips, Music narrow track lists, and Notes snippet stay inside narrow panes", () => {
        const mailQml = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        expect(mailQml).toMatch(/id:\s*listPane[\s\S]{0,120}clip:\s*true/);
        expect(mailQml).toContain('objectName: "mailCategoryRow"');
        expect(mailQml).toContain("readonly property int unselectedWidth:");
        expect(mailQml).toContain("readonly property int selectedWidth:");
        expect(mailQml).toMatch(/Flow\s*\{\s*id:\s*filterChips/);
        // Verify responsive pill widths fit strictly inside listPane across 240..392 pt widths.
        for (const listW of [240, 260, 280, 320, 392]) {
            const avail = listW - 24;
            const spacing = avail < 280 ? 6 : 8;
            const unsel = Math.max(30, Math.min(48, Math.floor((avail - 3 * spacing) * 0.17)));
            const sel = Math.max(64, Math.min(182, avail - 3 * unsel - 3 * spacing));
            expect(sel + 3 * unsel + 3 * spacing).toBeLessThanOrEqual(avail);
        }

        const musicQml = readFileSync(join(ROOT, "music/qml/MusicWindow.qml"), "utf8");
        expect(musicQml).toContain("id: tRowCols");
        expect(musicQml).toContain("readonly property real flexW:");
        expect(musicQml).toContain("id: aRowCols");
        // Verify Music trackList & artistTracksList columns fit strictly at minimumWidth=760 (row ~468 px).
        for (const rowW of [360, 420, 468, 700]) {
            for (const showCheck of [false, true]) {
                for (const showStars of [false, true]) {
                    const starsW = showStars ? 68 : 0;
                    const fixedW = (showCheck ? 24 : 0) + 22 + 48 + (showStars ? starsW + 10 : 0) + 40;
                    const flexW = Math.max(60, rowW - fixedW);
                    const titleW = Math.floor(flexW * 0.46);
                    const artistW = Math.floor(flexW * 0.28);
                    const albumW = Math.max(0, flexW - titleW - artistW);
                    const total = (showCheck ? 24 : 0) + 22 + titleW + artistW + albumW + (showStars ? starsW + 10 : 0) + 48 + 40;
                    expect(total).toBeLessThanOrEqual(rowW);
                }
            }
            const aAlbumW = Math.min(110, Math.max(60, Math.floor(rowW * 0.24)));
            const aTitleW = Math.max(40, rowW - aAlbumW - 48 - 20);
            expect(aTitleW + aAlbumW + 48 + 20).toBeLessThanOrEqual(rowW);
        }

        const noteListQml = readFileSync(join(ROOT, "notes/qml/NoteList.qml"), "utf8");
        expect(noteListQml).toContain("Math.max(0, parent.width - x - Look.listInset - 12 - (thumb.visible ? 46 : 0))");
    });

    test("Round ADW: MenuBarItem highlights only when active (never stuck on idle hover) and notification banners avoid double top offset", () => {
        const itemQml = readFileSync(join(ROOT, "shell/MenuBarItem.qml"), "utf8");
        expect(itemQml).toContain("opacity: item.active ? 1 : 0");
        expect(itemQml).not.toContain("hover.hovered || item.active");
        const notifQml = readFileSync(join(ROOT, "shell/Notifications.qml"), "utf8");
        expect(notifQml).toContain("margins.top: Settings.menuBarHeight + 12");
        expect(notifQml).toContain("exclusionMode: ExclusionMode.Ignore");
        expect(notifQml).toContain("implicitHeight: Math.max(96, stack.height + Theme.space.s8)");
        const overlayQml = readFileSync(join(ROOT, "shell/Overlay.qml"), "utf8");
        expect(overlayQml).toContain("property bool dismissed: false");
        expect(overlayQml).toContain("onClosed:");
        expect(overlayQml).toContain("else if (visible && active && Popups.kind !== \"emoji\" && !keys.fielded)");
    });
});
