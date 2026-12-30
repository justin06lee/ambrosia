import { describe, expect, test } from "bun:test";
import { readFileSync } from "node:fs";
import { join } from "node:path";

const ROOT = join(import.meta.dir, "../..");

function parseTsCatalog(path: string): Array<{ source: string; translation: string }> {
    const xml = readFileSync(path, "utf8");
    const out: Array<{ source: string; translation: string }> = [];
    const re = /<message>\s*<source>([\s\S]*?)<\/source>\s*<translation>([\s\S]*?)<\/translation>\s*<\/message>/g;
    let m: RegExpExecArray | null;
    const decode = (s: string) => s
        .replaceAll("&amp;", "&")
        .replaceAll("&lt;", "<")
        .replaceAll("&gt;", ">")
        .replaceAll("&quot;", '"')
        .replaceAll("&apos;", "'");
    while ((m = re.exec(xml)) !== null) {
        out.push({ source: decode(m[1]!), translation: decode(m[2]!) });
    }
    return out;
}

describe("Korean interface text catalogs and wiring (Round AEY)", () => {
    const catalogs = [
        { name: "shell-ko", lang: "ko_KR", file: "translations/ambrosia-shell_ko.ts", minCount: 220 },
        { name: "settings-ko", lang: "ko_KR", file: "translations/ambrosia-settings_ko.ts", minCount: 200 },
        { name: "files-ko", lang: "ko_KR", file: "translations/ambrosia-files_ko.ts", minCount: 80 },
        { name: "shell-ar", lang: "ar_SA", file: "translations/ambrosia-shell_ar.ts", minCount: 220 },
        { name: "settings-ar", lang: "ar_SA", file: "translations/ambrosia-settings_ar.ts", minCount: 130 },
        { name: "files-ar", lang: "ar_SA", file: "translations/ambrosia-files_ar.ts", minCount: 75 },
    ];

    test("all six ko/ar .ts catalogs parse cleanly, have non-empty translations, matching placeholders, and zero Mac/맥/ماك leaks", () => {
        for (const c of catalogs) {
            const full = join(ROOT, c.file);
            const xml = readFileSync(full, "utf8");
            expect(xml).toContain(`<TS version="2.1" language="${c.lang}">`);
            const entries = parseTsCatalog(full);
            expect(entries.length).toBeGreaterThanOrEqual(c.minCount);
            const seen = new Set<string>();
            for (const { source, translation } of entries) {
                expect(source.length).toBeGreaterThan(0);
                expect(translation.length).toBeGreaterThan(0);
                expect(seen.has(source)).toBe(false);
                seen.add(source);
                // Placeholders %1, %2 must match between source and translation
                const srcPh = (source.match(/%\d+/g) ?? []).sort();
                const trPh = (translation.match(/%\d+/g) ?? []).sort();
                expect(trPh).toEqual(srcPh);
                // Never call this computer a Mac in user-visible translations
                expect(translation).not.toMatch(/\bMac\b/);
                expect(translation).not.toContain("맥");
                expect(translation).not.toContain("맥북");
                expect(translation).not.toContain("ماك");
            }
        }
    });

    test("shell/translations_{ko,ar}.mjs stay in sync with translations/ambrosia-shell_{ko,ar}.ts", async () => {
        for (const lang of ["ko", "ar"] as const) {
            const entries = parseTsCatalog(join(ROOT, `translations/ambrosia-shell_${lang}.ts`));
            const mod = await import(join(ROOT, `shell/translations_${lang}.mjs`));
            const table: Record<string, string> = mod[lang];
            expect(Object.keys(table).length).toBe(entries.length);
            for (const { source, translation } of entries) {
                expect(table[source]).toBe(translation);
            }
        }
        const koMod = await import(join(ROOT, "shell/translations_ko.mjs"));
        expect(koMod.ko["About This Computer"]).toBe("이 컴퓨터에 관하여");
        expect(koMod.ko["System Settings…"]).toBe("시스템 설정…");
        expect(koMod.ko["Force Quit…"]).toBe("강제 종료…");
        expect(koMod.ko["Control Center"]).toBe("제어 센터");
        expect(koMod.ko["Notification Center"]).toBe("알림 센터");
        expect(koMod.ko["Spotlight Search"]).toBe("Spotlight 검색");
        expect(koMod.ko["Trash"]).toBe("휴지통");

        const arMod = await import(join(ROOT, "shell/translations_ar.mjs"));
        expect(arMod.ar["About This Computer"]).toBe("حول هذا الكمبيوتر");
        expect(arMod.ar["System Settings…"]).toBe("إعدادات النظام…");
        expect(arMod.ar["Control Center"]).toBe("مركز التحكم");
        expect(arMod.ar["Notification Center"]).toBe("مركز الإشعارات");
        expect(arMod.ar["Trash"]).toBe("سلة المهملات");
    });

    test("kit/i18n.h, Settings, Files, Shell, and PKGBUILD wire Korean catalogs properly", () => {
        const i18nH = readFileSync(join(ROOT, "kit/i18n.h"), "utf8");
        expect(i18nH).toContain("class AmbrosiaTranslator : public QTranslator");
        expect(i18nH).toContain("kitInstallTranslator");
        expect(i18nH).toContain("AMBROSIA_LANG");
        expect(i18nH).toContain('"/usr/share/ambrosia/translations"');

        const settingsMain = readFileSync(join(ROOT, "settings/src/main.cpp"), "utf8");
        expect(settingsMain).toContain('kit/i18n.h"');
        expect(settingsMain).toContain('kitInstallTranslator(&app, QStringLiteral("ambrosia-settings"))');

        const filesMain = readFileSync(join(ROOT, "files/src/main.cpp"), "utf8");
        expect(filesMain).toContain('kit/i18n.h"');
        expect(filesMain).toContain('kitInstallTranslator(&app, QStringLiteral("ambrosia-files"))');

        const filesPlaces = readFileSync(join(ROOT, "files/src/places.cpp"), "utf8");
        expect(filesPlaces).toContain('tr("Favorites")');
        expect(filesPlaces).toContain('tr("Locations")');

        const trQml = readFileSync(join(ROOT, "shell/Tr.qml"), "utf8");
        expect(trQml).toContain("pragma Singleton");
        expect(trQml).toContain("isKorean");
        expect(trQml).toContain("AMBROSIA_LANG");

        const pkgbuild = readFileSync(join(ROOT, "packaging/PKGBUILD"), "utf8");
        expect(pkgbuild).toContain("qt6-tools");
        expect(pkgbuild).toContain("translations/ambrosia-shell_*.ts");
        expect(pkgbuild).toContain("translations/ambrosia-settings_*.ts");
        expect(pkgbuild).toContain("translations/ambrosia-files_*.ts");
    });
});
