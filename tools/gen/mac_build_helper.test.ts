import { describe, expect, test } from "bun:test";
import { mkdirSync, mkdtempSync, rmSync, utimesSync, writeFileSync } from "fs";
import { tmpdir } from "os";
import { join } from "path";
import { appSourcePaths, ensureBuiltApps, isAppBuildStale, newestMtimeMs } from "./mac_build_helper";

function setMtime(path: string, sec: number): void {
    const d = new Date(sec * 1000);
    utimesSync(path, d, d);
}

describe("mac_build_helper mtime freshness detection (Round AIO)", () => {
    test("detects missing binary, fresh binary (no-op), and stale app src/qml/CMakeLists/kit/translations sources", () => {
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-aio-fresh-"));
        try {
            const root = join(tmp, "repo");
            const bld = join(tmp, "build");
            mkdirSync(join(root, "notes", "src"), { recursive: true });
            mkdirSync(join(root, "notes", "qml"), { recursive: true });
            mkdirSync(join(root, "kit"), { recursive: true });
            mkdirSync(join(root, "translations"), { recursive: true });
            mkdirSync(join(bld, "notes"), { recursive: true });

            const srcCpp = join(root, "notes", "src", "main.cpp");
            const qmlFile = join(root, "notes", "qml", "NotesWindow.qml");
            const cmakeFile = join(root, "notes", "CMakeLists.txt");
            const kitFile = join(root, "kit", "i18n.h");
            const notesTs = join(root, "translations", "ambrosia-notes_ko.ts");
            const kitTs = join(root, "translations", "ambrosia-kit_ar.ts");
            const otherTs = join(root, "translations", "ambrosia-mail_ko.ts");
            const bin = join(bld, "notes", "ambrosia-notes");

            const baseSec = 1_700_000_000;
            for (const f of [srcCpp, qmlFile, cmakeFile, kitFile, notesTs, kitTs, otherTs]) {
                writeFileSync(f, "// test\n");
                setMtime(f, baseSec);
            }

            // 1. Missing binary => stale
            expect(isAppBuildStale(root, "notes", bld)).toBe(true);

            // 2. Binary newer than all sources => fresh, and ensureBuiltApps is a no-op
            writeFileSync(bin, "binary");
            setMtime(bin, baseSec + 100);
            expect(isAppBuildStale(root, "notes", bld)).toBe(false);
            expect(ensureBuiltApps(root, ["notes"], bld)).toEqual([]);

            // 3. Unrelated app's translation does NOT mark notes stale
            setMtime(otherTs, baseSec + 200);
            expect(appSourcePaths(root, "notes")).not.toContain(otherTs);
            expect(isAppBuildStale(root, "notes", bld)).toBe(false);

            // 4. Newer <app>/src => stale
            setMtime(srcCpp, baseSec + 300);
            expect(isAppBuildStale(root, "notes", bld)).toBe(true);
            setMtime(bin, baseSec + 350);
            expect(isAppBuildStale(root, "notes", bld)).toBe(false);

            // 5. Newer <app>/qml => stale
            setMtime(qmlFile, baseSec + 400);
            expect(isAppBuildStale(root, "notes", bld)).toBe(true);
            setMtime(bin, baseSec + 450);
            expect(isAppBuildStale(root, "notes", bld)).toBe(false);

            // 6. Newer <app>/CMakeLists.txt => stale
            setMtime(cmakeFile, baseSec + 500);
            expect(isAppBuildStale(root, "notes", bld)).toBe(true);
            setMtime(bin, baseSec + 550);
            expect(isAppBuildStale(root, "notes", bld)).toBe(false);

            // 7. Newer kit/ file => stale
            setMtime(kitFile, baseSec + 600);
            expect(isAppBuildStale(root, "notes", bld)).toBe(true);
            setMtime(bin, baseSec + 650);
            expect(isAppBuildStale(root, "notes", bld)).toBe(false);

            // 8. Newer translations/ambrosia-notes_*.ts => stale
            setMtime(notesTs, baseSec + 700);
            expect(isAppBuildStale(root, "notes", bld)).toBe(true);
            setMtime(bin, baseSec + 750);
            expect(isAppBuildStale(root, "notes", bld)).toBe(false);

            // 9. Newer translations/ambrosia-kit_*.ts => stale
            setMtime(kitTs, baseSec + 800);
            expect(isAppBuildStale(root, "notes", bld)).toBe(true);
            expect(newestMtimeMs([join(root, "does-not-exist")])).toBe(0);
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });
});
