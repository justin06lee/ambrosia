#!/usr/bin/env bun
// Validates Qt Linguist .ts catalogs under translations/, generates
// shell/translations_ko.mjs from translations/ambrosia-shell_ko.ts so the
// Quickshell shell shares the exact same catalog source, and compiles .ts -> .qm
// into dist/translations/ whenever lrelease/lrelease6 is installed.
import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { basename, join, resolve } from "node:path";

const ROOT = resolve(import.meta.dir, "..");
const TS_DIR = join(ROOT, "translations");
const OUT_QM = join(ROOT, "dist/translations");

export function unescapeXml(s: string): string {
    return s
        .replace(/&lt;/g, "<")
        .replace(/&gt;/g, ">")
        .replace(/&quot;/g, '"')
        .replace(/&apos;/g, "'")
        .replace(/&amp;/g, "&")
        .replace(/\\n/g, "\n");
}

export function parseTsCatalog(xml: string): Record<string, string> {
    const map: Record<string, string> = Object.create(null);
    const re = /<message>\s*<source>([\s\S]*?)<\/source>\s*<translation[^>]*>([\s\S]*?)<\/translation>\s*<\/message>/g;
    let m: RegExpExecArray | null;
    while ((m = re.exec(xml)) !== null) {
        const src = unescapeXml(m[1] ?? "");
        const dst = unescapeXml(m[2] ?? "");
        if (src && dst) map[src] = dst;
    }
    return map;
}

function findLrelease(): string | null {
    for (const cand of ["lrelease6", "/usr/lib/qt6/bin/lrelease", "lrelease", "/opt/homebrew/opt/qt/bin/lrelease", "/usr/local/opt/qt/bin/lrelease"]) {
        const r = spawnSync(cand, ["-version"], { encoding: "utf8" });
        if (r.status === 0) return cand;
    }
    return null;
}

if (import.meta.main) {
    const generated: string[] = [];
    for (const lang of ["ko", "ar"]) {
        const tsPath = join(TS_DIR, `ambrosia-shell_${lang}.ts`);
        if (!existsSync(tsPath)) continue;
        const shellMap = parseTsCatalog(readFileSync(tsPath, "utf8"));
        const entries = Object.entries(shellMap)
            .sort(([a], [b]) => a.localeCompare(b))
            .map(([k, v]) => `    ${JSON.stringify(k)}: ${JSON.stringify(v)},`)
            .join("\n");
        const mjs = `// Generated from translations/ambrosia-shell_${lang}.ts by tools/build-translations.ts — do not edit by hand.\nexport const ${lang} = {\n${entries}\n};\n`;
        writeFileSync(join(ROOT, `shell/translations_${lang}.mjs`), mjs, "utf8");
        generated.push(`shell/translations_${lang}.mjs (${Object.keys(shellMap).length})`);
    }

    const lrelease = findLrelease();
    if (lrelease) {
        mkdirSync(OUT_QM, { recursive: true });
        for (const f of readdirSync(TS_DIR).sort()) {
            if (!f.endsWith(".ts")) continue;
            const src = join(TS_DIR, f);
            const qm = join(OUT_QM, basename(f, ".ts") + ".qm");
            const r = spawnSync(lrelease, ["-silent", src, "-qm", qm], { encoding: "utf8" });
            if (r.status !== 0) {
                console.error(`lrelease failed on ${f}:`, r.stderr || r.stdout);
                process.exit(1);
            }
        }
        console.log(`build-translations: generated ${generated.join(", ")} and compiled .qm files with ${lrelease}`);
    } else {
        console.log(`build-translations: generated ${generated.join(", ")} (lrelease not present locally)`);
    }
}
