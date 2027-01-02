import { describe, expect, test } from "bun:test";
import { spawnSync } from "node:child_process";
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

describe("Files Advanced relocated homes (Archive Utility Settings & System Settings Extensions)", () => {
    test("ArchiveSettingsWindow exposes only the three backed files.conf keys and is reachable from MenuBar and CLI", () => {
        const win = readFileSync("files/qml/ArchiveSettingsWindow.qml", "utf8");
        expect(win).toContain("Prefs.archiveExpandInto");
        expect(win).toContain("Prefs.archiveAfterExpand");
        expect(win).toContain("Prefs.archiveRevealExpanded");
        // Must NOT contain unbacked macOS-only Archive Utility options
        expect(win).not.toContain("Keep expanding if possible");
        expect(win).not.toContain("Use archive format");
        expect(win).not.toContain("Regular archive");

        const menu = readFileSync("files/qml/MenuBar.qml", "utf8");
        expect(menu).toContain("Archive Utility Settings");
        expect(menu).toContain("ArchiveSettingsWindow");

        const main = readFileSync("files/src/main.cpp", "utf8");
        expect(main).toContain("archive-settings");
        expect(main).toContain("openArchiveSettings");

        const cmake = readFileSync("files/CMakeLists.txt", "utf8");
        expect(cmake).toContain("qml/ArchiveSettingsWindow.qml");
    });

    test("System Settings LoginItemsPage exposes Extensions -> Quick Actions and Files Customize… links to it", () => {
        const page = readFileSync("settings/qml/LoginItemsPage.qml", "utf8");
        expect(page).toContain('qsTr("Extensions")');
        expect(page).toContain("LoginItems.quickActions");
        expect(page).toContain("LoginItems.setQuickActionEnabled");

        const li = readFileSync("settings/src/loginitems.cpp", "utf8");
        expect(li).toContain("files.conf");
        expect(li).toContain("quickActionsDisabled");
        for (const id of ["rotateLeft", "markup", "removeBackground", "createPdf", "convertImage", "compress", "duplicate"]) {
            expect(li).toContain(`"${id}"`);
        }

        const fw = readFileSync("files/qml/FinderWindow.qml", "utf8");
        expect(fw).toContain("App.openQuickActionsSettings()");

        const prefsCpp = readFileSync("files/src/prefs.cpp", "utf8");
        expect(prefsCpp).toContain("m_watcher");
        expect(prefsCpp).toContain("FolderViewPrefs::syncIfContentsChanged(");
        const fvH = readFileSync("files/src/folderview.h", "utf8");
        expect(fvH).toContain("settings.sync();");

        // Step 3: Files Settings Advanced tab ends cleanly after the search popup (304 pt body -> 392 pt window)
        const sw = readFileSync("files/qml/SettingsWindow.qml", "utf8");
        expect(sw).toContain("implicitHeight: 304");
        expect(sw).not.toContain("Save expanded archives:");
        expect(sw).not.toContain("Quick Actions:");
    });

    test("Files Quick Actions and Quick Look do not offer Markup on PDFs (Preview only marks up raster images)", () => {
        const qa = readFileSync("files/qml/QuickActions.qml", "utf8");
        expect(qa).toContain("readonly property bool canMarkup: canPictureAct");
        expect(qa).not.toContain("canPdfAct");

        const fw = readFileSync("files/qml/FinderWindow.qml", "utf8");
        const pdfBlock = fw.match(/else if \(onePdf\) \{[\s\S]*?\n\s*\}/);
        expect(pdfBlock).not.toBeNull();
        expect(pdfBlock![0]).not.toContain('text: "Markup"');

        const ql = readFileSync("files/qml/QuickLook.qml", "utf8");
        expect(ql).not.toContain('endsWith(".pdf") ? [\n                { glyph: "markup"');
        expect(ql).not.toContain('visible: look.picture || info.url.toString().toLowerCase().endsWith(".pdf")');
        expect(ql).not.toContain("visible: look.picture || qlContextMenu.isPdf");
    });

    test("Files ViewOptionsCard backs all four Icon-view controls (Label Right, Picture, Always open in, Browse in)", () => {
        const vo = readFileSync("files/qml/ViewOptionsCard.qml", "utf8");
        expect(vo).toContain("Prefs.setFolderView(sheet.finder.url, sheet.mode");
        expect(vo).toContain("Prefs.clearFolderView(sheet.finder.url)");
        expect(vo).toContain("checkEnabled: alwaysOpenCheck.checked");
        expect(vo).toContain('sheet.setIconOpt("iconLabelRight", true)');
        expect(vo).toContain('sheet.setIconOpt("iconBackgroundMode", "picture")');
        expect(vo).toContain("iconBackgroundPicture");
        expect(vo).toContain("Platform.FileDialog");

        const ip = readFileSync("files/qml/IconPane.qml", "utf8");
        expect(ip).toContain("finder.iconLabelRight");
        expect(ip).toContain('iconBackgroundMode === "picture"');
        expect(ip).toContain("iconBackgroundPicture");
        expect(ip).toContain('hasCustomBg ? "#000000"');
        expect(ip).toContain('hasCustomBg ? "#0068da"');

        const fw = readFileSync("files/qml/FinderWindow.qml", "utf8");
        expect(fw).toContain("property bool iconLabelRight: false");
        expect(fw).toContain('property string iconBackgroundPicture: ""');
        expect(fw).toContain("Prefs.resolveFolderView(target)");
        expect(fw).toContain("applyFolderView(target)");
        expect(fw).toContain("loadFolderOptions(target)");
        expect(fw).toContain("setFolderOption(key, value)");
    });

    test("per-folder Always open in / Browse in and viewDefaults survive restart via production FolderViewPrefs", () => {
        const pkg = spawnSync("pkg-config", ["--cflags", "--libs", "Qt6Core"], { encoding: "utf8" });
        if (pkg.status !== 0) {
            throw new Error(`Qt6Core pkg-config unavailable: ${pkg.stderr}`);
        }
        const dir = mkdtempSync(join(tmpdir(), "ambrosia-folderviews-"));
        try {
            const cpp = join(dir, "test_folderviews.cpp");
            const bin = join(dir, "test_folderviews");
            const headerPath = join(process.cwd(), "files/src/folderview.h");
            writeFileSync(
                cpp,
                `#include <QCoreApplication>
#include <QDir>
#include <QSettings>
#include <QUrl>
#include <cstdio>
#include <cstdlib>
#include "${headerPath}"

static void check(bool c, const char *m) {
    if (!c) { std::fprintf(stderr, "FAIL: %s\\n", m); std::exit(1); }
}

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString root = QString::fromUtf8(argv[1]);
    const QString confPath = root + "/files.conf";
    const QString photos = root + "/Photos";
    const QString sub2026 = photos + "/2026";
    const QString summer = sub2026 + "/Summer";
    const QString docs = root + "/Docs";
    QDir().mkpath(summer);
    QDir().mkpath(docs);

    const QUrl uPhotos = QUrl::fromLocalFile(photos);
    const QUrl uSub = QUrl::fromLocalFile(sub2026);
    const QUrl uSummer = QUrl::fromLocalFile(summer);
    const QUrl uDocs = QUrl::fromLocalFile(docs);

    // 1. Save "Always open in icon view" (browseIn=false) on Photos
    {
        QSettings s(confPath, QSettings::IniFormat);
        FolderViewPrefs::set(s, uPhotos, "icon", false);
    }
    // Simulate restart (fresh QSettings instance)
    {
        QSettings s(confPath, QSettings::IniFormat);
        const auto m = FolderViewPrefs::get(s, uPhotos);
        check(m.value("view").toString() == "icon", "Photos saved view survives restart");
        check(m.value("browseIn").toBool() == false, "Photos browseIn=false survives restart");
        check(FolderViewPrefs::effectiveView(s, uPhotos) == "icon", "Photos opens in icon view");
        check(FolderViewPrefs::effectiveView(s, uSub).isEmpty(), "Subfolder does not inherit when browseIn=false");
        check(FolderViewPrefs::effectiveView(s, uDocs).isEmpty(), "Unrelated folder stays unset");
    }

    // 2. Enable "Browse in icon view" on Photos and override 2026 to column (browseIn=false)
    {
        QSettings s(confPath, QSettings::IniFormat);
        FolderViewPrefs::set(s, uPhotos, "icon", true);
        FolderViewPrefs::set(s, uSub, "column", false);
    }
    // Simulate restart
    {
        QSettings s(confPath, QSettings::IniFormat);
        check(FolderViewPrefs::effectiveView(s, uPhotos) == "icon", "Photos opens in icon view");
        check(FolderViewPrefs::effectiveView(s, uSub) == "column", "2026 direct override wins over ancestor browseIn");
        check(FolderViewPrefs::effectiveView(s, uSummer) == "icon", "Summer inherits nearest ancestor with browseIn=true");
        check(FolderViewPrefs::effectiveView(s, uDocs).isEmpty(), "Sibling folder unaffected by Photos browseIn");
    }

    // 3. Clear Photos rule and verify persistence across restart
    {
        QSettings s(confPath, QSettings::IniFormat);
        FolderViewPrefs::clear(s, uPhotos);
    }
    {
        QSettings s(confPath, QSettings::IniFormat);
        check(FolderViewPrefs::effectiveView(s, uPhotos).isEmpty(), "Cleared Photos returns empty");
        check(FolderViewPrefs::effectiveView(s, uSummer).isEmpty(), "Summer no longer inherits cleared ancestor");
        check(FolderViewPrefs::effectiveView(s, uSub) == "column", "2026 entry remains intact");
    }

    // 4. Plain folder after visiting "Always open in list" (browseIn=false):
    //    verify resolve() returns empty view so FinderWindow reverts to browseView,
    //    forward and on Back.
    {
        QSettings s(confPath, QSettings::IniFormat);
        FolderViewPrefs::set(s, uPhotos, "list", false);
        QString browseView = "icon";
        auto nav = [&](const QUrl &u) -> QString {
            const auto res = FolderViewPrefs::resolve(s, u);
            const QString v = res.value("view").toString();
            if (!v.isEmpty()) {
                if (res.value("browseIn").toBool()) browseView = v;
                return v;
            }
            return browseView;
        };
        check(nav(uDocs) == "icon", "start in plain Docs -> icon");
        check(nav(uPhotos) == "list", "enter always-list Photos -> list");
        check(nav(uDocs) == "icon", "forward to plain Docs -> reverts to icon");
        check(nav(uPhotos) == "list", "Back to always-list Photos -> list");
        check(nav(uDocs) == "icon", "Back to plain Docs -> reverts to icon");
    }

    // 5. Per-folder Icon View options (label position & background picture) stay scoped to one folder across restart
    {
        QSettings s(confPath, QSettings::IniFormat);
        FolderViewPrefs::setOption(s, uPhotos, "iconLabelRight", true);
        FolderViewPrefs::setOption(s, uPhotos, "iconBackgroundMode", "picture");
        FolderViewPrefs::setOption(s, uPhotos, "iconBackgroundPicture", "file:///tmp/sky.png");
    }
    {
        QSettings s(confPath, QSettings::IniFormat);
        const auto pOpts = FolderViewPrefs::getOptions(s, uPhotos);
        const auto dOpts = FolderViewPrefs::getOptions(s, uDocs);
        check(pOpts.value("iconLabelRight").toBool() == true, "Photos keeps labelRight across restart");
        check(pOpts.value("iconBackgroundMode").toString() == "picture", "Photos keeps background picture mode");
        check(pOpts.value("iconBackgroundPicture").toString() == "file:///tmp/sky.png", "Photos keeps picture URL");
        check(dOpts.isEmpty(), "Docs has no per-folder icon options (uses defaults)");
    }

    // Per-folder List options & Group/Sort By persist per folder across restarts
    {
        QSettings s(confPath, QSettings::IniFormat);
        FolderViewPrefs::setOption(s, uPhotos, "iconSize", 96);
        FolderViewPrefs::setOption(s, uPhotos, "listTextSize", 15);
        FolderViewPrefs::setOption(s, uPhotos, "listLargeIcon", true);
        FolderViewPrefs::setOption(s, uPhotos, "groupBy", "kind");
        FolderViewPrefs::setOption(s, uPhotos, "sortColumn", "size");
        FolderViewPrefs::setOption(s, uPhotos, "sortAscending", true);
        s.sync();
    }
    {
        QSettings s(confPath, QSettings::IniFormat);
        const auto pOpts = FolderViewPrefs::getOptions(s, uPhotos);
        const auto dOpts = FolderViewPrefs::getOptions(s, uDocs);
        check(pOpts.value("iconSize").toInt() == 96, "Photos keeps status-bar iconSize 96");
        check(pOpts.value("listTextSize").toInt() == 15, "Photos keeps listTextSize 15");
        check(pOpts.value("listLargeIcon").toBool() == true, "Photos keeps listLargeIcon true");
        check(pOpts.value("groupBy").toString() == "kind", "Photos keeps groupBy kind");
        check(pOpts.value("sortColumn").toString() == "size", "Photos keeps sortColumn size");
        check(pOpts.value("sortAscending").toBool() == true, "Photos keeps reversed sortAscending true");
        check(dOpts.isEmpty(), "Docs remains unaffected by Photos icon/list/group/sort options");
    }

    std::printf("FOLDERVIEW_PREFS_OK\\n");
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
            expect(run.stdout).toContain("FOLDERVIEW_PREFS_OK");
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    });

    test("saved archive and quickActionsDisabled choices in files.conf round-trip cleanly via QSettings IniFormat", () => {
        const pkg = spawnSync("pkg-config", ["--cflags", "--libs", "Qt6Core"], { encoding: "utf8" });
        if (pkg.status !== 0) {
            throw new Error(`Qt6Core pkg-config unavailable: ${pkg.stderr}`);
        }
        const dir = mkdtempSync(join(tmpdir(), "ambrosia-filesconf-"));
        try {
            const cpp = join(dir, "test_conf.cpp");
            const bin = join(dir, "test_conf");
            writeFileSync(
                cpp,
                `#include <QCoreApplication>
#include <QDir>
#include <QSettings>
#include <QStringList>
#include <cstdio>
#include <cstdlib>

static void check(bool c, const char *m) {
    if (!c) { std::fprintf(stderr, "FAIL: %s\\n", m); std::exit(1); }
}

int main(int argc, char **argv) {
    QCoreApplication app(argc, argv);
    const QString confPath = QString::fromUtf8(argv[1]) + "/files.conf";

    // Simulate pre-existing user choices saved before trimming Files Advanced
    {
        QSettings writer(confPath, QSettings::IniFormat);
        writer.setValue("archiveExpandInto", "downloads");
        writer.setValue("archiveAfterExpand", "trash");
        writer.setValue("archiveRevealExpanded", false);
        writer.setValue("quickActionsDisabled", QStringList{"markup", "duplicate"});
        writer.sync();
    }

    // Both ArchiveSettingsWindow (Prefs) and System Settings (LoginItems) read the same INI file
    {
        QSettings reader(confPath, QSettings::IniFormat);
        check(reader.value("archiveExpandInto", "same").toString() == "downloads", "archiveExpandInto preserved");
        check(reader.value("archiveAfterExpand", "leave").toString() == "trash", "archiveAfterExpand preserved");
        check(reader.value("archiveRevealExpanded", true).toBool() == false, "archiveRevealExpanded preserved");
        const QStringList dis = reader.value("quickActionsDisabled").toStringList();
        check(dis.contains("markup") && dis.contains("duplicate") && !dis.contains("compress"), "quickActionsDisabled preserved");
    }

    // Toggle from System Settings side and confirm Files side sees updated value after sync()
    {
        QSettings settingsSide(confPath, QSettings::IniFormat);
        QSettings filesSide(confPath, QSettings::IniFormat);
        QStringList dis = settingsSide.value("quickActionsDisabled").toStringList();
        dis.removeAll("markup");
        dis.append("compress");
        settingsSide.setValue("quickActionsDisabled", dis);
        settingsSide.sync();

        filesSide.sync();
        const QStringList after = filesSide.value("quickActionsDisabled").toStringList();
        check(!after.contains("markup") && after.contains("duplicate") && after.contains("compress"), "live sync across processes");
        check(filesSide.value("archiveExpandInto").toString() == "downloads", "archive keys untouched");
    }

    std::printf("FILES_CONF_ROUNDTRIP_OK\\n");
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
            expect(run.stdout).toContain("FILES_CONF_ROUNDTRIP_OK");
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    });

    test("FinderWindow tabs restore browseView and folder options; StatusBar slider saves per-folder iconSize", () => {
        const fw = readFileSync("files/qml/FinderWindow.qml", "utf8");
        const tabStateStart = fw.indexOf("function tabState()");
        const tabStateBody = fw.slice(tabStateStart, tabStateStart + 350);
        expect(tabStateBody).toContain("browseView:");

        const takeTabStart = fw.indexOf("function takeTab(tab)");
        const takeTabBody = fw.slice(takeTabStart, takeTabStart + 700);
        expect(takeTabBody).toContain("browseView = tab.browseView");
        expect(takeTabBody).toContain("applyingFolderView_ = true;");
        expect(takeTabBody).toContain("view = tab.view;");
        expect(takeTabBody).toContain("applyingFolderView_ = false;");
        expect(takeTabBody).toContain("loadFolderOptions(tab.url);");

        const loadDefStart = fw.indexOf("function loadViewDefaults()");
        const loadDefBody = fw.slice(loadDefStart, loadDefStart + 900);
        expect(loadDefBody).toContain("listTextSize = 13;");
        expect(loadDefBody).toContain("listLargeIcon = false;");
        expect(loadDefBody).toContain("colTextSize = 13;");
        expect(loadDefBody).toContain("colShowIcons = true;");
        expect(loadDefBody).toContain("galleryThumbSize = 1;");
        expect(loadDefBody).toContain("galleryShowFilename = false;");
        expect(loadDefBody).toContain('applyGroupBy("none", false);');
        expect(loadDefBody).toContain('applySortBy("name", false, true);');

        const sb = readFileSync("files/qml/StatusBar.qml", "utf8");
        expect(sb).toContain('bar.finder.setFolderOption("iconSize"');
        expect(sb).not.toMatch(/setFromX[\s\S]{0,200}bar\.finder\.iconSize\s*=/);
        expect(sb).not.toMatch(/nudgeSize[\s\S]{0,200}bar\.finder\.iconSize\s*=/);
        expect(sb).not.toMatch(/Qt\.Key_Home[\s\S]{0,120}bar\.finder\.iconSize\s*=/);
    });

    test("ListPane headers route through finder.sortBy, sortAscending persists per folder and in defaults, and Sort By omits unbacked None", () => {
        const lp = readFileSync("files/qml/ListPane.qml", "utf8");
        expect(lp).toContain("pane.finder.sortBy(col, asc)");
        // Both Keys.onPressed and TapHandler route through pane.finder.sortBy
        expect((lp.match(/pane\.finder\.sortBy\(col, asc\)/g) ?? []).length).toBe(2);

        const fw = readFileSync("files/qml/FinderWindow.qml", "utf8");
        expect(fw).toContain('Prefs.setFolderOption(url, "sortAscending", asc)');
        expect(fw).toContain('typeof d.sortAscending === "boolean"');
        expect(fw).toContain('applySortBy("name", false, true);');

        const vo = readFileSync("files/qml/ViewOptionsCard.qml", "utf8");
        expect(vo).toContain("sortAscending: finder.model ? finder.model.ascending : true");
        const sortPopIdx = vo.indexOf('popupId: "sortBy"');
        expect(sortPopIdx).toBeGreaterThan(-1);
        const sortPopSlice = vo.slice(sortPopIdx, sortPopIdx + 440);
        expect(sortPopSlice).toContain('{ text: qsTr("Name"), value: "name" }');
        expect(sortPopSlice).toContain('{ text: qsTr("Kind"), value: "kind" }');
        expect(sortPopSlice).toContain('{ text: qsTr("Date Modified"), value: "date" }');
        expect(sortPopSlice).toContain('{ text: qsTr("Size"), value: "size" }');
        expect(sortPopSlice).not.toContain('"None"');
    });

    test("Round SM: Icon View empty/full folder art, 7/8 framed thumbnails, text previews, and Spotlight-matched item info", () => {
        const emptySvg = readFileSync("files/art/folder-empty.svg", "utf8");
        expect(emptySvg).not.toContain('id="paper"');
        const fullSvg = readFileSync("files/art/folder.svg", "utf8");
        expect(fullSvg).toContain('id="paper"');

        const cmake = readFileSync("files/CMakeLists.txt", "utf8");
        expect(cmake).toContain("art/folder-empty.svg");

        const mainCpp = readFileSync("files/src/main.cpp", "utf8");
        expect(mainCpp).toContain('art/folder-empty.svg');

        const thumbCpp = readFileSync("files/src/thumbnailer.cpp", "utf8");
        expect(thumbCpp).toContain('#include "thumbframe.h"');
        const thumbFrameH = readFileSync("files/src/thumbframe.h", "utf8");
        expect(thumbFrameH).toContain("const int inner = box * 7 / 8;");
        expect(thumbFrameH).toContain("QColor(255, 255, 255, 64)");
        expect(thumbFrameH).toContain("height * 3.0 / 4.0");
        expect(thumbFrameH).toContain("blurAlpha(shadow,");

        const fmCpp = readFileSync("files/src/foldermodel.cpp", "utf8");
        expect(fmCpp).toContain('{EmptyDirRole, "emptyDir"}');
        expect(fmCpp).toContain('{ItemInfoRole, "itemInfo"}');
        const metaSlice = fmCpp.slice(fmCpp.indexOf("FolderModel::itemMetaFor("), fmCpp.indexOf("FolderModel::data("));
        expect(metaSlice).toContain("FolderItemMeta::dispatch(");
        expect(metaSlice).toContain("finishItemMeta(");
        expect(metaSlice).not.toContain("::opendir(");
        expect(metaSlice).not.toContain("QThreadPool::globalInstance()");

        const itemMetaH = readFileSync("files/src/itemmeta.h", "utf8");
        expect(itemMetaH).toContain('QCoreApplication::translate("Ambrosia", "No items")');
        expect(itemMetaH).toContain("S_ISREG(st.st_mode)");
        expect(itemMetaH).toContain("out.readable = false;");
        expect(itemMetaH).toContain("out.emptyDir = false;");

        const fi = readFileSync("files/qml/FileIcon.qml", "utf8");
        expect(fi).toContain("property bool emptyFolder: false");
        expect(fi).toContain("folder-empty");
        expect(fi).toContain("icon.size * 7 / 8");

        const ip = readFileSync("files/qml/IconPane.qml", "utf8");
        expect(ip).toContain("required property bool emptyDir");
        expect(ip).toContain("required property string itemInfo");
        expect(ip).toContain("emptyFolder: cell.cellEmptyFolder");
        expect(ip).toContain("font.weight: 400");
        expect(ip).toContain('"GRAD": 400');
        expect(ip).toContain("y: name.y + name.paintedHeight + 1.0");
    });

    test("Round ADK: ListPane keeps Name readable (>= 227 pt) with horizontal scroll on half-tile & narrow windows, unchanged on wide windows", () => {
        const lp = readFileSync("files/qml/ListPane.qml", "utf8");
        expect(lp).toContain("readonly property real minNameEnd: Finder.nameText + 180");
        expect(lp).toContain("readonly property real tableRight: Math.max(stripeRight - 1, minNameEnd + secondaryW)");
        expect(lp).toContain("readonly property real tableW: tableStripeRight + Finder.rowInsetRight");
        expect(lp).toContain("readonly property real maxScrollX: Math.max(0, tableW - width)");
        expect(lp).toContain("onMaxScrollXChanged: if (scrollX > maxScrollX) scrollX = maxScrollX");

        // Verify the exact Finder column layout math across wide (737pt), half-tile (523pt), and min-width (335pt) panes:
        const nameText = 47;
        const rowInsetRight = 10;
        const minNameEnd = nameText + 180; // 227 pt (180 pt for filename text -> "Activity Monitor" unelided)
        const secondaryW = 181 + 97 + 121; // 399 pt (Date + Size + Kind)
        const compute = (paneW: number) => {
            const stripeRight = paneW - rowInsetRight;
            const tableRight = Math.max(stripeRight - 1, minNameEnd + secondaryW);
            const tableStripeRight = tableRight + 1;
            const kindX = tableRight - 121;
            const sizeX = kindX - 97;
            const dateX = sizeX - 181;
            const nameTextW = dateX - nameText - 8;
            const maxScrollX = Math.max(0, tableStripeRight + rowInsetRight - paneW);
            return { nameEnd: dateX, nameTextW, dateX, sizeX, kindX, maxScrollX };
        };

        // Wide window (922px -> 737px pane): zero horizontal scroll, exact original geometry
        const wide = compute(737);
        expect(wide.maxScrollX).toBe(0);
        expect(wide.nameEnd).toBe(737 - 10 - 1 - 399);
        expect(wide.nameTextW).toBeGreaterThan(250);

        // Half-tile window (708px -> 523px pane): Name stays 227pt (172pt text, never ~50pt), Date starts at 227pt, scrolls smoothly
        const half = compute(523);
        expect(half.nameEnd).toBe(minNameEnd);
        expect(half.nameTextW).toBeGreaterThanOrEqual(170);
        expect(half.dateX).toBeGreaterThanOrEqual(half.nameEnd);
        expect(half.maxScrollX).toBeGreaterThan(0);

        // Minimum-width window (520px -> 335px pane): Name never goes negative or overlaps Date Modified
        const minW = compute(335);
        expect(minW.nameEnd).toBe(minNameEnd);
        expect(minW.nameTextW).toBeGreaterThanOrEqual(170);
        expect(minW.dateX).toBe(minW.nameEnd);
        expect(minW.maxScrollX).toBeGreaterThan(half.maxScrollX);
    });
});
