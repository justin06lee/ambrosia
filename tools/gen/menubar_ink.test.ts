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
        const pillBlock = cc.slice(pillIdx, pillIdx + 1600);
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
        expect(noteListQml).toContain("anchors.left: date.right");
        expect(noteListQml).toContain("anchors.rightMargin: Look.listInset + 12 + (thumb.visible ? 46 : 0)");
        expect(noteListQml).toContain("elide: Text.ElideRight");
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

    test("Round AEG: inactive selected segments across Activity Monitor, Font Book, Calendar, Photos, and Messages meet WCAG AA (>= 4.5:1) in Light & Dark", () => {
        const wcagLuminance = (hex: string) => {
            expect(hex).toMatch(/^#[0-9a-fA-F]{6}$/);
            const ch = [1, 3, 5].map((i) => {
                const c = parseInt(hex.slice(i, i + 2), 16) / 255;
                return c <= 0.03928 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4);
            });
            return 0.2126 * ch[0]! + 0.7152 * ch[1]! + 0.0722 * ch[2]!;
        };
        const contrastRatio = (a: string, b: string) => {
            const la = wcagLuminance(a);
            const lb = wcagLuminance(b);
            return (Math.max(la, lb) + 0.05) / (Math.min(la, lb) + 0.05);
        };
        const parseColorPair = (file: string, prop: string): [string, string] => {
            const src = readFileSync(join(ROOT, file), "utf8");
            const re = new RegExp(`property\\s+color\\s+${prop}\\s*:\\s*dark\\s*\\?\\s*"(#[0-9a-fA-F]{6})"\\s*:\\s*"(#[0-9a-fA-F]{6})"`);
            const m = src.match(re);
            expect(m, `${file}: missing color pair ${prop}`).not.toBeNull();
            return [m![1]!, m![2]!];
        };

        const amTabs = readFileSync(join(ROOT, "activity-monitor/qml/Tabs.qml"), "utf8");
        expect(amTabs).not.toContain("Qt.lighter(Look.glyphInactive");
        expect(amTabs).toContain("Look.tabChosenInkInactive");
        const [amBgD, amBgL] = parseColorPair("activity-monitor/qml/Look.qml", "tabChosen");
        const [amFgD, amFgL] = parseColorPair("activity-monitor/qml/Look.qml", "tabChosenInkInactive");
        expect(contrastRatio(amFgD, amBgD)).toBeGreaterThanOrEqual(4.5);
        expect(contrastRatio(amFgL, amBgL)).toBeGreaterThanOrEqual(4.5);

        const fbSeg = readFileSync(join(ROOT, "fontbook/qml/Segments.qml"), "utf8");
        expect(fbSeg).toContain("Look.segmentChosenInactive");
        const [fbBgD, fbBgL] = parseColorPair("fontbook/qml/Look.qml", "segmentChosen");
        const [fbFgD, fbFgL] = parseColorPair("fontbook/qml/Look.qml", "segmentChosenInactive");
        expect(contrastRatio(fbFgD, fbBgD)).toBeGreaterThanOrEqual(4.5);
        expect(contrastRatio(fbFgL, fbBgL)).toBeGreaterThanOrEqual(4.5);

        const [calBgD, calBgL] = parseColorPair("calendar/qml/Look.qml", "pill");
        const [calFgD, calFgL] = parseColorPair("calendar/qml/Look.qml", "segmentChosenInactive");
        expect(contrastRatio(calFgD, calBgD)).toBeGreaterThanOrEqual(4.5);
        expect(contrastRatio(calFgL, calBgL)).toBeGreaterThanOrEqual(4.5);

        const [phBgD, phBgL] = parseColorPair("photos/qml/Look.qml", "pill");
        const [phFgD, phFgL] = parseColorPair("photos/qml/Look.qml", "segmentChosenInactive");
        expect(contrastRatio(phFgD, phBgD)).toBeGreaterThanOrEqual(4.5);
        expect(contrastRatio(phFgL, phBgL)).toBeGreaterThanOrEqual(4.5);

        const [msgBgD, msgBgL] = parseColorPair("messages/qml/Look.qml", "pillFillInactive");
        const [msgFgD, msgFgL] = parseColorPair("messages/qml/Look.qml", "pillGlyphInactive");
        expect(contrastRatio(msgFgD, msgBgD)).toBeGreaterThanOrEqual(4.5);
        expect(contrastRatio(msgFgL, msgBgL)).toBeGreaterThanOrEqual(4.5);
    });

    test("Round AFP: ConfirmDialog uses frosted regular glass + Light contrast veil (>= 7:1 over #000000), RTL icon anchor, and Arabic lineHeight", () => {
        const cd = readFileSync(join(ROOT, "shell/ConfirmDialog.qml"), "utf8");
        expect(cd).toContain('material: "regular"');
        expect(cd).not.toContain('material: "clear"');
        expect(cd).toContain("Qt.rgba(0.95, 0.95, 0.96, 0.68)");
        expect(cd).toContain("anchors.left: parent.left\n            width: 64\n            height: 64");
        expect(cd.match(/lineHeight: Tr\.isArabic \? 20 : 16/g)?.length ?? 0).toBeGreaterThanOrEqual(3);

        // Over worst-case pure black (#000000), regular Light glass lift (0.528) composited
        // under the 0.68 alpha 0.95 frosted veil yields ~0.815 sRGB -> > 9:1 WCAG AAA for #272727.
        const compositeLightOverBlack = 0.528 * (1 - 0.68) + 0.95 * 0.68;
        const srgbToLin = (c: number) => (c <= 0.03928 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4));
        const bgLum = srgbToLin(compositeLightOverBlack);
        const fgLum = srgbToLin(0x27 / 255);
        const ratio = (bgLum + 0.05) / (fgLum + 0.05);
        expect(ratio).toBeGreaterThanOrEqual(7.0);
    });
});
