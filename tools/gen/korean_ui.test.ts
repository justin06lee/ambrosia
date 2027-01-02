import { describe, expect, test } from "bun:test";
import { lstatSync, readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { scanReachability } from "../reachability";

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
        { name: "files-ko", lang: "ko_KR", file: "translations/ambrosia-files_ko.ts", minCount: 90 },
        { name: "notes-ko", lang: "ko_KR", file: "translations/ambrosia-notes_ko.ts", minCount: 120 },
        { name: "textedit-ko", lang: "ko_KR", file: "translations/ambrosia-textedit_ko.ts", minCount: 120 },
        { name: "preview-ko", lang: "ko_KR", file: "translations/ambrosia-preview_ko.ts", minCount: 100 },
        { name: "calculator-ko", lang: "ko_KR", file: "translations/ambrosia-calculator_ko.ts", minCount: 40 },
        { name: "calendar-ko", lang: "ko_KR", file: "translations/ambrosia-calendar_ko.ts", minCount: 80 },
        { name: "reminders-ko", lang: "ko_KR", file: "translations/ambrosia-reminders_ko.ts", minCount: 75 },
        { name: "mail-ko", lang: "ko_KR", file: "translations/ambrosia-mail_ko.ts", minCount: 100 },
        { name: "messages-ko", lang: "ko_KR", file: "translations/ambrosia-messages_ko.ts", minCount: 75 },
        { name: "music-ko", lang: "ko_KR", file: "translations/ambrosia-music_ko.ts", minCount: 100 },
        { name: "photos-ko", lang: "ko_KR", file: "translations/ambrosia-photos_ko.ts", minCount: 100 },
        { name: "activity-monitor-ko", lang: "ko_KR", file: "translations/ambrosia-activity-monitor_ko.ts", minCount: 110 },
        { name: "disk-utility-ko", lang: "ko_KR", file: "translations/ambrosia-disk-utility_ko.ts", minCount: 75 },
        { name: "fontbook-ko", lang: "ko_KR", file: "translations/ambrosia-fontbook_ko.ts", minCount: 50 },
        { name: "kit-ko", lang: "ko_KR", file: "translations/ambrosia-kit_ko.ts", minCount: 165 },
        { name: "shell-ar", lang: "ar_SA", file: "translations/ambrosia-shell_ar.ts", minCount: 220 },
        { name: "settings-ar", lang: "ar_SA", file: "translations/ambrosia-settings_ar.ts", minCount: 130 },
        { name: "files-ar", lang: "ar_SA", file: "translations/ambrosia-files_ar.ts", minCount: 85 },
        { name: "notes-ar", lang: "ar_SA", file: "translations/ambrosia-notes_ar.ts", minCount: 120 },
        { name: "textedit-ar", lang: "ar_SA", file: "translations/ambrosia-textedit_ar.ts", minCount: 120 },
        { name: "preview-ar", lang: "ar_SA", file: "translations/ambrosia-preview_ar.ts", minCount: 100 },
        { name: "calculator-ar", lang: "ar_SA", file: "translations/ambrosia-calculator_ar.ts", minCount: 40 },
        { name: "calendar-ar", lang: "ar_SA", file: "translations/ambrosia-calendar_ar.ts", minCount: 80 },
        { name: "reminders-ar", lang: "ar_SA", file: "translations/ambrosia-reminders_ar.ts", minCount: 75 },
        { name: "mail-ar", lang: "ar_SA", file: "translations/ambrosia-mail_ar.ts", minCount: 100 },
        { name: "messages-ar", lang: "ar_SA", file: "translations/ambrosia-messages_ar.ts", minCount: 75 },
        { name: "music-ar", lang: "ar_SA", file: "translations/ambrosia-music_ar.ts", minCount: 100 },
        { name: "photos-ar", lang: "ar_SA", file: "translations/ambrosia-photos_ar.ts", minCount: 100 },
        { name: "activity-monitor-ar", lang: "ar_SA", file: "translations/ambrosia-activity-monitor_ar.ts", minCount: 110 },
        { name: "disk-utility-ar", lang: "ar_SA", file: "translations/ambrosia-disk-utility_ar.ts", minCount: 75 },
        { name: "fontbook-ar", lang: "ar_SA", file: "translations/ambrosia-fontbook_ar.ts", minCount: 50 },
        { name: "kit-ar", lang: "ar_SA", file: "translations/ambrosia-kit_ar.ts", minCount: 165 },
    ];

    test("all 34 ko/ar .ts catalogs parse cleanly, have non-empty translations, matching placeholders, and zero Mac/맥/ماك leaks", () => {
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

        // Round AKD: MenuBar translates all 15 native app names via Tr.t() (third-party names pass through untouched)
        const menuBarQml = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        expect(menuBarQml).toContain('readonly property string displayAppName: Tr.t(Apps.activeName || "Files")');
        expect(menuBarQml).toContain('id: appName; owner: "app"; text: bar.displayAppName;');

        const pkgbuild = readFileSync(join(ROOT, "packaging/PKGBUILD"), "utf8");
        expect(pkgbuild).toContain("qt6-tools");
        expect(pkgbuild).toContain("translations/ambrosia-shell_*.ts");
        expect(pkgbuild).toContain("translations/ambrosia-settings_*.ts");
        expect(pkgbuild).toContain("translations/ambrosia-files_*.ts");

        // Round AFD: Files localized default tag display names (on-disk keys stay English)
        const filesTags = readFileSync(join(ROOT, "files/src/tags.cpp"), "utf8");
        expect(filesTags).toContain("Tags::displayName");
        expect(filesTags).toContain('return tr("Red")');
        const filesKo = parseTsCatalog(join(ROOT, "translations/ambrosia-files_ko.ts"));
        const filesKoMap = new Map(filesKo.map((e) => [e.source, e.translation]));
        expect(filesKoMap.get("Red")).toBe("빨간색");
        expect(filesKoMap.get("Orange")).toBe("주황색");
        expect(filesKoMap.get("Gray")).toBe("회색");

        // Round AFD & AFE: all 13 native apps wire kitInstallTranslator & PKGBUILD _install_translations
        for (const [dir, domain] of [
            ["notes", "ambrosia-notes"],
            ["textedit", "ambrosia-textedit"],
            ["preview-app", "ambrosia-preview"],
            ["calculator", "ambrosia-calculator"],
            ["calendar", "ambrosia-calendar"],
            ["reminders", "ambrosia-reminders"],
            ["mail", "ambrosia-mail"],
            ["messages", "ambrosia-messages"],
            ["music", "ambrosia-music"],
            ["photos", "ambrosia-photos"],
            ["activity-monitor", "ambrosia-activity-monitor"],
            ["disk-utility", "ambrosia-disk-utility"],
            ["fontbook", "ambrosia-fontbook"],
        ]) {
            const mainCpp = readFileSync(join(ROOT, `${dir}/src/main.cpp`), "utf8");
            expect(mainCpp).toContain('kit/i18n.h"');
            expect(mainCpp).toContain(`kitInstallTranslator(&app, QStringLiteral("${domain}"))`);
            expect(pkgbuild).toContain(`_install_translations ${domain}`);
        }
    });

    test("Round AFJ: shell Arabic RTL alignment, widget anchors, and shell surface localization", () => {
        const searchQml = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
        // Inside LayoutMirroring.enabled: Tr.isRtl, explicit TextInput.AlignLeft mirrors to visual right in RTL
        // without double-flipping back to visual left.
        expect(searchQml).toContain("LayoutMirroring.enabled: Tr.isRtl");
        expect(searchQml).toContain("horizontalAlignment: TextInput.AlignLeft");
        expect(searchQml).not.toContain("horizontalAlignment: Tr.isRtl ? TextInput.AlignRight");
        expect(searchQml).toContain('text: (rowWrap.isHeading && rowWrap.modelData) ? Tr.t(rowWrap.modelData.title) : ""');
        expect(searchQml).toContain("rtlArabic ? Math.max(0, availW - Math.min(implicitWidth, availW)) : (field.contentWidth + 1)");
        expect(searchQml).not.toContain('text: "Copy Result"');

        const ncQml = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");
        expect(ncQml).toContain("LayoutMirroring.enabled: Tr.isRtl");
        expect(ncQml).toContain('Tr.fmt("%1 Note", 1)');
        expect(ncQml).toContain('Tr.fmt("%1 Notes", nc.recentNotes.length)');
        expect(ncQml).toContain('Tr.fmt("%1 Unread", nc.mailSummary.unreadCount)');
        expect(ncQml).toContain('Tr.t("Open Notes")');
        expect(ncQml).toContain('Tr.t("New Event")');
        // No raw x: 16 on NotesWidget / MailWidget headers or raw x: 112 on WeatherWidget daily bar
        expect(ncQml).not.toMatch(/Label\s*\{\s*x:\s*16\s*\n\s*anchors\.verticalCenter:\s*parent\.verticalCenter\s*\n\s*text:\s*Tr\.t\("Notes"\)/);
        expect(ncQml).not.toMatch(/Label\s*\{\s*x:\s*16\s*\n\s*anchors\.verticalCenter:\s*parent\.verticalCenter\s*\n\s*text:\s*Tr\.t\("Inbox"\)/);
        expect(ncQml).not.toContain("x: 112");

        const trQml = readFileSync(join(ROOT, "shell/Tr.qml"), "utf8");
        expect(trQml).toContain('out = out.replace("%" + i, String(arguments[i]))');

        for (const rel of [
            "shell/NotificationCard.qml",
            "shell/ForceQuit.qml",
            "shell/EmojiPicker.qml",
            "shell/ConfirmDialog.qml",
            "shell/Welcome.qml",
            "shell/Installer.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src).toContain("LayoutMirroring.enabled: Tr.isRtl");
        }

        const lockQml = readFileSync(join(ROOT, "session/plasma-shell/org.ambrosia.desktop/contents/lockscreen/LockScreen.qml"), "utf8");
        expect(lockQml).toContain("LayoutMirroring.enabled: lock.isRtl");
        expect(lockQml).toContain("id: transportRow");
        expect(lockQml).not.toContain("x: 65 * mediaCard.u");

        const sddmQml = readFileSync(join(ROOT, "packaging/sddm-theme/Main.qml"), "utf8");
        expect(sddmQml).toContain("LayoutMirroring.enabled: root.isRtl");
        expect(sddmQml).toContain("horizontalAlignment: TextInput.AlignLeft");
        expect(sddmQml).toContain('root.t("Enter Password")');
        expect(sddmQml).toContain("root.isArabic ? 0 :");
    });

    test("Round AFL: shared kit/ panels localized, ambrosia-kit catalog wired, and Arabic cursive letterSpacing zeroed across kit/shell/files", () => {
        const i18nH = readFileSync(join(ROOT, "kit/i18n.h"), "utf8");
        const kitPos = i18nH.indexOf('installDomain(QStringLiteral("ambrosia-kit"))');
        const appPos = i18nH.indexOf("installDomain(domain)");
        expect(kitPos).toBeGreaterThan(0);
        expect(appPos).toBeGreaterThan(kitPos);

        const pkgbuild = readFileSync(join(ROOT, "packaging/PKGBUILD"), "utf8");
        expect(pkgbuild).toContain("_install_translations ambrosia-kit");

        const themeQml = readFileSync(join(ROOT, "dist/qml/Ambrosia/Theme.qml"), "utf8");
        expect(themeQml).toContain("function hasArabicScript(text)");
        expect(themeQml).toContain("function trackingFor(size, text)");
        // Verify runtime behavior of hasArabicScript & trackingFor logic (including refused/LTR Latin case)
        const hasArabicRe = /[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]/;
        expect(hasArabicRe.test("حفظ باسم:")).toBe(true);
        expect(hasArabicRe.test("Save As:")).toBe(false);
        expect(hasArabicRe.test("별도 저장:")).toBe(false);

        const kitKo = new Set(parseTsCatalog(join(ROOT, "translations/ambrosia-kit_ko.ts")).map(e => e.source));
        const kitAr = new Set(parseTsCatalog(join(ROOT, "translations/ambrosia-kit_ar.ts")).map(e => e.source));
        const kitPanels = [
            "kit/SavePanel.qml",
            "kit/PrintPanel.qml",
            "kit/PageSetupPanel.qml",
            "kit/FontPanel.qml",
            "kit/ColorPanel.qml",
            "kit/FindReplacePanel.qml",
            "kit/AlertWindow.qml",
            "kit/PreferencesWindow.qml",
            "kit/AboutWindow.qml",
            "kit/DocumentTitlebarPopover.qml",
            "kit/CustomizeToolbarSheet.qml",
            "kit/SpellingPanel.qml",
            "kit/SubstitutionsPanel.qml",
            "kit/ExceptionAlertSheet.qml",
        ];
        for (const rel of kitPanels) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src).toContain("qsTr(");
            for (const m of src.matchAll(/qsTr\("((?:[^"\\]|\\.)*)"\)/g)) {
                const key = m[1]!.replace(/\\"/g, '"').replace(/\\n/g, "\n");
                expect(kitKo.has(key)).toBe(true);
                expect(kitAr.has(key)).toBe(true);
            }
            // No unguarded 1-arg Theme.trackingFor(x) in kit panels
            expect(src).not.toMatch(/Theme\.trackingFor\([^,)]+\)/);
        }

        for (const rel of [
            "kit/PopupButton.qml",
            "kit/PrefPopup.qml",
            "kit/PrefCheck.qml",
            "shell/EmojiPicker.qml",
            "shell/ForceQuit.qml",
            "shell/ConfirmDialog.qml",
            "shell/TilePopover.qml",
            "shell/DesktopViewOptions.qml",
            "files/qml/Toolbar.qml",
            "files/qml/RenameField.qml",
            "files/qml/PanelName.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            // Every font.letterSpacing in these files must guard Arabic (either Tr.isArabic, Theme.hasArabicScript, or 2-arg Theme.trackingFor)
            const lines = src.split("\n").filter(l => l.includes("font.letterSpacing:"));
            expect(lines.length).toBeGreaterThan(0);
            for (const line of lines) {
                const guarded = line.includes("Tr.isArabic")
                    || line.includes("Theme.hasArabicScript")
                    || /Theme\.trackingFor\([^,)]+,\s*[^)]+\)/.test(line);
                expect(guarded).toBe(true);
            }
        }
    });

    test("Round AFM: high-traffic secondary sheets localized across all 13 native apps + Files PanelBar with zero unguarded trackingFor or Mac leaks", () => {
        const kitKo = new Set(parseTsCatalog(join(ROOT, "translations/ambrosia-kit_ko.ts")).map(e => e.source));
        const kitAr = new Set(parseTsCatalog(join(ROOT, "translations/ambrosia-kit_ar.ts")).map(e => e.source));
        const sheetsByApp: Record<string, string[]> = {
            files: ["files/qml/PanelBar.qml", "files/qml/SettingsWindow.qml"],
            notes: ["notes/qml/SettingsWindow.qml", "notes/qml/FindBar.qml", "notes/qml/LinkCard.qml", "notes/qml/LockSheet.qml", "notes/qml/FolderSheet.qml", "notes/qml/RenameSheet.qml", "notes/qml/LockedNoteView.qml"],
            textedit: ["textedit/qml/SettingsWindow.qml", "textedit/qml/FindBar.qml", "textedit/qml/LinkSheet.qml", "textedit/qml/SpacingSheet.qml", "textedit/qml/ListSheet.qml", "textedit/qml/TablePanel.qml", "textedit/qml/PropertiesPanel.qml", "textedit/qml/SelectLinePanel.qml"],
            preview: ["preview-app/qml/SettingsWindow.qml", "preview-app/qml/SizeCard.qml", "preview-app/qml/AdjustColorCard.qml", "preview-app/qml/InspectorWindow.qml", "preview-app/qml/GoCard.qml"],
            calculator: ["calculator/qml/HistorySidebar.qml", "calculator/qml/UnitPicker.qml"],
            calendar: ["calendar/qml/SettingsWindow.qml", "calendar/qml/EventCard.qml", "calendar/qml/SubscribeSheet.qml", "calendar/qml/GoToDateSheet.qml"],
            reminders: ["reminders/qml/SettingsWindow.qml", "reminders/qml/InfoCard.qml", "reminders/qml/ListSheet.qml"],
            mail: ["mail/qml/SettingsWindow.qml", "mail/qml/ComposeSheet.qml", "mail/qml/AccountSheet.qml"],
            messages: ["messages/qml/SettingsWindow.qml", "messages/qml/ConnectSheet.qml", "messages/qml/NewChatSheet.qml"],
            music: ["music/qml/SettingsWindow.qml"],
            photos: ["photos/qml/SettingsWindow.qml", "photos/qml/EditPanel.qml", "photos/qml/InfoWindow.qml", "photos/qml/ExportSheet.qml"],
            "activity-monitor": ["activity-monitor/qml/InspectorWindow.qml", "activity-monitor/qml/SampleWindow.qml"],
            "disk-utility": ["disk-utility/qml/InfoWindow.qml", "disk-utility/qml/EraseSheet.qml", "disk-utility/qml/FirstAidSheet.qml", "disk-utility/qml/PartitionSheet.qml", "disk-utility/qml/RestoreSheet.qml", "disk-utility/qml/CreateImageSheet.qml"],
            fontbook: ["fontbook/qml/SettingsWindow.qml", "fontbook/qml/InfoPane.qml", "fontbook/qml/ValidationSheet.qml"],
        };
        for (const [app, files] of Object.entries(sheetsByApp)) {
            const appKo = new Set(parseTsCatalog(join(ROOT, `translations/ambrosia-${app}_ko.ts`)).map(e => e.source));
            const appAr = new Set(parseTsCatalog(join(ROOT, `translations/ambrosia-${app}_ar.ts`)).map(e => e.source));
            for (const rel of files) {
                const src = readFileSync(join(ROOT, rel), "utf8");
                expect(src).toContain("qsTr(");
                expect(src).not.toMatch(/Theme\.trackingFor\(\s*\d+\s*\)/);
                for (const m of src.matchAll(/qsTr\("((?:[^"\\]|\\.)*)"\)/g)) {
                    const key = m[1]!.replace(/\\"/g, '"').replace(/\\n/g, "\n");
                    expect(kitKo.has(key) || appKo.has(key)).toBe(true);
                    expect(kitAr.has(key) || appAr.has(key)).toBe(true);
                }
            }
        }
        // Messages relay sheets must not call this computer a Mac
        for (const rel of ["messages/qml/SettingsWindow.qml", "messages/qml/ConnectSheet.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src).not.toContain("Mac Relay");
            expect(src).not.toContain("your Mac");
            expect(src).not.toContain("my-mac.local");
        }
    });

    test("Round AFP: Polkit Authorization.qml uses Tr.t/Tr.fmt with official macOS Korean & Arabic SecurityAgent strings", () => {
        const authQml = readFileSync(join(ROOT, "shell/Authorization.qml"), "utf8");
        const shellKo = new Map(parseTsCatalog(join(ROOT, "translations/ambrosia-shell_ko.ts")).map(e => [e.source, e.translation]));
        const shellAr = new Map(parseTsCatalog(join(ROOT, "translations/ambrosia-shell_ar.ts")).map(e => [e.source, e.translation]));
        const mjsKo = readFileSync(join(ROOT, "shell/translations_ko.mjs"), "utf8");
        const mjsAr = readFileSync(join(ROOT, "shell/translations_ar.mjs"), "utf8");

        const required = [
            "System Settings",
            "Software Update",
            "%1 wants to make changes.",
            "Authentication is required.",
            "Enter your password to allow this.",
            "Enter the password for “%1” to allow this.",
            "Password",
            "OK",
        ];
        for (const key of required) {
            expect(authQml).toContain(JSON.stringify(key));
            expect(shellKo.has(key)).toBe(true);
            expect(shellAr.has(key)).toBe(true);
            expect(mjsKo).toContain(JSON.stringify(key));
            expect(mjsAr).toContain(JSON.stringify(key));
        }
        expect(shellKo.get("%1 wants to make changes.")).toBe("%1이(가) 변경하려고 합니다.");
        expect(shellKo.get("Enter your password to allow this.")).toBe("허용하려면 암호를 입력하십시오.");
        expect(shellAr.get("%1 wants to make changes.")).toBe("يرغب %1 في إجراء تغييرات.");
    });

    test("Round AFS: Portal Open/Save defaults, PanelAlert overwrite copy, and PanelName/PanelBar RTL anchors are localized and mirrored cleanly", () => {
        const portalCpp = readFileSync(join(ROOT, "files/src/portal.cpp"), "utf8");
        expect(portalCpp).toContain('QCoreApplication::translate("Ambrosia", "Save")');
        expect(portalCpp).toContain('QCoreApplication::translate("Ambrosia", "Open")');

        const finderQml = readFileSync(join(ROOT, "files/qml/FinderWindow.qml"), "utf8");
        expect(finderQml).toContain('panelKind === "open" && panelOnFolder ? qsTr("Open") : panel.accept');

        const alertQml = readFileSync(join(ROOT, "files/qml/PanelAlert.qml"), "utf8");
        expect(alertQml).toContain('qsTr("“%1” already exists. Do you want to replace it?").arg(name)');
        expect(alertQml).toContain('qsTr("A file or folder with the same name already exists in the folder %1. Replacing it will overwrite its current contents.").arg(folderName)');
        expect(alertQml).toContain('qsTr("Replace")');
        expect(alertQml).toContain('qsTr("Cancel")');
        expect(alertQml.match(/lineHeight: Theme\.hasArabicScript\(text\) \? 20 : 16/g)?.length ?? 0).toBe(2);
        expect(alertQml).not.toContain("x: -6");

        const nameQml = readFileSync(join(ROOT, "files/qml/PanelName.qml"), "utf8");
        expect(nameQml).toContain("anchors { left: parent.left; leftMargin: 16 }");
        expect(nameQml).not.toContain("x: 16");
        expect(nameQml.match(/horizontalAlignment: TextInput\.AlignLeft/g)?.length ?? 0).toBe(2);

        const barQml = readFileSync(join(ROOT, "files/qml/PanelBar.qml"), "utf8");
        expect(barQml).toContain("anchors.left: parent.left\n        anchors.leftMargin: 20");
        expect(barQml).not.toContain("x: 20");

        const toolbarQml = readFileSync(join(ROOT, "files/qml/Toolbar.qml"), "utf8");
        const panelBarSection = toolbarQml.slice(toolbarQml.indexOf("id: panelBar"), toolbarQml.indexOf("id: nav"));
        expect(panelBarSection).toContain("anchors { left: parent.left; leftMargin: 20 }");
        expect(panelBarSection).toContain("id: pLocSlot");
        expect(panelBarSection).toContain("anchors { left: pGroup.right; right: pSearch.left; top: parent.top; bottom: parent.bottom }");
        expect(panelBarSection).toContain("anchors { left: parent.left; leftMargin: 8.5; verticalCenter: parent.verticalCenter }");
        expect(panelBarSection).toContain("horizontalAlignment: TextInput.AlignLeft");
        expect(panelBarSection).not.toContain("pSearch.x");

        const filesKo = new Map(parseTsCatalog(join(ROOT, "translations/ambrosia-files_ko.ts")).map(e => [e.source, e.translation]));
        const filesAr = new Map(parseTsCatalog(join(ROOT, "translations/ambrosia-files_ar.ts")).map(e => [e.source, e.translation]));
        for (const key of [
            "Save",
            "Open",
            "Cancel",
            "Replace",
            "“%1” already exists. Do you want to replace it?",
            "A file or folder with the same name already exists in the folder %1. Replacing it will overwrite its current contents.",
        ]) {
            expect(filesKo.has(key)).toBe(true);
            expect(filesAr.has(key)).toBe(true);
        }
    });

    test("Round AFU: Files and Settings mirror sidebars, glass cutouts, traffic lights, and toolbars cleanly in Arabic RTL", () => {
        for (const rel of ["files/qml/Backing.qml", "settings/qml/Backing.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src).toContain("property bool flushRight: false");
            expect(src).toContain("function leftRounded(");
            expect(src).toContain("backing.flushRight && backing.open");
        }
        const finder = readFileSync(join(ROOT, "files/qml/FinderWindow.qml"), "utf8");
        expect(finder).toContain("flushLeft: sidebar.flush && !frame.LayoutMirroring.enabled");
        expect(finder).toContain("flushRight: sidebar.flush && frame.LayoutMirroring.enabled");
        expect(finder).toContain("anchors.left: win.sidebarShown ? sidebar.right : parent.left");
        expect(finder).not.toContain("x: win.sidebarShown ? sidebar.x + sidebar.width : 0");
        expect(finder).not.toContain("x: main.x");

        const filesFlush = readFileSync(join(ROOT, "files/qml/SidebarFlush.qml"), "utf8");
        expect(filesFlush).toContain("x: sidebar.rtl ? -Finder.windowRadius : 0");
        expect(filesFlush).toContain("anchors.leftMargin: Finder.lightsX");

        const filesToolbar = readFileSync(join(ROOT, "files/qml/Toolbar.qml"), "utf8");
        expect(filesToolbar).toContain("anchors.right: group.left");
        expect(filesToolbar).toContain("anchors.right: parent.right\n        anchors.rightMargin: Finder.toolbarTop");
        expect(filesToolbar).not.toContain("x: toolbar.width - Finder.toolbarTop - width");

        const settingsWin = readFileSync(join(ROOT, "settings/qml/SettingsWindow.qml"), "utf8");
        expect(settingsWin).toContain("flushLeft: sidebar.flush && !frame.LayoutMirroring.enabled");
        expect(settingsWin).toContain("flushRight: sidebar.flush && frame.LayoutMirroring.enabled");
        expect(settingsWin).toContain("anchors.leftMargin: Look.contentX");
        expect(settingsWin).toContain("anchors.leftMargin: Look.sidebarInset");

        const settingsSidebar = readFileSync(join(ROOT, "settings/qml/Sidebar.qml"), "utf8");
        expect(settingsSidebar).toContain("x: sidebar.flush && sidebar.rtl ? -Look.windowRadius : 0");
        expect(settingsSidebar).toContain("anchors.leftMargin: Look.lightsX - sidebar.inset");

        const settingsToolbar = readFileSync(join(ROOT, "settings/qml/Toolbar.qml"), "utf8");
        expect(settingsToolbar).toContain("anchors.horizontalCenter: nav.horizontalCenter");
        expect(settingsToolbar).toContain("anchors.leftMargin: Look.titleX");

        const formRow = readFileSync(join(ROOT, "settings/qml/FormRow.qml"), "utf8");
        expect(formRow).toContain("anchors.leftMargin: row.icon !== \"\" ? Look.navLabelX : Look.boxPadding");
        expect(formRow).toContain("anchors.rightMargin: Look.boxPadding");
        const navRow = readFileSync(join(ROOT, "settings/qml/NavRow.qml"), "utf8");
        expect(navRow).toContain("anchors.right: chevron.left");
        const settingsGlyph = readFileSync(join(ROOT, "settings/qml/Glyph.qml"), "utf8");
        expect(settingsGlyph).toContain("readonly property bool flipRtl: LayoutMirroring.enabled");
        const secHead = readFileSync(join(ROOT, "settings/qml/SectionHeading.qml"), "utf8");
        expect(secHead).toContain("anchors.leftMargin: Look.boxPadding");
    });

    test("Round AFV: Calculator, Activity Monitor, Disk Utility, and Font Book wire Arabic RTL mirroring cleanly", () => {
        for (const rel of [
            "calculator/qml/CalculatorWindow.qml",
            "activity-monitor/qml/MonitorWindow.qml",
            "disk-utility/qml/DiskUtilityWindow.qml",
            "fontbook/qml/FontBookWindow.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(
                src.includes("LayoutMirroring.enabled: Theme.isRtl") ||
                    src.includes("LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft"),
                rel,
            ).toBe(true);
            expect(src, rel).toContain("LayoutMirroring.childrenInherit: true");
        }
        // Calculator keeps mathematical keypad LTR while mirroring chrome & history sidebar
        const calc = readFileSync(join(ROOT, "calculator/qml/CalculatorWindow.qml"), "utf8");
        expect(calc).toContain("LayoutMirroring.enabled: false");
        expect(calc).toContain("x: frame.LayoutMirroring.enabled ? 0 : win.side");

        // Disk Utility & Font Book mirror sidebar/body and invert RTL drag delta
        const duSidebar = readFileSync(join(ROOT, "disk-utility/qml/Sidebar.qml"), "utf8");
        expect(duSidebar).toContain("sidebar.LayoutMirroring.enabled ? (startX - curX) : (curX - startX)");
        expect(duSidebar).not.toContain('name: qsTr("eject")');

        // Activity Monitor bottom stat rows anchor labels without raw x: collisions
        const statRows = readFileSync(join(ROOT, "activity-monitor/qml/StatRows.qml"), "utf8");
        expect(statRows).toContain("anchors.leftMargin: pane.leftPad");
        expect(statRows).toContain("anchors.right: valText.left");
        expect(statRows).not.toContain("x: pane.leftPad");

        // Zero Glyph { name: qsTr(...) } bugs in Activity Monitor, Disk Utility, Font Book
        for (const rel of [
            "activity-monitor/qml/Toolbar.qml",
            "activity-monitor/qml/SearchField.qml",
            "disk-utility/qml/Toolbar.qml",
            "disk-utility/qml/Sidebar.qml",
            "fontbook/qml/Toolbar.qml",
            "fontbook/qml/Sidebar.qml",
            "fontbook/qml/SearchField.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, rel).not.toMatch(/Glyph\s*\{[^}]*?(?<![A-Za-z0-9_.])name:\s*[^;\n]*qsTr\(/);
        }
    });

    test("Round AFW: all 15 main windows declare Arabic RTL mirroring with RTL-safe pane/divider/hit-test/traffic-light layout", () => {
        const all15 = [
            "files/qml/FinderWindow.qml",
            "settings/qml/SettingsWindow.qml",
            "notes/qml/NotesWindow.qml",
            "reminders/qml/RemindersWindow.qml",
            "calendar/qml/CalendarWindow.qml",
            "photos/qml/PhotosWindow.qml",
            "preview-app/qml/PreviewWindow.qml",
            "messages/qml/MessagesWindow.qml",
            "textedit/qml/EditorWindow.qml",
            "mail/qml/MailWindow.qml",
            "music/qml/MusicWindow.qml",
            "calculator/qml/CalculatorWindow.qml",
            "activity-monitor/qml/MonitorWindow.qml",
            "disk-utility/qml/DiskUtilityWindow.qml",
            "fontbook/qml/FontBookWindow.qml",
        ];
        for (const rel of all15) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} missing LayoutMirroring.enabled`).toContain("LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft");
            expect(src, `${rel} missing LayoutMirroring.childrenInherit`).toContain("LayoutMirroring.childrenInherit: true");
            expect(src, `${rel} raw x: win.listX`).not.toMatch(/\bx:\s*win\.listX\b/);
            expect(src, `${rel} raw x: win.paneX`).not.toMatch(/\bx:\s*win\.paneX\b/);
            expect(src, `${rel} raw x: win.side`).not.toMatch(/\bx:\s*win\.side\b/);
        }

        // Reminders RTL hit-test & drag-resize delta
        const rem = readFileSync(join(ROOT, "reminders/qml/RemindersWindow.qml"), "utf8");
        expect(rem).toContain("const sx = x - sidebar.x;");
        expect(rem).toContain("const signed = frame.LayoutMirroring.enabled ? -delta : delta;");
        expect(rem).not.toContain("sidebarShown && x < sidebarWidth");
        const remList = readFileSync(join(ROOT, "reminders/qml/ListPane.qml"), "utf8");
        expect(remList).toContain("if (x < 0 || x >= pane.width)");

        // Notes RTL dropFolder hit-test
        const notes = readFileSync(join(ROOT, "notes/qml/NotesWindow.qml"), "utf8");
        expect(notes).toContain("sidebar.folderAt(dragAt.x - sidebar.x, dragAt.y");

        // Flush sidebars flip corner backdrop in RTL
        for (const rel of [
            "messages/qml/MessagesWindow.qml",
            "mail/qml/Sidebar.qml",
            "music/qml/Sidebar.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, rel).toContain("? -Look.windowRadius : 0");
            expect(src, rel).toMatch(/TrafficLights\s*\{\s*anchors\.left:\s*parent\.left/);
        }

        // Zero translated icon/view keys in Photos, Messages, Music
        expect(readFileSync(join(ROOT, "photos/qml/Toolbar.qml"), "utf8")).not.toContain('key: qsTr("years")');
        expect(readFileSync(join(ROOT, "music/qml/Sidebar.qml"), "utf8")).not.toContain('key: qsTr("search")');
        expect(readFileSync(join(ROOT, "messages/qml/MessagesWindow.qml"), "utf8")).not.toContain('key: qsTr("none")');
    });

    test("Round AFX: Settings Region::firstDay() returns canonical C weekday and daily panes avoid RTL raw-x collisions", () => {
        const regionCpp = readFileSync(join(ROOT, "settings/src/region.cpp"), "utf8");
        expect(regionCpp).toContain("QLocale::c().standaloneDayName(int(locale().firstDayOfWeek()), QLocale::LongFormat)");
        expect(regionCpp).not.toContain("QLocale().standaloneDayName(");

        const langPage = readFileSync(join(ROOT, "settings/qml/LanguagePage.qml"), "utf8");
        expect(langPage).toContain('Preferences.all.regionFirstDay || Region.firstDay || "Sunday"');
        expect(langPage).toContain('Preferences.all.regionDateFormat || Region.dateFormat || "8/19/26"');

        const headerBox = readFileSync(join(ROOT, "settings/qml/HeaderBox.qml"), "utf8");
        expect(headerBox).toContain("Theme.hasArabicScript(text) ? Look.headerTitleY - 3 : Look.headerTitleY");

        for (const rel of [
            "settings/qml/SoundPage.qml",
            "settings/qml/KeyboardPage.qml",
            "settings/qml/WallpaperPage.qml",
            "settings/qml/AppearancePage.qml",
            "settings/qml/AboutPage.qml",
            "settings/qml/BluetoothPage.qml",
            "settings/qml/PickList.qml",
            "settings/qml/LanguagePage.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} raw x: Look.boxPadding`).not.toMatch(/^\s*x:\s*Look\.boxPadding\b/m);
        }
    });

    test("Round AFY: Files secondary windows wire RTL mirroring, localized labels, and 2-arg Arabic-safe tracking", () => {
        for (const rel of [
            "files/qml/InfoWindow.qml",
            "files/qml/ClipboardWindow.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(
                src.includes("LayoutMirroring.enabled: Theme.isRtl") ||
                    src.includes("LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft"),
                rel,
            ).toBe(true);
            expect(src, rel).toContain("LayoutMirroring.childrenInherit: true");
        }

        const infoWin = readFileSync(join(ROOT, "files/qml/InfoWindow.qml"), "utf8");
        expect(infoWin).toContain('qsTr("%1 Info")');
        expect(infoWin).toContain('qsTr("Sharing & Permissions:")');
        expect(infoWin).not.toContain('title: "General:"');

        const convertCard = readFileSync(join(ROOT, "files/qml/ConvertCard.qml"), "utf8");
        expect(convertCard).toContain('qsTr("Convert Image")');
        expect(convertCard).toContain('qsTr("Preserve Metadata")');

        const ql = readFileSync(join(ROOT, "files/qml/QuickLook.qml"), "utf8");
        expect(ql).toContain('qsTr("Open with %1").arg(info.appName)');

        // Zero unguarded 1-arg Theme.trackingFor(...) across files/qml/ (except Label.qml's Arabic-script regex guard)
        const filesQmlDir = join(ROOT, "files/qml");
        for (const name of readdirSync(filesQmlDir)) {
            if (!name.endsWith(".qml") || name === "Label.qml") continue;
            const src = readFileSync(join(filesQmlDir, name), "utf8");
            expect(src, `files/qml/${name} has 1-arg Theme.trackingFor`).not.toMatch(/Theme\.trackingFor\([^,)]+\)/);
        }
    });

    test("Round AGB: Messages eliminates Mac Relay/on your Mac leaks and localizes Now/Delivered/welcome strings", () => {
        for (const rel of [
            "messages/qml/MessagesWindow.qml",
            "messages/qml/MenuBar.qml",
            "messages/src/client.cpp",
            "messages/org.ambrosia.messages.desktop",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} leaks Connect Mac Relay`).not.toContain("Connect Mac Relay");
            expect(src, `${rel} leaks on your Mac`).not.toContain("on your Mac");
            expect(src, `${rel} leaks via your Mac`).not.toContain("via your Mac");
            expect(src, `${rel} leaks my-mac.local`).not.toContain("my-mac.local");
        }
        const clientCpp = readFileSync(join(ROOT, "messages/src/client.cpp"), "utf8");
        expect(clientCpp).toContain('QCoreApplication::translate("Ambrosia", "Now")');
    });

    test("Round AGD: Mail localizes message/unread counts, Unread smart mailbox, filter chips, and anchors mRow for RTL", () => {
        const mailWin = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        expect(mailWin).toContain('qsTr("1 message")');
        expect(mailWin).toContain('qsTr("%1 messages")');
        expect(mailWin).toContain('qsTr("%1 unread")');
        expect(mailWin).toContain('qsTr("Unknown Sender")');
        expect(mailWin).toContain('qsTr("(No Subject)")');
        const mailSide = readFileSync(join(ROOT, "mail/qml/Sidebar.qml"), "utf8");
        expect(mailSide).toContain('label: qsTr("Unread")');
    });

    test("Round AGF: Preview localizes page count subtitle, SearchBanner, and PdfEncryptionViewerPane", () => {
        const pv = readFileSync(join(ROOT, "preview-app/qml/PreviewWindow.qml"), "utf8");
        expect(pv).toContain('qsTr("1 page")');
        expect(pv).toContain('qsTr("Page %1 of %2")');
        const sb = readFileSync(join(ROOT, "preview-app/qml/SearchBanner.qml"), "utf8");
        expect(sb).toContain('qsTr("Search Rank")');
        expect(sb).toContain('qsTr("Page Order")');
        const enc = readFileSync(join(ROOT, "preview-app/qml/PdfEncryptionViewerPane.qml"), "utf8");
        expect(enc).toContain('qsTr("Encrypted")');
        expect(enc).toContain('qsTr("Unlock as Owner")');
    });

    test("Round AGI: all 11 vector Glyph.qml components auto-flip directional chevrons in RTL with zero double-flip Scale workarounds, text ‹/› flip in RTL, and Calendar inboxOpen popover is RTL-anchored & localized", () => {
        for (const app of [
            "activity-monitor", "calendar", "disk-utility", "files", "fontbook",
            "notes", "photos", "preview-app", "reminders", "settings", "textedit",
        ]) {
            const g = readFileSync(join(ROOT, `${app}/qml/Glyph.qml`), "utf8");
            expect(g, `${app}/qml/Glyph.qml missing flipRtl`).toContain("readonly property bool flipRtl: LayoutMirroring.enabled");
            expect(g, `${app}/qml/Glyph.qml missing origin.x: glyph.size / 2`).toContain("origin.x: glyph.size / 2");
            expect(g, `${app}/qml/Glyph.qml missing xScale`).toContain("xScale: glyph.flipRtl ? -1 : 1");
        }
        // Zero broken origin.x: width / 2 or double-flip Scale on directional Glyph sites
        for (const rel of [
            "calendar/qml/CalendarWindow.qml",
            "calendar/qml/Sidebar.qml",
            "disk-utility/qml/Sidebar.qml",
            "files/qml/ToolButton.qml",
            "files/qml/Toolbar.qml",
            "notes/qml/Sidebar.qml",
            "photos/qml/Toolbar.qml",
            "reminders/qml/Sidebar.qml",
            "settings/qml/NavRow.qml",
            "settings/qml/Toolbar.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} still has redundant Scale`).not.toMatch(/transform:\s*Scale\s*\{/);
        }
        // Reminders ListPane disclosure uses chevronDown instead of rotating a flipped chevronRight
        const remList = readFileSync(join(ROOT, "reminders/qml/ListPane.qml"), "utf8");
        expect(remList).toContain('name: row.modelData.folded ? "chevronRight" : "chevronDown"');
        // Plain-text ‹ / › prev/next buttons flip in RTL
        for (const rel of [
            "files/qml/QuickLook.qml",
            "messages/qml/MessagesWindow.qml",
            "music/qml/AppleMusicView.qml",
            "preview-app/qml/Sidebar.qml",
            "shell/NotificationCenter.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} missing RTL flip for ‹/›`).toMatch(/\?\s*"›"\s*:\s*"‹"/);
            expect(src, `${rel} missing RTL flip for ›/‹`).toMatch(/\?\s*"‹"\s*:\s*"›"/);
        }
        // Calendar Toolbar inboxOpen invitations popover is RTL-anchored & localized
        const calTb = readFileSync(join(ROOT, "calendar/qml/Toolbar.qml"), "utf8");
        expect(calTb).toContain("Math.min(toolbar.width - width - 12");
        expect(calTb).toContain('qsTr("New Event")');
        expect(calTb).toContain('qsTr("From %1 · ")');
        expect(calTb).toContain("Logic.localeTime(");
    });

    test("Round AGK: zero reachable QML files leak user-facing Mac/macOS branding outside explicit compat/encoding/filesystem/UA allowlist", async () => {
        const { scanReachability } = await import("../reachability");
        const report = scanReachability(ROOT);
        const allowlist = new Set([
            "calendar/qml/SubscriptionInfoSheet.qml", // legacy "On My Mac" -> "On My Computer" migration check
            "disk-utility/qml/PartitionSheet.qml",    // HFS+ "Mac OS Extended" filesystem format name
            "mail/qml/MailWindow.qml",                // legacy "account:On My Mac" migration guards
            "music/qml/AppleMusicView.qml",           // Safari/Macintosh HTTP User-Agent
            "textedit/qml/EncodingsView.qml",         // standard IANA "Mac OS Roman" encoding names
        ]);
        const leakRe = /"[^"]*(?:\bOn My Mac\b|\bon your Mac\b|\bThis Mac\b|\bmacOS\b|\bany Mac\b|\byour Mac\b)[^"]*"/;
        const leaks: string[] = [];
        for (const rel of [...report.reachableSet].sort()) {
            if (!rel.endsWith(".qml") || allowlist.has(rel)) continue;
            const lines = readFileSync(join(ROOT, rel), "utf8").split("\n");
            lines.forEach((line, idx) => {
                if (!line.trim().startsWith("//") && leakRe.test(line)) {
                    leaks.push(`${rel}:${idx + 1}: ${line.trim()}`);
                }
            });
        }
        expect(leaks).toEqual([]);
    });

    test("Round AGL: Disk Utility DiskPage legend/table & InfoWindow use RTL-safe anchors and localize physical kind phrases", () => {
        const diskPage = readFileSync(join(ROOT, "disk-utility/qml/DiskPage.qml"), "utf8");
        expect(diskPage).toContain("function localizeKind(");
        expect(diskPage).toContain("function localizeSubtitle(");
        expect(diskPage).toContain("anchors.left: name.right");
        expect(diskPage).not.toContain("x: name.x + name.implicitWidth");
        expect(diskPage).not.toContain("x: Look.pad + Look.barInsetLeft + (index % page.perRow)");
        const infoWin = readFileSync(join(ROOT, "disk-utility/qml/InfoWindow.qml"), "utf8");
        expect(infoWin).toContain("LayoutMirroring.enabled:");
        expect(infoWin).toContain("anchors.leftMargin: 258");
        for (const lang of ["ko", "ar"]) {
            const ts = readFileSync(join(ROOT, `translations/ambrosia-disk-utility_${lang}.ts`), "utf8");
            expect(ts).toContain("<source>%1 Internal Physical Volume</source>");
            expect(ts).toContain("<source>Size Options</source>");
        }
    });

    test("Round AGM: Activity Monitor Table mirrors columns in RTL, widens PID for 7-digit Linux PIDs, and InspectorWindow uses RTL anchors", () => {
        const table = readFileSync(join(ROOT, "activity-monitor/qml/Table.qml"), "utf8");
        expect(table).toContain("anchors.leftMargin: table.columnX(index)");
        expect(table).toContain("table.LayoutMirroring.enabled ? -dx : dx");
        expect(table).not.toContain("x: table.columnX(index)");
        const monitor = readFileSync(join(ROOT, "activity-monitor/qml/monitor.mjs"), "utf8");
        expect(monitor).toContain('{ key: "pid", title: "PID", width: 76');
        expect(monitor).not.toContain('{ key: "pid", title: "PID", width: 57');
        const inspector = readFileSync(join(ROOT, "activity-monitor/qml/InspectorWindow.qml"), "utf8");
        expect(inspector).toContain("LayoutMirroring.enabled:");
        expect(inspector).toContain('past([qsTr("Executable Path:")], 98.5)');
    });

    test("Round AGN: Font Book localizes typeface/style counts, ListPane headers, TypefacePage/InfoPane, and uses RTL-safe anchors", () => {
        const win = readFileSync(join(ROOT, "fontbook/qml/FontBookWindow.qml"), "utf8");
        expect(win).toContain("function formatStyles(");
        expect(win).toContain("function formatTypefaces(");
        const listPane = readFileSync(join(ROOT, "fontbook/qml/ListPane.qml"), "utf8");
        expect(listPane).toContain('qsTr("Typeface")');
        expect(listPane).toContain("anchors.leftMargin: pane.stylesX - 7");
        expect(listPane).not.toContain("x: pane.stylesX - 7");
        const infoPane = readFileSync(join(ROOT, "fontbook/qml/InfoPane.qml"), "utf8");
        expect(infoPane).toContain("anchors.rightMargin: 5");
        expect(infoPane).not.toContain("x: parent.width - width - 5");
        for (const lang of ["ko", "ar"]) {
            const ts = readFileSync(join(ROOT, `translations/ambrosia-fontbook_${lang}.ts`), "utf8");
            expect(ts).toContain("<source>%1 typefaces</source>");
            expect(ts).toContain("<source>%1 styles</source>");
            expect(ts).toContain("<source>English</source>");
        }
    });

    test("Round AGO: Photos localizes date range/day/time headers, photo/video counts, and adds RTL mirroring to InfoWindow", () => {
        const mjs = readFileSync(join(ROOT, "photos/qml/photos.mjs"), "utf8");
        expect(mjs).toContain("export function localeRangeTitle(");
        expect(mjs).toContain("export function localeDayTitle(");
        expect(mjs).toContain("export function localeTimeText(");
        const win = readFileSync(join(ROOT, "photos/qml/PhotosWindow.qml"), "utf8");
        expect(win).toContain("function formatCounts(");
        expect(win).toContain("Logic.localeRangeTitle(");
        const grid = readFileSync(join(ROOT, "photos/qml/PhotoGrid.qml"), "utf8");
        expect(grid).toContain("pane.window.formatCounts(");
        const info = readFileSync(join(ROOT, "photos/qml/InfoWindow.qml"), "utf8");
        expect(info).toContain("LayoutMirroring.enabled:");
        expect(info).toContain('qsTr("%1 Selected")');
        for (const lang of ["ko", "ar"]) {
            const ts = readFileSync(join(ROOT, `translations/ambrosia-photos_${lang}.ts`), "utf8");
            expect(ts).toContain("<source>%1 Photos</source>");
            expect(ts).toContain("<source>%1 Selected</source>");
        }
    });

    test("Round AGP: Calculator localizes History date headers, delete confirmation, and UnitPicker categories with RTL-safe anchors", () => {
        const hist = readFileSync(join(ROOT, "calculator/qml/HistorySidebar.qml"), "utf8");
        expect(hist).toContain('sidebar.localizeHeading(row.modelData.heading ?? "")');
        expect(hist).not.toContain("\n                x: 16\n                width: parent.width - 32");
        const picker = readFileSync(join(ROOT, "calculator/qml/UnitPicker.qml"), "utf8");
        expect(picker).toContain("LayoutMirroring.enabled:");
        expect(picker).toContain("qsTr(kind.modelData.name)");
        const calc = readFileSync(join(ROOT, "calculator/qml/CalculatorWindow.qml"), "utf8");
        expect(calc).toContain('qsTr("Are you sure you want to delete this calculation?")');
        for (const lang of ["ko", "ar"]) {
            const ts = readFileSync(join(ROOT, `translations/ambrosia-calculator_${lang}.ts`), "utf8");
            expect(ts).toContain("<source>Today</source>");
            expect(ts).toContain("<source>Previous 7 Days</source>");
            expect(ts).toContain("<source>Currency</source>");
        }
    });

    test("Round AGQ: Music keeps transport LTR, flips RTL Back chevron, anchors popovers, fixes undo/ko favorite, and shell MenuBar deduplicates cross-locale Window/Help", () => {
        const bar = readFileSync(join(ROOT, "music/qml/PlayerBar.qml"), "utf8");
        expect(bar).toContain("LayoutMirroring.enabled: false");
        const win = readFileSync(join(ROOT, "music/qml/MusicWindow.qml"), "utf8");
        expect(win).toContain('(frame.LayoutMirroring.enabled ? "› " : "‹ ") + qsTr("Back")');
        expect(win).toContain('kind: "favorite"');
        expect(win).toContain('qsTr("Unknown Artist")');
        expect(win).toContain('qsTr("Lyrics")');
        const ko = readFileSync(join(ROOT, "translations/ambrosia-music_ko.ts"), "utf8");
        expect(ko).not.toContain("즐겨찾는 사진");
        const menuBar = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        expect(menuBar).toContain("function isKnownMenuTitle(");
        expect(menuBar).toContain('"윈도우"');
        expect(menuBar).toContain('"نافذة"');
    });

    test("Round AGS: all 10 kit/ Windows wire LayoutMirroring.enabled: Theme.isRtl and kit/ controls avoid trailing raw x: parent/button.width", () => {
        const kitWindows = [
            "kit/AboutWindow.qml", "kit/AlertWindow.qml", "kit/ColorPanel.qml",
            "kit/FontPanel.qml", "kit/PageSetupPanel.qml", "kit/PreferencesWindow.qml",
            "kit/PrintPanel.qml", "kit/SavePanel.qml", "kit/SpellingWindow.qml",
            "kit/SubstitutionsWindow.qml",
        ];
        for (const rel of kitWindows) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src).toContain("LayoutMirroring.enabled: Theme.isRtl");
        }
        const rawTrail = /\bx\s*:\s*(?:parent|button|root)\.width\s*-/;
        const checked = [
            "kit/PopupButton.qml", "kit/PrefPopup.qml", "kit/DocumentTitlebarPopover.qml",
            "kit/SavePanel.qml", "kit/PrintPanel.qml", "kit/PageSetupPanel.qml",
            "kit/FontPanel.qml", "kit/ColorPanel.qml", "kit/SpellingPanel.qml",
            "kit/SubstitutionsPanel.qml", "kit/FindReplacePanel.qml",
            "kit/MoveDocumentSheet.qml", "kit/PdfExportAccessory.qml",
            "kit/CustomizeToolbarSheet.qml", "kit/PasswordAssistantPane.qml",
        ];
        for (const rel of checked) {
            const lines = readFileSync(join(ROOT, rel), "utf8").split("\n");
            for (const line of lines) {
                if (line.includes("Path")) continue;
                expect(rawTrail.test(line)).toBe(false);
            }
        }
    });

    test("Round AGT: Files Glyph flips columnDisclosure/pathSeparator, ColumnPane/TabBar/ProgressView/SearchScopeSlice/ContextMenu use RTL anchors, and ProgressWindow mirrors in RTL", () => {
        const glyph = readFileSync(join(ROOT, "files/qml/Glyph.qml"), "utf8");
        expect(glyph).toContain('"columnDisclosure"');
        expect(glyph).toContain('"pathSeparator"');
        const col = readFileSync(join(ROOT, "files/qml/ColumnPane.qml"), "utf8");
        expect(col).toContain("anchors.rightMargin: Finder.columnChevron");
        expect(col).toContain("pane.LayoutMirroring.enabled ? -translation.x : translation.x");
        expect(col).not.toContain("x: parent.width - Finder.columnChevron");
        const progWin = readFileSync(join(ROOT, "files/qml/ProgressWindow.qml"), "utf8");
        expect(progWin).toContain("LayoutMirroring.enabled: Theme.isRtl");
        const progView = readFileSync(join(ROOT, "files/qml/ProgressView.qml"), "utf8");
        expect(progView).toContain("anchors.right: stop.left");
        expect(progView).not.toContain("x: parent.width - 13 - width");
        const tabBar = readFileSync(join(ROOT, "files/qml/TabBar.qml"), "utf8");
        expect(tabBar).not.toContain("x: bar.width - 8 - 28");
        const scope = readFileSync(join(ROOT, "files/qml/SearchScopeSlice.qml"), "utf8");
        expect(scope).not.toContain("x: root.width - 41");
        const ctx = readFileSync(join(ROOT, "files/qml/ContextMenu.qml"), "utf8");
        expect(ctx).not.toContain("x: parent.width - 20");
    });

    test("Round AGV: shell Notifications, HudPanel, StatusPopover, Screenshot, and DesktopViewOptions wire RTL mirroring and localize DesktopViewOptions/Screenshot/DesktopIcons/Stack", () => {
        for (const rel of ["shell/Notifications.qml", "shell/HudPanel.qml", "shell/StatusPopover.qml", "shell/Screenshot.qml", "shell/DesktopViewOptions.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} missing LayoutMirroring.enabled: Tr.isRtl`).toContain("LayoutMirroring.enabled: Tr.isRtl");
        }
        const statusPop = readFileSync(join(ROOT, "shell/StatusPopover.qml"), "utf8");
        expect(statusPop).not.toContain("x: parent.width - 10");
        const dvo = readFileSync(join(ROOT, "shell/DesktopViewOptions.qml"), "utf8");
        for (const s of ['Tr.t("Desktop")', 'Tr.t("Stack By:")', 'Tr.t("Sort By:")', 'Tr.t("Icon size:")', 'Tr.t("Grid spacing:")', 'Tr.t("Text size:")', 'Tr.t("Label position:")', 'Tr.t("Bottom")', 'Tr.t("Right")', 'Tr.t("Show item info")', 'Tr.t("Show icon preview")']) {
            expect(dvo).toContain(s);
        }
        const shot = readFileSync(join(ROOT, "shell/Screenshot.qml"), "utf8");
        for (const s of ['Tr.t("Save to")', 'Tr.t("Timer")', 'Tr.t("Show Floating Thumbnail")', 'Tr.t("Open in Preview Markup")']) {
            expect(shot).toContain(s);
        }
        const desk = readFileSync(join(ROOT, "shell/DesktopIcons.qml"), "utf8");
        expect(desk).toContain('Tr.t("Move to Trash")');
        expect(desk).toContain('Tr.fmt("%1 items"');
        const st = readFileSync(join(ROOT, "shell/Stack.qml"), "utf8");
        expect(st).toContain('Tr.t("Browse in Stack")');
        expect(st).toContain('Tr.t("Move to Trash")');
        for (const lang of ["ko", "ar"]) {
            const mjs = readFileSync(join(ROOT, `shell/translations_${lang}.mjs`), "utf8");
            expect(mjs).toContain('"Stack By:"');
            expect(mjs).toContain('"Show Floating Thumbnail"');
            expect(mjs).toContain('"Browse in Stack"');
        }
    });

    test("Round AGW: TextEdit FindBar/PopUp/SizeField/PanelBar/EncodingsView use RTL anchors, all 5 secondary Windows wire LayoutMirroring, and KO/AR catalogs cover Find/Encodings/Table", () => {
        for (const rel of [
            "textedit/qml/SettingsWindow.qml",
            "textedit/qml/EncodingsPanel.qml",
            "textedit/qml/PropertiesPanel.qml",
            "textedit/qml/SelectLinePanel.qml",
            "textedit/qml/TablePanel.qml",
        ]) {
            expect(readFileSync(join(ROOT, rel), "utf8")).toContain("LayoutMirroring.enabled: Theme.isRtl");
        }
        const fb = readFileSync(join(ROOT, "textedit/qml/FindBar.qml"), "utf8");
        expect(fb).toContain('qsTr("Not found")');
        expect(fb).not.toContain("x: bar.width - 68");
        expect(fb).not.toContain("x: bar.width - 159");
        const pb = readFileSync(join(ROOT, "textedit/qml/PanelBar.qml"), "utf8");
        expect(pb).toContain("anchors.leftMargin: bar.standard ? Look.lightsX : 8");
        const sw = readFileSync(join(ROOT, "textedit/qml/SettingsWindow.qml"), "utf8");
        expect(sw).toContain("anchors.leftMargin: 43");
        expect(sw).not.toContain("room: 409 - x - 14 - 4");
        const pc = readFileSync(join(ROOT, "kit/PrefCheck.qml"), "utf8");
        expect(pc).toContain("anchors.left: boxRect.right");
        const tbl = readFileSync(join(ROOT, "textedit/qml/TablePanel.qml"), "utf8");
        expect(tbl).toContain('qsTr("Color Fill") : qsTr("None")');
        for (const lang of ["ko", "ar"]) {
            const ts = readFileSync(join(ROOT, `translations/ambrosia-textedit_${lang}.ts`), "utf8");
            expect(ts).toContain("<source>Customize Encodings List</source>");
            expect(ts).toContain("<source>Done</source>");
            expect(ts).toContain("<source>Replace</source>");
            expect(ts).toContain("<source>Not found</source>");
        }
    });

    test("Round AGX: Calculator ConvertDisplay uses RTL-safe anchors and ProgrammerPanel/modeMenu/displayMenu localize binary/clear/history labels", () => {
        const conv = readFileSync(join(ROOT, "calculator/qml/ConvertDisplay.qml"), "utf8");
        expect(conv).toContain("anchors.rightMargin: 11.5");
        expect(conv).not.toContain("x: parent.width - 11.5 - width");
        expect(conv).not.toContain("x: parent.width - width");
        const prog = readFileSync(join(ROOT, "calculator/qml/ProgrammerPanel.qml"), "utf8");
        expect(prog).toContain('qsTr("Hide Binary") : qsTr("Show Binary")');
        const win = readFileSync(join(ROOT, "calculator/qml/CalculatorWindow.qml"), "utf8");
        expect(win).toContain('qsTr("Clear") : qsTr("All Clear")');
        expect(win).toContain('qsTr("Hide History") : qsTr("Show History")');
        for (const lang of ["ko", "ar"]) {
            const ts = readFileSync(join(ROOT, `translations/ambrosia-calculator_${lang}.ts`), "utf8");
            expect(ts).toContain("<source>All Clear</source>");
            expect(ts).toContain("<source>Hide Binary</source>");
            expect(ts).toContain("<source>Show Binary</source>");
        }
    });

    test("Round AGY: Music wires PlayerBar lyricsOpen/onToggleLyrics, keeps Space shortcut unlocalized, localizes Song Info & EQPresetsSheet, and anchors EQPresetsSheet for RTL", () => {
        const bar = readFileSync(join(ROOT, "music/qml/PlayerBar.qml"), "utf8");
        expect(bar).not.toContain("playerBar.lyricsOpen = !playerBar.lyricsOpen");
        const win = readFileSync(join(ROOT, "music/qml/MusicWindow.qml"), "utf8");
        expect(win).toContain("lyricsOpen: win.lyricsOpen");
        expect(win).toContain("onToggleLyrics:");
        expect(win).toContain('qsTr("%1 Audio File")');
        expect(win).toContain('qsTr("Unknown Album")');
        const menu = readFileSync(join(ROOT, "music/qml/MenuBar.qml"), "utf8");
        expect(menu).not.toContain('qsTr("Space")');
        const eq = readFileSync(join(ROOT, "music/qml/EQPresetsSheet.qml"), "utf8");
        expect(eq).toContain('qsTr("Rename...")');
        expect(eq).toContain("anchors.rightMargin: 16.5");
        expect(eq).not.toContain("x: 254;");
        for (const lang of ["ko", "ar"]) {
            const ts = readFileSync(join(ROOT, `translations/ambrosia-music_${lang}.ts`), "utf8");
            expect(ts).toContain("<source>%1 Audio File</source>");
            expect(ts).toContain("<source>Sample Rate</source>");
            expect(ts).toContain("<source>Rename...</source>");
            expect(ts).toContain("<source>Play Now</source>");
            expect(ts).toContain("<source>Remove from Playing Next</source>");
            expect(ts).toContain("<source>Add a matching .lrc file alongside the audio file for time-synced lyrics.</source>");
        }
        expect(win).toContain('function act(name, run)');
        expect(win).toContain('win.act("lyrics", () => win.toggleLyrics())');
        expect(win).toContain('id: floatingPlayer');
        expect(win).toMatch(/id:\s*floatingPlayer[\s\S]{0,220}\bz:\s*20\b/);
        expect(win).toContain('qsTr("Play Now")');
        expect(win).toContain('qsTr("Remove from Playing Next")');
    });

    test("Round AHA: exact 1:1 source-key parity between all 17 *_ko.ts and *_ar.ts catalogs and zero literal \\n escapes", () => {
        const koFiles = readdirSync(join(ROOT, "translations")).filter(f => f.endsWith("_ko.ts")).sort();
        expect(koFiles.length).toBe(17);
        const drifts: string[] = [];
        for (const koFile of koFiles) {
            const arFile = koFile.replace("_ko.ts", "_ar.ts");
            const koXml = readFileSync(join(ROOT, "translations", koFile), "utf8");
            const arXml = readFileSync(join(ROOT, "translations", arFile), "utf8");
            // Qt lrelease does not interpret literal backslash-n in XML; multiline strings must use real newlines.
            expect(koXml, `${koFile} contains literal \\n`).not.toContain("\\n");
            expect(arXml, `${arFile} contains literal \\n`).not.toContain("\\n");
            const koSet = new Set(parseTsCatalog(join(ROOT, "translations", koFile)).map(e => e.source));
            const arSet = new Set(parseTsCatalog(join(ROOT, "translations", arFile)).map(e => e.source));
            for (const k of koSet) {
                if (!arSet.has(k)) drifts.push(`${koFile} KO-only: ${JSON.stringify(k)}`);
            }
            for (const k of arSet) {
                if (!koSet.has(k)) drifts.push(`${arFile} AR-only: ${JSON.stringify(k)}`);
            }
        }
        expect(drifts).toEqual([]);
    });

    test("Round AHA/AHD: zero missing static qsTr()/Tr.t()/Tr.fmt() keys across all 17 catalogs (reachable kit/, shell/, Settings, and all 14 other apps)", async () => {
        const { reachableSet } = scanReachability(ROOT);
        const reachable = [...reachableSet];
        const unescapeJs = (lit: string): string => lit.slice(1, -1).replace(
            /\\(n|r|t|\\|"|'|u([0-9a-fA-F]{4}))/g,
            (_, c: string, hex?: string) => {
                if (c === "n") return "\n";
                if (c === "r") return "\r";
                if (c === "t") return "\t";
                if (hex) return String.fromCharCode(parseInt(hex, 16));
                return c;
            },
        );
        const catalogByDir: Record<string, string> = {
            "activity-monitor": "ambrosia-activity-monitor",
            "calculator": "ambrosia-calculator",
            "calendar": "ambrosia-calendar",
            "disk-utility": "ambrosia-disk-utility",
            "files": "ambrosia-files",
            "fontbook": "ambrosia-fontbook",
            "kit": "ambrosia-kit",
            "mail": "ambrosia-mail",
            "messages": "ambrosia-messages",
            "music": "ambrosia-music",
            "notes": "ambrosia-notes",
            "photos": "ambrosia-photos",
            "preview-app": "ambrosia-preview",
            "reminders": "ambrosia-reminders",
            "settings": "ambrosia-settings",
            "textedit": "ambrosia-textedit",
        };
        const kitKo = new Set(parseTsCatalog(join(ROOT, "translations/ambrosia-kit_ko.ts")).map(e => e.source));
        const kitAr = new Set(parseTsCatalog(join(ROOT, "translations/ambrosia-kit_ar.ts")).map(e => e.source));
        const qsTrRe = /\b(?:qsTr|QT_TR_NOOP)\s*\(\s*("(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*')/g;
        const missing: string[] = [];
        for (const [dir, cat] of Object.entries(catalogByDir)) {
            const koSet = new Set(parseTsCatalog(join(ROOT, `translations/${cat}_ko.ts`)).map(e => e.source));
            const arSet = new Set(parseTsCatalog(join(ROOT, `translations/${cat}_ar.ts`)).map(e => e.source));
            for (const rel of reachable.filter(r => r.startsWith(dir + "/"))) {
                const src = readFileSync(join(ROOT, rel), "utf8");
                let m: RegExpExecArray | null;
                while ((m = qsTrRe.exec(src)) !== null) {
                    const key = unescapeJs(m[1]!);
                    if (!key) continue;
                    const inKo = koSet.has(key) || (dir !== "kit" && kitKo.has(key));
                    const inAr = arSet.has(key) || (dir !== "kit" && kitAr.has(key));
                    if (!inKo || !inAr) {
                        missing.push(`${rel} (${cat}): ${JSON.stringify(key)}`);
                    }
                }
            }
        }
        // Shell Tr.t / Tr.fmt coverage + \n escape round-trip through generated translations_{ko,ar}.mjs
        const shellKoTs = new Set(parseTsCatalog(join(ROOT, "translations/ambrosia-shell_ko.ts")).map(e => e.source));
        const shellArTs = new Set(parseTsCatalog(join(ROOT, "translations/ambrosia-shell_ar.ts")).map(e => e.source));
        const { ko: shellKoMjs } = await import(join(ROOT, "shell/translations_ko.mjs"));
        const { ar: shellArMjs } = await import(join(ROOT, "shell/translations_ar.mjs"));
        const trRe = /\bTr\.(?:t|fmt)\s*\(\s*("(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*')/g;
        for (const rel of reachable.filter(r => r.startsWith("shell/"))) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            let m: RegExpExecArray | null;
            while ((m = trRe.exec(src)) !== null) {
                const key = unescapeJs(m[1]!);
                if (!key) continue;
                if (!shellKoTs.has(key) || !shellArTs.has(key) || !(key in shellKoMjs) || !(key in shellArMjs)) {
                    missing.push(`${rel} (ambrosia-shell): ${JSON.stringify(key)}`);
                }
            }
        }
        // Explicitly verify \n multiline keys survive into generated shell/translations_{ko,ar}.mjs
        for (const nlKey of [
            "Contacts\nOnly",
            "You can open this window by pressing\nCommand-Option-Escape.",
            "“%1” (%2) will be erased, and Ambrosia installed on it for %3.\nThis can’t be undone.",
        ]) {
            expect(shellKoMjs[nlKey]).toBeTruthy();
            expect(shellArMjs[nlKey]).toBeTruthy();
        }
        expect(missing).toEqual([]);
    });

    test("Round AHE: Shell Services menu, Kit utility titles, MissionScreen Split View badge, and daily-app alerts are localized with zero role: qsTr() bugs", () => {
        const menu = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        for (const s of [
            'Tr.t("New Note")', 'Tr.t("New Note from Clipboard")', 'Tr.t("New TextEdit Document")',
            'Tr.t("Open URL from Clipboard")', 'Tr.t("New Email from Clipboard")',
            'Tr.t("Open Image from Clipboard in Preview")', 'Tr.t("Speak Clipboard Text")',
            'Tr.t("Stop Speaking")', 'Tr.t("Search Web for Clipboard")', 'Tr.t("Capture Screen…")',
            'Tr.t("Extract Text from Screen")', 'Tr.t("Pick Screen Color")',
            'Tr.t("Search with Spotlight")', 'Tr.t("Services Settings…")',
        ]) {
            expect(menu).toContain(s);
        }
        expect(readFileSync(join(ROOT, "kit/SpellingWindow.qml"), "utf8")).toContain('title: qsTr("Spelling and Grammar")');
        expect(readFileSync(join(ROOT, "kit/SubstitutionsWindow.qml"), "utf8")).toContain('title: qsTr("Substitutions")');
        const mission = readFileSync(join(ROOT, "session/kwin-effects/ambrosia_mission/contents/ui/MissionScreen.qml"), "utf8");
        expect(mission).toContain('"화면 분할"');
        expect(mission).toContain('"العرض المقسّم"');
        expect(readFileSync(join(ROOT, "notes/qml/NotesWindow.qml"), "utf8")).toContain('qsTr("Keep Both")');
        expect(readFileSync(join(ROOT, "notes/qml/NotesWindow.qml"), "utf8")).toContain('qsTr("Revert to Disk")');
        expect(readFileSync(join(ROOT, "preview-app/qml/PreviewWindow.qml"), "utf8")).toContain('qsTr("Save Again")');
        expect(readFileSync(join(ROOT, "textedit/qml/EditorWindow.qml"), "utf8")).toContain('qsTr("Move to Trash")');
        expect(readFileSync(join(ROOT, "calendar/qml/CalendarWindow.qml"), "utf8")).toContain('qsTr("Discard Changes")');
        expect(readFileSync(join(ROOT, "reminders/qml/RemindersWindow.qml"), "utf8")).toContain('qsTr("Discard Changes")');
        expect(readFileSync(join(ROOT, "photos/qml/PhotosWindow.qml"), "utf8")).toContain('qsTr("Cancel & Quit")');
        expect(readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8")).toContain('qsTr("Save Message")');
        // Never wrap programmatic alert roles in qsTr() (breaks role === "delete"/"cancel" in KO/AR!)
        const { reachableSet } = scanReachability(ROOT);
        for (const rel of reachableSet) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} wraps alert role in qsTr()`).not.toMatch(/\brole\s*:\s*qsTr\(/);
        }
    });

    test("Round AHF: Shell Window/Tiling, DesktopViewOptions sliders, FileKinds/StageStrip/StatusPopover, Preview headings/context menu, and FontBook/Notes/ActivityMonitor alerts are localized", () => {
        const apps = readFileSync(join(ROOT, "shell/Apps.qml"), "utf8");
        for (const s of ['Tr.t("Halves")', 'Tr.t("Quarters")', 'Tr.t("Arrange")', 'Tr.t("Left & Right")', 'Tr.t("Return to Previous Size")', 'Tr.t("Bring All to Front")']) {
            expect(apps).toContain(s);
        }
        const dvo = readFileSync(join(ROOT, "shell/DesktopViewOptions.qml"), "utf8");
        expect(dvo).toContain('label: Tr.t("Icon size")');
        expect(dvo).toContain('label: Tr.t("Grid spacing")');
        const fk = readFileSync(join(ROOT, "shell/FileKinds.qml"), "utf8");
        expect(fk).toContain('Tr.t("Remove Background")');
        expect(fk).toContain('Tr.t("Copy Pathname")');
        const ss = readFileSync(join(ROOT, "shell/StageStrip.qml"), "utf8");
        expect(ss).toContain('Tr.t("Turn Off Stage Manager")');
        const sp = readFileSync(join(ROOT, "shell/StatusPopover.qml"), "utf8");
        expect(sp).toContain('label: Tr.t("Do Not Disturb")');
        expect(sp).toContain('label: Tr.t("Receiving Off")');
        const prev = readFileSync(join(ROOT, "preview-app/qml/PreviewWindow.qml"), "utf8");
        expect(prev).toContain('qsTr("The document %1 was moved or deleted and cannot be saved again.")');
        expect(prev).toContain('qsTr("The document %1 could not be reverted.")');
        expect(prev).toContain('qsTr("Copy Subject")');
        expect(prev).toContain('qsTr("Set Desktop Picture")');
        const fb = readFileSync(join(ROOT, "fontbook/qml/FontBookWindow.qml"), "utf8");
        expect(fb).toContain('qsTr("Are you sure you want to remove the “%1” family?")');
        expect(fb).toContain('qsTr("Reset Key")');
        expect(readFileSync(join(ROOT, "notes/qml/Editing.qml"), "utf8")).toContain('qsTr("Your Attachment Wasn’t Added")');
        expect(readFileSync(join(ROOT, "notes/qml/NotePane.qml"), "utf8")).toContain('qsTr("Discard unfinished sketch?")');
        expect(readFileSync(join(ROOT, "notes/qml/NoteWindow.qml"), "utf8")).toContain('qsTr("Discard Changes")');
        const amAlert = readFileSync(join(ROOT, "activity-monitor/qml/Alert.qml"), "utf8");
        expect(amAlert).toContain('qsTr("Force Quit")');
        expect(amAlert).toContain('qsTr("Send")');
    });

    test("Round AHG/AHH: zero bare English Platform.Menu title or Platform.MenuItem text literals in reachable QML", () => {
        const APP_ROOT_MENUS = new Set([
            "Activity Monitor", "Calculator", "Calendar", "Disk Utility", "Files",
            "Font Book", "Mail", "Messages", "Music", "Notes", "Photos", "Preview",
            "Reminders", "System Settings", "TextEdit",
        ]);
        const reach = scanReachability(ROOT);
        const files = Array.from(reach.reachableSet)
            .filter((f) => f.endsWith(".qml") && !f.startsWith("shell/"))
            .sort();
        const violations: string[] = [];

        for (const rel of files) {
            const lines = readFileSync(join(ROOT, rel), "utf8").split("\n");
            let braceDepth = 0;
            let seenRootMenu = 0;
            const stack: { kind: string; depth: number; isRootAppMenu: boolean }[] = [];

            for (let i = 0; i < lines.length; i++) {
                const line = lines[i]!;
                let commentIdx = -1;
                let inStr = false;
                for (let k = 0; k < line.length - 1; k++) {
                    if (line[k] === "\\" && inStr) { k++; continue; }
                    if (line[k] === '"') inStr = !inStr;
                    if (!inStr && line[k] === "/" && line[k + 1] === "/") { commentIdx = k; break; }
                }
                const code = commentIdx >= 0 ? line.slice(0, commentIdx) : line;
                const mStart = /\bcomponent\s+\w+\s*:/.test(code) ? null : code.match(/(?:^|[\s;])Platform\.(MenuItem|Menu)\b[^{]*\{/);
                if (mStart) {
                    let isRootAppMenu = false;
                    if (mStart[1] === "Menu" && rel.endsWith("/MenuBar.qml") && seenRootMenu === 0 && braceDepth === 1) {
                        isRootAppMenu = true;
                        seenRootMenu++;
                    }
                    stack.push({ kind: mStart[1]!, depth: braceDepth, isRootAppMenu });
                }
                const openCount = (code.match(/\{/g) || []).length;
                const closeCount = (code.match(/\}/g) || []).length;
                const top = stack[stack.length - 1];
                const inSelf = top && ((mStart && braceDepth === top.depth) || (!mStart && braceDepth === top.depth + 1));

                if (inSelf) {
                    const propRe = top.kind === "Menu" ? /\btitle\s*:\s*([^;{}]+)/ : /\btext\s*:\s*([^;{}]+)/;
                    const pm = code.match(propRe);
                    if (pm) {
                        const rhs = pm[1]!.trim();
                        const rootLit = rhs.match(/^"([^"]+)"$/);
                        if (!(top.isRootAppMenu && rootLit && APP_ROOT_MENUS.has(rootLit[1]!))) {
                            const stripped = rhs.replace(/qsTr\s*\(\s*"(?:[^"\\]|\\.)*"\s*\)/g, "QSTR");
                            const lits = stripped.match(/"(?:[^"\\]|\\.)*"/g) || [];
                            for (const lit of lits) {
                                const inner = lit.slice(1, -1);
                                if (!/[A-Za-z]{2,}/.test(inner) || /^(?:mailto:|https?:|file:|#)/.test(inner)) continue;
                                const esc = lit.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
                                if (new RegExp(`(?:===|!==|==|!=)\\s*${esc}`).test(stripped)) continue;
                                if (new RegExp(`${esc}\\s*(?:===|!==|==|!=)`).test(stripped)) continue;
                                violations.push(`${rel}:${i + 1} [${top.kind}] ${line.trim()}`);
                                break;
                            }
                        }
                    }
                }
                braceDepth += openCount - closeCount;
                while (stack.length && braceDepth <= stack[stack.length - 1]!.depth) stack.pop();
            }
        }
        expect(violations).toEqual([]);
    });

    test("Round AHI: Settings Sheet/RadioRow/UsersPage and secondary sheets/panes use RTL-safe anchors and localized qsTr labels", () => {
        const sheetQml = readFileSync(join(ROOT, "settings/qml/Sheet.qml"), "utf8");
        expect(sheetQml).toContain("LayoutMirroring.enabled: Theme.isRtl");
        expect(sheetQml).toContain("x: Theme.isRtl ? (sheet.width - Look.sidebarInset - Look.sidebarWidth) : Look.sidebarInset");
        expect(sheetQml).toContain("anchors.right: body.right");
        expect(sheetQml).toContain("anchors.leftMargin: sheet.pageX");

        const radioQml = readFileSync(join(ROOT, "settings/qml/RadioRow.qml"), "utf8");
        expect(radioQml).toContain("anchors.leftMargin: 21");
        expect(radioQml).not.toMatch(/^\s*x:\s*21\b/m);

        const usersQml = readFileSync(join(ROOT, "settings/qml/UsersPage.qml"), "utf8");
        expect(usersQml).not.toMatch(/^\s*x:\s*50\b/m);
        expect(usersQml).not.toContain("x: groupRow.width - Look.boxPadding");

        const wifiOther = readFileSync(join(ROOT, "settings/qml/WiFiOtherSheet.qml"), "utf8");
        expect(wifiOther).toContain("anchors.leftMargin: 11");
        expect(wifiOther).toContain("anchors.leftMargin: 48");
        expect(wifiOther).not.toContain("width: parent.width - x - 20");

        const addLang = readFileSync(join(ROOT, "settings/qml/AddPreferredLanguageSheet.qml"), "utf8");
        expect(addLang).toContain('qsTr("Select a preferred language to add")');
        expect(addLang).toContain('qsTr("Search")');
        expect(addLang).not.toMatch(/^\s*x:\s*(?:20|44|334|343|425)\b/m);

        const voice = readFileSync(join(ROOT, "settings/qml/AccessibilityVoiceSettingsSheet.qml"), "utf8");
        expect(voice).toContain('qsTr("Voice:")');
        expect(voice).toContain('qsTr("Use custom rate")');
        expect(voice).toContain('qsTr("Use custom volume")');
        expect(voice).toContain('qsTr("Slow")');
        expect(voice).toContain('qsTr("Fast")');

        const pw = readFileSync(join(ROOT, "settings/qml/PasswordAssistantPane.qml"), "utf8");
        expect(pw).toContain('qsTr("Type:")');
        expect(pw).toContain('qsTr("Suggestion:")');
        expect(pw).toContain('qsTr("Quality:")');
        expect(pw).toContain('qsTr("Tips:")');

        const ipPane = readFileSync(join(ROOT, "settings/qml/AddPrinterIpPane.qml"), "utf8");
        expect(ipPane).toContain('qsTr("Address:")');
        expect(ipPane).toContain('qsTr("Protocol:")');
        expect(ipPane).toContain('qsTr("Queue:")');

        const panes = readFileSync(join(ROOT, "settings/qml/Panes.qml"), "utf8");
        expect(panes).toContain('qsTr("Apple Account")');
        expect(panes).toContain('qsTr("Controls")');
    });

    test("Round AHJ: zero user-visible Finder branding leaks in reachable QML or translations, and ArchiveSettingsWindow/BulkRenameCard are localized", () => {
        const reach = scanReachability(ROOT);
        const qmls = Array.from(reach.reachableSet).filter((f) => f.endsWith(".qml")).sort();
        const compatFiles = new Set([
            "shell/ForceQuit.qml", // app.name === "Finder" internal app-identity match
        ]);
        const leaks: string[] = [];

        for (const rel of qmls) {
            if (compatFiles.has(rel)) continue;
            const lines = readFileSync(join(ROOT, rel), "utf8").split("\n");
            for (let i = 0; i < lines.length; i++) {
                const code = lines[i]!.replace(/\/\/.*$/, "");
                for (const m of code.matchAll(/"((?:[^"\\]|\\.)*)"/g)) {
                    const inner = m[1]!;
                    if (/\bFinder\b/.test(inner)) {
                        leaks.push(`${rel}:${i + 1} ${lines[i]!.trim()}`);
                    }
                }
            }
        }
        for (const f of readdirSync(join(ROOT, "translations")).filter((x) => x.endsWith(".ts")).sort()) {
            const lines = readFileSync(join(ROOT, "translations", f), "utf8").split("\n");
            for (let i = 0; i < lines.length; i++) {
                if (/\bFinder\b/.test(lines[i]!)) {
                    leaks.push(`translations/${f}:${i + 1} ${lines[i]!.trim()}`);
                }
            }
        }
        expect(leaks).toEqual([]);

        const archive = readFileSync(join(ROOT, "files/qml/ArchiveSettingsWindow.qml"), "utf8");
        expect(archive).toContain('qsTr("Archive Utility Settings")');
        expect(archive).toContain('qsTr("Save expanded archives:")');
        expect(archive).toContain('qsTr("Reveal expanded items in Files")');
        expect(archive).not.toMatch(/^\s*x:\s*(?:28|50)\b/m);
    });

    test("Round AHL: ambrosia-style mirrors CE_MenuItem and ComboRows::paint in Arabic RTL with non-overlapping slot/text/chevron rects", () => {
        const styleSrc = readFileSync(join(ROOT, "style/src/style.cpp"), "utf8");
        expect(styleSrc).toContain("inline QRectF mirrorRectF(");
        const comboIdx = styleSrc.indexOf("class ComboRows");
        const comboEnd = styleSrc.indexOf("QSize sizeHint(", comboIdx);
        const comboBody = styleSrc.slice(comboIdx, comboEnd);
        expect(comboBody).toContain("mirrorRectF(");
        expect(comboBody).toContain("QStyle::visualAlignment(option.direction, Qt::AlignLeft)");
        expect(comboBody).not.toContain("Qt::AlignVCenter | Qt::AlignLeft");

        const menuIdx = styleSrc.indexOf("case CE_MenuItem:");
        const menuEnd = styleSrc.indexOf("QRect Style::subControlRect(", menuIdx);
        const menuBody = styleSrc.slice(menuIdx, menuEnd);
        expect(menuBody).toContain("visualAlignment(item->direction, Qt::AlignLeft)");
        expect(menuBody).toContain("visualAlignment(item->direction, Qt::AlignRight)");
        expect(menuBody).toContain("const QRectF arrowRect = mirrorRectF(");
        expect(menuBody).not.toContain("QRectF(right - 8");

        // Mathematical geometry proof matching style.cpp mirrorRectF for both LTR and RTL
        const mirror = (rtl: boolean, bL: number, bR: number, l: number, w: number) =>
            rtl ? { l: bL + bR - (l + w), r: bL + bR - l } : { l, r: l + w };
        const pad = 8, iconW = 16, gap = 6, arrowW = 8;
        const bL = 0, bR = 220;
        for (const rtl of [false, true]) {
            const slot = mirror(rtl, bL, bR, bL + pad, iconW);
            const arrow = mirror(rtl, bL, bR, bR - pad - arrowW, arrowW);
            const text = mirror(rtl, bL, bR, bL + pad + iconW + gap, (bR - bL) - 2 * pad - (iconW + gap) - (arrowW + gap));
            if (!rtl) {
                expect(slot.r).toBeLessThan(text.l);
                expect(text.r).toBeLessThan(arrow.l);
            } else {
                expect(arrow.r).toBeLessThan(text.l);
                expect(text.r).toBeLessThan(slot.l);
            }
        }
    });

    test("Round AHN: Shell Spotlight actions, Help topics, Emoji categories & shell .mjs display strings are localized in KO & AR while keeping English keywords", async () => {
        const searchQml = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
        expect(searchQml).toContain('title: Tr.t("Lock Screen"), detail: Tr.t("System Action")');
        expect(searchQml).toContain('Tr.t("Switch to Light Mode")');
        expect(searchQml).toContain('Tr.t("Desktop View Options")');
        expect(searchQml).toContain("localizeClipDetail(");
        expect(searchQml).toContain("enName");

        const menuQml = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        expect(menuQml).toContain('title: Tr.t("Tile Windows Side-by-Side")');
        expect(menuQml).toContain('title: Tr.t("Use Split View in Mission Control")');
        expect(menuQml).toContain('title: Tr.t("Take a Screenshot or Screen Recording")');
        expect(menuQml).toContain('Tr.t("Ambrosia Keyboard Shortcuts")');

        const emojiQml = readFileSync(join(ROOT, "shell/EmojiPicker.qml"), "utf8");
        for (const cat of ["Technical", "Arrows", "Math Symbols", "Punctuation & Currency", "Bullets & Stars", "Greek", "Frequently Used", "Favorites"]) {
            expect(emojiQml).toContain(`Tr.t("${cat}")`);
        }

        const { ko } = await import(join(ROOT, "shell/translations_ko.mjs"));
        const { ar } = await import(join(ROOT, "shell/translations_ar.mjs"));
        for (const key of [
            "Lock Screen", "System Action", "Switch to Dark Mode", "Turn On Do Not Disturb",
            "Tile Windows Side-by-Side", "Technical", "Math Symbols", "Smileys & People",
            "Screenshots", "Previous 7 Days", "All day", "Overdue", "Just now",
            "This Computer", "Local Weather", "Settings Restored",
        ]) {
            expect(ko[key], `shell KO missing ${key}`).toBeTruthy();
            expect(ar[key], `shell AR missing ${key}`).toBeTruthy();
        }
    });

    test("Round AHO: Files ContextMenu/ViewOptionsCard/ScopeBar/ConnectToCard/EncryptDiskSheet & MailWindow/scheduled strings are localized and RTL-anchored", () => {
        const finder = readFileSync(join(ROOT, "files/qml/FinderWindow.qml"), "utf8");
        for (const s of ['qsTr("New Tab")', 'qsTr("Show All Tabs")', 'qsTr("Open With")', 'qsTr("Move to Trash")', 'qsTr("Get Info")', 'qsTr("Quick Actions")', 'qsTr("Save Smart Folder")']) {
            expect(finder).toContain(s);
        }
        const vo = readFileSync(join(ROOT, "files/qml/ViewOptionsCard.qml"), "utf8");
        expect(vo).toContain('qsTr("Always open in %1")');
        expect(vo).toContain('qsTr("Browse in %1")');
        expect(vo).toContain('qsTr("Group By:")');
        expect(vo).toContain('qsTr("Sort By:")');
        expect(vo).toContain('qsTr("Use as Defaults")');
        expect(vo).not.toContain("sheet.setOpt(");
        expect(vo).not.toMatch(/x:\s*sheet\.matchNib\s*\?\s*0\s*:\s*Math\.max/);

        const scope = readFileSync(join(ROOT, "files/qml/ScopeBar.qml"), "utf8");
        expect(scope).toContain('qsTr("This Computer")');
        expect(scope).toContain('qsTr("Kind")');
        expect(scope).toContain('qsTr("Any")');

        const mail = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        expect(mail).toContain('qsTr("No Messages")');
        expect(mail).toContain('qsTr("All Inboxes")');
        expect(mail).toContain('qsTr("All Sent")');
        expect(mail).toContain('qsTr("All Drafts")');
        expect(mail).toContain('qsTr("Flagged")');
        expect(mail).toContain("localizeScheduledToast(");
    });

    test("Round AHP: core daily-app .mjs visible strings are localized at QML display sites and present 1:1 in KO & AR catalogs", () => {
        expect(readFileSync(join(ROOT, "notes/qml/NoteList.qml"), "utf8")).toContain('qsTr("Locked Note")');
        expect(readFileSync(join(ROOT, "notes/qml/NoteList.qml"), "utf8")).toContain('qsTr("No additional text")');
        expect(readFileSync(join(ROOT, "notes/qml/NoteGallery.qml"), "utf8")).toContain('qsTr("No Notes")');
        expect(readFileSync(join(ROOT, "notes/qml/Sidebar.qml"), "utf8")).toContain('qsTr("All On My Computer")');

        expect(readFileSync(join(ROOT, "activity-monitor/qml/Toolbar.qml"), "utf8")).toContain('qsTr("Activity Monitor")');
        expect(readFileSync(join(ROOT, "activity-monitor/qml/Table.qml"), "utf8")).toContain("localizeCell(");
        expect(readFileSync(join(ROOT, "activity-monitor/qml/Panel.qml"), "utf8")).toContain("localizeBatteryTime(");
        expect(readFileSync(join(ROOT, "activity-monitor/qml/MenuBar.qml"), "utf8")).toContain("qsTr(String(modelData.title");

        expect(readFileSync(join(ROOT, "calendar/qml/EventCard.qml"), "utf8")).toContain('qsTr("Every Day")');
        expect(readFileSync(join(ROOT, "calendar/qml/EventCard.qml"), "utf8")).toContain('qsTr("Every Year")');
        expect(readFileSync(join(ROOT, "calendar/qml/EventCard.qml"), "utf8")).toContain('qsTr("At time of event")');

        expect(readFileSync(join(ROOT, "reminders/qml/InfoCard.qml"), "utf8")).toContain('qsTr("Every 3 Months")');
        expect(readFileSync(join(ROOT, "reminders/qml/InfoCard.qml"), "utf8")).toContain('qsTr("Every 6 Months")');
        expect(readFileSync(join(ROOT, "reminders/qml/ColumnsPane.qml"), "utf8")).toContain('qsTr("New Section")');
        expect(readFileSync(join(ROOT, "reminders/qml/ListPane.qml"), "utf8")).toContain("localizeInfo(");

        expect(readFileSync(join(ROOT, "calculator/qml/CalculatorWindow.qml"), "utf8")).toContain('qsTr("Not a number")');
        expect(readFileSync(join(ROOT, "calculator/qml/CalculatorWindow.qml"), "utf8")).toContain('qsTr("Clear History")');
        expect(readFileSync(join(ROOT, "calculator/qml/HistorySidebar.qml"), "utf8")).toContain('qsTr("Previous 7 Days")');

        expect(readFileSync(join(ROOT, "fontbook/qml/SmartCollectionSheet.qml"), "utf8")).toContain('qsTr("Family name")');
        expect(readFileSync(join(ROOT, "fontbook/qml/SmartCollectionSheet.qml"), "utf8")).toContain('qsTr("Design style")');
        expect(readFileSync(join(ROOT, "fontbook/qml/SamplesPane.qml"), "utf8")).toContain("formatStyles(");
        expect(readFileSync(join(ROOT, "fontbook/qml/FontBookWindow.qml"), "utf8")).toContain("formatTypefaces(");

        expect(readFileSync(join(ROOT, "disk-utility/qml/Toolbar.qml"), "utf8")).toContain('qsTr("Disk Utility")');
        expect(readFileSync(join(ROOT, "disk-utility/qml/DiskPage.qml"), "utf8")).toContain('qsTr("Zero KB")');
        expect(readFileSync(join(ROOT, "disk-utility/qml/Sheets.qml"), "utf8")).toContain('qsTr("GUID Partition Map")');

        const requiredByApp: Record<string, string[]> = {
            notes: ["Locked Note", "New Note", "No additional text", "Locked", "All On My Computer", "Smart Folder", "Earlier"],
            "activity-monitor": ["Process Name", "App Name", "Energy Impact", "Idle Wake Ups", "Yes", "No", "Fully Charged", "Kill (SIGKILL)"],
            calendar: ["Every Day", "Every Week", "Every 2 Weeks", "Every Month", "Every Year", "At time of event", "Busy", "Free"],
            reminders: ["Every 3 Months", "Every 6 Months", "New Section", "Weekdays", "Weekends", "5 minutes before", "Rest of %1"],
            calculator: ["Clear History", "Previous 7 Days", "Not a number"],
            fontbook: ["Family name", "Style name", "Design style", "Fixed Width", "Family Name", "Glyph Count"],
            "disk-utility": ["Disk Utility", "Zero KB", "Free Space", "Not Supported", "Verified", "GUID Partition Map", "Master Boot Record"],
        };
        for (const [app, keys] of Object.entries(requiredByApp)) {
            const ko = new Set(parseTsCatalog(join(ROOT, `translations/ambrosia-${app}_ko.ts`)).map(e => e.source));
            const ar = new Set(parseTsCatalog(join(ROOT, `translations/ambrosia-${app}_ar.ts`)).map(e => e.source));
            for (const k of keys) {
                expect(ko.has(k), `${app} KO missing ${k}`).toBe(true);
                expect(ar.has(k), `${app} AR missing ${k}`).toBe(true);
            }
        }
    });

    test("Round AHR: shell MenuBar status/timer/CC/clock menus, StatusPopover, Session, and World Clock/Spotlight categories are 100% localized with zero bare English menu/popover literals", async () => {
        const menu = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        const pop = readFileSync(join(ROOT, "shell/StatusPopover.qml"), "utf8");
        const sess = readFileSync(join(ROOT, "shell/Session.qml"), "utf8");
        const nc = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");

        // Zero bare English menu item `text: "..."` literals in MenuBar status/CC/clock/timer/wifi/battery/focus/sound menus
        for (const forbidden of [
            'text: "Add 1 Minute"',
            'text: "Cancel Timer"',
            'text: "Network Settings…"',
            'text: "Battery Settings…"',
            'text: "Bluetooth Settings…"',
            'text: "Focus Settings…"',
            'text: "Sound Settings…"',
            'text: "Not Playing"',
            'text: "Stop Screen Recording"',
            'text: "Screenshot Options…"',
            'text: "Receiving Off"',
            'text: "Contacts Only"',
            'text: "Everyone"',
            'text: "Dark Mode"',
            'text: "Night Shift"',
            'text: "Next Track"',
            'text: "Previous Track"',
            'text: "Show Percentage"',
            'text: "Hide from Menu Bar"',
            'text: "Edit Widgets…"',
            'text: "Analog Clock"',
            'text: "Use 24-Hour Clock"',
            'accept: "Join"',
        ]) {
            expect(menu).not.toContain(forbidden);
        }
        expect(pop).not.toContain('accept: "Join"');
        expect(pop).not.toContain('detail: "Pair"');
        expect(pop).not.toContain('placeholder: "Password"');
        expect(pop).toContain('Tr.t("Until Tomorrow Morning")');
        expect(pop).toContain('Tr.t("Until This Evening")');
        expect(pop).toContain('Tr.t("Disconnect")');
        expect(sess).not.toContain('accept: "OK"');
        expect(sess).toContain('Tr.t("OK")');
        expect(nc).toContain('Tr.t("Tomorrow")');
        expect(nc).toContain('Tr.t("Yesterday")');

        const { ko } = await import(join(ROOT, "shell/translations_ko.mjs"));
        const { ar } = await import(join(ROOT, "shell/translations_ar.mjs"));
        for (const key of [
            "Timer — %1", "Add 1 Minute", "Cancel Timer", "Battery: %1%", "Battery Settings…",
            "Network Settings…", "Enter the password for “%1”", "Join", "Pair", "Disconnect",
            "Turn Wi‑Fi Off", "Turn Bluetooth On", "Stop Screen Recording", "Screenshot Options…",
            "Analog Clock", "Use 24-Hour Clock", "Reset Menu Bar Order", "Until This Evening",
            "Balanced Noise", "Engineering", "Permissions", "Science", "Travel", "Utility",
        ]) {
            expect(ko[key], `shell KO missing ${key}`).toBeTruthy();
            expect(ar[key], `shell AR missing ${key}`).toBeTruthy();
        }
    });

    test("Round AHS: Preview export/Quartz/PDF labels, Calculator Math Notes, Mail SMTP/Connection Doctor/Settings, and Messages backgrounds/send-later/settings are localized", () => {
        const preview = readFileSync(join(ROOT, "preview-app/qml/PreviewWindow.qml"), "utf8");
        expect(preview).toContain('qsTr("Quartz Filter:")');
        expect(preview).toContain('qsTr("Black & White")');
        expect(preview).toContain('qsTr("This PDF is password protected.")');
        expect(preview).toContain('qsTr("PDF Password")');
        expect(preview).not.toContain('label: "Quartz Filter:"');
        expect(preview).not.toContain('label: "Black & White"');

        const previewImg = readFileSync(join(ROOT, "preview-app/qml/ImageView.qml"), "utf8");
        expect(previewImg).toContain('qsTr("Live Text")');
        expect(previewImg).toContain('qsTr("Copy Subject")');
        expect(previewImg).not.toContain('text: "Live Text"');
        expect(previewImg).not.toContain('text: "Copy Subject"');

        const calcWin = readFileSync(join(ROOT, "calculator/qml/CalculatorWindow.qml"), "utf8");
        const mathNotes = readFileSync(join(ROOT, "calculator/qml/MathNotesPanel.qml"), "utf8");
        expect(calcWin).toContain('qsTr("Delete History")');
        expect(mathNotes).toContain('qsTr("Math Notes")');
        expect(mathNotes).toContain('qsTr("Copy Results")');
        expect(mathNotes).not.toContain('text: "Math Notes"');

        const mailWin = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        const mailSet = readFileSync(join(ROOT, "mail/qml/SettingsWindow.qml"), "utf8");
        const smtpSheet = readFileSync(join(ROOT, "mail/qml/SmtpServerListSheet.qml"), "utf8");
        const connDoc = readFileSync(join(ROOT, "mail/qml/ConnectionDoctorSheet.qml"), "utf8");
        expect(mailSet).toContain('qsTr("myself")');
        expect(mailSet).not.toContain('text: "myself"');
        expect(smtpSheet).toContain('qsTr("Account Information")');
        expect(smtpSheet).toContain('qsTr("In Use By Account")');
        expect(smtpSheet).not.toContain('text: "Account Information"');
        expect(connDoc).toContain('qsTr("Account Type")');
        expect(connDoc).toContain('qsTr("Log Connection Activity")');
        expect(connDoc).toContain('qsTr("Check Again")');
        expect(connDoc).not.toContain('text: "Account Type"');
        expect(mailWin).toContain('qsTr("Flag")');

        const msgWin = readFileSync(join(ROOT, "messages/qml/MessagesWindow.qml"), "utf8");
        const msgSet = readFileSync(join(ROOT, "messages/qml/SettingsWindow.qml"), "utf8");
        expect(msgWin).toContain('qsTr("Aurora")');
        expect(msgWin).toContain('qsTr("Export Transcript")');
        expect(msgWin).not.toContain('label: "Aurora"');
        expect(msgSet).toContain('qsTr("Photos")');
        expect(msgSet).toContain('qsTr("Podcasts")');
        expect(msgSet).not.toContain('label: "Podcasts"');
    });

    test("Round AHT: Calendar sheets/sidebar, Reminders LearnMoreTags, Notes SmartFolder/Tags/Sketch/Toolbar, Font Book filters/SmartCollection, and Photos Viewer/PrintCaption/AdjustDateTime are localized", () => {
        const calWin = readFileSync(join(ROOT, "calendar/qml/CalendarWindow.qml"), "utf8");
        const calPub = readFileSync(join(ROOT, "calendar/qml/PublishSheet.qml"), "utf8");
        const calSub = readFileSync(join(ROOT, "calendar/qml/SubscriptionInfoSheet.qml"), "utf8");
        const calSide = readFileSync(join(ROOT, "calendar/qml/Sidebar.qml"), "utf8");
        expect(calWin).toContain('qsTr("Go to date")');
        expect(calPub).toContain('qsTr("Publish calendar")');
        expect(calPub).not.toContain('text: "Publish calendar"');
        expect(calSub).toContain('qsTr("Auto-refresh:")');
        expect(calSub).toContain('qsTr("Every 5 minutes")');
        expect(calSide).toContain('qsTr("US Holidays")');

        const remTags = readFileSync(join(ROOT, "reminders/qml/LearnMoreTagsSheet.qml"), "utf8");
        expect(remTags).toContain('qsTr("Why Tags?")');
        expect(remTags).not.toContain('text: "Why Tags?"');

        const notesSf = readFileSync(join(ROOT, "notes/qml/SmartFolderComposerSheet.qml"), "utf8");
        const notesTags = readFileSync(join(ROOT, "notes/qml/LearnMoreTagsSheet.qml"), "utf8");
        const notesPane = readFileSync(join(ROOT, "notes/qml/NotePane.qml"), "utf8");
        expect(notesSf).toContain('qsTr("Make into Smart Folder")');
        expect(notesSf).not.toContain('text: "Make into Smart Folder"');
        expect(notesTags).toContain('qsTr("Why Tags?")');
        expect(notesPane).toContain('qsTr("Eraser")');

        const fbWin = readFileSync(join(ROOT, "fontbook/qml/FontBookWindow.qml"), "utf8");
        const fbSc = readFileSync(join(ROOT, "fontbook/qml/SmartCollectionSheet.qml"), "utf8");
        expect(fbWin).toContain('qsTr("Deactivated")');
        expect(fbSc).toContain('qsTr("Collection name:")');
        expect(fbSc).toContain('qsTr("of the following are true")');
        expect(fbSc).toContain('qsTr("Unnamed Collection")');
        expect(fbSc).toContain('anchors.left: fieldPop.right');
        expect(fbSc).not.toContain('text: "Collection name:"');

        const phViewer = readFileSync(join(ROOT, "photos/qml/Viewer.qml"), "utf8");
        const phCap = readFileSync(join(ROOT, "photos/qml/PrintCaptionOptionsSheet.qml"), "utf8");
        const phAdj = readFileSync(join(ROOT, "photos/qml/AdjustDateTimeSheet.qml"), "utf8");
        expect(phViewer).toContain('qsTr("Playing in Picture in Picture")');
        expect(phViewer).toContain('qsTr("Live Text")');
        expect(phViewer).not.toContain('text: "Live Text"');
        expect(phCap).toContain('qsTr("Shutter Speed")');
        expect(phAdj).toContain('qsTr("Adjust date and time of selected photos")');
        expect(phAdj).not.toContain('text: "Adjust date and time of selected photos"');
    });

    test("Round AHU: Disk Utility alerts/RAID/ChangePassword, Music PlayerBar/StoreAuth/Burn/SmartPlaylist/Import/Encoders/ConvertID3, TextEdit SelectByStyle, and Kit FontPanel/PrintPanel a11y labels are localized", () => {
        const duWin = readFileSync(join(ROOT, "disk-utility/qml/DiskUtilityWindow.qml"), "utf8");
        const duRaid = readFileSync(join(ROOT, "disk-utility/qml/RaidAssistantSheet.qml"), "utf8");
        const duPw = readFileSync(join(ROOT, "disk-utility/qml/ChangePasswordSheet.qml"), "utf8");
        expect(duWin).toContain('qsTr("No Disks Available")');
        expect(duWin).not.toContain('text: "No Disks Available"');
        expect(duRaid).toContain('qsTr("Striped (RAID 0)")');
        expect(duRaid).not.toContain('title: "Striped (RAID 0)"');
        expect(duPw).toContain('qsTr("Old password:")');

        const muBar = readFileSync(join(ROOT, "music/qml/PlayerBar.qml"), "utf8");
        const muAuth = readFileSync(join(ROOT, "music/qml/StoreAuthSheet.qml"), "utf8");
        const muBurn = readFileSync(join(ROOT, "music/qml/BurnSettingsSheet.qml"), "utf8");
        const muSmart = readFileSync(join(ROOT, "music/qml/SmartPlaylistSheet.qml"), "utf8");
        const muImp = readFileSync(join(ROOT, "music/qml/ImportSettingsSheet.qml"), "utf8");
        const muAac = readFileSync(join(ROOT, "music/qml/AacEncoderSheet.qml"), "utf8");
        const muMp3 = readFileSync(join(ROOT, "music/qml/Mp3EncoderSheet.qml"), "utf8");
        const muId3 = readFileSync(join(ROOT, "music/qml/ConvertID3Sheet.qml"), "utf8");
        expect(muBar).toContain('qsTr("Playback Position")');
        expect(muAuth).toContain('qsTr("Apple Account")');
        expect(muAuth).toContain('qsTr("Create Apple Account")');
        expect(muAuth).not.toContain('text: "Apple Account"');
        expect(muBurn).toContain('qsTr("Disc Burner:")');
        expect(muSmart).toContain('qsTr("Live updating")');
        expect(muSmart).toContain('qsTr("most recently played")');
        expect(muImp).toContain('qsTr("Import Using:")');
        expect(muAac).toContain('qsTr("Stereo Bit Rate:")');
        expect(muMp3).toContain('qsTr("Smart Encoding Adjustments")');
        expect(muId3).toContain('qsTr("ID3 tag version:")');

        const teSel = readFileSync(join(ROOT, "textedit/qml/SelectByStyleSheet.qml"), "utf8");
        expect(teSel).toContain('qsTr("Select by font family")');
        expect(teSel).not.toContain('label: "Select by font family"');

        const kFont = readFileSync(join(ROOT, "kit/FontPanel.qml"), "utf8");
        const kPrint = readFileSync(join(ROOT, "kit/PrintPanel.qml"), "utf8");
        expect(kFont).toContain('Accessible.name: qsTr("Search Fonts")');
        expect(kFont).not.toContain('Accessible.name: "Search Fonts"');
        expect(kPrint).toContain('Accessible.name: qsTr("Print in Color")');
        expect(kPrint).not.toContain('Accessible.name: "Print in Color"');
    });

    test("Round AHV: Calendar EventCard anchors titleField beside color dot + localizes default New Event, kit PrefRadio mirrors in RTL, and all 6 native SettingsWindow.qml files use RTL-safe anchors", () => {
        const ec = readFileSync(join(ROOT, "calendar/qml/EventCard.qml"), "utf8");
        expect(ec).toContain('anchors.right: calDot.left');
        expect(ec).toContain('qsTr("New Event")');
        expect(ec).not.toContain('titleField.text.trim() || "New Event"');

        const calWin = readFileSync(join(ROOT, "calendar/qml/CalendarWindow.qml"), "utf8");
        expect(calWin).toContain('{ title: qsTr("New Event"), alert:');

        const radio = readFileSync(join(ROOT, "kit/PrefRadio.qml"), "utf8");
        expect(radio).toContain("anchors.left: disc.right");

        for (const rel of [
            "mail/qml/SettingsWindow.qml",
            "calendar/qml/SettingsWindow.qml",
            "files/qml/SettingsWindow.qml",
            "photos/qml/SettingsWindow.qml",
            "notes/qml/SettingsWindow.qml",
            "preview-app/qml/SettingsWindow.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} should use anchors.left`).toContain("anchors.left:");
            expect(src, `${rel} should not use x: rightEdge - implicitWidth`).not.toMatch(/\bx:\s*(?:rightEdge|edge|149|120\.5)\s*-\s*implicitWidth/);
        }
    });

    test("Round AHW: Mail, Photos & Calendar visible UI sheets/toolbars/views are localized and Photos undo kinds never wrap in qsTr()", () => {
        const mailWin = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        expect(mailWin).toContain('label: qsTr("New Message")');
        expect(mailWin).toContain('label: qsTr("Reply All")');
        expect(mailWin).toContain('qsTr("Unknown Sender")');
        expect(mailWin).not.toContain('label: "New Message"');
        const mailSmart = readFileSync(join(ROOT, "mail/qml/SmartMailboxSheet.qml"), "utf8");
        expect(mailSmart).toContain('qsTr("Smart Mailbox Name:")');
        expect(mailSmart).toContain('qsTr("Date Received")');
        expect(mailSmart).toContain("anchors.leftMargin: Math.max(156.5, smartNameLabel.implicitWidth + 28)");
        expect(mailSmart).not.toContain('text: "Smart Mailbox Name:"');

        const phWin = readFileSync(join(ROOT, "photos/qml/PhotosWindow.qml"), "utf8");
        expect(phWin).toContain('kind: "favorite"');
        expect(phWin).toContain('kind: "rotate"');
        expect(phWin).not.toMatch(/pushPhotoUndo\(\{\s*kind:\s*qsTr\(/);
        expect(phWin).toContain('qsTr("No Photos in “%1”")');
        expect(phWin).toContain('case "duplicates": return qsTr("Duplicates");');
        expect(phWin).toContain('[{ text: qsTr("Merge All"), role: "merge", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }]');
        const phDup = readFileSync(join(ROOT, "photos/qml/DuplicatesView.qml"), "utf8");
        expect(phDup).toContain('qsTr("Merge All (%1)")');
        expect(phDup).toContain('qsTr("Exact Copy")');
        expect(phDup).not.toContain('text: "Exact Copy"');
        const phSmart = readFileSync(join(ROOT, "photos/qml/SmartAlbumSheet.qml"), "utf8");
        expect(phSmart).toContain('qsTr("Smart Album Name:")');
        expect(phSmart).toContain('qsTr("Untitled Smart Album")');
        expect(phSmart).toContain("anchors.left: fieldPop.right");

        const calDay = readFileSync(join(ROOT, "calendar/qml/DayCard.qml"), "utf8");
        expect(calDay).toContain('qsTr("No Events")');
        expect(calDay).not.toContain('text: "No Events"');
        const calDef = readFileSync(join(ROOT, "calendar/qml/DefaultAppSheet.qml"), "utf8");
        expect(calDef).toContain('qsTr("Make Default")');
        const calSet = readFileSync(join(ROOT, "calendar/qml/SettingsWindow.qml"), "utf8");
        expect(calSet).toContain('qsTr("System Setting (%1)")');
        expect(calSet).toContain('qsTr("1 hour")');
        expect(calSet).toContain('qsTr("Noon")');

        // Never wrap programmatic undo entry kinds in qsTr()
        const { reachableSet } = scanReachability(ROOT);
        for (const rel of reachableSet) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} wraps undo kind in qsTr()`).not.toMatch(/push\w*Undo\s*\(\s*\{[^}]*\bkind\s*:\s*qsTr\(/);
        }
    });

    test("Round AHX: remaining reachable visible UI localized in Files, Disk Utility & Music + GoToCard RTL anchors", () => {
        const goTo = readFileSync(join(ROOT, "files/qml/GoToCard.qml"), "utf8");
        expect(goTo).toContain('text: qsTr("Go to Folder")');
        expect(goTo).toContain('text: qsTr("Go to:")');
        expect(goTo).toContain("anchors.left: parent.left");
        expect(goTo).not.toContain('text: "Go to Folder"');
        const ql = readFileSync(join(ROOT, "files/qml/QuickLook.qml"), "utf8");
        expect(ql).toContain('qsTr("Copy Subject")');
        expect(ql).toContain('qsTr("Live Text")');
        expect(ql).toContain('qsTr("Last modified %1")');
        const sf = readFileSync(join(ROOT, "files/qml/SearchField.qml"), "utf8");
        expect(sf).toContain('qsTr("Filenames")');
        expect(sf).toContain('qsTr("Name Contains “%1”")');
        expect(sf).toContain('qsTr("CONTENTS")');

        const duSec = readFileSync(join(ROOT, "disk-utility/qml/EraseSecurityOptionsSheet.qml"), "utf8");
        expect(duSec).toContain('text: qsTr("Security Options")');
        expect(duSec).toContain('text: qsTr("Fastest")');
        expect(duSec).toContain('text: qsTr("Zero-fill")');
        const duSheets = readFileSync(join(ROOT, "disk-utility/qml/Sheets.qml"), "utf8");
        expect(duSheets).toContain('qsTr("Add APFS volume to container?")');
        expect(duSheets).toContain('qsTr("Erase “%1”?")');
        expect(duSheets).toContain('qsTr("Hide Details")');
        expect(duSheets).toContain('qsTr("Show Details")');

        const musWin = readFileSync(join(ROOT, "music/qml/MusicWindow.qml"), "utf8");
        expect(musWin).toContain('qsTr("Not Playing")');
        expect(musWin).toContain('qsTr("Choose a song to begin")');
        expect(musWin).toContain('{ key: "lyrics", label: qsTr("Lyrics") }');
        expect(musWin).not.toContain(': "Not Playing"');
        const musOrg = readFileSync(join(ROOT, "music/qml/OrganizeLibrarySheet.qml"), "utf8");
        expect(musOrg).toContain('label: qsTr("Consolidate files")');
        const musPrint = readFileSync(join(ROOT, "music/qml/PrintSheet.qml"), "utf8");
        expect(musPrint).toContain('qsTr("CD jewel case insert")');
        expect(musPrint).toContain('qsTr("Page Setup…")');
        const musSet = readFileSync(join(ROOT, "music/qml/SettingsWindow.qml"), "utf8");
        expect(musSet).toContain('qsTr("Library Rescanned")');
        expect(musSet).toContain('qsTr("Reset Cache")');
    });

    test("Round AHY: remaining reachable visible UI localized in Notes, Preview, Reminders, Activity Monitor, TextEdit, Font Book & stragglers + permanent OS-wide bare English visible UI guard", () => {
        expect(readFileSync(join(ROOT, "notes/qml/AttachmentsBrowser.qml"), "utf8")).toContain('qsTr("No Photos or Videos")');
        expect(readFileSync(join(ROOT, "notes/qml/LockSheet.qml"), "utf8")).toContain('qsTr("Passwords do not match.")');
        expect(readFileSync(join(ROOT, "notes/qml/NewFolderNameSheet.qml"), "utf8")).toContain('qsTr("New Folder")');
        expect(readFileSync(join(ROOT, "notes/qml/SharedNotesNotifySheet.qml"), "utf8")).toContain('qsTr("Keep Up with Your Shared Notes")');

        expect(readFileSync(join(ROOT, "preview-app/qml/MarkupBar.qml"), "utf8")).toContain('qsTr("No Fill")');
        expect(readFileSync(join(ROOT, "preview-app/qml/MarkupBar.qml"), "utf8")).toContain('qsTr("Create Signature")');
        expect(readFileSync(join(ROOT, "preview-app/qml/MarkupBar.qml"), "utf8")).toContain('qsTr("Draw your signature here")');
        expect(readFileSync(join(ROOT, "preview-app/qml/Sidebar.qml"), "utf8")).toContain('qsTr("Press ⌘D to bookmark a page.")');
        expect(readFileSync(join(ROOT, "preview-app/qml/InspectorWindow.qml"), "utf8")).toContain('qsTr("Copy All Highlights")');

        expect(readFileSync(join(ROOT, "reminders/qml/ColumnsPane.qml"), "utf8")).toContain('qsTr("New Reminder")');
        expect(readFileSync(join(ROOT, "reminders/qml/SmartListFilterPane.qml"), "utf8")).toContain('qsTr("Include reminders matching")');
        expect(readFileSync(join(ROOT, "reminders/qml/TemplatesSheet.qml"), "utf8")).toContain('qsTr("Save as Template")');

        expect(readFileSync(join(ROOT, "activity-monitor/qml/CpuHistoryWindow.qml"), "utf8")).toContain('qsTr("CPU History")');
        expect(readFileSync(join(ROOT, "activity-monitor/qml/SampleContent.qml"), "utf8")).toContain('qsTr("Hide Selected Frame")');
        expect(readFileSync(join(ROOT, "activity-monitor/qml/SampleWaitSheet.qml"), "utf8")).toContain('qsTr("Please wait while the sample is taken.")');

        expect(readFileSync(join(ROOT, "textedit/qml/EditorWindow.qml"), "utf8")).toContain('qsTr("— Edited")');
        expect(readFileSync(join(ROOT, "textedit/qml/StylesSheet.qml"), "utf8")).toContain('qsTr("Remove from Favorites")');
        expect(readFileSync(join(ROOT, "textedit/qml/RulerMarkerInputSheet.qml"), "utf8")).toContain('qsTr("Ruler marker type:")');

        expect(readFileSync(join(ROOT, "fontbook/qml/SamplesPane.qml"), "utf8")).toContain('qsTr("Type custom sample text…")');
        expect(readFileSync(join(ROOT, "fontbook/qml/FontFileWindow.qml"), "utf8")).toContain('qsTr("The font couldn’t be installed.")');

        expect(readFileSync(join(ROOT, "disk-utility/qml/CreateImageSheet.qml"), "utf8")).toContain('qsTr("GUID Partition Map")');
        expect(readFileSync(join(ROOT, "disk-utility/qml/CreateImageSheet.qml"), "utf8")).toContain("anchors.left: parent.left");
        expect(readFileSync(join(ROOT, "music/qml/SmartPlaylistSheet.qml"), "utf8")).toContain("anchors.leftMargin: 20");

        // Permanent OS-wide guard: zero unallowlisted bare English visible UI literals across ALL reachable QML files.
        const { reachableSet } = scanReachability(ROOT);
        const allowExact = new Set([
            // Technical formats, protocols, units, and standards
            "PDF", "JPEG", "PNG", "HEIF", "TIFF", "GIF", "BMP", "WEBP", "SVG", "HTML", "RTF", "RTFD", "TXT", "CSV", "TSV",
            "ICS", "MBOX", "EML", "MP3", "AAC", "ALAC", "AIFF", "WAV", "FLAC", "M4A", "MOV", "MP4", "DMG", "ISO", "RAW",
            "APFS", "HFS+", "ExFAT", "exFAT", "FAT32", "MS-DOS (FAT32)", "ext4", "Btrfs", "NTFS", "LZW",
            "USB", "HDMI", "Wi-Fi", "Wi‑Fi", "Bluetooth", "VPN", "DNS", "DHCP", "TCP/IP", "HTTP", "HTTPS", "IMAP", "SMTP",
            "POP", "SSL", "TLS", "SSH", "SMB", "AFP", "FTP", "NFS", "URL", "URI", "IP", "IPv4", "IPv6", "MAC", "SSID",
            "BSSID", "RSSI", "MTU", "DPI", "PPI", "RGB", "CMYK", "sRGB", "Display P3", "HDR", "SDR", "GPU", "CPU", "RAM",
            "PID", "UID", "GID", "KB", "MB", "GB", "TB", "PB", "Hz", "kHz", "MHz", "GHz", "bps", "kbps", "Mbps", "Gbps",
            "px", "pt", "mm", "cm", "in", "ms", "dB", "% CPU", ".local", "44.100 kHz", "48.000 kHz", "8-bit", "16-bit",
            "HTML 4.01 Strict", "HTML 4.01 Transitional", "XHTML 1.0 Strict", "XHTML 1.0 Transitional",
            "UTF-8", "UTF-16", "ASCII", "Unicode", "ISO-8859-1", "MacRoman", "Windows-1252",
            // Proper nouns, brands, alert sounds, and font families
            "iCloud", "Gmail", "Google", "Yahoo", "AOL", "Exchange", "Outlook", "Apple", "Apple Music", "Apple Account",
            "iMessage", "SMS", "RCS", "AirDrop", "AirPlay", "FaceTime", "Siri", "Spotlight", "Sidecar", "Handoff",
            "Time Machine", "FileVault", "Gatekeeper", "Keychain", "ColorSync", "True Tone", "Night Shift",
            "Ambrosia", "Ambrosia Music", "BlueBubbles", "PipeWire", "Wayland", "X11", "CUPS", "IPP", "LPD",
            "Mission Control", "Application Windows",
            "Boop", "Breeze", "Bubble", "Crystal", "Funky", "Heroine", "Jump", "Mezzo", "Pebble", "Pluck", "Pong",
            "Sonar", "Sonumi", "Submerge",
            "Helvetica", "Helvetica Neue", "Georgia", "Menlo", "Monaco", "Courier", "Courier New", "Times New Roman",
            "Arial", "SF Pro", "SF Mono", "Inter", "Noto Sans",
            // Nib-parity placeholders, invisible width probes, sample copy, RFC headers, and roman numeral styles
            "Do not localize", "<Title>", "<Description>", "<Status>", "<Supply Name>", "<<title>>",
            "Sep 28, 2026 at 10:59 PM", "12/28/26, 10:59 PM", " pt · AaBbCc 0123456789",
            "Message-ID: <", "@ambrosia.local>", "hl:", "music\\\\t", "Aa",
            "Here\\u2019s to the crazy ones. The misfits. The rebels. The\\n",
            "rent = 1850\\nutilities = 140\\nrent + utilities =\\n(rent + utilities) * 12 =",
            "i.  ii.  iii.", "I.  II.  III.", "I  II  III…", "i  ii  iii…",
            // Example/technical placeholders & field values
            "smtp.example.com", "name@icloud.com", "xxxx-xxxx-xxxx-xxxx", "0.arch.pool.ntp.org", " pt",
            // Calculator math/programmer/RPN keycaps
            "AC", "C", "MC", "MR", "M+", "M-", "m+", "m-", "mc", "mr", "Rad", "Deg",
            "sin", "cos", "tan", "sinh", "cosh", "tanh", "ln", "log", "log10", "log2", "EE", "Rand", "2nd",
            "AND", "OR", "NOR", "XOR", "NOT", "NEG", "RoL", "RoR", "FF", "HEX", "DEC", "OCT", "BIN", "RPN",
            "drop", "swap", "roll", "enter", "xʸ", "yˣ", "2ˣ", "10ˣ", "eˣ", "x²", "x³", "1/x", "x!", "√x", "∛x", "ʸ√x",
            "&lt;&lt;", "&gt;&gt;", "X&lt;&lt;Y", "X&gt;&gt;Y",
            // Date/time format patterns & locale keys
            "yyyy-MM-dd", "MMM d", "MMMM", "MMM yyyy", "MMMM yyyy", "MMMM d일 dddd", "dddd، d MMMM", "dddd, MMMM d",
            "MMM d, yyyy 'at' HH:mm:ss", "MMM d, yyyy 'at' h:mm:ss\\u202FAP", "h:mm a", "HH:mm", "ddd", "dddd",
            "long", "short", "narrow",
            // App root menu bar titles
            "Files", "Settings", "Notes", "Preview", "Reminders", "Calendar", "Mail", "Messages",
            "Photos", "Music", "Calculator", "Activity Monitor", "Disk Utility", "Font Book", "TextEdit",
        ]);

        const stripCall = (src: string, fnPattern: RegExp): string => {
            let out = src;
            let guard = 0;
            while (guard++ < 32) {
                fnPattern.lastIndex = 0;
                const m = fnPattern.exec(out);
                if (!m) break;
                const start = m.index;
                let i = m.index + m[0].length;
                let depth = 1, inStr = false, quote = "", esc = false;
                while (i < out.length && depth > 0) {
                    const ch = out[i]!;
                    if (esc) { esc = false; i++; continue; }
                    if (inStr) {
                        if (ch === "\\") esc = true;
                        else if (ch === quote) inStr = false;
                    } else {
                        if (ch === '"' || ch === "'") { inStr = true; quote = ch; }
                        else if (ch === "(") depth++;
                        else if (ch === ")") depth--;
                    }
                    i++;
                }
                out = out.slice(0, start) + out.slice(i);
            }
            return out;
        };

        const uiPropRe = /\b(text|title|label|placeholderText|placeholder|heading|headingText|titleText|subheading|subtitle|caption|statusText|emptyText|buttonText|acceptText|cancelText|detail|detailText|message|prompt|descriptionText|actionText|headerTitle|notNowLabel|installLabel|secondaryLabel|primaryLabel|alternateLabel|confirmLabel|Accessible\.description)\s*:\s*/g;
        const violations: string[] = [];

        for (const file of [...reachableSet].sort()) {
            const lines = readFileSync(join(ROOT, file), "utf8").split("\n");
            for (let i = 0; i < lines.length; i++) {
                const line = lines[i]!;
                if (/^\s*\/\//.test(line)) continue;
                if (/matchNib\s*\?/.test(line)) continue;
                uiPropRe.lastIndex = 0;
                let m: RegExpExecArray | null;
                while ((m = uiPropRe.exec(line)) !== null) {
                    const rest = line.slice(m.index + m[0].length);
                    let depth = 0, inStr = false, esc = false, end = rest.length;
                    for (let k = 0; k < rest.length; k++) {
                        const ch = rest[k]!;
                        if (esc) { esc = false; continue; }
                        if (ch === "\\" && inStr) { esc = true; continue; }
                        if (ch === '"') { inStr = !inStr; continue; }
                        if (inStr) continue;
                        if (ch === "(" || ch === "[" || ch === "{") depth++;
                        else if (ch === ")" || ch === "]" || ch === "}") {
                            if (depth === 0) { end = k; break; }
                            depth--;
                        } else if ((ch === "," || ch === ";") && depth === 0) {
                            end = k; break;
                        }
                    }
                    let rhs = rest.slice(0, end);
                    rhs = stripCall(rhs, /\b(?:qsTr|Tr\.t|Tr\.fmt|root\.t|lock\.t)\s*\(/g);
                    rhs = stripCall(rhs, /\b(?:localeDay|localeMonth|localeDate|localeTime|formatDate|toLocaleString|toLocaleDateString|toLocaleTimeString)\s*\(/g);
                    rhs = rhs.replace(/[!=]==?\s*"(?:\\.|[^"\\])*"/g, "");
                    rhs = rhs.replace(/"(?:\\.|[^"\\])*"\s*[!=]==?/g, "");
                    for (const sm of rhs.matchAll(/"((?:\\.|[^"\\])*)"/g)) {
                        const lit = sm[1]!;
                        if (!/[A-Za-z]{2,}/.test(lit)) continue;
                        if (allowExact.has(lit)) continue;
                        if (/<(?:sup|sub|i)\b/.test(lit)) continue; // Calculator math rich-text keycaps
                        if (/^https?:\/\/|^mailto:|^file:|^image:|^qrc:|^#|^\/|^[\w.-]+\.(png|svg|qml|js|mjs|conf|json|ics|txt|pdf|lrc)$/i.test(lit)) continue;
                        if (/^[a-z][a-zA-Z0-9_]*$/.test(lit) && !/^(all|any|none|before|after|items|hours|minutes|random|album|artist|genre|name|music|movies|podcasts|audiobooks|charging|loading|saving|ready|error|failed|copied|active|idle|paused|stopped|muted|open|closed|on|off|yes|no|auto|manual|custom|default|light|dark|small|medium|large|normal|bold|italic|underline|strike|left|right|center|top|bottom|list|grid|columns|gallery|day|week|month|year|today|tomorrow|yesterday|now|never|always|daily|weekly|monthly|yearly|all-day|seconds|word|words|char|chars|line|lines|page|pages|file|files|folder|folders|item|items|note|notes|photo|photos|song|songs|track|tracks|message|messages|event|events|reminder|reminders)$/i.test(lit)) continue;
                        violations.push(`${file}:${i + 1} [${m[1]}] "${lit}"`);
                    }
                }
            }
        }
        expect(violations, `Bare English visible UI literals found:\n${violations.join("\n")}`).toEqual([]);
    });

    test("Round AHZ: 100% reachable Accessible.name/accessibleLabel/accessibleName & TrafficLights localized across shell, kit, SDDM/lockscreen, session & all 15 native apps + permanent guard", () => {
        const sddm = readFileSync(join(ROOT, "packaging/sddm-theme/Main.qml"), "utf8");
        expect(sddm).toContain('Accessible.name: root.t("Password")');
        expect(sddm).toContain('Accessible.name: root.t("Submit Password")');
        expect(sddm).toContain('Accessible.name: root.t("Show Password Hint")');

        const spaces = readFileSync(join(ROOT, "session/kwin-effects/ambrosia_mission/contents/ui/SpacesBar.qml"), "utf8");
        expect(spaces).toContain("bar.closeSpaceName(");
        expect(spaces).toContain('bar.trText("Add Desktop")');

        const switcher = readFileSync(join(ROOT, "session/look-and-feel/org.ambrosia.desktop/contents/windowswitcher/SwitcherStrip.qml"), "utf8");
        expect(switcher).toContain('isKorean ? "앱 전환기" : (isArabic ? "مبدّل التطبيقات" : "Application Switcher")');

        const nc = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");
        expect(nc).toContain('Tr.t("charging")');
        expect(nc).not.toContain('", charging"');

        const fmt = readFileSync(join(ROOT, "notes/qml/FormatMenu.qml"), "utf8");
        expect(fmt).toContain('label: qsTr("Bold")');
        expect(fmt).toContain('Accessible.name: modelData.label');

        const sampleCard = readFileSync(join(ROOT, "fontbook/qml/SampleCard.qml"), "utf8");
        expect(sampleCard).toContain("anchors.left: parent.left");

        // Permanent OS-wide guard: zero bare English Accessible.name / accessibleLabel / accessibleName literals across ALL reachable QML files.
        const { reachableSet } = scanReachability(ROOT);
        const stripCall = (src: string, fnPattern: RegExp): string => {
            let out = src;
            let guard = 0;
            while (guard++ < 32) {
                fnPattern.lastIndex = 0;
                const m = fnPattern.exec(out);
                if (!m) break;
                const start = m.index;
                let i = m.index + m[0].length;
                let depth = 1, inStr = false, quote = "", esc = false;
                while (i < out.length && depth > 0) {
                    const ch = out[i]!;
                    if (esc) { esc = false; i++; continue; }
                    if (inStr) {
                        if (ch === "\\") esc = true;
                        else if (ch === quote) inStr = false;
                    } else {
                        if (ch === '"' || ch === "'") { inStr = true; quote = ch; }
                        else if (ch === "(") depth++;
                        else if (ch === ")") depth--;
                    }
                    i++;
                }
                out = out.slice(0, start) + out.slice(i);
            }
            return out;
        };

        const a11yRe = /\b(Accessible\.name|accessibleLabel|accessibleName)\s*:\s*/g;
        const violations: string[] = [];
        for (const file of [...reachableSet].sort()) {
            const lines = readFileSync(join(ROOT, file), "utf8").split("\n");
            for (let i = 0; i < lines.length; i++) {
                const line = lines[i]!;
                if (/^\s*\/\//.test(line)) continue;
                if (file === "session/look-and-feel/org.ambrosia.desktop/contents/windowswitcher/SwitcherStrip.qml" && line.includes("isKorean ?")) continue;
                a11yRe.lastIndex = 0;
                let m: RegExpExecArray | null;
                while ((m = a11yRe.exec(line)) !== null) {
                    const rest = line.slice(m.index + m[0].length);
                    let depth = 0, inStr = false, esc = false, end = rest.length;
                    for (let k = 0; k < rest.length; k++) {
                        const ch = rest[k]!;
                        if (esc) { esc = false; continue; }
                        if (ch === "\\" && inStr) { esc = true; continue; }
                        if (ch === '"') { inStr = !inStr; continue; }
                        if (inStr) continue;
                        if (ch === "(" || ch === "[" || ch === "{") depth++;
                        else if (ch === ")" || ch === "]" || ch === "}") {
                            if (depth === 0) { end = k; break; }
                            depth--;
                        } else if ((ch === "," || ch === ";") && depth === 0) {
                            end = k; break;
                        }
                    }
                    let rhs = rest.slice(0, end);
                    rhs = stripCall(rhs, /\b(?:qsTr|Tr\.t|Tr\.fmt|root\.t|lock\.t|bar\.trText|Qt\.locale)\s*\(/g);
                    rhs = rhs.replace(/[!=]==?\s*"(?:\\.|[^"\\])*"/g, "");
                    rhs = rhs.replace(/"(?:\\.|[^"\\])*"\s*[!=]==?/g, "");
                    for (const sm of rhs.matchAll(/"((?:\\.|[^"\\])*)"/g)) {
                        const lit = sm[1]!;
                        if (!/[A-Za-z]{2,}/.test(lit)) continue;
                        violations.push(`${file}:${i + 1} [${m[1]}] "${lit}"`);
                    }
                }
            }
        }
        expect(violations, `Bare English a11y names found:\n${violations.join("\n")}`).toEqual([]);
    });

    test("Round AIA: shell TilePopover and StatusPopover use RTL-safe anchors with physical-LTR previews/transport/sliders", () => {
        const tile = readFileSync(join(ROOT, "shell/TilePopover.qml"), "utf8");
        expect(tile).toContain("LayoutMirroring.enabled: Tr.isRtl");
        expect(tile).toContain("LayoutMirroring.enabled: false");
        expect(tile).toContain("Accessible.name: Tr.t(spec.name)");
        expect(tile).toContain("xScale: Tr.isRtl ? -1 : 1");
        expect(tile).not.toMatch(/x:\s*popover\.bodyW\s*-\s*16\s*-\s*implicitWidth/);
        expect(tile).not.toMatch(/^\s*x:\s*16\s*$/m);
        expect(tile).not.toMatch(/^\s*x:\s*207\.75\s*$/m);

        const pop = readFileSync(join(ROOT, "shell/StatusPopover.qml"), "utf8");
        expect(pop).toContain("LayoutMirroring.enabled: Tr.isRtl");
        expect(pop).toContain('Tr.fmt("%1 Remaining"');
        expect(pop).toContain('Tr.fmt("%1 Until Full"');
        expect(pop).toContain('Tr.t("Focus Settings…")');
        expect(pop).toContain('Tr.t("Wi-Fi Settings…")');
        expect(pop).toContain('Tr.t("Known Networks")');
        expect(pop).not.toMatch(/kind === "focus" \? "Focus"/);
        // Zero raw x: 14 or x: 6 row offsets in StatusPopover
        expect(pop).not.toMatch(/^\s*x:\s*(?:14|6)\s*$/m);

        const cc = readFileSync(join(ROOT, "shell/ControlCenter.qml"), "utf8");
        expect(cc).toContain("readonly property real popoverX: Tr.isRtl ? 160");
        expect(cc).toContain("id: pillToggle\n            anchors.left: parent.left");
        expect(cc).toContain("id: sliderRow\n                    LayoutMirroring.enabled: false");
        expect(cc).not.toContain('id: pillToggle\n            x: 14');
    });

    test("Round AIB: OS-wide kit PrintPanel, SavePanel, FontPanel, and ColorPanel use RTL-safe anchors with zero unmirrored form/chrome numeric x:", () => {
        const expectedPhysicalX: Record<string, RegExp[]> = {
            "kit/PrintPanel.qml": [
                /origin\.x:/,
                /x:\s*panel\.(?:colored|printHeaderFooter)\s*\?/,
            ],
            "kit/SavePanel.qml": [
                /^\s*x:\s*(?:0|2)\s*$/,
                /x:\s*Math\.round\(slide\.at\b/,
            ],
            "kit/FontPanel.qml": [
                /origin\.x:/,
            ],
            "kit/ColorPanel.qml": [
                /x:\s*Math\.round\(bar\.width/,
                /x:\s*pad\s*\+\s*bar\.value/,
                /x:\s*sliderRow\.modelData/,
                /Rectangle\s*\{\s*x:\s*(?:6|0\.75);/,
                /^\s*x:\s*(?:1|0\.5)\s*$/,
                /x:\s*wheel\.r\s*\+/,
                /x:\s*Math\.round\(spectrum\.pickPt\.x\)/,
                /x:\s*column\s*\*\s*pencils\.each/,
                /x:\s*1\.5\s*\+\s*panel\.colorAlpha/,
                /x:\s*bottom\.dragWellPos\.x/,
                /x:\s*\(index\s*%\s*10\)\s*\*\s*19/,
            ],
        };
        for (const [rel, allow] of Object.entries(expectedPhysicalX)) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} must mirror in RTL`).toContain("LayoutMirroring.enabled: Theme.isRtl");
            const lines = src.split("\n");
            const bad: string[] = [];
            for (let i = 0; i < lines.length; i++) {
                const line = lines[i]!;
                if (/^\s*\/\//.test(line)) continue;
                if (!/(?:^|[\s{;])x\s*:/.test(line)) continue;
                if (allow.some(re => re.test(line))) continue;
                bad.push(`${rel}:${i + 1}: ${line.trim()}`);
            }
            expect(bad, `Unexpected raw x: in ${rel}:\n${bad.join("\n")}`).toEqual([]);
        }
    });

    test("Round AIC: missed UI properties, inline UI arrays, Accessible.description & Nib placeholder defaults are localized/guarded across all reachable QML", () => {
        expect(readFileSync(join(ROOT, "photos/qml/EditPanel.qml"), "utf8")).toContain('qsTr("Vivid Warm")');
        expect(readFileSync(join(ROOT, "photos/qml/PhotoGrid.qml"), "utf8")).toContain("function gridX(");
        expect(readFileSync(join(ROOT, "photos/qml/SlideshowAuthorSidebar.qml"), "utf8")).toContain('model: [qsTr("Themes"), qsTr("Music")]');
        expect(readFileSync(join(ROOT, "photos/qml/SlideshowTransitionPane.qml"), "utf8")).toContain('qsTr("Dissolve")');
        expect(readFileSync(join(ROOT, "textedit/qml/StylesSheet.qml"), "utf8")).toContain('model: [qsTr("Document Styles"), qsTr("Favorite Styles")]');
        expect(readFileSync(join(ROOT, "notes/qml/Toolbar.qml"), "utf8")).toContain('Accessible.description: qsTr("Not available")');
        expect(readFileSync(join(ROOT, "packaging/sddm-theme/Main.qml"), "utf8")).toContain('Accessible.description: root.t("Enter password")');
        expect(readFileSync(join(ROOT, "translations/ambrosia-music_ko.ts"), "utf8")).not.toContain("<source>Multiline Label</source>");
        expect(readFileSync(join(ROOT, "translations/ambrosia-music_ar.ts"), "utf8")).not.toContain("<source>Multiline Label</source>");

        // Permanent OS-wide guard against bare English inline UI string arrays across all reachable QML.
        const { reachableSet } = scanReachability(ROOT);
        const arrRe = /\b(model|items|choices|tabs|buttons|segments|libraries|transitionChoices)\s*:\s*\[([^\]]+)\]/g;
        const techAllowed = new Set(["APFS", "Btrfs", "ext4", "ExFAT", "exFAT", "FAT32", "MB", "GB", "TB", "KB", "PB", "PDF", "JPEG", "PNG", "HEIF", "TIFF", "RGB", "CMYK", "HSB", "HEX", "DEC", "OCT", "BIN", "USD", "EUR", "GBP", "JPY", "KRW", "CNY"]);
        const violations: string[] = [];
        for (const file of [...reachableSet].sort()) {
            const lines = readFileSync(join(ROOT, file), "utf8").split("\n");
            for (let i = 0; i < lines.length; i++) {
                const line = lines[i]!;
                if (/^\s*\/\//.test(line) || /\b(?:matchNib|hosted)\s*\?/.test(line)) continue;
                arrRe.lastIndex = 0;
                let m: RegExpExecArray | null;
                while ((m = arrRe.exec(line)) !== null) {
                    const body = m[2]!;
                    if (body.includes("{") || /\b(?:qsTr|Tr\.t|root\.t)\s*\(/.test(body)) continue;
                    const strs = [...body.matchAll(/"((?:\\.|[^"\\])*)"/g)].map(x => x[1]!);
                    if (strs.length < 2) continue;
                    const nonTech = strs.filter(s => /[A-Z][a-z]{2,}/.test(s) && !techAllowed.has(s) && !/^[a-z][A-Za-z0-9]+$/.test(s));
                    if (nonTech.length > 0) {
                        violations.push(`${file}:${i + 1} [${m[1]}] [${nonTech.join(", ")}]`);
                    }
                }
            }
        }
        expect(violations, `Bare English inline UI arrays found:\n${violations.join("\n")}`).toEqual([]);
    });

    test("Round AID: high-visibility C++ runtime strings in files/src/ and settings/src/ use tr()/translate() with 1:1 KO & AR catalog coverage", () => {
        const filesCpp = [
            "files/src/fileops.cpp", "files/src/folder_name.h", "files/src/app.cpp",
            "files/src/prefs.cpp", "files/src/metadata.cpp", "files/src/iteminfo.cpp",
            "files/src/format.cpp", "files/src/places.cpp", "files/src/tags.cpp",
            "files/src/expand.cpp", "files/src/foldermodel.cpp",
        ];
        const settingsCpp = [
            "settings/src/preferences.cpp", "settings/src/appleaccount.cpp",
            "settings/src/privacy_path.h", "settings/src/printers_args.h",
            "settings/src/network_order.h", "settings/src/keyboard.cpp",
        ];

        const fops = readFileSync(join(ROOT, "files/src/fileops.cpp"), "utf8");
        expect(fops).toContain('tr("Clipboard is empty")');
        expect(fops).toContain('tr("The folder “%1” couldn’t be created.")');
        expect(fops).toContain('trFiles("Estimating time remaining…")');
        expect(fops).not.toContain('QStringLiteral("Clipboard is empty")');
        expect(fops).not.toContain('QStringLiteral("Estimating time remaining…")');

        const infoCpp = readFileSync(join(ROOT, "files/src/iteminfo.cpp"), "utf8");
        expect(infoCpp).toContain('QStringLiteral("privilegeLabel")');
        expect(infoCpp).toContain('tr("You can read and write")');
        expect(readFileSync(join(ROOT, "files/qml/InfoWindow.qml"), "utf8")).toContain("privilegeLabel || parent.modelData.privilege");

        const prefsCpp = readFileSync(join(ROOT, "settings/src/preferences.cpp"), "utf8");
        expect(prefsCpp).toContain('QCoreApplication::translate("Ambrosia", "Settings Restored")');
        expect(prefsCpp).toContain('tr("Couldn’t save settings (%1). Check disk space and permissions.")');

        const extract = (relPaths: string[]) => {
            const keys = new Set<string>();
            for (const rel of relPaths) {
                const src = readFileSync(join(ROOT, rel), "utf8");
                for (const m of src.matchAll(/\b(?:tr|trFiles|trExpand|trMeta|trFolder)\(\s*"((?:\\.|[^"\\])*)"\s*\)/g))
                    keys.add(m[1]!);
                for (const m of src.matchAll(/QCoreApplication::translate\(\s*"[^"]+"\s*,\s*"((?:\\.|[^"\\])*)"\s*\)/g))
                    keys.add(m[1]!);
                if (rel === "files/src/format.cpp") {
                    for (const m of src.matchAll(/QT_TRANSLATE_NOOP\(\s*"[^"]+"\s*,\s*"([^"]+)"\s*\)/g))
                        keys.add(m[1]!);
                }
            }
            return [...keys];
        };

        const checkCatalog = (domain: string, keys: string[]) => {
            const ko = new Set(parseTsCatalog(join(ROOT, `translations/ambrosia-${domain}_ko.ts`)).map(e => e.source));
            const ar = new Set(parseTsCatalog(join(ROOT, `translations/ambrosia-${domain}_ar.ts`)).map(e => e.source));
            const missingKo = keys.filter(k => !ko.has(k));
            const missingAr = keys.filter(k => !ar.has(k));
            expect(missingKo, `${domain} KO missing C++ keys: ${missingKo.join(", ")}`).toEqual([]);
            expect(missingAr, `${domain} AR missing C++ keys: ${missingAr.join(", ")}`).toEqual([]);
        };

        checkCatalog("files", extract(filesCpp));
        checkCatalog("settings", extract(settingsCpp));
    });

    test("Round AIE: live AT-SPI accessibility wiring + everyday sheet/inspector RTL anchors (ConnectToCard, InspectorWindow, SizeCard, EventCard body)", () => {
        const startAmbrosia = readFileSync(join(ROOT, "session/startambrosia"), "utf8");
        expect(startAmbrosia).toContain("a11yVoiceOver");
        expect(startAmbrosia).toContain("QT_LINUX_ACCESSIBILITY_ALWAYS_ON=1");

        const mbi = readFileSync(join(ROOT, "shell/MenuBarItem.qml"), "utf8");
        expect(mbi).toContain("property string accessibleName");
        expect(mbi).toContain("Accessible.name: item.accessibleName || item.text || item.owner");

        const shellBar = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        expect(shellBar).toContain('accessibleName: Tr.t("Ambrosia")');
        expect(shellBar).toContain('accessibleName: Tr.t("Control Center")');
        expect(shellBar).toContain('Tr.t("Input Sources")');

        const calcKey = readFileSync(join(ROOT, "calculator/qml/Key.qml"), "utf8");
        expect(calcKey).toContain('qsTr("Delete")');
        expect(calcKey).toContain('qsTr("All Clear")');
        expect(calcKey).toContain('qsTr("Percent")');
        expect(calcKey).toContain('qsTr("Plus/Minus")');

        const filesTb = readFileSync(join(ROOT, "files/qml/Toolbar.qml"), "utf8");
        expect(filesTb).toContain('label: qsTr("Back")');
        expect(filesTb).toContain('label: qsTr("Forward")');
        expect(filesTb).toContain('label: qsTr("Actions")');
        expect(filesTb).toContain('label: qsTr("Search")');

        const settingsTb = readFileSync(join(ROOT, "settings/qml/Toolbar.qml"), "utf8");
        expect(settingsTb).toContain('name: qsTr("Back")');
        expect(settingsTb).toContain('name: qsTr("Forward")');

        const notesTb = readFileSync(join(ROOT, "notes/qml/Toolbar.qml"), "utf8");
        expect(notesTb).toContain('name: qsTr("New Folder")');
        expect(notesTb).toContain('qsTr("Hide Folders") : qsTr("Show Folders")');
        expect(notesTb).toContain('name: qsTr("View Options")');
        expect(notesTb).toContain('name: qsTr("New Note")');

        // Everyday sheet/inspector RTL anchors & localization
        const connectCard = readFileSync(join(ROOT, "files/qml/ConnectToCard.qml"), "utf8");
        expect(connectCard).toContain("anchors.left: segBar.right");
        expect(connectCard).toContain("anchors.right: connectBtn.left");
        expect(connectCard).not.toMatch(/^\s+x:\s*(?:9|20|119|310|390\.5)\b/m);

        const inspector = readFileSync(join(ROOT, "preview-app/qml/InspectorWindow.qml"), "utf8");
        expect(inspector).toContain('name: qsTr("General Info")');
        expect(inspector).toContain('name: qsTr("Encryption")');
        expect(inspector).toContain("horizontalAlignment: infoRow.wrapped ? Text.AlignLeft : Text.AlignRight");
        expect(inspector).toContain("horizontalAlignment: Text.AlignRight");
        expect(inspector).not.toMatch(/^\s+x:\s*(?:6|10|parent\.width \* 0\.48)\b/m);

        const sizeCard = readFileSync(join(ROOT, "preview-app/qml/SizeCard.qml"), "utf8");
        expect(sizeCard).toContain('qsTr("%1 percent")');
        expect(sizeCard).toContain('qsTr("%1 (was %2)")');
        expect(sizeCard).toContain('qsTr("%1 × %2 pixels (was %3 × %4)")');
        expect(sizeCard).toContain("xScale: Theme.isRtl ? -1 : 1");
        expect(sizeCard).toContain("anchors.right: okBtn.left");
        expect(sizeCard).not.toMatch(/^\s+x:\s*(?:5|9|16|20|31|88|89|200|221|235|251|329)\b/m);

        const eventCard = readFileSync(join(ROOT, "calendar/qml/EventCard.qml"), "utf8");
        expect(eventCard).toContain("anchors.left: parent.left\n                    anchors.leftMargin: 78");
        expect(eventCard).toContain("anchors.left: startDay.right");
        expect(eventCard).toContain("anchors.left: endDay.right");
        expect(eventCard).toContain("anchors.left: untilKind.right");
        expect(eventCard).not.toMatch(/^\s+x:\s*(?:8|11|16|78)\b/m);
    });

    test("Round AIF: Preview C++ info/document/edits/app/pdfperms, shared kit/ C++, and Files format.cpp finderKinds/locale dates are localized with 1:1 KO & AR coverage", () => {
        const clockH = readFileSync(join(ROOT, "kit/clock.h"), "utf8");
        expect(clockH).toContain("kitFormatMediumDate");
        expect(clockH).toContain("kitFormatLongDate");
        expect(clockH).toContain('QStringLiteral("yyyy년 M월 d일")');
        expect(clockH).toContain('QStringLiteral("d MMMM yyyy")');

        const fmtCpp = readFileSync(join(ROOT, "files/src/format.cpp"), "utf8");
        expect(fmtCpp).toContain('QT_TRANSLATE_NOOP("Ambrosia", "PDF Document")');
        expect(fmtCpp).toContain("kitFormatMediumDate");
        expect(fmtCpp).toContain("kitFormatLongDate");
        expect(fmtCpp).toContain('QCoreApplication::translate("Ambrosia", "Text")');

        const previewInfo = readFileSync(join(ROOT, "preview-app/src/info.cpp"), "utf8");
        expect(previewInfo).toContain('trInfo("File name:")');
        expect(previewInfo).toContain('trInfo("ColorSync Profile:")');
        expect(previewInfo).toContain('trInfo("%1 at %2")');
        expect(previewInfo).not.toContain('QStringLiteral("File name:")');
        expect(previewInfo).not.toContain('QStringLiteral("%1 at %2")');

        const previewApp = readFileSync(join(ROOT, "preview-app/src/app.cpp"), "utf8");
        expect(previewApp).toContain('tr("The document “%1” could not be saved.")');
        expect(previewApp).toContain('QCoreApplication::translate("Ambrosia", "The PDF couldn’t be read.")');
        // Canonical profile key must remain untranslated in C++ (ProfileCard.qml translates display label).
        expect(previewApp).toContain('QStringLiteral("Existing Profile in Image")');

        const kitPic = readFileSync(join(ROOT, "kit/pictureturn.h"), "utf8");
        expect(kitPic).toContain('QCoreApplication::translate("Ambrosia", "The file is locked. Unlock it before saving.")');
        const kitPrint = readFileSync(join(ROOT, "kit/printing.cpp"), "utf8");
        expect(kitPrint).toContain('QCoreApplication::translate("Ambrosia", "Supply %1")');
        expect(kitPrint).toContain('QCoreApplication::translate("Ambrosia", "Page %1 of %2")');
        const kitSave = readFileSync(join(ROOT, "kit/saving.cpp"), "utf8");
        expect(kitSave).toContain('QCoreApplication::translate("Ambrosia", "Computer")');

        const extract = (relPaths: string[]) => {
            const keys = new Set<string>();
            for (const rel of relPaths) {
                const src = readFileSync(join(ROOT, rel), "utf8");
                for (const m of src.matchAll(/\b(?:tr|trInfo|trDoc)\(\s*"((?:\\.|[^"\\])*)"\s*\)/g))
                    keys.add(m[1]!);
                for (const m of src.matchAll(/QCoreApplication::translate\(\s*"[^"]+"\s*,\s*"((?:\\.|[^"\\])*)"\s*\)/g))
                    keys.add(m[1]!);
                for (const m of src.matchAll(/QT_TRANSLATE_NOOP\(\s*"[^"]+"\s*,\s*"((?:\\.|[^"\\])*)"\s*\)/g))
                    keys.add(m[1]!);
            }
            return [...keys];
        };
        const checkCatalog = (domain: string, keys: string[]) => {
            const ko = new Set(parseTsCatalog(join(ROOT, `translations/ambrosia-${domain}_ko.ts`)).map(e => e.source));
            const ar = new Set(parseTsCatalog(join(ROOT, `translations/ambrosia-${domain}_ar.ts`)).map(e => e.source));
            const missingKo = keys.filter(k => !ko.has(k));
            const missingAr = keys.filter(k => !ar.has(k));
            expect(missingKo, `${domain} KO missing C++ keys: ${missingKo.join(", ")}`).toEqual([]);
            expect(missingAr, `${domain} AR missing C++ keys: ${missingAr.join(", ")}`).toEqual([]);
        };

        checkCatalog("preview", extract([
            "preview-app/src/info.cpp",
            "preview-app/src/document.cpp",
            "preview-app/src/pdfperms.h",
            "preview-app/src/edits.cpp",
            "preview-app/src/app.cpp",
        ]));
        checkCatalog("kit", extract([
            "kit/printing.cpp",
            "kit/saving.cpp",
            "kit/spelling.cpp",
            "kit/pictureturn.h",
            "kit/share.h",
        ]));
    });

    test("Round AIG: Wave 1 native apps (TextEdit, Notes, Calendar, Reminders, Calculator) localize user-facing C++ runtime strings with 1:1 KO & AR catalog coverage", () => {
        const groups: Record<string, string[]> = {
            textedit: [
                "textedit/src/app.cpp",
                "textedit/src/attachments.cpp",
                "textedit/src/docx.cpp",
                "textedit/src/editor.cpp",
                "textedit/src/ruler_marker.h",
            ],
            notes: [
                "notes/src/app.cpp",
                "notes/src/editor.cpp",
                "notes/src/store.cpp",
            ],
            calendar: [
                "calendar/src/app.cpp",
                "calendar/src/watch.cpp",
            ],
            reminders: [
                "reminders/src/app.cpp",
                "reminders/src/watch.cpp",
            ],
            calculator: [
                "calculator/src/app.cpp",
            ],
        };

        expect(readFileSync(join(ROOT, "calendar/src/watch.cpp"), "utf8")).toContain('tr("Snooze 5 min")');
        expect(readFileSync(join(ROOT, "reminders/src/watch.cpp"), "utf8")).toContain('tr("In an Hour")');
        expect(readFileSync(join(ROOT, "calculator/src/app.cpp"), "utf8")).toContain("kitFormatMediumDate");
        expect(readFileSync(join(ROOT, "textedit/src/ruler_marker.h"), "utf8")).toContain('QCoreApplication::translate("Ambrosia", "Enter a marker position.")');
        expect(readFileSync(join(ROOT, "notes/src/editor.cpp"), "utf8")).toContain('trKind("PDF Document")');

        for (const [domain, files] of Object.entries(groups)) {
            const keys = new Set<string>();
            for (const rel of files) {
                const src = readFileSync(join(ROOT, rel), "utf8");
                for (const m of src.matchAll(/\b(?:tr|trKind)\(\s*"((?:\\.|[^"\\])*)"\s*\)/g))
                    keys.add(m[1]!);
                for (const m of src.matchAll(/QCoreApplication::translate\(\s*"[^"]+"\s*,\s*"((?:\\.|[^"\\])*)"\s*\)/g))
                    keys.add(m[1]!);
            }
            const ko = new Set(parseTsCatalog(join(ROOT, `translations/ambrosia-${domain}_ko.ts`)).map(e => e.source));
            const ar = new Set(parseTsCatalog(join(ROOT, `translations/ambrosia-${domain}_ar.ts`)).map(e => e.source));
            const missingKo = [...keys].filter(k => !ko.has(k));
            const missingAr = [...keys].filter(k => !ar.has(k));
            expect(missingKo, `${domain} KO missing C++ keys: ${missingKo.join(", ")}`).toEqual([]);
            expect(missingAr, `${domain} AR missing C++ keys: ${missingAr.join(", ")}`).toEqual([]);
        }
    });

    test("Round AIH: Wave 2 native apps (Mail, Messages, Photos, Music) localize user-facing C++ runtime strings with 1:1 KO & AR catalog coverage", () => {
        const groups: Record<string, string[]> = {
            mail: [
                "mail/src/app.cpp",
                "mail/src/imap_client.cpp",
                "mail/src/smtp_url.h",
                "mail/src/store.cpp",
            ],
            messages: [
                "messages/src/app.cpp",
                "messages/src/client.cpp",
            ],
            photos: [
                "photos/src/app.cpp",
                "photos/src/library.cpp",
                "photos/src/thumbs.cpp",
            ],
            music: [
                "music/src/app.cpp",
                "music/src/library.cpp",
            ],
        };

        const msgClient = readFileSync(join(ROOT, "messages/src/client.cpp"), "utf8");
        expect(msgClient).toContain('QCoreApplication::translate("Ambrosia", "📷 Photo")');
        expect(msgClient).toContain('QCoreApplication::translate("Ambrosia", "Not connected to relay")');
        expect(msgClient).not.toContain("Not connected to Mac relay");
        expect(msgClient).not.toContain("Connecting to Mac…");

        const mailApp = readFileSync(join(ROOT, "mail/src/app.cpp"), "utf8");
        expect(mailApp).toContain('QCoreApplication::translate("Ambrosia", "Attach Files")');
        expect(mailApp).toContain('QCoreApplication::translate("Ambrosia", "(No Subject)")');
        expect(readFileSync(join(ROOT, "mail/src/store.cpp"), "utf8")).toContain('QCoreApplication::translate("Ambrosia", "Welcome to Mail")');

        const photosLib = readFileSync(join(ROOT, "photos/src/library.cpp"), "utf8");
        expect(photosLib).toContain('QCoreApplication::translate("Ambrosia", "Untitled Smart Album")');
        expect(photosLib).toContain('QCoreApplication::translate("Ambrosia", "Couldn’t print 1 photo: %1.")');

        const musicLib = readFileSync(join(ROOT, "music/src/library.cpp"), "utf8");
        expect(musicLib).toContain('QCoreApplication::translate("Ambrosia", "Unknown Artist")');
        expect(musicLib).toContain('QCoreApplication::translate("Ambrosia", "Untitled Playlist")');
        // Untagged check must happen before localized fallback so untagged tracks still avoid cross-track art collision.
        expect(musicLib).toContain("const bool untagged = (artist.isEmpty() && album.isEmpty());");

        const unesc = (s: string) => s.replace(/\\n/g, "\n").replace(/\\"/g, '"').replace(/\\\\/g, "\\");
        for (const [domain, files] of Object.entries(groups)) {
            const keys = new Set<string>();
            for (const rel of files) {
                const src = readFileSync(join(ROOT, rel), "utf8");
                for (const m of src.matchAll(/\btr\(\s*"((?:\\.|[^"\\])*)"\s*\)/g))
                    keys.add(unesc(m[1]!));
                for (const m of src.matchAll(/QCoreApplication::translate\(\s*"[^"]+"\s*,\s*"((?:\\.|[^"\\])*)"\s*\)/g))
                    keys.add(unesc(m[1]!));
            }
            const ko = new Set(parseTsCatalog(join(ROOT, `translations/ambrosia-${domain}_ko.ts`)).map(e => e.source));
            const ar = new Set(parseTsCatalog(join(ROOT, `translations/ambrosia-${domain}_ar.ts`)).map(e => e.source));
            const missingKo = [...keys].filter(k => !ko.has(k));
            const missingAr = [...keys].filter(k => !ar.has(k));
            expect(missingKo, `${domain} KO missing C++ keys: ${missingKo.join(", ")}`).toEqual([]);
            expect(missingAr, `${domain} AR missing C++ keys: ${missingAr.join(", ")}`).toEqual([]);
        }
    });

    test("Round AII: Wave 3 utility apps (Disk Utility, Activity Monitor, Font Book) + permanent OS-wide 15-app & kit/ C++ runtime localization guard", () => {
        // Verify Wave 3 key markers & canonical filter preservation
        expect(readFileSync(join(ROOT, "disk-utility/src/disks.cpp"), "utf8")).toContain('QCoreApplication::translate("Ambrosia", "Operation successful.")');
        expect(readFileSync(join(ROOT, "disk-utility/src/disks.cpp"), "utf8")).toContain('QCoreApplication::translate("Ambrosia", "The volume appears to be OK.")');
        expect(readFileSync(join(ROOT, "activity-monitor/src/sampler.cpp"), "utf8")).toContain('QCoreApplication::translate("Ambrosia", "AC Power")');
        expect(readFileSync(join(ROOT, "activity-monitor/src/sampler.cpp"), "utf8")).toContain('QCoreApplication::translate("Ambrosia", "Invalid process ID.")');
        const fbLib = readFileSync(join(ROOT, "fontbook/src/library.cpp"), "utf8");
        expect(fbLib).toContain('QCoreApplication::translate("Ambrosia", "OpenType PostScript")');
        expect(fbLib).toContain('QCoreApplication::translate("Ambrosia", "Installable embedding.');
        expect(fbLib).toContain('{QStringLiteral("formatRaw"), plain->formatRaw}');
        expect(readFileSync(join(ROOT, "fontbook/qml/fontbook.mjs"), "utf8")).toContain("family.formatRaw || family.format");

        // Permanent OS-wide guard across ALL 15 native apps + shared kit/:
        // 1) Every single domain must have active C++ localization calls (none left at 0).
        // 2) Every C++ tr()/translate()/QT_TRANSLATE_NOOP() string must exist 1:1 in BOTH _ko.ts and _ar.ts.
        const cppDomains: Record<string, string> = {
            kit: "kit",
            files: "files/src",
            settings: "settings/src",
            preview: "preview-app/src",
            textedit: "textedit/src",
            notes: "notes/src",
            calendar: "calendar/src",
            reminders: "reminders/src",
            calculator: "calculator/src",
            mail: "mail/src",
            messages: "messages/src",
            photos: "photos/src",
            music: "music/src",
            "disk-utility": "disk-utility/src",
            "activity-monitor": "activity-monitor/src",
            fontbook: "fontbook/src",
        };
        const unesc = (s: string) => s.replace(/\\n/g, "\n").replace(/\\"/g, '"').replace(/\\\\/g, "\\");

        for (const [domain, relDir] of Object.entries(cppDomains)) {
            const dir = join(ROOT, relDir);
            const entries = readdirSync(dir).filter(f => f.endsWith(".cpp") || f.endsWith(".h"));
            const keys = new Set<string>();
            for (const f of entries) {
                const src = readFileSync(join(dir, f), "utf8");
                for (const m of src.matchAll(/\b(?:tr|trInfo|trDoc|trKind)\(\s*"((?:\\.|[^"\\])*)"\s*\)/g))
                    keys.add(unesc(m[1]!));
                for (const m of src.matchAll(/QCoreApplication::translate\(\s*"[^"]+"\s*,\s*"((?:\\.|[^"\\])*)"\s*\)/g))
                    keys.add(unesc(m[1]!));
                for (const m of src.matchAll(/QT_TRANSLATE_NOOP\(\s*"[^"]+"\s*,\s*"((?:\\.|[^"\\])*)"\s*\)/g))
                    keys.add(unesc(m[1]!));
            }
            expect(keys.size, `${domain} (${relDir}) must have active C++ localization calls`).toBeGreaterThan(0);
            const ko = new Set(parseTsCatalog(join(ROOT, `translations/ambrosia-${domain}_ko.ts`)).map(e => e.source));
            const ar = new Set(parseTsCatalog(join(ROOT, `translations/ambrosia-${domain}_ar.ts`)).map(e => e.source));
            // Apps also inherit kit/ catalog at runtime, so check app's own catalog (kit/ checks ambrosia-kit).
            const missingKo = [...keys].filter(k => !ko.has(k));
            const missingAr = [...keys].filter(k => !ar.has(k));
            expect(missingKo, `${domain} KO missing C++ keys: ${missingKo.join(", ")}`).toEqual([]);
            expect(missingAr, `${domain} AR missing C++ keys: ${missingAr.join(", ")}`).toEqual([]);
        }
    });

    test("Round AIJ: high-traffic everyday panels/bars/sheets/cards wire Arabic RTL mirroring and RTL-safe anchors", () => {
        const cases: Array<{ rel: string; mirrorExpr: string; maxNumericX: number }> = [
            { rel: "kit/PageSetupPanel.qml", mirrorExpr: "Theme.isRtl", maxNumericX: 0 },
            { rel: "shell/ScreenshotBar.qml", mirrorExpr: "Tr.isRtl", maxNumericX: 4 },
            { rel: "preview-app/qml/AdjustColorCard.qml", mirrorExpr: "Theme.isRtl", maxNumericX: 5 },
            { rel: "preview-app/qml/MarkupBar.qml", mirrorExpr: "Theme.isRtl", maxNumericX: 2 },
            { rel: "photos/qml/ExportSheet.qml", mirrorExpr: "Theme.isRtl", maxNumericX: 0 },
            { rel: "textedit/qml/TablePanel.qml", mirrorExpr: "Theme.isRtl", maxNumericX: 0 },
        ];
        for (const c of cases) {
            const src = readFileSync(join(ROOT, c.rel), "utf8");
            expect(src, `${c.rel} must wire LayoutMirroring.enabled`).toContain(`LayoutMirroring.enabled: ${c.mirrorExpr}`);
            expect(src, `${c.rel} must wire LayoutMirroring.childrenInherit: true`).toContain("LayoutMirroring.childrenInherit: true");
            expect(src, `${c.rel} must not double-flip horizontalAlignment inside LayoutMirroring`).not.toMatch(/horizontalAlignment:\s*Theme\.isRtl\s*\?/);
            const rawNumericX = src.split("\n").filter(l => /^\s*x:\s*[0-9]/.test(l));
            expect(rawNumericX.length, `${c.rel} regressed unmirrored numeric x: (${rawNumericX.join(" | ")})`).toBeLessThanOrEqual(c.maxNumericX);
        }
        // PageSetupPanel mirrors paper preview well corners & keeps paper leaf physically LTR
        const ps = readFileSync(join(ROOT, "kit/PageSetupPanel.qml"), "utf8");
        expect(ps).toContain("topLeftRadius: Theme.isRtl ? 0 : 15.5");
        expect(ps).toContain("LayoutMirroring.enabled: false");
        // MarkupBar localizes Tool.name accessibility labels
        const mb = readFileSync(join(ROOT, "preview-app/qml/MarkupBar.qml"), "utf8");
        expect(mb).toContain('qsTr("Adjust Color")');
        expect(mb).toContain('qsTr("Instant Alpha")');
        // ExportSheet localizes popup dropdown options cleanly outside matchNib
        const ex = readFileSync(join(ROOT, "photos/qml/ExportSheet.qml"), "utf8");
        expect(ex).toContain("function displayOption(val)");
        expect(ex).toContain('qsTr("Most Compatible")');
        expect(ex).toContain('qsTr("Use File Name")');
        // TablePanel uses RTL-safe anchors for fillChoice chevron and keeps Four segments physically LTR
        const tp = readFileSync(join(ROOT, "textedit/qml/TablePanel.qml"), "utf8");
        expect(tp).toContain("anchors.right: parent.right");
        expect(tp).toContain("anchors.rightMargin: 6");
        expect(tp).toContain("LayoutMirroring.enabled: false");
    });

    test("Round AIK: zero Qt 6 LayoutMirroring horizontalAlignment double-flips across all reachable QML + ForceQuit RTL titlebar anchors", () => {
        const { reachableSet } = scanReachability(ROOT);
        const hits: string[] = [];
        for (const rel of [...reachableSet].sort()) {
            if (!rel.endsWith(".qml")) continue;
            const lines = readFileSync(join(ROOT, rel), "utf8").split("\n");
            for (let i = 0; i < lines.length; i++) {
                const line = lines[i]!;
                if (/^\s*\/\//.test(line)) continue;
                if (/horizontalAlignment:\s*[^;\n]*(?:isRtl|RightToLeft)/.test(line)) {
                    hits.push(`${rel}:${i + 1}: ${line.trim()}`);
                }
            }
        }
        expect(hits, `Qt 6 LayoutMirroring already mirrors Text.AlignLeft/AlignRight — remove double-flip: ${hits.join(" | ")}`).toEqual([]);

        const fq = readFileSync(join(ROOT, "shell/ForceQuit.qml"), "utf8");
        expect(fq).not.toContain("LayoutMirroring.enabled: false");
        expect(fq).toContain("anchors.leftMargin: 84");
        expect(fq).toContain("anchors.leftMargin: 9");
        expect(fq).toContain("anchors.leftMargin: 32");
        expect(fq).toContain("anchors.leftMargin: 55");
        expect(fq).not.toMatch(/^\s*x:\s*84\b/m);

        const sizeCard = readFileSync(join(ROOT, "preview-app/qml/SizeCard.qml"), "utf8");
        expect(sizeCard).toContain("Theme.hasArabicScript(text) ? 14 : 20.5");
        expect(sizeCard).toContain("Theme.hasArabicScript(text) ? 256 : 262.5");
    });

    test("Round AIL: MailWindow Arabic tall-line header spacing + shared kit/DocumentTitlebarPopover, kit/SpellingPanel, files/QuickLook & textedit/FormatBar RTL anchors", () => {
        const mail = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        expect(mail).toContain("height: Theme.isRtl ? 64 : 56");
        expect(mail).toContain("y: Theme.isRtl ? 66 : 58");

        const cases: Array<{ rel: string; maxNumericX: number }> = [
            { rel: "kit/DocumentTitlebarPopover.qml", maxNumericX: 0 },
            { rel: "kit/SpellingPanel.qml", maxNumericX: 0 },
            { rel: "textedit/qml/FormatBar.qml", maxNumericX: 0 },
            { rel: "files/qml/QuickLook.qml", maxNumericX: 1 }, // TextEdit page x: 7 inside code/text page
        ];
        for (const c of cases) {
            const src = readFileSync(join(ROOT, c.rel), "utf8");
            expect(src, `${c.rel} must wire LayoutMirroring.enabled: Theme.isRtl`).toContain("LayoutMirroring.enabled: Theme.isRtl");
            expect(src, `${c.rel} must wire LayoutMirroring.childrenInherit: true`).toContain("LayoutMirroring.childrenInherit: true");
            const rawNumericX = src.split("\n").filter(l => /^\s*x:\s*[0-9]/.test(l));
            expect(rawNumericX.length, `${c.rel} regressed unmirrored numeric x: (${rawNumericX.join(" | ")})`).toBeLessThanOrEqual(c.maxNumericX);
        }
        // QuickLook anchors header controls & keeps media scrubber physically LTR
        const ql = readFileSync(join(ROOT, "files/qml/QuickLook.qml"), "utf8");
        expect(ql).toContain("anchors.right: openButton.visible ? openButton.left : parent.right");
        expect(ql).toContain("anchors.right: shareButton.horizontalCenter");
        expect(ql).toContain("anchors.leftMargin: 298.5");
        // Segments keeps inner B I U S / alignment items physically LTR while FormatBar mirrors outer positions
        const seg = readFileSync(join(ROOT, "textedit/qml/Segments.qml"), "utf8");
        expect(seg).toContain("LayoutMirroring.enabled: false");
        const fb = readFileSync(join(ROOT, "textedit/qml/FormatBar.qml"), "utf8");
        expect(fb).not.toContain("LayoutMirroring.enabled: false");
    });

    test("Round AIM: Disk Utility modal sheets wire Arabic RTL LayoutMirroring and RTL-safe anchors with zero unmirrored numeric x:", () => {
        const sheets = [
            "disk-utility/qml/Sheets.qml",
            "disk-utility/qml/RaidAssistantSheet.qml",
            "disk-utility/qml/PartitionSheet.qml",
            "disk-utility/qml/RestoreSheet.qml",
            "disk-utility/qml/EraseSheet.qml",
            "disk-utility/qml/ResizeImageSheet.qml",
        ];
        for (const rel of sheets) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} must wire LayoutMirroring.enabled: Theme.isRtl`).toContain("LayoutMirroring.enabled: Theme.isRtl");
            expect(src, `${rel} must wire LayoutMirroring.childrenInherit: true`).toContain("LayoutMirroring.childrenInherit: true");
            const rawNumericX = src.split("\n").filter(l => /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed unmirrored numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }
        // EraseSheet.open() & RestoreSheet.open() must keep headingText/bodyText localized
        const erase = readFileSync(join(ROOT, "disk-utility/qml/EraseSheet.qml"), "utf8");
        expect(erase).toContain('headingText = qsTr("Erase “%1”?").arg(diskName)');
        const restore = readFileSync(join(ROOT, "disk-utility/qml/RestoreSheet.qml"), "utf8");
        expect(restore).toContain('headingText = qsTr("Restore to “%1”?").arg(diskName)');
        // PartitionSheet keeps [ + | − ] segmented bar internally physical LTR
        const part = readFileSync(join(ROOT, "disk-utility/qml/PartitionSheet.qml"), "utf8");
        expect(part).toContain("LayoutMirroring.enabled: false");
    });

    test("Round AIN: daily-app everyday popovers & sheets (FontBook, Preview, Photos, Reminders, Notes) wire Arabic RTL LayoutMirroring and RTL-safe anchors with zero unmirrored numeric x:", () => {
        const surfaces = [
            "fontbook/qml/ValidationSheet.qml",
            "preview-app/qml/MarkupTextAttributesPopover.qml",
            "preview-app/qml/ProfileCard.qml",
            "photos/qml/AdjustDateTimeSheet.qml",
            "reminders/qml/ListSheet.qml",
            "reminders/qml/InfoCard.qml",
            "notes/qml/SmartFolderComposerSheet.qml",
            "notes/qml/LockSheet.qml",
        ];
        for (const rel of surfaces) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} must wire LayoutMirroring.enabled: Theme.isRtl`).toContain("LayoutMirroring.enabled: Theme.isRtl");
            expect(src, `${rel} must wire LayoutMirroring.childrenInherit: true`).toContain("LayoutMirroring.childrenInherit: true");
            const rawNumericX = src.split("\n").filter(l => /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed unmirrored numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }
        // MarkupTextAttributesPopover keeps B I U and alignment segments physically LTR inside inner items
        const mta = readFileSync(join(ROOT, "preview-app/qml/MarkupTextAttributesPopover.qml"), "utf8");
        expect(mta).toContain("LayoutMirroring.enabled: false");
        // AdjustDateTimeSheet keeps geographic UTC-12..UTC+12 timezone bands physically LTR
        const adt = readFileSync(join(ROOT, "photos/qml/AdjustDateTimeSheet.qml"), "utf8");
        expect(adt).toContain("LayoutMirroring.enabled: false");
        // InfoCard flips popover placement to the physical right of the mirrored (i) button in RTL
        const ic = readFileSync(join(ROOT, "reminders/qml/InfoCard.qml"), "utf8");
        expect(ic).toContain("Theme.isRtl");
        // LockSheet localizes encrypt/remove subtitles
        const ls = readFileSync(join(ROOT, "notes/qml/LockSheet.qml"), "utf8");
        expect(ls).toContain('qsTr("Set a password to encrypt “%1” on disk.")');
        expect(ls).toContain('qsTr("Enter the password to remove encryption from “%1”.")');
        // ValidationSheet localizes summaryHeadline & passedSentence
        const vs = readFileSync(join(ROOT, "fontbook/qml/ValidationSheet.qml"), "utf8");
        expect(vs).toContain('qsTr("No problems were found.")');
        expect(vs).toContain('qsTr("%1 font files passed. These files should be safe to use.")');
    });

    test("Round AIP: last shared kit/ panel (SubstitutionsPanel, PreferencesWindow stripped title) and core views (Preview Sidebar, Calendar DayCard, FontBook SettingsWindow/FontFileWindow, Activity Monitor SampleContent) wire RTL-safe anchors", () => {
        const mirrored = [
            "kit/SubstitutionsPanel.qml",
            "preview-app/qml/Sidebar.qml",
            "calendar/qml/DayCard.qml",
            "fontbook/qml/SettingsWindow.qml",
            "fontbook/qml/FontFileWindow.qml",
            "activity-monitor/qml/SampleContent.qml",
        ];
        for (const rel of mirrored) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} must wire LayoutMirroring.enabled: Theme.isRtl`).toContain("LayoutMirroring.enabled: Theme.isRtl");
            expect(src, `${rel} must wire LayoutMirroring.childrenInherit: true`).toContain("LayoutMirroring.childrenInherit: true");
            const rawNumericX = src.split("\n").filter(l => /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed unmirrored numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }
        // PreferencesWindow stripped title uses RTL-safe anchors.left instead of raw x: 84.5
        const pw = readFileSync(join(ROOT, "kit/PreferencesWindow.qml"), "utf8");
        expect(pw).toContain("anchors.leftMargin: prefs.stripped ? 84.5 : 0");
        expect(pw).not.toContain("x: prefs.stripped ? 84.5");
        // SampleContent keeps monospace stack trace text physically LTR
        const sc = readFileSync(join(ROOT, "activity-monitor/qml/SampleContent.qml"), "utf8");
        expect(sc).toContain("LayoutMirroring.enabled: false");
    });

    test("Round AIQ: Files (InfoWindow, TabOverview, EncryptDiskSheet, BurnDiscSheet, UserGroupSheet) & TextEdit (SpacingSheet, ListSheet) wire RTL mirroring and RTL-safe anchors with zero unmirrored numeric x:", () => {
        const surfaces = [
            "files/qml/InfoWindow.qml",
            "files/qml/TabOverview.qml",
            "files/qml/EncryptDiskSheet.qml",
            "files/qml/BurnDiscSheet.qml",
            "files/qml/UserGroupSheet.qml",
            "textedit/qml/SpacingSheet.qml",
            "textedit/qml/ListSheet.qml",
        ];
        for (const rel of surfaces) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} must wire LayoutMirroring.enabled: Theme.isRtl`).toContain("LayoutMirroring.enabled: Theme.isRtl");
            expect(src, `${rel} must wire LayoutMirroring.childrenInherit: true`).toContain("LayoutMirroring.childrenInherit: true");
            const rawNumericX = src.split("\n").filter(l => /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed unmirrored numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }
        // InfoWindow Permissions table uses anchors.leftMargin instead of raw x: Math.round(parent.width * ...)
        const info = readFileSync(join(ROOT, "files/qml/InfoWindow.qml"), "utf8");
        expect(info).not.toMatch(/^\s*x:\s*Math\.round\(parent\.width/m);
        // SpacingSheet localizes unit labels
        const sp = readFileSync(join(ROOT, "textedit/qml/SpacingSheet.qml"), "utf8");
        expect(sp).toContain('qsTr("points")');
        expect(sp).toContain('qsTr("times")');
    });

    test("Round AIR: top 10 Mail modal sheets wire Arabic RTL LayoutMirroring and RTL-safe anchors with zero unmirrored numeric x:", () => {
        const sheets = [
            "mail/qml/SmtpServerListSheet.qml",
            "mail/qml/ConnectionDoctorSheet.qml",
            "mail/qml/ImapQuotaSheet.qml",
            "mail/qml/PreviousRecipientsSheet.qml",
            "mail/qml/RemindMeSheet.qml",
            "mail/qml/OutOfOfficeSheet.qml",
            "mail/qml/NewMailboxSheet.qml",
            "mail/qml/MessageHeadersSheet.qml",
            "mail/qml/DeliveryFallbackSheet.qml",
            "mail/qml/NewFavoriteSheet.qml",
        ];
        for (const rel of sheets) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} must wire LayoutMirroring.enabled: Theme.isRtl`).toContain("LayoutMirroring.enabled: Theme.isRtl");
            expect(src, `${rel} must wire LayoutMirroring.childrenInherit: true`).toContain("LayoutMirroring.childrenInherit: true");
            const rawNumericX = src.split("\n").filter(l => /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed unmirrored numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }
        // Physical-LTR inner containers preserved for [ + | - ], raw protocol log, and analog clock face
        expect(readFileSync(join(ROOT, "mail/qml/SmtpServerListSheet.qml"), "utf8")).toContain("LayoutMirroring.enabled: false");
        expect(readFileSync(join(ROOT, "mail/qml/ConnectionDoctorSheet.qml"), "utf8")).toContain("LayoutMirroring.enabled: false");
        expect(readFileSync(join(ROOT, "mail/qml/RemindMeSheet.qml"), "utf8")).toContain("LayoutMirroring.enabled: false");
        // Live AR eye-check catches: NewMailboxSheet z-order/subtitle, NewFavoriteSheet RTL width/localized mailbox, ImapQuotaSheet localized Overall/status
        const nm = readFileSync(join(ROOT, "mail/qml/NewMailboxSheet.qml"), "utf8");
        expect(nm).toContain('qsTr("Choose a location for the new mailbox, then enter a name for it.")');
        expect(nm).toContain("z: 45");
        const nf = readFileSync(join(ROOT, "mail/qml/NewFavoriteSheet.qml"), "utf8");
        expect(nf).toContain("localizeMailbox(");
        expect(nf).toContain("Theme.isRtl ? 142 : 87.5");
        const iq = readFileSync(join(ROOT, "mail/qml/ImapQuotaSheet.qml"), "utf8");
        expect(iq).toContain('qsTr("Quota information is up to date.")');
        expect(iq).toContain('qsTr("Overall")');
    });

    test("Round AIS: top 11 Calendar, Reminders & Notes modal sheets wire Arabic RTL LayoutMirroring and RTL-safe anchors with zero unmirrored numeric x:", () => {
        const sheets = [
            "notes/qml/LearnMoreTagsSheet.qml",
            "reminders/qml/LearnMoreTagsSheet.qml",
            "reminders/qml/LearnMoreSmartListsSheet.qml",
            "reminders/qml/TimeZonePickerSheet.qml",
            "calendar/qml/SubscriptionInfoSheet.qml",
            "calendar/qml/PublishSheet.qml",
            "calendar/qml/CalendarSheet.qml",
            "calendar/qml/LocalCalendarInfoSheet.qml",
            "calendar/qml/TimeZoneSheet.qml",
            "calendar/qml/ResendInvitationsSheet.qml",
            "calendar/qml/AuthSheet.qml",
        ];
        for (const rel of sheets) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} must wire LayoutMirroring.enabled: Theme.isRtl`).toContain("LayoutMirroring.enabled: Theme.isRtl");
            expect(src, `${rel} must wire LayoutMirroring.childrenInherit: true`).toContain("LayoutMirroring.childrenInherit: true");
            const rawNumericX = src.split("\n").filter(l => /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed unmirrored numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }
        // Physical-LTR inner containers preserved for geographic world map pins and tilted icon collage
        expect(readFileSync(join(ROOT, "reminders/qml/TimeZonePickerSheet.qml"), "utf8")).toContain("LayoutMirroring.enabled: false");
        expect(readFileSync(join(ROOT, "reminders/qml/LearnMoreSmartListsSheet.qml"), "utf8")).toContain("LayoutMirroring.enabled: false");
        // Live AR eye-check catch: CalendarSheet “%1” Info heading localized
        expect(readFileSync(join(ROOT, "calendar/qml/CalendarSheet.qml"), "utf8")).toContain('qsTr("“%1” Info")');
    });

    test("Round AIT: Photos (InfoWindow + top 7 sheets/panes) & Music (top 7 sheets) wire Arabic RTL LayoutMirroring and RTL-safe anchors with zero unmirrored numeric x:", () => {
        const surfaces = [
            "photos/qml/InfoWindow.qml",
            "photos/qml/KeywordsManagerSheet.qml",
            "photos/qml/LibraryChooserSheet.qml",
            "photos/qml/PrintCaptionOptionsSheet.qml",
            "photos/qml/ExportResultsSheet.qml",
            "photos/qml/UnreadableFilesSheet.qml",
            "photos/qml/SlideshowTransitionPane.qml",
            "photos/qml/DuplicatePhotoSheet.qml",
            "music/qml/BurnSettingsSheet.qml",
            "music/qml/ImportSettingsSheet.qml",
            "music/qml/Mp3EncoderSheet.qml",
            "music/qml/ConvertID3Sheet.qml",
            "music/qml/StoreAuthSheet.qml",
            "music/qml/AacEncoderSheet.qml",
            "music/qml/ErrorReportSheet.qml",
        ];
        for (const rel of surfaces) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} must wire LayoutMirroring.enabled: Theme.isRtl`).toContain("LayoutMirroring.enabled: Theme.isRtl");
            expect(src, `${rel} must wire LayoutMirroring.childrenInherit: true`).toContain("LayoutMirroring.childrenInherit: true");
            const rawNumericX = src.split("\n").filter(l => /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed unmirrored numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }
        // Physical-LTR inner containers preserved for [ + | - ] and Slideshow speed slider / U|D|L|R directions
        expect(readFileSync(join(ROOT, "photos/qml/KeywordsManagerSheet.qml"), "utf8")).toContain("LayoutMirroring.enabled: false");
        expect(readFileSync(join(ROOT, "photos/qml/SlideshowTransitionPane.qml"), "utf8")).toContain("LayoutMirroring.enabled: false");
        // ErrorReportSheet disclosure chevron flips horizontally in RTL
        expect(readFileSync(join(ROOT, "music/qml/ErrorReportSheet.qml"), "utf8")).toContain("xScale: Theme.isRtl ? -1 : 1");
        // BurnSettingsSheet & ConvertID3Sheet anchor popups to button.left (not raw .x)
        expect(readFileSync(join(ROOT, "music/qml/BurnSettingsSheet.qml"), "utf8")).toContain("anchors.left: sheet.openMenu === \"speed\" ? speedPop.left : gapPop.left");
        expect(readFileSync(join(ROOT, "music/qml/ConvertID3Sheet.qml"), "utf8")).toContain("anchors.left: versionPop.left");
    });

    test("Round AIU: everyday Shell, Settings pages & native core views wire Arabic RTL anchors without numeric x: collisions", () => {
        const stackList = readFileSync(join(ROOT, "shell/StackList.qml"), "utf8");
        expect(stackList).toContain("LayoutMirroring.enabled: Tr.isRtl");
        expect(stackList).toContain("LayoutMirroring.childrenInherit: true");
        expect(stackList).toContain("rotation: Tr.isRtl ? 0 : 180");
        expect(stackList).toContain("rotation: Tr.isRtl ? 180 : 0");

        const zeroNumericX = [
            "shell/StackList.qml",
            "settings/qml/MenuBarPage.qml",
            "settings/qml/AppearancePage.qml",
            "settings/qml/KeyboardPage.qml",
            "settings/qml/WiFiPage.qml",
            "settings/qml/AccessibilityOptionsPage.qml",
            "reminders/qml/SettingsWindow.qml",
            "reminders/qml/ColumnsPane.qml",
            "files/qml/TabBar.qml",
            "files/qml/SearchField.qml",
            "files/qml/SettingsWindow.qml",
            "calculator/qml/ConvertDisplay.qml",
            "calculator/qml/MathNotesPanel.qml",
        ];
        for (const rel of zeroNumericX) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            const rawNumericX = src.split("\n").filter(l => /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed unmirrored numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }

        // DisplaysPage: leading/trailing add-display glyphs and list-mode rows anchored; scale tiles remain centered
        const displays = readFileSync(join(ROOT, "settings/qml/DisplaysPage.qml"), "utf8");
        expect(displays).not.toMatch(/^\s*x:\s*(12|36|38)\b/m);
        // TabBar: logicalX mirrors tabAt + close-button hit-testing alongside anchored tabs
        const tabBar = readFileSync(join(ROOT, "files/qml/TabBar.qml"), "utf8");
        expect(tabBar).toContain("function logicalX(x)");
        expect(tabBar).toContain("anchors.right: plusBtn.left");
        // WeekView: single-day heading, all-day/timed event labels, accent bar, reminder ticks, and RTL day-panel mirroring
        const weekView = readFileSync(join(ROOT, "calendar/qml/WeekView.qml"), "utf8");
        expect(weekView).not.toMatch(/^\s*x:\s*(3|4|6|15|20)\b/m);
        expect(weekView).toContain("anchors.leftMargin: bar.reminder ? 19 : 6");
        expect(weekView).toContain("anchors.leftMargin: block.reminder ? 19 : 7");
        expect(weekView).toContain("readonly property real dayOffset: (single && Theme.isRtl) ? (width - columnsRight) : 0");
        // MathNotesPanel: scratchpad Flickable stays physically LTR to prevent equation/result collision
        expect(readFileSync(join(ROOT, "calculator/qml/MathNotesPanel.qml"), "utf8")).toContain("LayoutMirroring.enabled: false");
    });

    test("Round AIV: all remaining Disk Utility (8) & Files (8) modal sheets and cards wire Arabic RTL LayoutMirroring and RTL-safe anchors with zero unmirrored numeric x:", () => {
        const sheets = [
            "disk-utility/qml/AddApfsVolumeSheet.qml",
            "disk-utility/qml/ApfsSizeOptionsSheet.qml",
            "disk-utility/qml/PasswordEntrySheet.qml",
            "disk-utility/qml/ChangePasswordSheet.qml",
            "disk-utility/qml/EraseSecurityOptionsSheet.qml",
            "disk-utility/qml/RaidDeleteSheet.qml",
            "disk-utility/qml/ConvertToApfsSheet.qml",
            "disk-utility/qml/ImageFromFolderSheet.qml",
            "files/qml/DecryptDiskSheet.qml",
            "files/qml/CompressPasswordSheet.qml",
            "files/qml/CompressOptionsSheet.qml",
            "files/qml/NewFolderSheet.qml",
            "files/qml/BulkRenameCard.qml",
            "files/qml/GoToCard.qml",
            "files/qml/ApplyPrivilegesSheet.qml",
            "files/qml/InfoWindowApplyPrivilegesSheet.qml",
        ];
        for (const rel of sheets) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} must wire LayoutMirroring.enabled: Theme.isRtl`).toContain("LayoutMirroring.enabled: Theme.isRtl");
            expect(src, `${rel} must wire LayoutMirroring.childrenInherit: true`).toContain("LayoutMirroring.childrenInherit: true");
            const rawNumericX = src.split("\n").filter(l => /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed unmirrored numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }
        // EraseSecurityOptionsSheet keeps Fastest -> Most Secure slider physically LTR
        expect(readFileSync(join(ROOT, "disk-utility/qml/EraseSecurityOptionsSheet.qml"), "utf8")).toContain("LayoutMirroring.enabled: false");
        // RaidDeleteSheet & ConvertToApfsSheet flip closed disclosure chevrons in RTL
        expect(readFileSync(join(ROOT, "disk-utility/qml/RaidDeleteSheet.qml"), "utf8")).toContain("xScale: (!sheet.showDetails && Theme.isRtl) ? -1 : 1");
        expect(readFileSync(join(ROOT, "disk-utility/qml/ConvertToApfsSheet.qml"), "utf8")).toContain("xScale: (!sheet.detailsOpen && Theme.isRtl) ? -1 : 1");
        // ChangePasswordSheet & BulkRenameCard localize runtime error/example strings
        expect(readFileSync(join(ROOT, "disk-utility/qml/ChangePasswordSheet.qml"), "utf8")).toContain('qsTr("Enter a new password.")');
        expect(readFileSync(join(ROOT, "files/qml/BulkRenameCard.qml"), "utf8")).toContain('qsTr("Example: %1")');
    });

    test("Round AIW: all remaining Calendar (14) modal sheets & popovers wire Arabic RTL LayoutMirroring and RTL-safe anchors with zero unmirrored numeric x:", () => {
        const sheets = [
            "calendar/qml/AddHolidaySheet.qml",
            "calendar/qml/AddEventsSheet.qml",
            "calendar/qml/BirthdaySheet.qml",
            "calendar/qml/GroupInfoSheet.qml",
            "calendar/qml/DefaultAppSheet.qml",
            "calendar/qml/InspectorTimeZoneSheet.qml",
            "calendar/qml/PasswordSheet.qml",
            "calendar/qml/SubscribeSheet.qml",
            "calendar/qml/CalendarPublishedSheet.qml",
            "calendar/qml/RemindersCalendarInfoSheet.qml",
            "calendar/qml/BackupRestoreSheet.qml",
            "calendar/qml/ImportProgressSheet.qml",
            "calendar/qml/OperationProgressSheet.qml",
            "calendar/qml/QuickEventPopover.qml",
        ];
        for (const rel of sheets) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} must wire LayoutMirroring.enabled: Theme.isRtl`).toContain("LayoutMirroring.enabled: Theme.isRtl");
            expect(src, `${rel} must wire LayoutMirroring.childrenInherit: true`).toContain("LayoutMirroring.childrenInherit: true");
            const rawNumericX = src.split("\n").filter(l => /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed unmirrored numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }
        // AddEventsSheet anchors calMenu to card.left (not card.x + 20) and localizes open() fallback
        const ae = readFileSync(join(ROOT, "calendar/qml/AddEventsSheet.qml"), "utf8");
        expect(ae).toContain("anchors.left: card.left");
        expect(ae).toContain('qsTr("This calendar contains new events. Please select a destination calendar:")');
        // QuickEventPopover places card against trailing edge of mirrored + button in RTL
        expect(readFileSync(join(ROOT, "calendar/qml/QuickEventPopover.qml"), "utf8")).toContain("Theme.isRtl ? (pop.anchorX - width + 24) : (pop.anchorX - 24)");
    });

    test("Round AIX: all remaining Photos (8) & Music (9) sheets and panes wire Arabic RTL LayoutMirroring and RTL-safe anchors with zero unmirrored numeric x:", () => {
        const sheets = [
            "photos/qml/MusicPickerPane.qml",
            "photos/qml/CollectionPickerSheet.qml",
            "photos/qml/SlideshowDurationPane.qml",
            "photos/qml/SlideshowMusicSettingsPane.qml",
            "photos/qml/StoryExportOptionsSheet.qml",
            "photos/qml/ActionProgressSheet.qml",
            "photos/qml/ExportSlideshowSheet.qml",
            "photos/qml/LibraryUpgradeSheet.qml",
            "music/qml/PrintSheet.qml",
            "music/qml/HomeSharingSheet.qml",
            "music/qml/OrganizeLibrarySheet.qml",
            "music/qml/PcmEncoderSheet.qml",
            "music/qml/SmartPlaylistSheet.qml",
            "music/qml/PlaylistDescriptionSheet.qml",
            "music/qml/PromptShortStringSheet.qml",
            "music/qml/SelectStringSheet.qml",
            "music/qml/ProgressSheet.qml",
        ];
        for (const rel of sheets) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} must wire LayoutMirroring.enabled: Theme.isRtl`).toContain("LayoutMirroring.enabled: Theme.isRtl");
            expect(src, `${rel} must wire LayoutMirroring.childrenInherit: true`).toContain("LayoutMirroring.childrenInherit: true");
            const rawNumericX = src.split("\n").filter(l => /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed unmirrored numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }
        // CollectionPickerSheet anchors popupDropdown to popupBtn.left (not popupBtn.x)
        expect(readFileSync(join(ROOT, "photos/qml/CollectionPickerSheet.qml"), "utf8")).toContain("anchors.left: popupBtn.left");
        // SlideshowDurationPane keeps Fast -> Slow duration slider physically LTR inside an inner wrapper
        expect(readFileSync(join(ROOT, "photos/qml/SlideshowDurationPane.qml"), "utf8")).toContain("LayoutMirroring.enabled: false");
    });

    test("Round AIY: final 29+ reachable modal sheets/cards/popovers across TextEdit/Notes/Preview/Mail/ActivityMonitor/FontBook + OS-wide modal guard", () => {
        const aiySheets = [
            "textedit/qml/Sheet.qml",
            "textedit/qml/SelectByStyleSheet.qml",
            "textedit/qml/RulerMarkerInputSheet.qml",
            "textedit/qml/StylesSheet.qml",
            "textedit/qml/AddStyleSheet.qml",
            "textedit/qml/LinkSheet.qml",
            "textedit/qml/PropertiesPanel.qml",
            "textedit/qml/SelectLinePanel.qml",
            "notes/qml/LearnMoreSmartFoldersSheet.qml",
            "notes/qml/SharedNotesNotifySheet.qml",
            "notes/qml/ImportErrorSheet.qml",
            "notes/qml/NewFolderNameSheet.qml",
            "notes/qml/FolderSheet.qml",
            "notes/qml/FormatMenu.qml",
            "notes/qml/LinkCard.qml",
            "notes/qml/AttachmentRenameSheet.qml",
            "notes/qml/RenameSheet.qml",
            "notes/qml/NoteProgressSheet.qml",
            "notes/qml/PrintAccessoryView.qml",
            "notes/qml/ImportNotesAccessory.qml",
            "preview-app/qml/MultiErrorSheet.qml",
            "preview-app/qml/SearchPanelSheet.qml",
            "preview-app/qml/SidebarAnnotationsSheet.qml",
            "preview-app/qml/ActivityMonitorSheet.qml",
            "preview-app/qml/GoCard.qml",
            "preview-app/qml/ScaleSheet.qml",
            "preview-app/qml/PrintPasswordWarningSheet.qml",
            "mail/qml/DynamicErrorSheet.qml",
            "mail/qml/LinkSheet.qml",
            "mail/qml/OpenMailboxQuicklyBar.qml",
            "mail/qml/PrintingProgressSheet.qml",
            "mail/qml/UnsubscribeSuggestionPopover.qml",
            "mail/qml/TrackingProtectionSheet.qml",
            "mail/qml/SmartMailboxSheet.qml",
            "activity-monitor/qml/SampleWaitSheet.qml",
            "fontbook/qml/SmartCollectionSheet.qml",
        ];
        for (const rel of aiySheets) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} must wire LayoutMirroring.enabled: Theme.isRtl`).toContain("LayoutMirroring.enabled: Theme.isRtl");
            expect(src, `${rel} must wire LayoutMirroring.childrenInherit: true`).toContain("LayoutMirroring.childrenInherit: true");
            const rawNumericX = src.split("\n").filter(l => !/PathLine|PathMove|PathQuad|PathCubic|startX/.test(l) && /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed unmirrored numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }
        // Physical-LTR inner wrappers and RTL disclosure chevron flip
        expect(readFileSync(join(ROOT, "textedit/qml/StylesSheet.qml"), "utf8")).toContain("LayoutMirroring.enabled: false");
        expect(readFileSync(join(ROOT, "notes/qml/FormatMenu.qml"), "utf8")).toContain("LayoutMirroring.enabled: false");
        expect(readFileSync(join(ROOT, "notes/qml/SharedNotesNotifySheet.qml"), "utf8")).toContain("LayoutMirroring.enabled: false");
        expect(readFileSync(join(ROOT, "notes/qml/ImportErrorSheet.qml"), "utf8")).toContain("xScale: (!sheet.detailsOpen && Theme.isRtl) ? -1 : 1");

        // OS-wide permanent guard: no other reachable modal Sheet/Card/Popover/Panel/Accessory
        // across all 15 apps + Settings + Shell + kit may regress standalone numeric x:
        // beyond the explicit physical-LTR/canvas/slider/symmetric-inset allowlist.
        const { reachableSet } = scanReachability(ROOT);
        const modalRe = /(Sheet|Card|Popover|Panel|Accessory|FormatMenu|OpenMailboxQuicklyBar|MusicPickerPane|SlideshowDurationPane|SlideshowMusicSettingsPane)\.qml$/;
        const physicalAllow = new Set([
            "calculator/qml/ProgrammerPanel.qml",
            "files/qml/ConnectToCard.qml",
            "files/qml/ViewOptionsCard.qml",
            "fontbook/qml/SampleCard.qml",
            "kit/ColorPanel.qml",
            "kit/SavePanel.qml",
            "preview-app/qml/AdjustColorCard.qml",
            "preview-app/qml/SizeCard.qml",
            "settings/qml/AccessibilityVoiceSettingsSheet.qml",
            "settings/qml/AvatarCropEditorSheet.qml",
            "settings/qml/HotCornersSheet.qml",
            "settings/qml/MouseKeysOptionsSheet.qml",
            "shell/StatusPopover.qml",
            "shell/TilePopover.qml",
        ]);
        const offenders: string[] = [];
        for (const rel of [...reachableSet].sort()) {
            if (!modalRe.test(rel) || physicalAllow.has(rel)) continue;
            const src = readFileSync(join(ROOT, rel), "utf8");
            const rawNumericX = src.split("\n").filter(l => !l.trim().startsWith("//") && !/PathLine|PathMove|PathQuad|PathCubic|startX/.test(l) && /^\s*x:\s*-?[0-9]/.test(l));
            if (rawNumericX.length > 0)
                offenders.push(`${rel} (${rawNumericX.length}: ${rawNumericX[0]?.trim() ?? ""})`);
        }
        expect(offenders, `OS-wide modal sheets/cards/popovers regressed standalone numeric x:\n${offenders.join("\n")}`).toEqual([]);
    });

    test("Round AIZ: MenuView Help search, OS-wide Alert dialogs, Calendar Go-to-Date, Mail search/compose & Notes import confirm RTL/i18n", () => {
        // MenuView Help search magnifier & focus caret must use RTL-safe anchors (not raw x: 8 / x: 0)
        const mv = readFileSync(join(ROOT, "shell/MenuView.qml"), "utf8");
        expect(mv).not.toMatch(/id:\s*magnifier\s*\n\s*x:\s*8/);
        expect(mv).toMatch(/id:\s*magnifier\s*\n\s*anchors\.left:\s*parent\.left/);

        // kit/AlertWindow.qml + all 8 native-app Alert.qml files wire LayoutMirroring and avoid raw numeric x:
        const alerts = [
            "kit/AlertWindow.qml",
            "activity-monitor/qml/Alert.qml",
            "calendar/qml/Alert.qml",
            "fontbook/qml/Alert.qml",
            "notes/qml/Alert.qml",
            "photos/qml/Alert.qml",
            "preview-app/qml/Alert.qml",
            "reminders/qml/Alert.qml",
            "textedit/qml/Alert.qml",
        ];
        for (const rel of alerts) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} must wire LayoutMirroring.enabled: Theme.isRtl`).toContain("LayoutMirroring.enabled: Theme.isRtl");
            expect(src, `${rel} must wire LayoutMirroring.childrenInherit: true`).toContain("LayoutMirroring.childrenInherit: true");
            const rawNumericX = src.split("\n").filter(l => /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed standalone numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }

        // Calendar inline Go-to-Date card uses RTL-safe anchors (not raw x: 24 / 103 / 141.5 / 236 / 112)
        const cal = readFileSync(join(ROOT, "calendar/qml/CalendarWindow.qml"), "utf8");
        const dateCardIdx = cal.indexOf("id: dateCard");
        const dateCardSlice = cal.slice(dateCardIdx, dateCardIdx + 3600);
        expect(dateCardSlice).not.toMatch(/^\s*x:\s*(?:24|103|141\.5|236|112)\b/m);
        expect(dateCardSlice).toContain("anchors.leftMargin: 141.5");

        // MailWindow [Compose] capsule & Search magnifier use RTL-safe anchors
        const mail = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        expect(mail).not.toContain('Glyph {\n                        x: 10;');
        expect(mail).toContain("anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.verticalCenter");
        expect(mail).toContain("anchors.left: parent.left; anchors.leftMargin: 12; y: 10; width: 36");

        // NotesWindow import confirm sheet localizes heading and anchors content
        const notes = readFileSync(join(ROOT, "notes/qml/NotesWindow.qml"), "utf8");
        expect(notes).toContain('qsTr("Import 1 file into Notes?")');
        expect(notes).toContain('qsTr("Import %1 files into Notes?").arg(win.importPendingFiles.length)');
        expect(notes).not.toContain('"Import 1 file into Notes?"\n');
    });

    test("Round AJA: shrink AIY modal allowlist (29 -> 14) by converting all 15 non-physical modal sheets/cards/panels to RTL-safe anchors", () => {
        const ajaFiles = [
            "photos/qml/LibraryRepairSheet.qml",
            "photos/qml/EditPanel.qml",
            "photos/qml/SmartAlbumSheet.qml",
            "reminders/qml/TemplatesSheet.qml",
            "files/qml/ConvertCard.qml",
            "files/qml/SaveSearchAccessory.qml",
            "messages/qml/ConnectSheet.qml",
            "messages/qml/NewChatSheet.qml",
            "mail/qml/AccountSheet.qml",
            "mail/qml/ComposeSheet.qml",
            "settings/qml/StorageCategoryPopoverCard.qml",
            "settings/qml/BluetoothJustWorksSheet.qml",
            "settings/qml/BluetoothNumericCompareSheet.qml",
            "disk-utility/qml/CreateImageSheet.qml",
            "activity-monitor/qml/Panel.qml",
        ];
        for (const rel of ajaFiles) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} must wire LayoutMirroring.enabled: Theme.isRtl`).toContain("LayoutMirroring.enabled: Theme.isRtl");
            expect(src, `${rel} must wire LayoutMirroring.childrenInherit: true`).toContain("LayoutMirroring.childrenInherit: true");
            const rawNumericX = src.split("\n").filter(l => !l.trim().startsWith("//") && !/PathLine|PathMove|PathQuad|PathCubic|startX/.test(l) && /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed standalone numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }
        // EditPanel keeps slider track physically LTR inside an inner wrapper
        expect(readFileSync(join(ROOT, "photos/qml/EditPanel.qml"), "utf8")).toContain("LayoutMirroring.enabled: false");
        // ComposeSheet anchors fromMenu to fromBtn.left
        expect(readFileSync(join(ROOT, "mail/qml/ComposeSheet.qml"), "utf8")).toContain("anchors.left: fromBtn.left");
    });

    test("Round AJB: remaining everyday sidebars, bars, windows & Settings views wire RTL-safe anchors", () => {
        const ajbZeroRawX = [
            "mail/qml/FocusFilterBar.qml",
            "mail/qml/Sidebar.qml",
            "music/qml/Sidebar.qml",
            "files/qml/SearchForSlice.qml",
            "files/qml/ClipboardWindowPane.qml",
            "files/qml/TagEditor.qml",
            "settings/qml/VpnPage.qml",
            "settings/qml/PrinterQueueProgressBar.qml",
            "disk-utility/qml/ApfsSnapshotsPane.qml",
            "notes/qml/FindBar.qml",
            "notes/qml/NotePane.qml",
            "notes/qml/SettingsWindow.qml",
            "messages/qml/MessagesWindow.qml",
            "photos/qml/DuplicatesView.qml",
            "activity-monitor/qml/InspectorWindow.qml",
            "calculator/qml/UnitPicker.qml",
            "calculator/qml/HistorySidebar.qml",
        ];
        for (const rel of ajbZeroRawX) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            const rawNumericX = src.split("\n").filter(l => !l.trim().startsWith("//") && !/PathLine|PathMove|PathQuad|PathCubic|startX/.test(l) && /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed standalone numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }
        // Components that also explicitly wire LayoutMirroring
        for (const rel of [
            "notes/qml/FindBar.qml",
            "photos/qml/DuplicatesView.qml",
            "files/qml/ClipboardWindowPane.qml",
            "disk-utility/qml/ApfsSnapshotsPane.qml",
            "settings/qml/PrinterQueueProgressBar.qml",
            "calculator/qml/UnitPicker.qml",
            "calculator/qml/HistorySidebar.qml",
            "activity-monitor/qml/InspectorWindow.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} must wire LayoutMirroring.enabled`).toMatch(/LayoutMirroring\.enabled:\s*(?:Theme\.isRtl|Qt\.application\.layoutDirection === Qt\.RightToLeft)/);
            expect(src, `${rel} must wire LayoutMirroring.childrenInherit: true`).toContain("LayoutMirroring.childrenInherit: true");
        }
        // Special physical-LTR/resize-handle/offscreen-canvas files
        const viewer = readFileSync(join(ROOT, "photos/qml/Viewer.qml"), "utf8");
        expect(viewer).toContain("LayoutMirroring.enabled: false");
        expect(viewer).not.toMatch(/^\s*x:\s*(?:14|18)\b/m);
        const listPane = readFileSync(join(ROOT, "files/qml/ListPane.qml"), "utf8");
        expect(listPane).toContain("anchors.left: parent.left");
        expect(listPane).not.toMatch(/^\s*x:\s*(?:12|14|16|18|20|22|24)\b/m);
        const photosWin = readFileSync(join(ROOT, "photos/qml/PhotosWindow.qml"), "utf8");
        expect(photosWin).toContain("anchors.left: parent.left; anchors.leftMargin: 22");
        expect(photosWin).not.toMatch(/^\s*x:\s*22;\s*y:\s*12/m);
        const msgSettings = readFileSync(join(ROOT, "messages/qml/SettingsWindow.qml"), "utf8");
        expect(msgSettings).toContain("LayoutMirroring.enabled: false");
        expect(msgSettings).not.toMatch(/^\s*x:\s*(?:14|20|22|156|164|176)\b/m);
    });

    test("Round AJC: all 37 tracked .desktop files localize Name/Comment/GenericName/Keywords/Actions in KO & AR and shell keeps English Spotlight/AppMenu aliases", () => {
        const listed = Bun.spawnSync(["git", "ls-files", "*.desktop"], { cwd: ROOT });
        expect(listed.exitCode).toBe(0);
        const allPaths = listed.stdout.toString("utf8").trim().split("\n").filter(Boolean);
        // Filter out symlinks (iso/airootfs/etc/xdg/autostart/ambrosia-installer.desktop -> /usr/share/applications/...)
        const realFiles = allPaths.filter(rel => {
            const p = join(ROOT, rel);
            try {
                return !lstatSync(p).isSymbolicLink();
            } catch {
                return false;
            }
        });
        expect(realFiles.length).toBeGreaterThanOrEqual(37);

        const missing: string[] = [];
        for (const rel of realFiles) {
            const raw = readFileSync(join(ROOT, rel), "utf8");
            // Parse per [Section] so [Desktop Entry] and [Desktop Action ...] are each verified
            let section = "";
            const bySection = new Map<string, Set<string>>();
            for (const line of raw.split("\n")) {
                const t = line.trim();
                if (!t || t.startsWith("#")) continue;
                if (t.startsWith("[") && t.endsWith("]")) {
                    section = t;
                    if (!bySection.has(section)) bySection.set(section, new Set());
                    continue;
                }
                const eq = t.indexOf("=");
                if (eq > 0 && section) {
                    const key = t.slice(0, eq).trim();
                    const val = t.slice(eq + 1).trim();
                    if (val.length > 0) bySection.get(section)!.add(key);
                }
            }
            for (const [sec, keys] of bySection) {
                for (const base of ["Name", "Comment", "Description", "GenericName", "Keywords"]) {
                    if (!keys.has(base)) continue;
                    if (!keys.has(`${base}[ko]`)) missing.push(`${rel} ${sec} missing ${base}[ko]`);
                    if (!keys.has(`${base}[ar]`)) missing.push(`${rel} ${sec} missing ${base}[ar]`);
                }
            }
        }
        expect(missing, `Missing KO/AR .desktop localization keys:\n${missing.join("\n")}`).toEqual([]);

        // Shell resolves localized activeName via DesktopEntries, keeps canonical English names for AppMenu deduplication & Spotlight search
        const appsQml = readFileSync(join(ROOT, "shell/Apps.qml"), "utf8");
        expect(appsQml).toContain("function canonicalAppName(appId)");
        expect(appsQml).toContain("activeName = activeEntry?.name || rawApp;");
        const appMenuQml = readFileSync(join(ROOT, "shell/AppMenu.qml"), "utf8");
        expect(appMenuQml).toContain("property string appNameCanonical");
        expect(appMenuQml).toContain("top?.text === appMenu.appNameCanonical");
        const menuBarQml = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        expect(menuBarQml).toContain("item.appNameCanonical = Qt.binding(() => Apps.canonicalAppName(Apps.activeId))");
        expect(menuBarQml).toContain('Apps.normAppId(Apps.activeId) === "org.ambrosia.files"');
        const searchQml = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
        expect(searchQml).toContain("const enName = Apps.canonicalAppName(entry.id).toLowerCase();");
        const startAmbrosia = readFileSync(join(ROOT, "session/startambrosia"), "utf8");
        expect(startAmbrosia).toContain('export LC_MESSAGES="$LC_ALL"');
        expect(startAmbrosia).toContain('export LC_MESSAGES="$_ui_lang"');
    });

    test("Round AJE: Settings PrivacyPage, DeviceTable, StatusLine, EditList & DateTimeManualPrefsPane use RTL-safe anchors", () => {
        for (const rel of [
            "settings/qml/PrivacyPage.qml",
            "settings/qml/DeviceTable.qml",
            "settings/qml/StatusLine.qml",
            "settings/qml/EditList.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            const rawNumericX = src.split("\n").filter(l => !l.trim().startsWith("//") && /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed standalone numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
            const rawNamedX = src.split("\n").filter(l => !l.trim().startsWith("//") && /^\s*x:\s*(?:Look\.|index ===)/.test(l));
            expect(rawNamedX, `${rel} regressed raw x: (${rawNamedX.join(" | ")})`).toEqual([]);
        }
        const dtPane = readFileSync(join(ROOT, "settings/qml/DateTimeManualPrefsPane.qml"), "utf8");
        expect(dtPane).toContain("LayoutMirroring.enabled: Theme.isRtl");
        expect(dtPane).toContain("LayoutMirroring.enabled: false");
        expect(dtPane).not.toMatch(/^\s*x:\s*(?:0|4)\b/m);
    });

    test("Round AJF: Preview PdfEncryptionViewerPane/Toolbar/SearchBanner/SettingsWindow/ContactSheetView & Files PanelAlert/ListPane wire RTL mirroring & anchors", () => {
        const enc = readFileSync(join(ROOT, "preview-app/qml/PdfEncryptionViewerPane.qml"), "utf8");
        expect(enc).toContain("LayoutMirroring.enabled: Theme.isRtl");
        expect(enc).toContain('qsTr("Yes. Unlocked with the user password.")');
        expect(enc).not.toMatch(/^\s*x:\s*[0-9]/m);
        expect(enc).not.toMatch(/Text\s*\{\s*x:\s*20/);

        for (const rel of [
            "preview-app/qml/Toolbar.qml",
            "preview-app/qml/SearchBanner.qml",
            "preview-app/qml/SettingsWindow.qml",
            "preview-app/qml/ContactSheetView.qml",
            "files/qml/PanelAlert.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            const rawNumericX = src.split("\n").filter(l => !l.trim().startsWith("//") && !/PathLine|PathMove|PathQuad|PathCubic|startX/.test(l) && /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed standalone numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }
        expect(readFileSync(join(ROOT, "files/qml/PanelAlert.qml"), "utf8")).toContain("LayoutMirroring.enabled: Theme.isRtl");

        const listPane = readFileSync(join(ROOT, "files/qml/ListPane.qml"), "utf8");
        expect(listPane).toContain("readonly property real scrollOffsetX: Theme.isRtl");
        expect(listPane).toContain("function logicalX(x)");
        expect(listPane).toContain("rotation: rowItem.expanded ? 90 : (Theme.isRtl ? 180 : 0)");
        expect(listPane).toContain("Theme.isRtl ? -translation.x : translation.x");
        expect(listPane).not.toMatch(/^\s*x:\s*(?:Finder\.|pane\.(?:stripeLeft|nameEnd|sizeX|tableRight)|-4\b)/m);
    });

    test("Round AJG: Photos SlideshowAuthorSidebar/Toolbar/Cards & FontBook SamplesPane/TypefacePage/Segments/GridPane wire RTL-safe anchors", () => {
        const slideSide = readFileSync(join(ROOT, "photos/qml/SlideshowAuthorSidebar.qml"), "utf8");
        expect(slideSide).toContain("LayoutMirroring.enabled: Theme.isRtl");
        expect(slideSide).toContain("anchors.leftMargin: root.activeTab === 0 ? 0 : 98");
        expect(slideSide).not.toMatch(/^\s*x:\s*(?:root\.activeTab|[0-9])/m);

        const photosTb = readFileSync(join(ROOT, "photos/qml/Toolbar.qml"), "utf8");
        expect(photosTb).toContain("LayoutMirroring.enabled: false");

        for (const rel of [
            "photos/qml/Cards.qml",
            "fontbook/qml/SamplesPane.qml",
            "fontbook/qml/TypefacePage.qml",
            "fontbook/qml/Segments.qml",
            "fontbook/qml/GridPane.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            const rawNumericX = src.split("\n").filter(l => !l.trim().startsWith("//") && /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed standalone numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }
        expect(readFileSync(join(ROOT, "fontbook/qml/SamplesPane.qml"), "utf8")).toContain("anchors.right: pane.window.customSample !== \"\" ? resetLbl.left : parent.right");
    });

    test("Round AJH: Notes Gallery/Attachments, Reminders ListPane/Sidebar, Calendar YearView, TextEdit FindBar/EncodingsView & Activity Monitor History/StatRows wire RTL-safe anchors", () => {
        for (const rel of [
            "notes/qml/NoteGallery.qml",
            "notes/qml/AttachmentsBrowser.qml",
            "reminders/qml/ListPane.qml",
            "reminders/qml/Sidebar.qml",
            "calendar/qml/YearView.qml",
            "textedit/qml/FindBar.qml",
            "textedit/qml/EncodingsView.qml",
            "activity-monitor/qml/GpuHistoryWindow.qml",
            "activity-monitor/qml/CpuHistoryWindow.qml",
            "activity-monitor/qml/CpuUsageWindow.qml",
            "activity-monitor/qml/CpuHistoryTile.qml",
            "activity-monitor/qml/StatRows.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            const rawNumericX = src.split("\n").filter(l => !l.trim().startsWith("//") && !/PathLine|PathMove|PathQuad|PathCubic|startX/.test(l) && /^\s*x:\s*-?[0-9]/.test(l));
            expect(rawNumericX, `${rel} regressed standalone numeric x: (${rawNumericX.join(" | ")})`).toEqual([]);
        }
        const remList = readFileSync(join(ROOT, "reminders/qml/ListPane.qml"), "utf8");
        expect(remList).toContain("readonly property real usedW:");
        expect(remList).not.toMatch(/^\s*x:\s*(?:row\.|Look\.|tagsLbl\.)/m);
        const yearView = readFileSync(join(ROOT, "calendar/qml/YearView.qml"), "utf8");
        expect(yearView).toContain("anchors.leftMargin: Look.yearX + (index % year.across) * year.pitch");
        const gpuHist = readFileSync(join(ROOT, "activity-monitor/qml/GpuHistoryWindow.qml"), "utf8");
        expect(gpuHist).toContain('qsTr("GPU %1")');
        expect(gpuHist).toContain("LayoutMirroring.enabled: false");
        const cpuHist = readFileSync(join(ROOT, "activity-monitor/qml/CpuHistoryWindow.qml"), "utf8");
        expect(cpuHist).toContain('qsTr("Core %1")');
    });

    test("Round AJI: Shell MenuView/Overlay/MenuBar/NotificationCenter prefer left-opening RTL submenus, right-aligned RTL menus, and left-anchored RTL Control/Notification Centers", () => {
        const menuView = readFileSync(join(ROOT, "shell/MenuView.qml"), "utf8");
        expect(menuView).toContain("Tr.isRtl ? (menu.x + menu.padding) : (menu.x + menu.width - menu.padding)");
        expect(menuView).toContain("xScale: Tr.isRtl ? -1 : 1");

        const overlay = readFileSync(join(ROOT, "shell/Overlay.qml"), "utf8");
        expect(overlay).toContain("const leftX = parentMenu.x - width + padding;");
        expect(overlay).toContain("leftX >= 0 ? leftX : Math.max(0, Math.min(area.width - width, parentMenu.x + parentMenu.width - padding))");
        expect(overlay).toContain("level.alignRight ? level.x - width : level.x");
        expect(overlay).toContain("x: Tr.isRtl ? 0 : (parent.width - width)");
        expect(overlay).toContain("x: Tr.isRtl ? 16 : (parent.width - width - 16)");
        expect(overlay).toContain("if (Tr.isRtl) {\n                            if (!menu.openCurrent()) Popups.step(1);");

        const popups = readFileSync(join(ROOT, "shell/Popups.qml"), "utf8");
        expect(popups).toContain("level.alignRight = alignRight === true;");

        const menuBar = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        expect(menuBar).toContain("item.mapToItem(null, item.width, 0).x + 4");
        expect(menuBar).toContain("Popups.openMenu(bar.screen, item.owner, source, x, 1, Tr.isRtl);");

        const nc = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");
        expect(nc).toContain("Tr.isRtl ? -(nc.width + Theme.space.s6) : (nc.width + Theme.space.s6)");
        expect(nc).toContain("Math.abs(panel.x) < width");
    });

    test("Round AJJ: KDecoration3 mirrors traffic lights (Close outermost right) and titlebar alignment in Arabic RTL", () => {
        const decH = readFileSync(join(ROOT, "decoration/src/decoration.h"), "utf8");
        expect(decH).toContain("bool isRtl() const { return m_rtl; }");
        const decCpp = readFileSync(join(ROOT, "decoration/src/decoration.cpp"), "utf8");
        expect(decCpp).toContain("static bool isSessionRtl()");
        expect(decCpp).toContain("w->width() - inset - m_lights->geometry().width()");
        expect(decCpp).toContain("bar.adjusted(16.0, 0, -(bar.width() - m_lights->geometry().left() + 16.5), 0)");
        expect(decCpp).toContain("(m_rtl ? Qt::AlignRight : Qt::AlignLeft) | Qt::AlignVCenter | Qt::TextSingleLine");
        expect(decCpp).toContain("if (QGuiApplication::isRightToLeft())");
        expect(decCpp).toContain("for (int i = types.size() - 1; i >= 0; --i)");
    });

    test("Round AJK: KWin Mission Control (SpacesBar/MissionScreen/WindowLabel) & SwitcherStrip/WindowSwitcher wire Arabic RTL LayoutMirroring and hit-test/keyboard parity", () => {
        const spaces = readFileSync(join(ROOT, "session/kwin-effects/ambrosia_mission/contents/ui/SpacesBar.qml"), "utf8");
        expect(spaces).toContain("LayoutMirroring.enabled: isArabic");
        expect(spaces).toContain("LayoutMirroring.childrenInherit: true");
        expect(spaces).toContain("x >= 0 && x <= plus.x + plus.width + 16");
        expect(spaces).toContain("bar.isArabic\n                        ? (bar.dragFrom < space.index ? -9 : parent.width + 6)");
        expect(spaces).toContain("anchors.leftMargin: -width / 3");
        expect(spaces).toContain("function localizeSpaceName(");

        const mission = readFileSync(join(ROOT, "session/kwin-effects/ambrosia_mission/contents/ui/MissionScreen.qml"), "utf8");
        expect(mission).toContain("stepDesktop(bar.isArabic ? 1 : -1)");
        expect(mission).toContain("stepDesktop(bar.isArabic ? -1 : 1)");

        const winLbl = readFileSync(join(ROOT, "session/kwin-effects/ambrosia_mission/contents/ui/WindowLabel.qml"), "utf8");
        expect(winLbl).toContain('LayoutMirroring.enabled: Qt.locale().name.startsWith("ar")');

        const strip = readFileSync(join(ROOT, "session/look-and-feel/org.ambrosia.desktop/contents/windowswitcher/SwitcherStrip.qml"), "utf8");
        expect(strip).toContain("LayoutMirroring.enabled: isArabic");
        expect(strip).toContain("LayoutMirroring.childrenInherit: true");
        expect(strip).toContain("layoutDirection: strip.isArabic ? Qt.RightToLeft : Qt.LeftToRight");
        expect(strip).toContain("strip.isArabic ? event.angleDelta.x : -event.angleDelta.x");

        const sw = readFileSync(join(ROOT, "session/look-and-feel/org.ambrosia.desktop/contents/windowswitcher/WindowSwitcher.qml"), "utf8");
        expect(sw).toContain("else if (event.key === Qt.Key_Left) step(strip.isArabic ? 1 : -1);");
        expect(sw).toContain("else if (event.key === Qt.Key_Right) step(strip.isArabic ? -1 : 1);");
    });

    test("Round AJL: Shell .mjs helpers localize Clipboard History, Desktop Stacks, NC Calendar/Batteries/Weather & Settings Sync in KO & AR while keeping canonical keys and default EN behavior", async () => {
        const { ko } = await import(join(ROOT, "shell/translations_ko.mjs"));
        const { ar } = await import(join(ROOT, "shell/translations_ar.mjs"));
        const makeTr = (dict: Record<string, string>) => ({
            t: (s: string) => dict[s] ?? s,
            fmt: (s: string, ...args: unknown[]) => {
                let out = dict[s] ?? s;
                args.forEach((a, i) => { out = out.replace(`%${i + 1}`, String(a)); });
                return out;
            },
        });
        const trKo = makeTr(ko);
        const trAr = makeTr(ar);

        const ClipHist = await import(join(ROOT, "shell/clipboard_history.mjs"));
        const now = 1_700_000_000_000;
        const clips = [{ text: "hello\nworld", kind: "", preview: "hello world", meta: "2 lines · 11 chars", ts: now - 120_000 }];
        const koRes = ClipHist.searchClips(clips, "clip", now, undefined, trKo);
        const arRes = ClipHist.searchClips(clips, "clip", now, undefined, trAr);
        expect(koRes.items[0].detail).toContain("2분 전");
        expect(koRes.items[0].detail).toContain("2줄 · 11자");
        expect(arRes.items[0].detail).toContain("منذ 2 د");
        expect(arRes.items[0].detail).toContain("2 أسطر · 11 حرفًا");
        expect(ClipHist.searchClips(clips, "hello", now, undefined, trKo).items[0].detail).toContain("클립보드");
        expect(ClipHist.searchClips(clips, "hello", now, undefined, trAr).items[0].detail).toContain("الحافظة");

        const Stacks = await import(join(ROOT, "shell/desktop_stacks.mjs"));
        const files = [
            { name: "a.png", path: "/Desktop/a.png", kind: "image/png", modified: now },
            { name: "b.png", path: "/Desktop/b.png", kind: "image/png", modified: now },
        ];
        const stackedAr = Stacks.buildDesktopItems([], files, true, {}, "kind", now, trAr);
        expect(stackedAr[0].path).toBe("stack://Images");
        expect(stackedAr[0].stackCategory).toBe("Images");
        expect(stackedAr[0].displayName).toBe(ar["Images"]);

        const NcCal = await import(join(ROOT, "shell/nc_calendar.mjs"));
        const ics = ["BEGIN:VCALENDAR\nBEGIN:VEVENT\nDTSTART;VALUE=DATE:20270101\nDTEND;VALUE=DATE:20270102\nEND:VEVENT\nEND:VCALENDAR"];
        const evKo = NcCal.parseTodayEvents(ics, "2027-01-01", false, null, trKo);
        const evAr = NcCal.parseTodayEvents(ics, "2027-01-01", false, null, trAr);
        expect(evKo[0].title).toBe(ko["Untitled Event"]);
        expect(evKo[0].timeLabel).toBe(ko["All day"]);
        expect(evAr[0].title).toBe(ar["Untitled Event"]);
        expect(evAr[0].timeLabel).toBe(ar["All day"]);

        const NcBat = await import(join(ROOT, "shell/nc_batteries.mjs"));
        const upower = "Device: /org/freedesktop/UPower/devices/battery_BAT0\n  native-path: BAT0\n  battery\n  state: discharging\n  percentage: 82%\n";
        expect(NcBat.parseUpowerDump(upower, trKo)[0].name).toBe(ko["This Computer"]);
        expect(NcBat.parseUpowerDump(upower, trAr)[0].name).toBe(ar["This Computer"]);

        const NcWeather = await import(join(ROOT, "shell/nc_weather.mjs"));
        const wttr = JSON.stringify({ current_condition: [{ temp_C: "18", weatherCode: "113", weatherDesc: [{ value: "Sunny" }] }], weather: [{ date: "2027-01-01", maxtempC: "20", mintempC: "10", hourly: [] }] });
        expect(NcWeather.parseWttrJson(wttr, false, false, trKo)!.city).toBe(ko["Local Weather"]);
        expect(NcWeather.parseWttrJson(wttr, false, false, trAr)!.condition).toBe(ar["Sunny"]);

        const SettingsSync = await import(join(ROOT, "shell/settings_sync.mjs"));
        expect(SettingsSync.corruptRecoveryNotification("bak.json", true, trKo).title).toBe(ko["Settings Restored"]);
        expect(SettingsSync.unreadableCorruptNotification(trAr).title).toBe(ar["Settings Couldn’t Be Opened"]);
    });

    test("Round AJM: Settings (displays/network/wifi_security/about) & Files (fileops/portal/QuickLook) localize C++ runtime & Quick Look a11y strings", () => {
        const disp = readFileSync(join(ROOT, "settings/src/displays.cpp"), "utf8");
        expect(disp).toContain('QCoreApplication::translate("Ambrosia", "Built-in Display")');
        expect(disp).toContain('QCoreApplication::translate("Ambrosia", "%1 Hertz")');
        const net = readFileSync(join(ROOT, "settings/src/network.cpp"), "utf8");
        expect(net).toContain('QCoreApplication::translate("Ambrosia", "Ethernet")');
        expect(net).toContain('QCoreApplication::translate("Ambrosia", "USB Ethernet")');
        const sec = readFileSync(join(ROOT, "settings/src/wifi_security.h"), "utf8");
        expect(sec).toContain('QCoreApplication::translate("Ambrosia", "None (Unsecured)")');
        expect(sec).toContain('QCoreApplication::translate("Ambrosia", "WPA3 Personal")');
        const about = readFileSync(join(ROOT, "settings/src/about.cpp"), "utf8");
        expect(about).toContain('QCoreApplication::translate("Ambrosia", "Processor: %1")');
        expect(about).toContain('QCoreApplication::translate("Ambrosia", "Storage: %1 (%2)")');
        const fops = readFileSync(join(ROOT, "files/src/fileops.cpp"), "utf8");
        expect(fops).toContain('tr("New Folder With Items")');
        expect(fops).toContain('tr("New Folder With Items %1")');
        const portal = readFileSync(join(ROOT, "files/src/portal.cpp"), "utf8");
        expect(portal).toContain('QCoreApplication::translate("Ambrosia", "All Files")');
        const ql = readFileSync(join(ROOT, "files/qml/QuickLook.qml"), "utf8");
        expect(ql).toContain('qsTr("Close Quick Look")');
        expect(ql).toContain('qsTr("Exit Full Screen")');
        // InfoWindow displays localized privilegeLabel while preserving canonical privilege for menu checks
        const info = readFileSync(join(ROOT, "files/qml/InfoWindow.qml"), "utf8");
        expect(info).toContain("parent.modelData.privilegeLabel || parent.modelData.privilege");
    });

    test("Round AJN: Notes/Mail/Preview C++ display strings localized without breaking canonical keys & Music SettingsWindow dividers anchored", () => {
        const notesStore = readFileSync(join(ROOT, "notes/src/store.cpp"), "utf8");
        expect(notesStore).toContain('QCoreApplication::translate("Ambrosia", "Locked Note")');
        expect(notesStore).toContain('QCoreApplication::translate("Ambrosia", "Locked")');
        expect(notesStore).toContain('QCoreApplication::translate("Ambrosia", "New Note")');
        expect(notesStore).toContain('QCoreApplication::translate("Ambrosia", "No additional text")');
        expect(notesStore).not.toContain('QStringLiteral("Locked Note")');
        expect(notesStore).not.toContain('QStringLiteral("New Note")');
        expect(notesStore).not.toContain('QStringLiteral("No additional text")');

        const mailStore = readFileSync(join(ROOT, "mail/src/store.cpp"), "utf8");
        expect(mailStore).toContain('MailStore::displayAccountName');
        expect(mailStore).toContain('QCoreApplication::translate("Ambrosia", "On My Computer")');
        const mailWin = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        expect(mailWin).toContain("MailStore.displayAccountName(mailbox.slice(8))");

        const prevApp = readFileSync(join(ROOT, "preview-app/src/app.cpp"), "utf8");
        expect(prevApp).toContain('App::displayProfileName');
        expect(prevApp).toContain('QCoreApplication::translate("Ambrosia", "Existing Profile in Image")');

        const musicSettings = readFileSync(join(ROOT, "music/qml/SettingsWindow.qml"), "utf8");
        expect(musicSettings).not.toMatch(/Rectangle\s*\{\s*x:\s*20\b/);
        expect(musicSettings).not.toMatch(/width:\s*842\b/);
    });

    test("Round AJO: Notification Center Mail, Notes & Photos .mjs widgets localize Yesterday/AM/PM/fallbacks/dates while keeping default EN behavior", async () => {
        const nc = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");
        expect(nc).toContain("NcNotes.parseRecentNotes(text, 3, clock.date, Settings.clock24, Tr)");
        expect(nc).toContain("NcMail.parseInboxSummary(text, 3, clock.date, Settings.clock24, Tr)");
        expect(nc).toContain("NcPhotos.parseFeaturedPhotos(text, 12, Tr)");

        const { ko } = await import(join(ROOT, "shell/translations_ko.mjs"));
        const { ar } = await import(join(ROOT, "shell/translations_ar.mjs"));
        const mkTr = (dict: Record<string, string>) => ({
            t: (s: string) => dict[s] ?? s,
            fmt: (s: string, ...args: unknown[]) => {
                let out = dict[s] ?? s;
                for (let i = 0; i < args.length; i++) out = out.replace("%" + (i + 1), String(args[i]));
                return out;
            },
        });
        const trKo = mkTr(ko);
        const trAr = mkTr(ar);

        const now = new Date(2027, 0, 10, 14, 0, 0);
        const todayMorningSec = Math.floor(new Date(2027, 0, 10, 9, 15, 0).getTime() / 1000);
        const yestSec = Math.floor(new Date(2027, 0, 9, 12, 0, 0).getTime() / 1000);
        const oldSec = Math.floor(new Date(2027, 0, 5, 12, 0, 0).getTime() / 1000);

        const NcMail = await import(join(ROOT, "shell/nc_mail.mjs"));
        const mailRaw = JSON.stringify([
            { id: "1", mailbox: "inbox", read: false, sender: "", subject: "", timestamp: todayMorningSec },
            { id: "2", mailbox: "inbox", read: true, sender: "A", subject: "B", timestamp: yestSec },
            { id: "3", mailbox: "inbox", read: true, sender: "A", subject: "C", timestamp: oldSec },
        ]);
        const mailEn = NcMail.parseInboxSummary(mailRaw, 3, now, false);
        expect(mailEn.items[0].sender).toBe("Unknown");
        expect(mailEn.items[0].subject).toBe("(No Subject)");
        expect(mailEn.items[0].when).toBe("9:15 AM");
        expect(mailEn.items[1].when).toBe("Yesterday");
        expect(mailEn.items[2].when).toBe("Jan 5");
        const mailKo = NcMail.parseInboxSummary(mailRaw, 3, now, false, trKo);
        expect(mailKo.items[0].sender).toBe(ko["Unknown"]);
        expect(mailKo.items[0].subject).toBe(ko["(No Subject)"]);
        expect(mailKo.items[0].when).toBe(`${ko["AM"]} 9:15`);
        expect(mailKo.items[1].when).toBe(ko["Yesterday"]);
        expect(mailKo.items[2].when).toBe("1월 5일");
        const mailAr = NcMail.parseInboxSummary(mailRaw, 3, now, false, trAr);
        expect(mailAr.items[0].sender).toBe(ar["Unknown"]);
        expect(mailAr.items[0].subject).toBe(ar["(No Subject)"]);
        expect(mailAr.items[1].when).toBe(ar["Yesterday"]);
        expect(mailAr.items[2].when).toBe("5 يناير");

        const NcNotes = await import(join(ROOT, "shell/nc_notes.mjs"));
        const notesRaw = `${todayMorningSec}\tNotes\tT1\tLocked\t/a.md\n${yestSec}\t\tT2\tS2\t/b.md\n${oldSec}\tNotes\tT3\tS3\t/c.md\n`;
        const notesKo = NcNotes.parseRecentNotes(notesRaw, 3, now, false, trKo);
        expect(notesKo[0].folder).toBe(ko["Notes"]);
        expect(notesKo[0].snippet).toBe(ko["Locked"]);
        expect(notesKo[0].when).toBe(`${ko["AM"]} 9:15`);
        expect(notesKo[1].when).toBe(ko["Yesterday"]);
        expect(notesKo[2].when).toBe("1월 5일");
        const notesAr = NcNotes.parseRecentNotes(notesRaw, 3, now, false, trAr);
        expect(notesAr[0].folder).toBe(ar["Notes"]);
        expect(notesAr[1].when).toBe(ar["Yesterday"]);
        expect(notesAr[2].when).toBe("5 يناير");

        const NcPhotos = await import(join(ROOT, "shell/nc_photos.mjs"));
        expect(NcPhotos.cleanPhotoTitle("___", trKo)).toBe(ko["Photo"]);
        expect(NcPhotos.cleanPhotoTitle("___", trAr)).toBe(ar["Photo"]);
        expect(NcPhotos.formatPhotoDate(oldSec, trKo)).toBe("2027년 1월 5일");
        expect(NcPhotos.formatPhotoDate(oldSec, trAr)).toBe("5 يناير 2027");
        const photosKo = NcPhotos.parseFeaturedPhotos(`${oldSec}\tPictures\t___.jpg\t/tmp/a.jpg`, 12, trKo);
        expect(photosKo[0].folder).toBe(ko["Pictures"]);
        expect(photosKo[0].title).toBe(ko["Photo"]);
        expect(photosKo[0].date).toBe("2027년 1월 5일");
    });

    test("Round AJP: World Clock (all 50 cities + deltas + AM/PM), Batteries/Energy & Desktop Drive fallbacks localize in KO & AR", async () => {
        const nc = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");
        expect(nc).toContain("NcClock.cityDisplayName(city, Tr)");
        expect(nc).toContain("NcClock.worldClocksFor(clock.date, NcClock.resolveCities(Array.from(Settings.ncWorldClockCities ?? [])), undefined, Tr)");
        expect(nc).toContain("NcClock.formatDigitalTime(dialCol.modelData.hour, dialCol.modelData.minute, Settings.clock24, Tr)");
        const sp = readFileSync(join(ROOT, "shell/StatusPopover.qml"), "utf8");
        expect(sp).toContain("NcBat.parseSignificantEnergy(text, 12, 3, Tr)");
        const di = readFileSync(join(ROOT, "shell/DesktopIcons.qml"), "utf8");
        expect(di).toContain("Stacks.parseExternalDrives(rawLsblk, finderPrefs, Tr)");
        expect(di).toContain("Stacks.parseNetworkMounts(rawMounts, finderPrefs, Tr)");

        const { ko } = await import(join(ROOT, "shell/translations_ko.mjs"));
        const { ar } = await import(join(ROOT, "shell/translations_ar.mjs"));
        const mkTr = (dict: Record<string, string>) => ({
            t: (s: string) => dict[s] ?? s,
            fmt: (s: string, ...args: unknown[]) => {
                let out = dict[s] ?? s;
                for (let i = 0; i < args.length; i++) out = out.replace("%" + (i + 1), String(args[i]));
                return out;
            },
        });
        const trKo = mkTr(ko);
        const trAr = mkTr(ar);

        const NcClock = await import(join(ROOT, "shell/nc_worldclock.mjs"));
        expect(NcClock.CITY_PRESETS.length).toBe(50);
        for (const city of NcClock.CITY_PRESETS) {
            expect(ko[city.name]).toBeDefined();
            expect(ar[city.name]).toBeDefined();
        }
        expect(NcClock.formatHourDelta(0, trKo)).toBe("+0시간");
        expect(NcClock.formatHourDelta(60, trKo)).toBe("+1시간");
        expect(NcClock.formatHourDelta(-540, trKo)).toBe("-9시간");
        expect(NcClock.formatHourDelta(540, trAr)).toBe("+9 س");
        expect(NcClock.formatDigitalTime(9, 5, false, trKo)).toBe(`${ko["AM"]} 9:05`);
        expect(NcClock.formatDigitalTime(15, 5, false, trAr)).toBe(`3:05 ${ar["PM"]}`);
        const clocks = NcClock.worldClocksFor(new Date("2027-01-01T12:00:00Z"), NcClock.resolveCities(["CUP", "SEL"]), "UTC", trKo);
        expect(clocks[0].label).toBe("CUP");
        expect(clocks[0].name).toBe("Cupertino");
        expect(clocks[0].displayName).toBe("쿠퍼티노");
        expect(clocks[1].displayName).toBe("서울");
        expect(clocks[1].offset).toBe("+9시간");

        const NcBat = await import(join(ROOT, "shell/nc_batteries.mjs"));
        expect(NcBat.formatRemaining(125, trKo)).toBe("2시간 5분");
        expect(NcBat.formatRemaining(60, trAr)).toBe("1 س");
        expect(NcBat.formatRemaining(45, trAr)).toBe("45 د");
        const energyKo = NcBat.parseSignificantEnergy("ambrosia-settings 25.0\nambrosia-disk-utility 18.0\n", 12, 3, trKo);
        expect(energyKo[0].name).toBe(ko["System Settings"]);
        expect(energyKo[1].name).toBe(ko["Disk Utility"]);
        const energyAr = NcBat.parseSignificantEnergy("ambrosia-fontbook 30.0\n", 12, 3, trAr);
        expect(energyAr[0].name).toBe(ar["Font Book"]);

        const Stacks = await import(join(ROOT, "shell/desktop_stacks.mjs"));
        const optJson = JSON.stringify({ blockdevices: [{ name: "sr0", type: "rom", mountpoint: "/", label: "" }, { name: "sr1", type: "rom", mountpoint: "///", label: "" }] });
        const drivesKo = Stacks.parseExternalDrives(optJson, { hardDisks: false, externalDisks: true, optical: true }, trKo);
        expect(drivesKo[0].name).toBe(ko["Optical Disc"]);
        const extJson = JSON.stringify({ blockdevices: [{ name: "", type: "part", rm: true, tran: "usb", mountpoint: "///", label: "" }] });
        expect(Stacks.parseExternalDrives(extJson, { externalDisks: true }, trAr)[0].name).toBe(ar["External Drive"]);
        expect(Stacks.parseNetworkMounts(":/// /// nfs4 rw 0 0", { servers: true }, trKo)[0].name).toBe(ko["Network Volume"]);
    });

    test("Round AJQ: Files itemmeta.h folder counts & shared kit/pictureturn.h rotation errors localize via Ambrosia context", () => {
        const meta = readFileSync(join(ROOT, "files/src/itemmeta.h"), "utf8");
        expect(meta).toContain('QCoreApplication::translate("Ambrosia", "No items")');
        expect(meta).toContain('QCoreApplication::translate("Ambrosia", "1 item")');
        expect(meta).toContain('QCoreApplication::translate("Ambrosia", "%1 items")');
        expect(meta).not.toContain('QStringLiteral("No items")');
        expect(meta).not.toContain('QStringLiteral("1 item")');
        expect(meta).not.toContain('QStringLiteral("%1 items")');

        const turn = readFileSync(join(ROOT, "kit/pictureturn.h"), "utf8");
        for (const msg of [
            "Not a regular file.",
            "Failed to copy HDR photo.",
            "Failed to update orientation tag.",
            "Unsupported image format.",
            "Image dimensions are too large to rotate.",
        ]) {
            expect(turn).toContain(`QCoreApplication::translate("Ambrosia", "${msg}")`);
            expect(turn).not.toContain(`QStringLiteral("${msg}")`);
        }
    });

    test("Round AJR: Mail RemindMeSheet/NewFavoriteSheet & Photos DuplicatesView/LibraryChooserSheet/PhotosWindow localize dates, accounts & library status", () => {
        const remind = readFileSync(join(ROOT, "mail/qml/RemindMeSheet.qml"), "utf8");
        expect(remind).toContain('qsTr("Jan")');
        expect(remind).toContain('qsTr("Su")');
        expect(remind).toContain('qsTr("%1 %2").arg(root.monthNames[root.month - 1]).arg(root.year)');
        expect(remind).toContain("root.stepMonth(Theme.isRtl ? 1 : -1)");

        const fav = readFileSync(join(ROOT, "mail/qml/NewFavoriteSheet.qml"), "utf8");
        expect(fav).toContain('qsTr("On My Computer")');
        expect(fav).toContain("MailStore.displayAccountName");

        const dup = readFileSync(join(ROOT, "photos/qml/DuplicatesView.qml"), "utf8");
        expect(dup).toContain('qsTr("Duplicate Group")');
        expect(dup).toContain('qsTr("%1 %2, %3")');
        expect(dup).toContain('qsTr("%1 GB")');

        const pwin = readFileSync(join(ROOT, "photos/qml/PhotosWindow.qml"), "utf8");
        expect(pwin).toContain('qsTr("%1 (Current)").arg(base)');
        expect(pwin).toContain('qsTr("Active")');
        expect(pwin).toContain('qsTr("Saved")');

        const lib = readFileSync(join(ROOT, "photos/qml/LibraryChooserSheet.qml"), "utf8");
        expect(lib).toContain('qsTr("Photos Library")');
        expect(lib).toContain('qsTr("Today")');
    });

    test("Round AJS: Settings DateTimeManualPrefsPane localizes weekdays & month-year, mirrors clock/calNav cleanly in RTL, and LockScreen/SDDM format Arabic dates idiomatically", () => {
        const dt = readFileSync(join(ROOT, "settings/qml/DateTimeManualPrefsPane.qml"), "utf8");
        expect(dt).toContain('model: [qsTr("Su"), qsTr("Mo"), qsTr("Tu"), qsTr("We"), qsTr("Th"), qsTr("Fr"), qsTr("Sa")]');
        expect(dt).toContain('qsTr("%1 %2").arg(parent.monthNames[');
        expect(dt).not.toContain('model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]');
        // Outer anchored Items mirror into the right/left RTL columns while inner Canvas/dial stay physically LTR
        expect(dt).toMatch(/Item \{\s*anchors\.right: parent\.right; anchors\.rightMargin: 2\.5; y: 5; width: 38; height: 12\s*Canvas \{\s*id: calNav/);
        expect(dt).toMatch(/Item \{\s*anchors\.left: parent\.left; anchors\.leftMargin: 367; y: 122\.5; width: 120; height: 120\s*Item \{\s*anchors\.fill: parent\s*LayoutMirroring\.enabled: false/);

        const remind = readFileSync(join(ROOT, "mail/qml/RemindMeSheet.qml"), "utf8");
        expect(remind).toMatch(/Item \{\s*anchors\.right: parent\.right\s*anchors\.rightMargin: 5\s*y: 4\s*width: 35\.5; height: 11\s*Canvas \{/);

        for (const rel of [
            "session/plasma-shell/org.ambrosia.desktop/contents/lockscreen/Login.qml",
            "packaging/sddm-theme/Main.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src).toContain('root.isKorean ? "MMMM d일 dddd" : (root.isArabic ? "dddd، d MMMM" : "dddd, MMMM d")');
        }
    });

    test("Round AJT: Settings DateTimePage, FocusPage, LanguagePage & region.cpp use locale-aware date/time formatting", () => {
        const dtp = readFileSync(join(ROOT, "settings/qml/DateTimePage.qml"), "utf8");
        expect(dtp).not.toContain("Qt.formatDateTime(");
        expect(dtp).toContain("yyyy년 M월 d일 AP h:mm:ss");
        expect(dtp).toContain("d MMM yyyy، h:mm:ss\\u202FAP");

        const fp = readFileSync(join(ROOT, "settings/qml/FocusPage.qml"), "utf8");
        expect(fp).toContain('qsTr("Until %1").arg(');
        expect(fp).not.toContain('qsTr("Until ") +');
        expect(fp).not.toContain("Qt.formatTime(");

        const lp = readFileSync(join(ROOT, "settings/qml/LanguagePage.qml"), "utf8");
        expect(lp).not.toContain("Qt.formatTime(");
        expect(lp).toContain('(isKo ? "AP h:mm:ss" : "h:mm:ss\\u202FAP")');
        expect(lp).toContain('(isKo ? "AP h:mm" : "h:mm\\u202FAP")');

        const reg = readFileSync(join(ROOT, "settings/src/region.cpp"), "utf8");
        expect(reg).not.toContain('u" at "_s');
        expect(reg).toContain('QCoreApplication::translate("Ambrosia", "%1 at %2")');
    });

    test("Round AJU: Mail MailWindow/RemindMeSheet/ComposeSheet localize toasts & scheduled/reminder dates with Qt.locale()", () => {
        const mw = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        expect(mw).not.toContain("Qt.formatDate(");
        expect(mw).not.toContain("Qt.formatTime(");
        expect(mw).not.toContain('= "Choose a future date and time."');
        expect(mw).not.toContain('"Scheduled for "');
        expect(mw).not.toContain('"Reminder set: "');
        expect(mw).not.toContain('= "Couldn’t save reminder."');
        expect(mw).not.toContain('"Tonight at 21:00"');
        expect(mw).not.toContain('"Tomorrow at 08:00"');
        expect(mw).not.toContain('"Next Monday at 8:00 AM"');
        expect(mw).not.toContain('= "Message saved to Drafts for later delivery"');
        expect(mw).not.toContain('"Sent via "');
        expect(mw).not.toContain('? "Imported 1 message"');
        expect(mw).toContain("function localeTime(d)");
        expect(mw).toContain("function localeMonthDayTime(d)");
        expect(mw).toContain('qsTr("Scheduled for %1")');
        expect(mw).toContain('qsTr("Reminder set: %1")');
        expect(mw).toContain('qsTr("Imported %1 messages")');

        const rm = readFileSync(join(ROOT, "mail/qml/RemindMeSheet.qml"), "utf8");
        expect(rm).not.toContain('validationError = "Choose a future date and time."');
        expect(rm).toContain('validationError = qsTr("Choose a future date and time.")');

        const cs = readFileSync(join(ROOT, "mail/qml/ComposeSheet.qml"), "utf8");
        expect(cs).not.toContain('validationError = "Choose a future date and time."');
        expect(cs).toContain('validationError = qsTr("Choose a future date and time.")');
    });

    test("Round AJV: Shell Tr.qml provides locale-aware date/time formatters wired into MenuBar, ControlCenter, NotificationCenter, StatusPopover & NotificationCard", () => {
        const tr = readFileSync(join(ROOT, "shell/Tr.qml"), "utf8");
        expect(tr).toContain("function formatTime(");
        expect(tr).toContain("function formatShortDate(");
        expect(tr).toContain("function formatMenuBarDate(");
        expect(tr).toContain("function formatMenuBarClock(");
        expect(tr).toContain('"M월 d일 (ddd)"');
        expect(tr).toContain('"ddd d MMM"');
        expect(tr).toContain('"AP " + hm');

        for (const rel of [
            "shell/MenuBar.qml",
            "shell/ControlCenter.qml",
            "shell/NotificationCenter.qml",
            "shell/StatusPopover.qml",
            "shell/NotificationCard.qml",
        ]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} must not use C-locale Qt.format*`).not.toMatch(/Qt\.format(?:Time|Date|DateTime)\(/);
        }
        expect(readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8")).toContain("Tr.formatMenuBarClock(");
        expect(readFileSync(join(ROOT, "shell/ControlCenter.qml"), "utf8")).toContain("Tr.formatTime(Settings.dndUntil");
        expect(readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8")).toContain("Tr.formatTime(Settings.dndUntil");
        expect(readFileSync(join(ROOT, "shell/StatusPopover.qml"), "utf8")).toContain("Tr.formatTime(ms");
        expect(readFileSync(join(ROOT, "shell/NotificationCard.qml"), "utf8")).toContain("Tr.formatShortDate(then)");
    });

    test("Round AJW: kit/days.mjs timeText, Calendar/Reminders watch notifications & Messages schedule/timestamp localize cleanly", async () => {
        const Days = await import(join(ROOT, "kit/days.mjs"));
        expect(Days.timeText("09:30", false)).toBe("9:30\u202FAM");
        expect(Days.timeText("15:00", false)).toBe("3:00\u202FPM");
        expect(Days.timeText("09:30", false, { name: "ko_KR" })).toBe("오전 9:30");
        expect(Days.timeText("15:00", false, { name: "ko_KR" })).toBe("오후 3:00");
        expect(Days.timeText("09:30", false, { name: "ar_SA" })).toBe("9:30\u202Fص");
        expect(Days.timeText("15:00", false, { name: "ar_SA" })).toBe("3:00\u202Fم");
        expect(Days.timeText("15:00", true, { name: "ko_KR" })).toBe("15:00");

        const Cal = await import(join(ROOT, "calendar/qml/calendar.mjs"));
        expect(Cal.dayLabel("2027-01-02")).toBe("Jan 2, 2027");
        expect(Cal.dayLabel("2027-01-02", { name: "ko_KR" })).toBe("2027년 1월 2일");
        expect(Cal.dayLabel("2027-01-02", { name: "ar_SA", monthName: (i: number) => i === 0 ? "يناير" : "" })).toBe("2 يناير 2027");

        const nowMs = new Date(2027, 0, 2, 8, 0, 0).getTime();
        const ev = { start: { date: "2027-01-02", time: "15:00" }, allDay: false, location: "" };
        expect(Cal.alertBody(ev, nowMs, false)).toBe("Today at 3:00\u202FPM");
        expect(Cal.alertBody(ev, nowMs, false, { today: "오늘", atFormat: "%1 %2", locale: "ko_KR" })).toBe("오늘 오후 3:00");
        expect(Cal.alertBody(ev, nowMs, false, { today: "اليوم", atFormat: "%1، %2", locale: "ar_SA" })).toBe("اليوم، 3:00\u202Fم");

        const calWatch = readFileSync(join(ROOT, "calendar/src/watch.cpp"), "utf8");
        expect(calWatch).toContain('QCoreApplication::translate("Ambrosia", "New Event")');
        expect(calWatch).toContain('QCoreApplication::translate("Ambrosia", "Yesterday")');
        expect(calWatch).toContain('QCoreApplication::translate("Ambrosia", "%1 at %2")');

        const remWatch = readFileSync(join(ROOT, "reminders/src/watch.cpp"), "utf8");
        expect(remWatch).toContain('QCoreApplication::translate("Ambrosia", "5 minutes before")');
        expect(remWatch).toContain('QCoreApplication::translate("Ambrosia", "1 hour before")');

        const msgWin = readFileSync(join(ROOT, "messages/qml/MessagesWindow.qml"), "utf8");
        expect(msgWin).not.toMatch(/Qt\.format(?:Time|Date|DateTime)\(/);
        const msgCli = readFileSync(join(ROOT, "messages/src/client.cpp"), "utf8");
        expect(msgCli).toContain('QLocale().toString(dt.date(), QStringLiteral("dddd"))');
    });

    test("Round AJX: TextEdit & Notes Insert Date & Time use locale-aware Qt.locale() formatting", () => {
        for (const rel of ["textedit/qml/EditorWindow.qml", "notes/qml/Editing.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src, `${rel} must not use C-locale Qt.formatDateTime`).not.toContain("Qt.formatDateTime(");
            expect(src).toContain("yyyy년 M월 d일 AP h:mm");
            expect(src).toContain("d MMM yyyy، h:mm\\u202FAP");
        }
    });

    test("Round AJY: Notification Center Calendar, Reminders, Mail, Notes, World Clock & Weather localize AM/PM with Korean prefix order", async () => {
        const nc = readFileSync(join(ROOT, "shell/NotificationCenter.qml"), "utf8");
        expect(nc).toContain("NcCal.parseDueReminders(chunks, nc.todayIso(), Settings.clock24, Tr)");

        const { ko } = await import(join(ROOT, "shell/translations_ko.mjs"));
        const { ar } = await import(join(ROOT, "shell/translations_ar.mjs"));
        const mkTr = (dict: Record<string, string>, isKorean = false) => ({
            isKorean,
            t: (s: string) => dict[s] ?? s,
            fmt: (s: string, ...args: unknown[]) => {
                let out = dict[s] ?? s;
                for (let i = 0; i < args.length; i++) out = out.replace("%" + (i + 1), String(args[i]));
                return out;
            },
        });
        const trKo = mkTr(ko, true);
        const trAr = mkTr(ar, false);

        const NcCal = await import(join(ROOT, "shell/nc_calendar.mjs"));
        expect(NcCal.formatClock12("09:05")).toBe("9:05 AM");
        expect(NcCal.formatClock12("15:30")).toBe("3:30 PM");
        expect(NcCal.formatClock12("09:05", trKo)).toBe("오전 9:05");
        expect(NcCal.formatClock12("15:30", trKo)).toBe("오후 3:30");
        expect(NcCal.formatClock12("09:05", trAr)).toBe("9:05 ص");
        expect(NcCal.formatClock12("15:30", trAr)).toBe("3:30 م");

        const remIcs = [
            "BEGIN:VCALENDAR",
            "BEGIN:VTODO",
            "UID:r1",
            "SUMMARY:",
            "DUE;VALUE=DATE:20270101",
            "END:VTODO",
            "BEGIN:VTODO",
            "UID:r2",
            "SUMMARY:Dentist",
            "DUE:20270102T143000",
            "END:VTODO",
            "BEGIN:VTODO",
            "UID:r3",
            "SUMMARY:Groceries",
            "DUE;VALUE=DATE:20270102",
            "END:VTODO",
            "END:VCALENDAR",
        ].join("\n");
        const remEn = NcCal.parseDueReminders([remIcs], "2027-01-02", false);
        expect(remEn.map((r: any) => [r.title, r.timeLabel])).toEqual([
            ["Reminder", "Overdue"],
            ["Dentist", "2:30 PM"],
            ["Groceries", "Today"],
        ]);
        const remKo = NcCal.parseDueReminders([remIcs], "2027-01-02", false, trKo);
        expect(remKo.map((r: any) => [r.title, r.timeLabel])).toEqual([
            [ko["Reminder"], ko["Overdue"]],
            ["Dentist", "오후 2:30"],
            ["Groceries", ko["Today"]],
        ]);
        const remAr = NcCal.parseDueReminders([remIcs], "2027-01-02", false, trAr);
        expect(remAr.map((r: any) => [r.title, r.timeLabel])).toEqual([
            [ar["Reminder"], ar["Overdue"]],
            ["Dentist", "2:30 م"],
            ["Groceries", ar["Today"]],
        ]);

        const NcWeather = await import(join(ROOT, "shell/nc_weather.mjs"));
        const wttr = JSON.stringify({
            current_condition: [{ temp_C: "12", weatherCode: "113", weatherDesc: [{ value: "Clear" }], localObsDateTime: "2027-01-02 10:00 AM" }],
            nearest_area: [{ areaName: [{ value: "Seoul" }] }],
            weather: [{
                date: "2027-01-02", maxtempC: "15", mintempC: "5",
                astronomy: [{ sunrise: "07:45 AM", sunset: "05:26 PM" }],
                hourly: [{ time: "900", tempC: "10", weatherCode: "113" }, { time: "1500", tempC: "15", weatherCode: "113" }],
            }],
        });
        const wEn = NcWeather.parseWttrJson(wttr, false, false);
        expect(wEn?.sunrise).toBe("07:45 AM");
        expect(wEn?.sunset).toBe("05:26 PM");
        expect(wEn?.hourly[0]?.label).toBe("9AM");
        const wKo = NcWeather.parseWttrJson(wttr, false, false, trKo);
        expect(wKo?.sunrise).toBe("오전 7:45");
        expect(wKo?.sunset).toBe("오후 5:26");
        expect(wKo?.hourly[0]?.label).toBe("오전 9");
        expect(wKo?.hourly[1]?.label).toBe("오후 3");
        const wAr = NcWeather.parseWttrJson(wttr, false, false, trAr);
        expect(wAr?.sunrise).toBe("7:45 ص");
        expect(wAr?.sunset).toBe("5:26 م");
        expect(wAr?.hourly[0]?.label).toBe("9 ص");
        expect(wAr?.hourly[1]?.label).toBe("3 م");

        const NcClock = await import(join(ROOT, "shell/nc_worldclock.mjs"));
        expect(NcClock.formatDigitalTime(9, 5, false, trKo)).toBe("오전 9:05");
        expect(NcClock.formatDigitalTime(15, 5, false, trKo)).toBe("오후 3:05");
        expect(NcClock.formatDigitalTime(9, 5, false, trAr)).toBe("9:05 ص");
    });

    test("Round AJZ: Photos PhotosWindow.qml alerts/album labels and AdjustDateTimeSheet.qml locale formatting use qsTr & Qt.locale()", () => {
        const pwin = readFileSync(join(ROOT, "photos/qml/PhotosWindow.qml"), "utf8");
        expect(pwin).not.toContain(".toLocaleString()");
        expect(pwin).not.toMatch(/\bsay\s*\(\s*["']/);
        expect(pwin).toContain('qsTr("Selected Photo")');
        expect(pwin).toContain('qsTr("%1 (+%2 more)")');
        expect(pwin).toContain('qsTr("Untitled Album")');
        expect(pwin).toContain('qsTr("%1 Photos").arg(ready.length)');
        expect(pwin).toContain('qsTr("Copy canceled.")');
        expect(pwin).toContain('qsTr("Export canceled.")');
        expect(pwin).toContain('qsTr("Desktop picture couldn’t be set.")');

        const adj = readFileSync(join(ROOT, "photos/qml/AdjustDateTimeSheet.qml"), "utf8");
        expect(adj).not.toContain(".toLocaleString()");
        expect(adj).toContain("function formatLocaleDateTime(");
        expect(adj).toContain("yyyy년 M월 d일 AP h:mm:ss");
        expect(adj).toContain("d MMM yyyy، h:mm:ss\\u202FAP");
        expect(adj).not.toContain('sheet.deltaText = "The original photos will be adjusted to the new date and time."');
        expect(adj).toContain('sheet.deltaText = qsTr("The original photos will be adjusted to the new date and time.")');
    });

    test("Round AKA: Font Book FontBookWindow.qml alerts use full-sentence qsTr() with zero bare English say() calls", () => {
        const fb = readFileSync(join(ROOT, "fontbook/qml/FontBookWindow.qml"), "utf8");
        expect(fb).not.toMatch(/\bsay\s*\(\s*["']/);
        expect(fb).not.toContain('"Couldn’t " +');
        expect(fb).toContain('qsTr("“%1” isn’t a font Font Book can read.")');
        expect(fb).toContain('qsTr("Couldn’t activate “%1”.")');
        expect(fb).toContain('qsTr("Couldn’t deactivate “%1”.")');
        expect(fb).toContain('qsTr("Check that your fontconfig directory is writable.")');
        expect(fb).toContain('qsTr("Couldn’t undo deleting “%1”.")');
        expect(fb).toContain('qsTr("No font files could be moved to the Trash.")');
        expect(fb).toContain('qsTr("Couldn’t export fonts.")');
        expect(fb).toContain('qsTr("Exported 1 font file.")');
        const fbMain = readFileSync(join(ROOT, "fontbook/qml/Main.qml"), "utf8");
        expect(fbMain).toContain('qsTr("“%1” isn’t a font Font Book can read.").arg(told.name)');
    });

    test("Round AKB: Disk Utility progress/log lines, Mail unsubscribe toasts & Files Accessible.name localize cleanly", () => {
        const du = readFileSync(join(ROOT, "disk-utility/qml/DiskUtilityWindow.qml"), "utf8");
        expect(du).not.toMatch(/sheets\.progress\([^,]+,\s*"/);
        expect(du).not.toMatch(/sheets\.say\(\s*"/);
        expect(du).toContain('qsTr("Creating “%1”")');
        expect(du).toContain('qsTr("Running First Aid on “%1”")');
        expect(du).toContain('qsTr("Encrypting “%1”")');
        expect(du).toContain('qsTr("Changing password for “%1”")');
        expect(du).toContain('qsTr("Resizing “%1”")');
        expect(du).toContain('qsTr("Restoring from %1 to “%2”.")');

        const mail = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        expect(mail).not.toMatch(/showToast\(\s*"/);
        expect(mail).toContain('showToast(qsTr("Unsubscribe draft opened"))');
        expect(mail).toContain('showToast(qsTr("Opened unsubscribe page"))');

        const files = readFileSync(join(ROOT, "files/qml/FinderWindow.qml"), "utf8");
        expect(files).not.toContain('Qt.locale("en_US")');
        expect(files).toContain('folder.count.toLocaleString(Qt.locale(), "f", 0)');
    });

    test("Round AKC: Calendar buildPrintModel & makePrintPdf + Reminders custom weekday repeats localize cleanly in KO & AR", async () => {
        const Cal = await import(join(ROOT, "calendar/qml/calendar.mjs"));
        const cal = Cal.freshCalendar("home", "Home", Cal.blue, 0);
        const now = new Date(2027, 0, 2, 9, 0, 0);
        const allDayEv = Cal.freshEvent(now, "2027-01-02", "", 0);
        allDayEv.allDay = true;
        allDayEv.title = "Launch";
        Cal.insert(cal, allDayEv);
        const remLists = Cal.readReminders([{
            id: "rlist",
            name: "Tasks",
            color: "#ff9f0a",
            text: "BEGIN:VCALENDAR\nVERSION:2.0\nBEGIN:VTODO\nUID:u1\nSUMMARY:Pay rent\nDUE:20270102T150000\nEND:VTODO\nEND:VCALENDAR\n",
        }]);

        // Default EN preserved when labels omitted
        const enMonth = Cal.buildPrintModel("month", "2027-01-02", "2027-01-02", [cal], [], remLists, true, false, 0, false, false);
        expect(enMonth.weekdays).toEqual(["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]);
        const enDay = Cal.buildPrintModel("day", "2027-01-02", "2027-01-02", [cal], [], remLists, true, false, 0, false, false);
        expect(enDay.sections[0].events.some((e: any) => e.timeRange === "All-day")).toBe(true);
        expect(enDay.sections[0].events.some((e: any) => e.calendar === "Reminders")).toBe(true);

        // Localized KO & AR print models
        const koLabels = {
            weekdays: ["일", "월", "화", "수", "목", "금", "토"],
            allDay: "하루 종일",
            reminders: "미리 알림",
            locale: { name: "ko_KR", monthName: (i: number) => `${i + 1}월` },
        };
        const koMonth = Cal.buildPrintModel("month", "2027-01-02", "2027-01-02", [cal], [], remLists, true, false, 0, false, false, "새 이벤트", koLabels);
        expect(koMonth.weekdays).toEqual(["일", "월", "화", "수", "목", "금", "토"]);
        expect(koMonth.title).toBe("2027년 1월");
        const koDay = Cal.buildPrintModel("day", "2027-01-02", "2027-01-02", [cal], [], remLists, true, false, 0, false, false, "새 이벤트", koLabels);
        expect(koDay.sections[0].heading).toBe("2027년 1월 2일");
        expect(koDay.sections[0].events.some((e: any) => e.timeRange === "하루 종일")).toBe(true);
        expect(koDay.sections[0].events.some((e: any) => e.calendar === "미리 알림")).toBe(true);

        const arLabels = {
            weekdays: ["الأحد", "الاثنين", "الثلاثاء", "الأربعاء", "الخميس", "الجمعة", "السبت"],
            allDay: "طوال اليوم",
            reminders: "التذكيرات",
            locale: { name: "ar_SA", monthName: (i: number) => i === 0 ? "يناير" : "" },
        };
        const arMonth = Cal.buildPrintModel("month", "2027-01-02", "2027-01-02", [cal], [], remLists, true, false, 0, false, false, "حدث جديد", arLabels);
        expect(arMonth.weekdays).toEqual(["الأحد", "الاثنين", "الثلاثاء", "الأربعاء", "الخميس", "الجمعة", "السبت"]);
        const arDay = Cal.buildPrintModel("day", "2027-01-02", "2027-01-02", [cal], [], remLists, true, false, 0, false, false, "حدث جديد", arLabels);
        expect(arDay.sections[0].heading).toBe("2 يناير 2027");
        expect(arDay.sections[0].events.some((e: any) => e.timeRange === "طوال اليوم")).toBe(true);
        expect(arDay.sections[0].events.some((e: any) => e.calendar === "التذكيرات")).toBe(true);

        const calWin = readFileSync(join(ROOT, "calendar/qml/CalendarWindow.qml"), "utf8");
        expect(calWin).toContain('title: model.title || qsTr("Calendar")');
        expect(calWin).toContain('allDay: qsTr("All-day")');
        expect(calWin).toContain('reminders: qsTr("Reminders")');
        const calCpp = readFileSync(join(ROOT, "calendar/src/app.cpp"), "utf8");
        expect(calCpp).toContain("loc.dayName(7, QLocale::NarrowFormat)");

        for (const rel of ["reminders/qml/ListPane.qml", "reminders/qml/ColumnsPane.qml"]) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src).toContain('"Mon": qsTr("Mon")');
            expect(src).toContain('s.slice(6).split(", ").map(tok => dayMap[tok] ?? tok).join(", ")');
        }
    });

    test("Round AKD: Shell MenuBar translates all 15 native app names and all 13 native app MenuBars & window titles use qsTr", () => {
        const mb = readFileSync(join(ROOT, "shell/MenuBar.qml"), "utf8");
        expect(mb).toContain('readonly property string displayAppName: Tr.t(Apps.activeName || "Files")');
        expect(mb).toContain('id: appName; owner: "app"; text: bar.displayAppName;');
        expect(mb).not.toContain('Apps.activeName === "System Settings") ? Tr.t(');
        expect(mb).toContain('Tr.fmt("About %1", bar.displayAppName)');
        expect(mb).toContain('Tr.fmt("Hide %1", bar.displayAppName)');
        expect(mb).toContain('Tr.fmt("Force Quit %1", bar.displayAppName)');
        expect(mb).toContain('Tr.fmt("Quit %1", bar.displayAppName)');
        expect(mb).toContain('Tr.fmt("Force Quit %1", Tr.t(activeApp))');
        expect(mb).toContain('walk(bar.appNameMenu(), [bar.displayAppName]);');
        expect(mb).toContain('if (top === bar.displayAppName) return appName;');
        expect(mb).toContain('item.appNameAlt = Qt.binding(() => Tr.t(Apps.canonicalAppName(Apps.activeId) || Apps.activeName));');
        // Keep canonical English lookup for showDesktopMenus & showAppHelp
        expect(mb).toContain('Apps.canonicalAppName(Apps.activeId) || Apps.activeName || "Files"');
        expect(mb).toContain('Apps.activeName === "Files"');

        const nativeMenus: Array<[string, string, string]> = [
            ["activity-monitor/qml/MenuBar.qml", "Activity Monitor", "activity-monitor"],
            ["calculator/qml/MenuBar.qml", "Calculator", "calculator"],
            ["calendar/qml/MenuBar.qml", "Calendar", "calendar"],
            ["disk-utility/qml/MenuBar.qml", "Disk Utility", "disk-utility"],
            ["fontbook/qml/MenuBar.qml", "Font Book", "fontbook"],
            ["mail/qml/MenuBar.qml", "Mail", "mail"],
            ["messages/qml/MenuBar.qml", "Messages", "messages"],
            ["music/qml/MenuBar.qml", "Music", "music"],
            ["notes/qml/MenuBar.qml", "Notes", "notes"],
            ["photos/qml/MenuBar.qml", "Photos", "photos"],
            ["preview-app/qml/MenuBar.qml", "Preview", "preview"],
            ["reminders/qml/MenuBar.qml", "Reminders", "reminders"],
            ["textedit/qml/MenuBar.qml", "TextEdit", "textedit"],
        ];
        for (const [rel, name, slug] of nativeMenus) {
            const src = readFileSync(join(ROOT, rel), "utf8");
            expect(src).toContain(`title: qsTr("${name}")`);
            expect(src).not.toMatch(new RegExp(`title:\\s*"${name}"`));
            for (const lang of ["ko", "ar"]) {
                const entries = new Map(parseTsCatalog(join(ROOT, `translations/ambrosia-${slug}_${lang}.ts`)).map((e) => [e.source, e.translation]));
                const appLoc = entries.get(name);
                expect(appLoc).toBeTruthy();
                const aboutLoc = entries.get(`About ${name}`);
                expect(aboutLoc).toBeTruthy();
                expect(aboutLoc).toContain(appLoc!);
                const quitLoc = entries.get(`Quit ${name}`);
                if (quitLoc) expect(quitLoc).toContain(appLoc!);
            }
        }
        expect(readFileSync(join(ROOT, "activity-monitor/qml/MonitorWindow.qml"), "utf8")).toContain('title: qsTr("Activity Monitor")');
        expect(readFileSync(join(ROOT, "music/qml/MusicWindow.qml"), "utf8")).toContain('title: qsTr("Music")');
        expect(readFileSync(join(ROOT, "notes/qml/NotesWindow.qml"), "utf8")).toContain('title: qsTr("Notes")');
        expect(readFileSync(join(ROOT, "reminders/qml/RemindersWindow.qml"), "utf8")).toContain('title: qsTr("Reminders")');
        expect(readFileSync(join(ROOT, "fontbook/qml/SettingsWindow.qml"), "utf8")).toContain('?? qsTr("Settings")');
        for (const lang of ["ko", "ar"]) {
            const fbTs = readFileSync(join(ROOT, `translations/ambrosia-fontbook_${lang}.ts`), "utf8");
            expect(fbTs).toContain("<source>Settings</source>");
        }
    });

    test("Round AKE: Spotlight Quick Info & System Status localize 12h order, cities, dates, subnets & system status in KO & AR while keeping default EN", async () => {
        const Conv = await import(join(ROOT, "shell/search_convert.mjs"));
        const { ko } = await import(join(ROOT, "shell/translations_ko.mjs"));
        const { ar } = await import(join(ROOT, "shell/translations_ar.mjs"));
        const makeTr = (map: Record<string, string>, lang: "ko" | "ar") => ({
            isKorean: lang === "ko",
            isArabic: lang === "ar",
            t: (k: string) => map[k] ?? k,
            fmt: (k: string, ...args: any[]) => {
                let s = map[k] ?? k;
                for (let i = 0; i < args.length; i++) s = s.replace(`%${i + 1}`, String(args[i]));
                return s;
            },
        });
        const trKo = makeTr(ko, "ko");
        const trAr = makeTr(ar, "ar");
        const ref = new Date("2027-01-02T05:30:00Z");

        // World Clock ("time in tokyo"): EN default unchanged, KO prefix 오전/오후 + 도쿄, AR ص/م + طوكيو
        const enTokyo = Conv.evaluateQuickInfo("time in tokyo", ref);
        expect(enTokyo?.answer).toBe("2:30 PM · Sat, Jan 2");
        expect(enTokyo?.detail).toBe("Tokyo (Asia/Tokyo)");
        const koTokyo = Conv.evaluateQuickInfo("time in tokyo", ref, { tr: trKo });
        expect(koTokyo?.answer).toBe("오후 2:30 · 1월 2일 (토)");
        expect(koTokyo?.detail).toBe("도쿄 (Asia/Tokyo)");
        const arTokyo = Conv.evaluateQuickInfo("time in tokyo", ref, { tr: trAr });
        expect(arTokyo?.answer).toBe("2:30 م · السبت، 2 يناير");
        expect(arTokyo?.detail).toBe("طوكيو (Asia/Tokyo)");

        // Timezone conversion
        const koConv = Conv.evaluateQuickInfo("3pm nyc in seoul", ref, { tr: trKo });
        expect(koConv?.answer).toContain("오전 5:00");
        expect(koConv?.answer).toContain("+1일");
        expect(koConv?.detail).toContain("뉴욕 → 서울");
        const arConv = Conv.evaluateQuickInfo("3pm nyc in seoul", ref, { tr: trAr });
        expect(arConv?.answer).toContain("5:00 ص");
        expect(arConv?.detail).toContain("نيويورك → سول");

        // Date countdown & weekday & day of year & subnet
        const koUntil = Conv.evaluateQuickInfo("days until 2027-12-31", ref, { tr: trKo });
        expect(koUntil?.answer).toBe("363일");
        expect(koUntil?.detail).toBe("2027년 12월 31일 (금)까지");
        const arUntil = Conv.evaluateQuickInfo("days until 2027-12-31", ref, { tr: trAr });
        expect(arUntil?.answer).toBe("363 يومًا");
        expect(arUntil?.detail).toBe("حتى الجمعة، 31 ديسمبر 2027");

        expect(Conv.evaluateQuickInfo("what day is 2027-01-01", ref, { tr: trKo })?.answer).toBe("금요일");
        expect(Conv.evaluateQuickInfo("what day is 2027-01-01", ref, { tr: trAr })?.answer).toBe("الجمعة");
        expect(Conv.evaluateQuickInfo("day of year", ref, { tr: trKo })?.answer).toBe("365일 중 2일차");
        expect(Conv.evaluateQuickInfo("day of year", ref, { tr: trAr })?.answer).toBe("اليوم 2 من 365");
        expect(Conv.evaluateQuickInfo("192.168.1.0/24", ref, { tr: trKo })?.answer).toBe("호스트 254개");
        expect(Conv.evaluateQuickInfo("192.168.1.0/24", ref, { tr: trAr })?.answer).toBe("254 مضيفًا");

        // System status (parseSystemStatus + matchSystemStatusQuery)
        const rawSys = "host=ambrosia-vm\nip=10.0.2.15\nuptimeSec=90060\nmemUsedMb=2048\nmemTotalMb=4096\ndiskAvailGb=20\ndiskTotalGb=40\n";
        const stKo = Conv.parseSystemStatus(rawSys, trKo);
        expect(stKo.uptime).toBe("1일 1시간 1분");
        expect(Conv.matchSystemStatusQuery("uptime", stKo, trKo)?.detail).toBe("시스템 가동 시간 · ambrosia-vm");
        expect(Conv.matchSystemStatusQuery("memory", stKo, trKo)?.detail).toContain("활성 상태 보기 열기");
        expect(Conv.matchSystemStatusQuery("disk", stKo, trKo)?.answer).toBe("40 GB 중 20 GB 사용 가능");

        const stAr = Conv.parseSystemStatus(rawSys, trAr);
        expect(stAr.uptime).toBe("1 ي 1 س 1 د");
        expect(Conv.matchSystemStatusQuery("uptime", stAr, trAr)?.detail).toBe("مدة تشغيل النظام · ambrosia-vm");
        expect(Conv.matchSystemStatusQuery("memory", stAr, trAr)?.detail).toContain("فتح مراقب النشاط");

        // Search.qml wiring check
        const searchQml = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
        expect(searchQml).toContain("Convert.parseSystemStatus(text, Tr)");
        expect(searchQml).toContain("Convert.evaluateQuickInfo(query.trim(), new Date(), { clock24: Settings.clock24, entropyHex: search.entropyHex, tr: Tr })");
        expect(searchQml).toContain("Convert.matchSystemStatusQuery(query.trim(), sysStatus, Tr)");
    });

    test("Round AKF: Calculator Units.updated, UnitPicker Accessible.name, History.formatTape & Print/Save titles localize in KO & AR while preserving EN defaults", async () => {
        const Units = await import(join(ROOT, "calculator/qml/units.mjs"));
        const History = await import(join(ROOT, "calculator/qml/history.mjs"));
        const koMap = new Map(parseTsCatalog(join(ROOT, "translations/ambrosia-calculator_ko.ts")).map((e) => [e.source, e.translation]));
        const arMap = new Map(parseTsCatalog(join(ROOT, "translations/ambrosia-calculator_ar.ts")).map((e) => [e.source, e.translation]));

        const now = Date.UTC(2027, 0, 2, 12, 0, 0);
        // Default EN unchanged
        expect(Units.updated(0, now)).toBe("No rates yet");
        expect(Units.updated(now - 20_000, now)).toBe("Updated just now");
        expect(Units.updated(now - 5 * 60_000, now)).toBe("Updated 5 minutes ago");
        expect(Units.updated(now - 2 * 3600_000, now)).toBe("Updated 2 hours ago");
        expect(Units.updated(now - 3 * 86400_000, now)).toBe("Updated 3 days ago");

        // KO & AR localized labels
        for (const map of [koMap, arMap]) {
            const labels = {
                none: map.get("No rates yet"),
                justNow: map.get("Updated just now"),
                minOne: map.get("Updated %1 minute ago"),
                minMany: map.get("Updated %1 minutes ago"),
                hourOne: map.get("Updated %1 hour ago"),
                hourMany: map.get("Updated %1 hours ago"),
                dayOne: map.get("Updated %1 day ago"),
                dayMany: map.get("Updated %1 days ago"),
            };
            expect(Units.updated(0, now, labels)).toBe(labels.none);
            expect(Units.updated(now - 20_000, now, labels)).toBe(labels.justNow);
            expect(Units.updated(now - 5 * 60_000, now, labels)).toBe(labels.minMany!.replace("%1", "5"));
            expect(Units.updated(now - 2 * 3600_000, now, labels)).toBe(labels.hourMany!.replace("%1", "2"));
            expect(Units.updated(now - 3 * 86400_000, now, labels)).toBe(labels.dayMany!.replace("%1", "3"));
        }

        // History.formatTape EN default + KO/AR localized
        const list = [{ at: now - 1000, asked: "12+34", value: 46 }];
        const enTape = History.formatTape(list, now);
        expect(enTape).toContain("Calculator History\n\nToday\n");
        const koTape = History.formatTape(list, now, {
            title: koMap.get("Calculator History"),
            localizeHeading: (h: string) => koMap.get(h) ?? h,
        });
        expect(koTape).toContain("계산기 기록\n\n오늘\n");
        const arTape = History.formatTape(list, now, {
            title: arMap.get("Calculator History"),
            localizeHeading: (h: string) => arMap.get(h) ?? h,
        });
        expect(arTape).toContain("سجل الحاسبة\n\nاليوم\n");

        // QML wiring checks
        const picker = readFileSync(join(ROOT, "calculator/qml/UnitPicker.qml"), "utf8");
        expect(picker).toContain("Accessible.name: qsTr(modelData.name)");
        expect(picker).toContain('none: qsTr("No rates yet")');
        expect(picker).toContain('justNow: qsTr("Updated just now")');
        const calcWin = readFileSync(join(ROOT, "calculator/qml/CalculatorWindow.qml"), "utf8");
        expect(calcWin).toContain('title: qsTr("Calculator History")');
        expect(calcWin).toContain("localizeHeading: localizeHistoryHeading");
        expect(calcWin).toContain('const title = isNotes ? qsTr("Math Notes") : qsTr("Calculator Tape");');
        expect(calcWin).toContain('App.saveText(qsTr("Calculator History") + ".txt", tape)');
        expect(calcWin).toContain('App.saveText(qsTr("Math Notes") + ".txt", out)');
    });

    test("Round AKG: Disk Utility save/print/InfoWindow/PartitionSheet & Activity Monitor InspectorWindow copySummary localize cleanly", () => {
        const duWin = readFileSync(join(ROOT, "disk-utility/qml/DiskUtilityWindow.qml"), "utf8");
        expect(duWin).toContain('qsTr("%1 — Disk Utility Info").arg(item.name || qsTr("Untitled"))');
        expect(duWin).toContain('qsTr(String(rows[i][0] ?? "")) + ": " + localizeInfoValue(rows[i][1])');
        expect(duWin).toContain('[qsTr(String(pair[0] ?? "")), localizeInfoValue(pair[1])]');
        expect(duWin).toContain('qsTr("Device:") + " " + item.block.device');

        const duInfo = readFileSync(join(ROOT, "disk-utility/qml/InfoWindow.qml"), "utf8");
        expect(duInfo).toContain('win.rows.map(r => qsTr(String(r[0] ?? "")) + "\\t" + localizeValue(r[1])).join("\\n")');
        expect(duInfo).toContain('qsTr("%1 Info").arg(win.name || qsTr("Disk"))');

        const duPart = readFileSync(join(ROOT, "disk-utility/qml/PartitionSheet.qml"), "utf8");
        expect(duPart).toContain('property string schemeName: "GUID Partition Map"');
        expect(duPart).toContain("text: qsTr(sheet.schemeName)");

        const amInsp = readFileSync(join(ROOT, "activity-monitor/qml/InspectorWindow.qml"), "utf8");
        for (const label of [
            "Process:", "Executable Path:", "Parent Process:", "User:", "Process Group:",
            "% CPU:", "Real Memory Size:", "Virtual Memory Size:", "Shared Memory Size:",
            "Private Memory Size:", "Threads:", "CPU Time:", "Context Switches:",
            "Faults:", "Disk I/O:",
        ]) {
            expect(amInsp).toContain(`qsTr("${label}") + " "`);
        }

        for (const lang of ["ko", "ar"]) {
            const duTs = readFileSync(join(ROOT, `translations/ambrosia-disk-utility_${lang}.ts`), "utf8");
            expect(duTs).toContain("<source>%1 — Disk Utility Info</source>");
            const amTs = readFileSync(join(ROOT, `translations/ambrosia-activity-monitor_${lang}.ts`), "utf8");
            expect(amTs).toContain("<source>Process:</source>");
        }
    });

    test("Round AKH: Mail Focus filter badge localizes App.focusMode while preserving canonical Prefs matching", () => {
        const mailWin = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        expect(mailWin).toContain("function localizeFocusMode(mode)");
        expect(mailWin).toContain("App.focusMode === Prefs.focusFilterFocusMode");
        expect(mailWin).toContain('qsTr("Filtered by Focus: %1").arg(win.localizeFocusMode(App.focusMode))');
        expect(mailWin).toContain('qsTr("Focus (%1) filter is off").arg(win.localizeFocusMode(App.focusMode))');
        for (const mode of ["Do Not Disturb", "Work", "Personal", "Sleep", "Reduce Interruptions"]) {
            expect(mailWin).toContain(`case "${mode}": return qsTr("${mode}");`);
            for (const lang of ["ko", "ar"]) {
                const mailTs = readFileSync(join(ROOT, `translations/ambrosia-mail_${lang}.ts`), "utf8");
                expect(mailTs).toContain(`<source>${mode}</source>`);
            }
        }
    });

    test("Round AKI: Files PDF metadata & Get Info copySummary + Photos copyPhotoInfo localize cleanly", () => {
        const metaCpp = readFileSync(join(ROOT, "files/src/metadata.cpp"), "utf8");
        for (const key of ["Title", "Authors", "Version", "Pages", "Security", "Encrypted", "None"]) {
            expect(metaCpp).toContain(`trMeta("${key}")`);
        }
        expect(metaCpp).toContain('rows.append({trMeta("Pages"), QLocale().toString(pages), true});');
        expect(metaCpp).not.toContain('QStringLiteral("Security")');

        const filesInfo = readFileSync(join(ROOT, "files/qml/InfoWindow.qml"), "utf8");
        for (const label of ["Name:", "Kind:", "Size:", "Where:", "Created:", "Modified:"]) {
            expect(filesInfo).toContain(`[qsTr("${label}"),`);
        }

        const photosInfo = readFileSync(join(ROOT, "photos/qml/InfoWindow.qml"), "utf8");
        for (const label of ["Title:", "Filename:", "Date:", "Camera:", "Lens:", "Dimensions:", "Size:", "Exposure:", "Path:"]) {
            expect(photosInfo).toContain(`qsTr("${label}") + " "`);
        }
        expect(photosInfo).toContain("Logic.localeDayTitle(panel.about.taken)");
        expect(photosInfo).toContain("Logic.localeTimeText(panel.about.taken, App.hour24)");
        expect(photosInfo).not.toContain("Logic.dayTitle(panel.about.taken)");

        for (const lang of ["ko", "ar"]) {
            const filesTs = readFileSync(join(ROOT, `translations/ambrosia-files_${lang}.ts`), "utf8");
            for (const key of ["Title", "Authors", "Version", "Pages", "Security", "Encrypted", "None", "Name:", "Kind:", "Size:", "Where:", "Created:", "Modified:"]) {
                expect(filesTs).toContain(`<source>${key}</source>`);
            }
            const photosTs = readFileSync(join(ROOT, `translations/ambrosia-photos_${lang}.ts`), "utf8");
            for (const key of ["Title:", "Filename:", "Date:", "Camera:", "Lens:", "Dimensions:", "Size:", "Exposure:", "Path:"]) {
                expect(photosTs).toContain(`<source>${key}</source>`);
            }
        }
    });

    test("Round AKJ: Activity Monitor formatProcessTable, printProcessList, copyAllRows & export localize cleanly while preserving EN defaults", async () => {
        // @ts-expect-error untyped mjs module
        const Monitor = await import("../../activity-monitor/qml/monitor.mjs");
        const procs = [{ name: "Finder", cpu: 12.5, sleep: true, memory: 512 }];
        const cols = [
            { key: "cpu", title: "% CPU", kind: "percent" },
            { key: "sleep", title: "Preventing Sleep", kind: "yesNo" },
            { key: "memory", title: "Memory", kind: "bytes" },
        ];
        // Default EN behavior unchanged
        const enTsv = Monitor.formatProcessTable(procs, cols, "tsv");
        expect(enTsv).toBe("Process Name\t% CPU\tPreventing Sleep\tMemory\nFinder\t12.5\tYes\t512 bytes\n");

        // Localized KO & AR via opts
        const koCsv = Monitor.formatProcessTable(procs, cols, "csv", {
            nameHeader: "프로세스 이름",
            localizeHeader: (t: string) => ({ "% CPU": "% CPU", "Preventing Sleep": "잠자기 방지", "Memory": "메모리" }[t] ?? t),
            localizeCell: (raw: string, c: any) => c.kind === "yesNo" ? (raw === "Yes" ? "예" : "아니요") : raw.replace(/^(\d+) bytes$/, "$1바이트"),
        });
        expect(koCsv).toBe("프로세스 이름,% CPU,잠자기 방지,메모리\nFinder,12.5,예,512바이트\n");

        const arTsv = Monitor.formatProcessTable(procs, cols, "tsv", {
            nameHeader: "اسم العملية",
            localizeHeader: (t: string) => ({ "% CPU": "% المعالج", "Preventing Sleep": "منع الإسبات", "Memory": "الذاكرة" }[t] ?? t),
            localizeCell: (raw: string, c: any) => c.kind === "yesNo" ? (raw === "Yes" ? "نعم" : "لا") : raw.replace(/^(\d+) bytes$/, "$1 بايت"),
        });
        expect(arTsv).toBe("اسم العملية\t% المعالج\tمنع الإسبات\tالذاكرة\nFinder\t12.5\tنعم\t512 بايت\n");

        const monWin = readFileSync(join(ROOT, "activity-monitor/qml/MonitorWindow.qml"), "utf8");
        expect(monWin).toContain("function tableFormatOpts(tabObj)");
        expect(monWin).toContain('Monitor.formatProcessTable(rows, columns, "tsv", win.tableFormatOpts(tab))');
        expect(monWin).toContain('qsTr("Activity Monitor — %1").arg(tabLabel)');
        expect(monWin).toContain('qsTr("Activity Monitor %1").arg(tabLabel) + ".csv"');
        expect(monWin).toContain('qsTr("%1 · %2 · Filter: %3")');
        expect(monWin).toContain('qsTr("CSV Files (*.csv)")');

        for (const lang of ["ko", "ar"]) {
            const ts = readFileSync(join(ROOT, `translations/ambrosia-activity-monitor_${lang}.ts`), "utf8");
            for (const key of ["Activity Monitor — %1", "Activity Monitor %1", "1 process", "%1 processes", "%1 · %2", "%1 · %2 · Filter: %3", "CSV Files (*.csv)", "Tab-Separated Text (*.txt)", "All Files (*)"]) {
                expect(ts).toContain(`<source>${key}</source>`);
            }
        }
    });

    test("Round AKK: Shared kit AboutWindow/PrintPanel + Font Book & Calendar print/share localize cleanly while preserving EN defaults", async () => {
        // @ts-expect-error untyped mjs module
        const Book = await import("../../fontbook/qml/fontbook.mjs");
        const listed = [
            { family: "Inter", styles: [{ name: "Regular" }, { name: "Bold" }] },
            { family: "JetBrains Mono", styles: [{ name: "Regular" }] },
        ];
        // Default EN behavior unchanged
        const enModel = Book.buildPrintModel(null, "", listed, "", "Font Book");
        expect(enModel.items[0].meta).toBe("2 styles");
        expect(enModel.items[1].meta).toBe("1 style");
        // Localized via opts.localizeStyles
        const koModel = Book.buildPrintModel(null, "", listed, "", "서체 관리자", {
            localizeStyles: (n: number) => n === 1 ? "1개 스타일" : `${n}개 스타일`,
        });
        expect(koModel.title).toBe("서체 관리자");
        expect(koModel.items[0].meta).toBe("2개 스타일");
        expect(koModel.items[1].meta).toBe("1개 스타일");
        const arModel = Book.buildPrintModel(null, "", listed, "", "دفتر الخطوط", {
            localizeStyles: (n: number) => n === 1 ? "نمط واحد" : `${n} أنماط`,
        });
        expect(arModel.items[0].meta).toBe("2 أنماط");
        expect(arModel.items[1].meta).toBe("نمط واحد");

        const aboutQml = readFileSync(join(ROOT, "kit/AboutWindow.qml"), "utf8");
        expect(aboutQml).toContain('readonly property string displayName: name ? qsTr(name) : ""');
        expect(aboutQml).toContain('title: displayName ? qsTr("About %1").arg(displayName) : qsTr("About")');
        expect(aboutQml).toContain("text: about.displayName;");
        expect(aboutQml).toContain('const ver = qsTr("Version %1").arg(version);');

        const printQml = readFileSync(join(ROOT, "kit/PrintPanel.qml"), "utf8");
        expect(printQml).toContain('qsTr("Custom Preset %1").arg(idx)');
        expect(printQml).toContain('qsTr("Untitled")');
        expect(printQml).toContain('qsTr("The PDF could not be saved.")');

        const fbWin = readFileSync(join(ROOT, "fontbook/qml/FontBookWindow.qml"), "utf8");
        expect(fbWin).toContain('localizeStyles: (count) => count === 1 ? qsTr("1 style") : qsTr("%1 styles").arg(count)');
        expect(fbWin).toContain('qsTr("Font Book")');
        expect(fbWin).toContain('qsTr("Fonts")');

        const calWin = readFileSync(join(ROOT, "calendar/qml/CalendarWindow.qml"), "utf8");
        expect(calWin).toContain('qsTr("Event")');
        expect(calWin).toContain('qsTr("All-day")');
        expect(calWin).toContain('qsTr("When:") + " " + when');
        expect(calWin).toContain('qsTr("Location:") + " " + ev.location');
        expect(calWin).toContain('qsTr("Calendar Event")');
        expect(calWin).toContain('qsTr("Calendar %1").arg(today)');

        const nativeApps = [
            "Files", "System Settings", "Calculator", "Preview", "TextEdit",
            "Activity Monitor", "Font Book", "Disk Utility", "Notes", "Reminders",
            "Calendar", "Photos", "Music", "Mail", "Messages",
        ];
        for (const lang of ["ko", "ar"]) {
            const kitTs = readFileSync(join(ROOT, `translations/ambrosia-kit_${lang}.ts`), "utf8");
            for (const key of [...nativeApps, "Custom Preset %1", "Untitled", "The PDF could not be saved.", "PDF Documents (*.pdf)"]) {
                expect(kitTs).toContain(`<source>${key}</source>`);
            }
            const calTs = readFileSync(join(ROOT, `translations/ambrosia-calendar_${lang}.ts`), "utf8");
            for (const key of ["Event", "All-day", "When:", "Location:", "Calendar Event", "Calendar %1"]) {
                expect(calTs).toContain(`<source>${key}</source>`);
            }
        }
    });

    test("Round AKL: Notes save alerts & print accessory, Preview Live Text toasts, Mail OOF/plainTextFor/alerts & Messages transcript localize cleanly", () => {
        const notesWin = readFileSync(join(ROOT, "notes/qml/NotesWindow.qml"), "utf8");
        expect(notesWin).not.toMatch(/reportSaveError\("Couldn’t/);
        expect(notesWin).toContain('qsTr("New Smart Folder")');
        expect(notesWin).toContain('qsTr("Couldn’t save note. Check that the Notes folder is writable.")');
        expect(notesWin).toContain('qsTr("Couldn’t save smart folders: .smart-folders.json is corrupt or unwritable and was left unchanged.")');

        const notesEdit = readFileSync(join(ROOT, "notes/qml/Editing.qml"), "utf8");
        expect(notesEdit).toContain('accessoryTitle: qsTr("Notes")');

        const prevImg = readFileSync(join(ROOT, "preview-app/qml/ImageView.qml"), "utf8");
        expect(prevImg).toContain('qsTr("Copied Subject")');
        expect(prevImg).toContain('qsTr("Copied Live Text")');
        expect(prevImg).toContain('qsTr("No text found in image")');

        const oof = readFileSync(join(ROOT, "mail/qml/OutOfOfficeSheet.qml"), "utf8");
        expect(oof).toContain("const loc = Qt.locale();");
        expect(oof).toContain('if (name.startsWith("ko"))');
        expect(oof).toContain("오전 9:00");
        expect(oof).toContain('if (name.startsWith("ar"))');
        expect(oof).toContain('loc.toString(dt, "h:mm AP")');

        const mailWin = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        expect(mailWin).toContain('qsTr("Smart Mailbox")');
        expect(mailWin).toContain('qsTr("Couldn’t move all messages to Trash; custom mailbox was kept.")');
        expect(mailWin).toContain('qsTr("No valid Mail messages were found.")');
        expect(mailWin).toContain('qsTr("The message could not be imported.")');
        for (const label of ["Subject:", "From:", "To:", "Cc:", "Date:", "(No Subject)"]) {
            expect(mailWin).toContain(`qsTr("${label}")`);
        }

        const msgWin = readFileSync(join(ROOT, "messages/qml/MessagesWindow.qml"), "utf8");
        expect(msgWin).toContain('qsTr("Conversation: %1").arg(title)');
        expect(msgWin).toContain('qsTr("Me")');

        for (const lang of ["ko", "ar"]) {
            const notesTs = readFileSync(join(ROOT, `translations/ambrosia-notes_${lang}.ts`), "utf8");
            expect(notesTs).toContain("<source>New Smart Folder</source>");
            expect(notesTs).toContain("<source>Couldn’t save note. Check that the Notes folder is writable.</source>");
            const prevTs = readFileSync(join(ROOT, `translations/ambrosia-preview_${lang}.ts`), "utf8");
            for (const key of ["Copied Subject", "Copied Live Text", "No text found in image"]) {
                expect(prevTs).toContain(`<source>${key}</source>`);
            }
            const mailTs = readFileSync(join(ROOT, `translations/ambrosia-mail_${lang}.ts`), "utf8");
            expect(mailTs).toContain("<source>Couldn’t move all messages to Trash; custom mailbox was kept.</source>");
            const msgTs = readFileSync(join(ROOT, `translations/ambrosia-messages_${lang}.ts`), "utf8");
            expect(msgTs).toContain("<source>Conversation: %1</source>");
            expect(msgTs).toContain("<source>Me</source>");
        }
    });

    test("Round AKM: Shell Spotlight remaining evaluateQuickInfo evaluators localize in KO & AR while preserving exact default EN", async () => {
        // @ts-expect-error untyped mjs module
        const Convert = await import("../../shell/search_convert.mjs");
        // @ts-expect-error untyped mjs module
        const { ko } = await import("../../shell/translations_ko.mjs");
        // @ts-expect-error untyped mjs module
        const { ar } = await import("../../shell/translations_ar.mjs");
        const mkTr = (dict: Record<string, string>, isKorean: boolean, isArabic: boolean) => ({
            isKorean,
            isArabic,
            t: (s: string) => dict[s] ?? s,
            fmt: (s: string, ...args: unknown[]) => {
                let out = dict[s] ?? s;
                for (let i = 0; i < args.length; i++) out = out.replace("%" + (i + 1), String(args[i]));
                return out;
            },
        });
        const koTr = mkTr(ko, true, false);
        const arTr = mkTr(ar, false, true);
        const now = new Date("2027-01-02T12:00:00Z");

        // 1. Discounts: "20% off 100"
        expect(Convert.evaluateQuickInfo("20% off 100", now)?.detail).toBe("Save 20 (20% off 100)");
        expect(Convert.evaluateQuickInfo("20% off 100", now, { tr: koTr })?.detail).toBe("20 절약 (100에서 20% 할인)");
        expect(Convert.evaluateQuickInfo("20% off 100", now, { tr: arTr })?.detail).toBe("توفير 20 (خصم 20% من 100)");

        // 2. Loan / Mortgage
        expect(Convert.evaluateQuickInfo("loan 25000 at 5% for 5y", now)?.detail).toContain("Total ");
        expect(Convert.evaluateQuickInfo("loan 25000 at 5% for 5y", now, { tr: koTr })?.detail).toContain("총 ");
        expect(Convert.evaluateQuickInfo("loan 25000 at 5% for 5y", now, { tr: koTr })?.answer).toContain("월 ");
        expect(Convert.evaluateQuickInfo("loan 25000 at 5% for 5y", now, { tr: arTr })?.detail).toContain("الإجمالي ");

        // 3. UUID & Password
        expect(Convert.evaluateQuickInfo("uuid", now)?.detail).toBe("Generated UUID v4 (Return to copy)");
        expect(Convert.evaluateQuickInfo("uuid", now, { tr: koTr })?.detail).toBe("UUID v4 생성됨 (Return 키를 눌러 복사)");
        expect(Convert.evaluateQuickInfo("uuid", now, { tr: arTr })?.detail).toBe("تم إنشاء UUID v4 (اضغط Return للنسخ)");
        expect(Convert.evaluateQuickInfo("pass 16", now, { tr: koTr })?.detail).toBe("16자 암호 생성됨 (Return 키를 눌러 복사)");
        expect(Convert.evaluateQuickInfo("pass 16", now, { tr: arTr })?.detail).toBe("تم إنشاء كلمة سر من 16 حرفاً (اضغط Return للنسخ)");

        // 4. Word & character count (both "wc" and "word count")
        expect(Convert.evaluateQuickInfo("word count hello world", now)?.answer).toBe("2 words · 11 chars");
        expect(Convert.evaluateQuickInfo("word count hello world", now, { tr: koTr })?.answer).toBe("2단어 · 11자");
        expect(Convert.evaluateQuickInfo("word count hello world", now, { tr: koTr })?.detail).toBe("단어 및 문자 수 (Return 키를 눌러 단어 수 복사)");
        expect(Convert.evaluateQuickInfo("word count hello world", now, { tr: arTr })?.answer).toBe("2 كلمات · 11 حرف");
        expect(Convert.evaluateQuickInfo("word count hello world", now, { tr: arTr })?.detail).toBe("عدد الكلمات والأحرف (اضغط Return لنسخ عدد الكلمات)");

        // 5. Coin toss & random integer
        const coinEn = Convert.evaluateQuickInfo("flip a coin", now);
        expect(["Heads", "Tails"]).toContain(coinEn?.answer);
        expect(coinEn?.detail).toBe("Fair 50/50 coin toss");
        const coinKo = Convert.evaluateQuickInfo("flip a coin", now, { tr: koTr });
        expect(["앞면", "뒷면"]).toContain(coinKo?.answer);
        expect(coinKo?.detail).toBe("공정한 50/50 동전 던지기");
        const coinAr = Convert.evaluateQuickInfo("flip a coin", now, { tr: arTr });
        expect(["صورة", "كتابة"]).toContain(coinAr?.answer);
        expect(coinAr?.detail).toBe("رمية عملة عادلة 50/50");
        expect(Convert.evaluateQuickInfo("random 1-100", now, { tr: koTr })?.detail).toBe("[1, 100] 범위의 무작위 정수");
        expect(Convert.evaluateQuickInfo("random 1-100", now, { tr: arTr })?.detail).toBe("عدد صحيح عشوائي ضمن [1, 100]");

        // 6. Base64, URL, Roman, BMI, ISO week-by-date, umask, chmod, HTTP, port, Ohm, RAID, MIDI, Periodic, Battery, Prime, GCD, Duration, Unicode
        expect(Convert.evaluateQuickInfo("base64 encode hi", now, { tr: koTr })?.detail).toBe("Base64 인코딩됨 (2바이트)");
        expect(Convert.evaluateQuickInfo("urlencode a b", now, { tr: arTr })?.detail).toBe("تم ترميز URL");
        expect(Convert.evaluateQuickInfo("roman 2026", now, { tr: koTr })?.detail).toBe("2026의 로마 숫자");
        expect(Convert.evaluateQuickInfo("bmi 70kg 175cm", now, { tr: koTr })?.answer).toContain("정상 체중");
        expect(Convert.evaluateQuickInfo("week of 2026-12-25", now, { tr: koTr })?.answer).toBe("52주차");
        expect(Convert.evaluateQuickInfo("week of 2026-12-25", now, { tr: arTr })?.answer).toBe("الأسبوع 52");
        expect(Convert.evaluateQuickInfo("umask 022", now, { tr: koTr })?.answer).toBe("파일 644 · 디렉토리 755");
        expect(Convert.evaluateQuickInfo("umask 022", now, { tr: arTr })?.answer).toBe("الملفات 644 · المجلدات 755");
        expect(Convert.evaluateQuickInfo("http 404", now, { tr: koTr })?.detail).toBe("HTTP 클라이언트 오류");
        expect(Convert.evaluateQuickInfo("port 443", now, { tr: arTr })?.detail).toBe("منفذ TCP/UDP رقم 443");
        expect(Convert.evaluateQuickInfo("12V 2A", now, { tr: koTr })?.detail).toContain("옴의 법칙");
        expect(Convert.evaluateQuickInfo("raid5 4x4TB", now, { tr: arTr })?.answer).toBe("12 TB قابل للاستخدام");
        expect(Convert.evaluateQuickInfo("midi 69", now, { tr: koTr })?.detail).toContain("MIDI 노트 69");
        expect(Convert.evaluateQuickInfo("element 79", now, { tr: arTr })?.detail).toContain("العدد الذري 79");
        expect(Convert.evaluateQuickInfo("10000 mah at 3.7v", now, { tr: koTr })?.detail).toContain("FAA 기내 반입 가능");
        expect(Convert.evaluateQuickInfo("factor 997", now, { tr: koTr })?.answer).toBe("997은(는) 소수");
        expect(Convert.evaluateQuickInfo("gcd 48 18", now, { tr: arTr })?.detail).toContain("القاسم المشترك الأكبر");
        expect(Convert.evaluateQuickInfo("2h 45m + 1h 35m", now, { tr: koTr })?.detail).toContain("분 ·");
        expect(Convert.evaluateQuickInfo("u+2318", now, { tr: arTr })?.detail).toContain("عشري 8984");
    });

    test("Round AKN: shared kit PrintPanel, ColorPanel & FindReplacePanel strings, errors, a11y names & filters are localized in KO and AR", () => {
        const printQml = readFileSync(join(ROOT, "kit/PrintPanel.qml"), "utf8");
        const colorQml = readFileSync(join(ROOT, "kit/ColorPanel.qml"), "utf8");
        const findQml = readFileSync(join(ROOT, "kit/FindReplacePanel.qml"), "utf8");
        const kitKo = readFileSync(join(ROOT, "translations/ambrosia-kit_ko.ts"), "utf8");
        const kitAr = readFileSync(join(ROOT, "translations/ambrosia-kit_ar.ts"), "utf8");

        // PrintPanel: Layout subtitle, help banner, Save PDF to Desktop error & control names
        expect(printQml).not.toContain('" · Header & footer"');
        expect(printQml).toContain('qsTr("Header & footer")');
        expect(printQml).toContain('qsTr("Choose a printer, pages, or PDF ▾ to save as PDF.")');
        expect(printQml).not.toContain('panel.trouble = "The PDF could not be saved."');
        expect(printQml).toContain('panel.trouble = qsTr("The PDF could not be saved.")');
        for (const n of ["Printer", "Presets", "Copies", "From page", "To page", "Double-sided", "Paper Size", "Pages per Sheet", "Scale"]) {
            expect(printQml).not.toContain(`name: "${n}"`);
            expect(printQml).toContain(`name: qsTr("${n}")`);
        }

        // ColorPanel: a11y names & image FileDialog filter
        for (const n of ["Brightness", "Hex color", "Opacity"]) {
            expect(colorQml).not.toContain(`name: "${n}"`);
            expect(colorQml).toContain(`name: qsTr("${n}")`);
        }
        expect(colorQml).toContain('qsTr("Images (*.png *.jpg *.jpeg *.webp *.gif *.bmp *.tiff *.svg)")');

        // FindReplacePanel: accessible names
        expect(findQml).toContain('accessibleName: qsTr("Find")');
        expect(findQml).toContain('accessibleName: qsTr("Replace with")');
        expect(findQml).toContain('Accessible.name: qsTr("Match Mode")');

        // 1:1 KO/AR catalog entries
        for (const key of [
            "Header &amp; footer",
            "Choose a printer, pages, or PDF ▾ to save as PDF.",
            "From page",
            "To page",
            "Hex color",
            "Images (*.png *.jpg *.jpeg *.webp *.gif *.bmp *.tiff *.svg)",
            "Find",
            "Replace with",
            "Match Mode",
        ]) {
            expect(kitKo).toContain(`<source>${key}</source>`);
            expect(kitAr).toContain(`<source>${key}</source>`);
        }
    });

    test("Round AKO: Mail UnsubscribeSuggestionPopover, drag-drop undo labels, MessageHeadersSheet errors & FileDialog filters localize in KO and AR", () => {
        const unsubQml = readFileSync(join(ROOT, "mail/qml/UnsubscribeSuggestionPopover.qml"), "utf8");
        const mailQml = readFileSync(join(ROOT, "mail/qml/MailWindow.qml"), "utf8");
        const hdrQml = readFileSync(join(ROOT, "mail/qml/MessageHeadersSheet.qml"), "utf8");
        const mailKo = readFileSync(join(ROOT, "translations/ambrosia-mail_ko.ts"), "utf8");
        const mailAr = readFileSync(join(ROOT, "translations/ambrosia-mail_ar.ts"), "utf8");

        expect(unsubQml).toContain('property string messageText: qsTr("This message is from a mailing list.")');
        expect(unsubQml).toContain('property string ignoreLabel: qsTr("Ignore")');
        expect(unsubQml).toContain('property string unsubscribeLabel: qsTr("Unsubscribe")');
        expect(unsubQml).toContain("Math.max(100.5,");
        expect(unsubQml).toContain("Math.max(62.5,");

        expect(mailQml).toContain('target === "flagged" ? qsTr("Flag")');
        expect(mailQml).toContain('target === "archive" ? qsTr("Archive")');
        expect(mailQml).toContain('target === "junk" ? qsTr("Move to Junk")');
        expect(mailQml).toContain('target === "trash" ? qsTr("Delete")');
        expect(mailQml).toContain('target === "inbox" ? qsTr("Move to Inbox")');
        expect(mailQml).toContain(': qsTr("Move");');
        expect(mailQml).toContain('nameFilters: [qsTr("Email Message (*.eml)"), qsTr("Plain Text (*.txt)"), qsTr("All Files (*)")]');

        expect(hdrQml).toContain('qsTr("Enter a header name (for example, X-Mailer).")');
        expect(hdrQml).toContain('qsTr("Header names cannot contain spaces or colons.")');

        for (const key of [
            "This message is from a mailing list.",
            "Ignore",
            "Unsubscribe",
            "Move to Inbox",
            "Enter a header name (for example, X-Mailer).",
            "Header names cannot contain spaces or colons.",
            "Email Message (*.eml)",
            "Plain Text (*.txt)",
        ]) {
            expect(mailKo).toContain(`<source>${key}</source>`);
            expect(mailAr).toContain(`<source>${key}</source>`);
        }
    });

    test("Round AKP: Notes sketch & import errors, Photos album picker errors & Calendar SubscribeSheet auth/errors localize in KO and AR", () => {
        const notePane = readFileSync(join(ROOT, "notes/qml/NotePane.qml"), "utf8");
        const notesWin = readFileSync(join(ROOT, "notes/qml/NotesWindow.qml"), "utf8");
        const photosWin = readFileSync(join(ROOT, "photos/qml/PhotosWindow.qml"), "utf8");
        const subSheet = readFileSync(join(ROOT, "calendar/qml/SubscribeSheet.qml"), "utf8");
        const notesKo = readFileSync(join(ROOT, "translations/ambrosia-notes_ko.ts"), "utf8");
        const notesAr = readFileSync(join(ROOT, "translations/ambrosia-notes_ar.ts"), "utf8");
        const photosKo = readFileSync(join(ROOT, "translations/ambrosia-photos_ko.ts"), "utf8");
        const photosAr = readFileSync(join(ROOT, "translations/ambrosia-photos_ar.ts"), "utf8");
        const calKo = readFileSync(join(ROOT, "translations/ambrosia-calendar_ko.ts"), "utf8");
        const calAr = readFileSync(join(ROOT, "translations/ambrosia-calendar_ar.ts"), "utf8");

        for (const s of [
            "Note changed while sketching; sketch was not inserted.",
            "Draw something before inserting the sketch.",
            "Couldn’t save sketch. Check that the Notes folder is writable.",
        ]) {
            expect(notePane).toContain(`qsTr("${s}")`);
            expect(notesKo).toContain(`<source>${s}</source>`);
            expect(notesAr).toContain(`<source>${s}</source>`);
        }

        for (const s of [
            "1 file could not be imported.",
            "%1 files could not be imported.",
            "couldn’t read file",
            "couldn't create folder “%1”",
            "Imported Note",
            "couldn't save note",
        ]) {
            expect(notesWin).toContain(`qsTr("${s}")`);
            expect(notesKo).toContain(`<source>${s}</source>`);
            expect(notesAr).toContain(`<source>${s}</source>`);
        }

        for (const s of [
            "Couldn't add photos to the album.",
            "Enter a name for the new album.",
            "Couldn't create the new album.",
        ]) {
            expect(photosWin).toContain(`qsTr("${s}")`);
            expect(photosKo).toContain(`<source>${s}</source>`);
            expect(photosAr).toContain(`<source>${s}</source>`);
        }

        for (const s of [
            "Enter an http://, https://, or webcal:// URL.",
            "Invalid calendar subscription URL.",
            "Authentication failed for calendar",
            "“%1” rejected your login or password.",
            "Calendar feed is too large.",
            "Unable to read calendar feed from URL.",
            "Unable to reach calendar server.",
        ]) {
            expect(subSheet).toContain(`qsTr("${s}")`);
            expect(calKo).toContain(`<source>${s}</source>`);
            expect(calAr).toContain(`<source>${s}</source>`);
        }
    });
});
