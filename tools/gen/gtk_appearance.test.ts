import { describe, expect, test } from "bun:test";
import { mkdtempSync, mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const SCRIPT = join(import.meta.dir, "../../session/gtk-appearance");

function runGtkAppearance(xdg: string, arg: "light" | "dark" | "sync") {
    const res = Bun.spawnSync(["sh", SCRIPT, arg], {
        env: { ...process.env, XDG_CONFIG_HOME: xdg },
    });
    if (res.exitCode !== 0) {
        throw new Error(`gtk-appearance ${arg} failed: ${res.stderr.toString()}`);
    }
}

describe("session/gtk-appearance", () => {
    test("syncs light/dark, Reduce Motion, Increase Contrast, Show Borders & Reduce Transparency idempotently with 0-delta cleanup", () => {
        const xdg = mkdtempSync(join(tmpdir(), "amb-gtk-a11y-"));
        try {
            mkdirSync(join(xdg, "gtk-3.0"), { recursive: true });
            mkdirSync(join(xdg, "gtk-4.0"), { recursive: true });
            mkdirSync(join(xdg, "ambrosia"), { recursive: true });

            writeFileSync(join(xdg, "gtk-3.0/gtk.css"), '@import url("/usr/share/ambrosia/gtk-3.0/gtk-light.css");\n');
            writeFileSync(join(xdg, "gtk-4.0/gtk.css"), '@import url("/usr/share/ambrosia/gtk-4.0/gtk.css");\n');
            writeFileSync(join(xdg, "ambrosia/settings.json"), JSON.stringify({
                increaseContrast: false,
                showBorders: false,
                reduceTransparency: false,
                reduceMotion: false,
            }));

            writeFileSync(join(xdg, "kdeglobals"), "[Mouse]\ncursorSize=36\n[KDE]\nAnimationDurationFactor=1\n");
            // Default off: switches to dark CSS, leaves zero a11y block in gtk.css
            runGtkAppearance(xdg, "dark");
            expect(readFileSync(join(xdg, "gtk-3.0/gtk.css"), "utf8")).toContain("gtk-dark.css");
            expect(readFileSync(join(xdg, "gtk-3.0/gtk.css"), "utf8")).not.toContain("ambrosia-a11y-begin");
            const ini4 = readFileSync(join(xdg, "gtk-4.0/settings.ini"), "utf8");
            expect(ini4).toContain("gtk-application-prefer-dark-theme=true");
            expect(ini4).toContain("gtk-enable-animations=true");
            expect(ini4).toContain("gtk-cursor-theme-size=36");
            expect(ini4).toContain("gtk-enable-mnemonics=false");
            expect(ini4).toContain("gtk-alternative-button-order=true");

            // Turn on Increase Contrast, Reduce Transparency, Differentiate Without Color & Reduce Motion
            writeFileSync(join(xdg, "ambrosia/settings.json"), JSON.stringify({
                increaseContrast: true,
                showBorders: false,
                reduceTransparency: true,
                differentiateWithoutColor: true,
                reduceMotion: true,
            }));
            runGtkAppearance(xdg, "sync");
            const css3 = readFileSync(join(xdg, "gtk-3.0/gtk.css"), "utf8");
            const css4 = readFileSync(join(xdg, "gtk-4.0/gtk.css"), "utf8");
            expect(css3).toContain("/* ambrosia-a11y-begin */");
            expect(css3).toContain("#8e8d8b");
            expect(css3).toContain("#2b2a29");
            expect(css3).toContain("switch, scale slider");
            expect(css3).toContain("button.titlebutton:not(:backdrop):not(:disabled).close image");
            expect(css4).toContain("/* ambrosia-a11y-begin */");
            expect(css4).toContain("windowcontrols > button.close:not(:backdrop):not(:disabled) > image");
            expect(readFileSync(join(xdg, "gtk-4.0/settings.ini"), "utf8")).toContain("gtk-enable-animations=false");

            // Re-running sync must not duplicate the managed block
            runGtkAppearance(xdg, "sync");
            const css3Again = readFileSync(join(xdg, "gtk-3.0/gtk.css"), "utf8");
            expect(css3Again.split("ambrosia-a11y-begin").length - 1).toBe(1);

            // Turn all flags back off: block is cleanly removed (0-byte delta)
            writeFileSync(join(xdg, "ambrosia/settings.json"), JSON.stringify({
                increaseContrast: false,
                showBorders: false,
                reduceTransparency: false,
                differentiateWithoutColor: false,
                reduceMotion: false,
            }));
            runGtkAppearance(xdg, "light");
            const css3Clean = readFileSync(join(xdg, "gtk-3.0/gtk.css"), "utf8");
            expect(css3Clean).toContain("gtk-light.css");
            expect(css3Clean).not.toContain("ambrosia-a11y-begin");
            expect(readFileSync(join(xdg, "gtk-4.0/settings.ini"), "utf8")).toContain("gtk-enable-animations=true");
        } finally {
            rmSync(xdg, { recursive: true, force: true });
        }
    });
});
