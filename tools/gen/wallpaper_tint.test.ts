import { describe, expect, test } from "bun:test";
import { spawnSync } from "node:child_process";
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";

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

describe("Dark window wallpaper tinting (Theme.tintGround & kit/highlight.h)", () => {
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

    test("returns exact neutral ground when wallpaperTint is off, Light mode, accessibility overrides are active, or wallpaperColor is empty/unreadable", () => {
        const neutral = parseHex("#242323");
        for (const state of [
            { dark: true, wallpaperTint: false, wallpaperColor: "#9e6c38" },
            { dark: false, wallpaperTint: true, wallpaperColor: "#9e6c38" },
            { dark: true, wallpaperTint: true, wallpaperColor: "#9e6c38", reduceTransparency: true },
            { dark: true, wallpaperTint: true, wallpaperColor: "#9e6c38", increaseContrast: true },
            { dark: true, wallpaperTint: true, wallpaperColor: "" },
            { dark: true, wallpaperTint: true, wallpaperColor: "not-a-color" },
        ]) {
            const tint = loadTintGround(state);
            const got = tint("#242323");
            expect(got.r).toBeCloseTo(neutral.r, 5);
            expect(got.g).toBeCloseTo(neutral.g, 5);
            expect(got.b).toBeCloseTo(neutral.b, 5);
        }
    });

    test("subtly shifts Dark neutral ground toward warm, cool, and grey wallpaper colors when enabled", () => {
        const warm = loadTintGround({ dark: true, wallpaperTint: true, wallpaperColor: "#c86e28" })("#242323", 0.022);
        expect(Math.round(warm.r * 255)).toBeGreaterThan(Math.round(warm.b * 255));

        const cool = loadTintGround({ dark: true, wallpaperTint: true, wallpaperColor: "#1e78d2" })("#242323", 0.022);
        expect(Math.round(cool.b * 255)).toBeGreaterThan(Math.round(cool.r * 255));

        const grey = loadTintGround({ dark: true, wallpaperTint: true, wallpaperColor: "#808080" })("#242323", 0.022);
        expect(Math.abs(Math.round(grey.r * 255) - Math.round(grey.b * 255))).toBeLessThanOrEqual(1);
    });

    test("wallpaperColorFor passes through #rrggbb or valid cachedColor and returns empty (never orange) for arbitrary uncomputed paths", () => {
        const m = themeQml.match(/function wallpaperColorFor\(spec, cachedColor\)\s*\{([\s\S]*?)\n\s*\}/);
        expect(m).not.toBeNull();
        const fn = new Function("spec", "cachedColor", m?.[1] ?? "") as (s: string, c?: string) => string;
        expect(fn("#2060B8")).toBe("#2060b8");
        expect(fn("/home/user/blue-ocean.png")).toBe("");
        expect(fn("nectar")).toBe("");
        expect(fn("/home/user/blue-ocean.png", "#1E78D2")).toBe("#1e78d2");
        expect(fn("", "")).toBe("");
    });

    test("Appearance.qml binds Theme.wallpaperTint and image-derived Theme.wallpaperColor across Settings and native apps", () => {
        const settingsSrc = readFileSync("settings/qml/Appearance.qml", "utf8");
        expect(settingsSrc).toContain('property: "wallpaperTint"');
        expect(settingsSrc).toContain("Preferences.all.wallpaperTint");
        expect(settingsSrc).toContain('property: "wallpaperColor"');
        expect(settingsSrc).toContain("Preferences.wallpaperColorFor(Preferences.wallpaper, App.dark)");

        for (const app of ["files", "textedit", "notes", "preview-app", "activity-monitor", "calendar", "fontbook", "disk-utility"]) {
            const src = readFileSync(`${app}/qml/Appearance.qml`, "utf8");
            expect(src).toContain('property: "wallpaperTint"');
            expect(src).toContain('property: "wallpaperColor"');
        }
    });

    test("kitWallpaperColorFor computes real average RGB from warm, cool, and grey images, caches it, invalidates on change, and returns empty when unreadable", () => {
        const pkg = spawnSync("pkg-config", ["--cflags", "--libs", "Qt6Gui"], { encoding: "utf8" });
        if (pkg.status !== 0) {
            throw new Error(`Qt6Gui pkg-config unavailable: ${pkg.stderr}`);
        }
        const dir = mkdtempSync(join(tmpdir(), "ambrosia-wptint-"));
        try {
            const cpp = join(dir, "test_wptint.cpp");
            const bin = join(dir, "test_wptint");
            const header = resolve("kit/highlight.h");
            writeFileSync(
                cpp,
                `#include "${header}"
#include <QGuiApplication>
#include <QImage>
#include <QFile>
#include <QThread>
#include <cstdio>
#include <cstdlib>

static void check(bool cond, const char *msg) {
    if (!cond) {
        std::fprintf(stderr, "FAIL: %s\\n", msg);
        std::exit(1);
    }
}

static QString writeSolid(const QString &path, int r, int g, int b, int w = 64, int h = 64) {
    QImage img(w, h, QImage::Format_ARGB32);
    img.fill(qRgb(r, g, b));
    check(img.save(path, "PNG"), "save png");
    return path;
}

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString dir = QString::fromUtf8(argv[1]);

    // 1. Warm image -> warm #rrggbb
    const QString warmPath = writeSolid(dir + "/warm.png", 200, 110, 40);
    const QString warmHex = kitWallpaperColorFor(warmPath, true);
    check(warmHex == QStringLiteral("#c86e28"), ("warmHex=" + warmHex).toUtf8().constData());

    // 2. Cool blue image -> cool #rrggbb (must NOT be orange!)
    const QString coolPath = writeSolid(dir + "/cool.png", 30, 120, 210);
    const QString coolHex = kitWallpaperColorFor(coolPath, true);
    check(coolHex == QStringLiteral("#1e78d2"), ("coolHex=" + coolHex).toUtf8().constData());

    // 3. Grey neutral image -> grey #rrggbb
    const QString greyPath = writeSolid(dir + "/grey.png", 128, 128, 128);
    const QString greyHex = kitWallpaperColorFor(greyPath, true);
    check(greyHex == QStringLiteral("#808080"), ("greyHex=" + greyHex).toUtf8().constData());

    // 4. Caching: second call on unchanged file increments cache hits without a miss
    const int hitsBefore = KitWallpaperColorCache::instance().hits.load();
    const int missesBefore = KitWallpaperColorCache::instance().misses.load();
    check(kitWallpaperColorFor(coolPath, true) == coolHex, "cached coolHex matches");
    check(KitWallpaperColorCache::instance().hits.load() == hitsBefore + 1, "cache hit incremented");
    check(KitWallpaperColorCache::instance().misses.load() == missesBefore, "cache miss unchanged");

    // 5. Cache invalidation when image changes (new color + different size)
    writeSolid(coolPath, 40, 180, 90, 96, 96);
    const QString greenHex = kitWallpaperColorFor(coolPath, true);
    check(greenHex == QStringLiteral("#28b45a"), ("greenHex=" + greenHex).toUtf8().constData());

    // 6. Unreadable / corrupt image -> "" (neutral fallback)
    const QString badPath = dir + "/corrupt.png";
    {
        QFile f(badPath);
        check(f.open(QIODevice::WriteOnly), "write corrupt");
        f.write("not a png image at all");
    }
    check(kitWallpaperColorFor(badPath, true).isEmpty(), "corrupt image returns empty");

    // 7. Missing image -> "" (neutral fallback)
    check(kitWallpaperColorFor(dir + "/missing.png", true).isEmpty(), "missing image returns empty");

    // 8. Solid #rrggbb passes through without file I/O
    check(kitWallpaperColorFor(QStringLiteral("#3366AA"), true) == QStringLiteral("#3366aa"), "solid hex");

    // 9. "nectar" resolves nectar-night.png in provided folder and returns "" if folder lacks it
    writeSolid(dir + "/nectar-night.png", 184, 104, 32);
    check(kitWallpaperColorFor(QStringLiteral("nectar"), true, dir) == QStringLiteral("#b86820"), "nectar from folder");
    check(kitWallpaperColorFor(QStringLiteral("nectar"), true, dir + "/empty").isEmpty(), "missing nectar returns empty");

    std::printf("ALL_CPP_WALLPAPER_TESTS_OK\\n");
    return 0;
}
`,
            );
            const flags = pkg.stdout.trim().split(/\s+/).filter(Boolean);
            const compile = spawnSync("clang++", ["-std=c++20", "-O2", cpp, "-o", bin, ...flags], { encoding: "utf8" });
            if (compile.status !== 0) {
                throw new Error(`clang++ failed:\n${compile.stderr}`);
            }
            const run = spawnSync(bin, [dir], { encoding: "utf8" });
            expect(run.status).toBe(0);
            expect(run.stdout).toContain("ALL_CPP_WALLPAPER_TESTS_OK");
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    });
});
