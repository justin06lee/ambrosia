import { existsSync, readdirSync, readFileSync, statSync, writeFileSync } from "node:fs";
import { basename, dirname, join, relative, resolve } from "node:path";

export interface AppReachability {
    app: string;
    total: number;
    reachableCount: number;
    unreachableCount: number;
    entryPoints: string[];
    reachable: string[];
    unreachable: string[];
}

export interface ReachabilityReport {
    totalFiles: number;
    reachableFiles: number;
    unreachableFiles: number;
    apps: AppReachability[];
    reachableSet: Set<string>;
    allFiles: string[];
}

const SKIP_DIRS = new Set([
    ".git",
    ".gusteau",
    ".ruri",
    "node_modules",
    "dist",
    "out",
    "tools",
    "build",
    "__pycache__",
]);

function walkFiles(dir: string, root: string, out: string[]): void {
    for (const entry of readdirSync(dir, { withFileTypes: true })) {
        if (entry.name.startsWith(".") || SKIP_DIRS.has(entry.name)) continue;
        const full = join(dir, entry.name);
        if (entry.isDirectory()) {
            walkFiles(full, root, out);
        } else if (entry.isFile() && entry.name.endsWith(".qml")) {
            out.push(relative(root, full).replace(/\\/g, "/"));
        }
    }
}

function isRegexStart(prevNonSpace: string): boolean {
    return prevNonSpace === "" || "=(,:;[!&|?{}\n+-*%^~<>".includes(prevNonSpace);
}

/**
 * Strip JS/QML line & block comments while preserving string literals and
 * regex literals (so /"/ or /'/ never unbalances quotes).
 */
function stripComments(src: string): string {
    let out = "";
    let i = 0;
    const n = src.length;
    let lastNonSpace = "";
    while (i < n) {
        const ch = src[i]!;
        const next = i + 1 < n ? src[i + 1]! : "";
        if (ch === '"' || ch === "'" || ch === "`") {
            const quote = ch;
            out += ch;
            i++;
            while (i < n) {
                const c = src[i]!;
                out += c;
                i++;
                if (c === "\\" && i < n) {
                    out += src[i]!;
                    i++;
                } else if (c === quote) {
                    break;
                }
            }
            lastNonSpace = quote;
            continue;
        }
        if (ch === "/" && next === "/") {
            i += 2;
            while (i < n && src[i] !== "\n") i++;
            continue;
        }
        if (ch === "/" && next === "*") {
            i += 2;
            while (i + 1 < n && !(src[i] === "*" && src[i + 1] === "/")) i++;
            i += 2;
            out += " ";
            continue;
        }
        if (ch === "/" && isRegexStart(lastNonSpace)) {
            // Skip regex literal safely (handling character classes [...] and escapes)
            let j = i + 1;
            let inClass = false;
            let closed = false;
            while (j < n && src[j] !== "\n") {
                const c = src[j]!;
                if (c === "\\") {
                    j += 2;
                    continue;
                }
                if (c === "[") inClass = true;
                else if (c === "]") inClass = false;
                else if (c === "/" && !inClass) {
                    j++;
                    while (j < n && /[a-z]/i.test(src[j]!)) j++;
                    closed = true;
                    break;
                }
                j++;
            }
            if (closed) {
                out += " /REGEX/ ";
                i = j;
                lastNonSpace = "/";
                continue;
            }
        }
        out += ch;
        if (!/\s/.test(ch)) lastNonSpace = ch;
        else if (ch === "\n") lastNonSpace = "\n";
        i++;
    }
    return out;
}

/**
 * Replace string literal contents with empty quotes so regexes for type
 * declarations don't match capitalized words inside strings.
 */
function maskStrings(code: string): string {
    let out = "";
    let i = 0;
    const n = code.length;
    while (i < n) {
        const ch = code[i]!;
        if (ch === '"' || ch === "'" || ch === "`") {
            const quote = ch;
            out += quote;
            i++;
            while (i < n) {
                const c = code[i]!;
                i++;
                if (c === "\\" && i < n) {
                    i++;
                } else if (c === quote) {
                    break;
                }
            }
            out += quote;
            continue;
        }
        out += ch;
        i++;
    }
    return out;
}

function collectCppFiles(dir: string): string[] {
    if (!existsSync(dir)) return [];
    const out: string[] = [];
    for (const entry of readdirSync(dir, { withFileTypes: true })) {
        const full = join(dir, entry.name);
        if (entry.isDirectory()) out.push(...collectCppFiles(full));
        else if (entry.isFile() && /\.(cpp|cc|h|hpp)$/.test(entry.name)) out.push(full);
    }
    return out;
}

function appGroupOf(relPath: string): string {
    const first = relPath.split("/")[0]!;
    return first;
}

export function scanReachability(rootDir: string): ReachabilityReport {
    const root = resolve(rootDir);
    const allFiles: string[] = [];
    walkFiles(root, root, allFiles);
    allFiles.sort();

    // Index QML files by (group -> Map<TypeName, relPath[]>) and global kit map
    const byGroup = new Map<string, string[]>();
    const typeMapByDir = new Map<string, Map<string, string>>();
    const singletonFiles = new Set<string>();

    for (const rel of allFiles) {
        const grp = appGroupOf(rel);
        const arr = byGroup.get(grp) ?? [];
        arr.push(rel);
        byGroup.set(grp, arr);

        const dir = dirname(rel);
        const typeName = basename(rel, ".qml");
        let dirMap = typeMapByDir.get(dir);
        if (!dirMap) {
            dirMap = new Map();
            typeMapByDir.set(dir, dirMap);
        }
        dirMap.set(typeName, rel);

        const head = readFileSync(join(root, rel), "utf8").slice(0, 256);
        if (/^\s*pragma\s+Singleton\b/m.test(head)) {
            singletonFiles.add(rel);
        }
    }

    // Parse kit/ files and QT_QML_SOURCE_TYPENAME aliases referenced in each app's CMakeLists.txt
    const appKitFiles = new Map<string, Map<string, string>>();
    for (const grp of byGroup.keys()) {
        const cmPath = join(root, grp, "CMakeLists.txt");
        if (!existsSync(cmPath)) continue;
        const cm = readFileSync(cmPath, "utf8");
        const m = new Map<string, string>();
        for (const match of cm.matchAll(/(?:\.\.\/)?kit\/([A-Z][A-Za-z0-9_]*)\.qml/g)) {
            const typeName = match[1]!;
            const kitRel = `kit/${typeName}.qml`;
            if (existsSync(join(root, kitRel))) {
                m.set(typeName, kitRel);
            }
        }
        // Handle set_source_files_properties(<file> PROPERTIES ... QT_QML_SOURCE_TYPENAME <Alias>)
        for (const match of cm.matchAll(/set_source_files_properties\s*\(\s*([^\s)]+\.qml)\s+PROPERTIES[^)]*QT_QML_SOURCE_TYPENAME\s+([A-Z][A-Za-z0-9_]*)/g)) {
            const srcRel = relative(root, resolve(root, grp, match[1]!)).replace(/\\/g, "/");
            const alias = match[2]!;
            if (existsSync(join(root, srcRel))) {
                m.set(alias, srcRel);
            }
        }
        appKitFiles.set(grp, m);
    }
    // Also expose all kit/*.qml as fallback when a file imports Kit or resides in kit/
    const kitDirMap = typeMapByDir.get("kit") ?? new Map<string, string>();

    // Determine real runtime entry points per app
    const entryPointsByGroup = new Map<string, Set<string>>();
    const addEntry = (grp: string, rel: string) => {
        if (!existsSync(join(root, rel))) return;
        let set = entryPointsByGroup.get(grp);
        if (!set) {
            set = new Set();
            entryPointsByGroup.set(grp, set);
        }
        set.add(rel);
    };

    for (const grp of byGroup.keys()) {
        if (grp === "shell") {
            addEntry("shell", "shell/shell.qml");
            continue;
        }
        if (grp === "packaging") {
            addEntry("packaging", "packaging/sddm-theme/Main.qml");
            continue;
        }
        if (grp === "session") {
            addEntry("session", "session/kwin-effects/ambrosia_mission/contents/ui/main.qml");
            addEntry("session", "session/plasma-shell/org.ambrosia.desktop/contents/lockscreen/LockScreen.qml");
            addEntry("session", "session/kwin-outline/outline.qml");
            addEntry("session", "session/look-and-feel/org.ambrosia.desktop/contents/windowswitcher/WindowSwitcher.qml");
            continue;
        }
        if (grp === "kit") {
            continue; // kit components are reachable iff a reachable app/shell instantiates them
        }

        // Scan C++ sources in <grp>/src for loadFromModule / QQmlComponent / AlertWindow
        const cppFiles = collectCppFiles(join(root, grp, "src"));
        const qmlDirMap = typeMapByDir.get(`${grp}/qml`) ?? new Map<string, string>();
        const kitMap = appKitFiles.get(grp) ?? new Map<string, string>();
        for (const cpp of cppFiles) {
            const code = stripComments(readFileSync(cpp, "utf8"));
            for (const m of code.matchAll(/loadFromModule\s*\([^,]+,\s*(?:QStringLiteral\s*\(\s*)?"([A-Z][A-Za-z0-9_]*)"/g)) {
                const t = m[1]!;
                const hit = qmlDirMap.get(t) ?? kitMap.get(t);
                if (hit) addEntry(grp, hit);
            }
            for (const m of code.matchAll(/QQmlComponent\s+\w+\s*\([^,]+,\s*[^,]+,\s*(?:QStringLiteral\s*\(\s*)?"([A-Z][A-Za-z0-9_]*)"/g)) {
                const t = m[1]!;
                const hit = qmlDirMap.get(t) ?? kitMap.get(t);
                if (hit) addEntry(grp, hit);
            }
            if (/#include\s+"(?:\.\.\/)*kit\/alert\.h"/.test(code) || /\bAlert::/.test(code)) {
                const aw = qmlDirMap.get("AlertWindow") ?? kitMap.get("AlertWindow");
                if (aw) addEntry(grp, aw);
            }
            // Direct .qml references in C++ (e.g. QUrl("qrc:/.../Foo.qml"))
            for (const m of code.matchAll(/"([^"\n]*?([A-Za-z0-9_]+)\.qml)"/g)) {
                const t = m[2]!;
                const hit = qmlDirMap.get(t) ?? kitMap.get(t);
                if (hit) addEntry(grp, hit);
            }
        }
    }

    // Helper: resolve a type name or .qml filename from a given source file
    const resolveTarget = (fromRel: string, nameOrFile: string): string | null => {
        const clean = nameOrFile.endsWith(".qml") ? basename(nameOrFile, ".qml") : nameOrFile;
        const fromDir = dirname(fromRel);
        const grp = appGroupOf(fromRel);

        // Relative path with subdirectory (e.g. "../kit/Foo.qml" or "sub/Foo.qml")
        if (nameOrFile.includes("/") && nameOrFile.endsWith(".qml")) {
            const cand = relative(root, resolve(root, fromDir, nameOrFile)).replace(/\\/g, "/");
            if (existsSync(join(root, cand)) && statSync(join(root, cand)).isFile()) return cand;
        }

        const localMap = typeMapByDir.get(fromDir);
        if (localMap?.has(clean)) return localMap.get(clean)!;

        // App's qml/ directory (if coming from a subdir or .mjs)
        const appQmlMap = typeMapByDir.get(`${grp}/qml`);
        if (appQmlMap?.has(clean)) return appQmlMap.get(clean)!;

        // Kit files declared in the app's CMakeLists.txt
        const appKit = appKitFiles.get(grp);
        if (appKit?.has(clean)) return appKit.get(clean)!;

        // Kit files referenced from another kit file
        if (grp === "kit" && kitDirMap.has(clean)) return kitDirMap.get(clean)!;

        // Shared Ambrosia QML module controls sourced from kit/
        if ((clean === "PopupButton" || clean === "FocusTrap" || clean === "ScrollKeeper") && kitDirMap.has(clean)) return kitDirMap.get(clean)!;

        return null;
    };

    // BFS starting from every entry point
    const reachableSet = new Set<string>();
    const visitedScripts = new Set<string>();
    const queue: string[] = [];

    for (const set of entryPointsByGroup.values()) {
        for (const rel of set) {
            if (!reachableSet.has(rel)) {
                reachableSet.add(rel);
                queue.push(rel);
            }
        }
    }

    const enqueue = (target: string | null) => {
        if (!target) return;
        if (!reachableSet.has(target)) {
            reachableSet.add(target);
            queue.push(target);
        }
    };

    const scanFileRefs = (rel: string, isScript: boolean) => {
        const raw = readFileSync(join(root, rel), "utf8");
        const noComments = stripComments(raw);
        const masked = maskStrings(noComments);

        // 1. Any explicit .qml string literal (Loader source, Qt.createComponent, page tables, StackView)
        for (const m of noComments.matchAll(/["'`]([^"'`\n]*?\.qml)["'`]/g)) {
            const lit = m[1]!;
            enqueue(resolveTarget(rel, lit));
        }

        // 1b. Preferences.show("<Module>", "<TypeName>") C++ helper (kit/preferences.h)
        for (const m of noComments.matchAll(/\bPreferences\.show\s*\(\s*["'][^"']+["']\s*,\s*["']([A-Z][A-Za-z0-9_]*)["']\s*\)/g)) {
            enqueue(resolveTarget(rel, m[1]!));
        }

        // 2. Local JS/MJS imports: scan them too for dynamic .qml tables
        for (const m of noComments.matchAll(/import\s+["']([^"']+\.(?:m?js))["']/g)) {
            const jsRel = relative(root, resolve(root, dirname(rel), m[1]!)).replace(/\\/g, "/");
            if (existsSync(join(root, jsRel)) && !visitedScripts.has(jsRel)) {
                visitedScripts.add(jsRel);
                scanFileRefs(jsRel, true);
            }
        }

        if (isScript) return;

        // Collect inline `component Foo:` names so we don't confuse local inline components with files
        const inlineComponents = new Set<string>();
        for (const m of masked.matchAll(/\bcomponent\s+([A-Z][A-Za-z0-9_]*)\s*:/g)) {
            inlineComponents.add(m[1]!);
        }

        // 3. Instantiated QML types: `TypeName {` or `Alias.TypeName {` (and `property TypeName ...`)
        for (const m of masked.matchAll(/(?:^|[^A-Za-z0-9_])(?:[A-Z][A-Za-z0-9_]*\.)?([A-Z][A-Za-z0-9_]*)\s*\{/gm)) {
            const t = m[1]!;
            if (inlineComponents.has(t)) continue;
            enqueue(resolveTarget(rel, t));
        }

        // 4. Singleton usages: `SingletonName.prop` (only resolves if target has `pragma Singleton`)
        for (const m of masked.matchAll(/\b([A-Z][A-Za-z0-9_]*)\.[a-zA-Z_]/g)) {
            const t = m[1]!;
            if (inlineComponents.has(t)) continue;
            const target = resolveTarget(rel, t);
            if (target && singletonFiles.has(target)) {
                enqueue(target);
            }
        }

        // 5. Type references in property declarations or `as TypeName` or `Component` bindings
        for (const m of masked.matchAll(/\bproperty\s+([A-Z][A-Za-z0-9_]*)\b/g)) {
            const t = m[1]!;
            if (inlineComponents.has(t)) continue;
            enqueue(resolveTarget(rel, t));
        }

        // 6. CMake/import Kit/Ambrosia singletons or components inside shell/kit
        for (const m of noComments.matchAll(/import\s+["'](\.\.\/[^"']+)["']/g)) {
            const dirRel = relative(root, resolve(root, dirname(rel), m[1]!)).replace(/\\/g, "/");
            const dirMap = typeMapByDir.get(dirRel);
            if (dirMap) {
                for (const m2 of masked.matchAll(/\b([A-Z][A-Za-z0-9_]*)\s*\{/g)) {
                    const hit = dirMap.get(m2[1]!);
                    if (hit) enqueue(hit);
                }
                for (const m2 of masked.matchAll(/\b([A-Z][A-Za-z0-9_]*)\.[a-zA-Z_]/g)) {
                    const hit = dirMap.get(m2[1]!);
                    if (hit && singletonFiles.has(hit)) enqueue(hit);
                }
            }
        }
    };

    while (queue.length > 0) {
        const cur = queue.shift()!;
        scanFileRefs(cur, false);
    }

    const apps: AppReachability[] = [];
    for (const [app, files] of byGroup.entries()) {
        const reachable = files.filter((f) => reachableSet.has(f)).sort();
        const unreachable = files.filter((f) => !reachableSet.has(f)).sort();
        const entries = [...(entryPointsByGroup.get(app) ?? [])].sort();
        apps.push({
            app,
            total: files.length,
            reachableCount: reachable.length,
            unreachableCount: unreachable.length,
            entryPoints: entries,
            reachable,
            unreachable,
        });
    }
    apps.sort((a, b) => b.unreachableCount - a.unreachableCount || a.app.localeCompare(b.app));

    const totalFiles = allFiles.length;
    const reachableFiles = allFiles.filter((f) => reachableSet.has(f)).length;
    return {
        totalFiles,
        reachableFiles,
        unreachableFiles: totalFiles - reachableFiles,
        apps,
        reachableSet,
        allFiles,
    };
}

export function syncGapsReachability(rootDir: string): { updatedLines: number } {
    const root = resolve(rootDir);
    const report = scanReachability(root);
    const gapsPath = join(root, "docs/GAPS.md");
    const raw = readFileSync(gapsPath, "utf8");

    // Build lookup by basename as fallback when a line only mentions Foo.qml
    const byBasename = new Map<string, string[]>();
    for (const rel of report.allFiles) {
        const b = basename(rel);
        const arr = byBasename.get(b) ?? [];
        arr.push(rel);
        byBasename.set(b, arr);
    }

    const startMarker = "<!-- REACHABILITY-SUMMARY-START -->";
    const endMarker = "<!-- REACHABILITY-SUMMARY-END -->";
    const tableLines: string[] = [
        startMarker,
        "## QML Reachability Summary (generated by `bun run tools/reachability.ts`)",
        "",
        `Total QML files scanned from app/shell/session/packaging entry points: **${report.reachableFiles}/${report.totalFiles} reachable**, **${report.unreachableFiles} unreachable**.`,
        "Non-regression enforced by `tools/gen/reachability.test.ts` (unreachable counts per app and total cannot increase).",
        "",
        "| App / Area | Reachable | Unreachable | Total |",
        "|---|---:|---:|---:|",
        ...report.apps.map((a) => `| \`${a.app}\` | ${a.reachableCount} | ${a.unreachableCount} | ${a.total} |`),
        `| **Total** | **${report.reachableFiles}** | **${report.unreachableFiles}** | **${report.totalFiles}** |`,
        endMarker,
    ];
    const block = tableLines.join("\n");

    let text = raw;
    if (text.includes(startMarker) && text.includes(endMarker)) {
        const s = text.indexOf(startMarker);
        const e = text.indexOf(endMarker) + endMarker.length;
        text = text.slice(0, s) + block + text.slice(e);
    } else {
        const anchor = "## Open, biggest first";
        const idx = text.indexOf(anchor);
        if (idx >= 0) {
            text = text.slice(0, idx) + block + "\n\n" + text.slice(idx);
        } else {
            text = block + "\n\n" + text;
        }
    }

    // Annotate every bullet line in GAPS.md that references one or more .qml files
    // with a factual [reachable] / [unreachable] / [reachable R/T] tag (idempotent).
    const lines = text.split("\n");
    let updatedLines = 0;
    let inSummary = false;
    for (let i = 0; i < lines.length; ++i) {
        const line = lines[i]!;
        if (line.includes(startMarker)) { inSummary = true; continue; }
        if (line.includes(endMarker)) { inSummary = false; continue; }
        if (inSummary) continue;
        if (!/^\s*-\s+/.test(line)) continue;
        if (!line.includes(".qml")) continue;

        // Strip any prior reachability tag so re-runs stay idempotent
        const cleaned = line.replace(/\s+`\[(?:reachable|unreachable|reachable \d+\/\d+)\]`/g, "");

        const matchedFiles = new Set<string>();
        // Expand brace lists like `dir/qml/{A,B,C}.qml`
        for (const m of cleaned.matchAll(/([a-z0-9_-]+(?:\/[a-z0-9_-]+)*)\/\{([A-Za-z0-9_,\s]+)\}\.qml/g)) {
            const prefix = m[1]!;
            for (const part of m[2]!.split(",")) {
                const p = `${prefix}/${part.trim()}.qml`;
                if (report.allFiles.includes(p)) matchedFiles.add(p);
            }
        }
        // Full relative paths like `mail/qml/RemindMeSheet.qml`
        for (const m of cleaned.matchAll(/\b([a-z0-9_-]+(?:\/[a-z0-9_-]+)*\/[A-Za-z0-9_]+\.qml)\b/g)) {
            const p = m[1]!;
            if (report.allFiles.includes(p)) matchedFiles.add(p);
        }
        // Bare `Foo.qml` when unique in repo
        for (const m of cleaned.matchAll(/`([A-Z][A-Za-z0-9_]+\.qml)`/g)) {
            const cands = byBasename.get(m[1]!);
            if (cands && cands.length === 1) matchedFiles.add(cands[0]!);
        }

        if (matchedFiles.size === 0) continue;
        let reach = 0;
        for (const f of matchedFiles) {
            if (report.reachableSet.has(f)) reach++;
        }
        const tag = reach === matchedFiles.size
            ? "`[reachable]`"
            : reach === 0
                ? "`[unreachable]`"
                : `\`[reachable ${reach}/${matchedFiles.size}]\``;

        // Insert right after the leading bullet (`- ` or `- [x] ` or `- [ ] `)
        const nextLine = cleaned.replace(/^(\s*-\s+(?:\[[ xX]\]\s+)?)/, `$1${tag} `);
        if (nextLine !== line) {
            lines[i] = nextLine;
            updatedLines++;
        }
    }

    writeFileSync(gapsPath, lines.join("\n"));
    return { updatedLines };
}

if (import.meta.main) {
    const args = process.argv.slice(2);
    if (args.includes("--sync-gaps")) {
        const res = syncGapsReachability(process.cwd());
        console.log(`Synced docs/GAPS.md reachability summary and tagged ${res.updatedLines} surface lines.`);
    } else if (args.includes("--json")) {
        const report = scanReachability(process.cwd());
        console.log(
            JSON.stringify(
                {
                    totalFiles: report.totalFiles,
                    reachableFiles: report.reachableFiles,
                    unreachableFiles: report.unreachableFiles,
                    apps: report.apps,
                },
                null,
                2,
            ),
        );
    } else if (args.includes("--list")) {
        const report = scanReachability(process.cwd());
        const target = args[args.indexOf("--list") + 1];
        for (const a of report.apps) {
            if (target && a.app !== target) continue;
            console.log(`=== ${a.app} (${a.reachableCount}/${a.total} reachable, ${a.unreachableCount} unreachable) ===`);
            for (const f of a.unreachable) console.log(`  ${f}`);
        }
    } else {
        const report = scanReachability(process.cwd());
        console.log(`Ambrosia QML Reachability: ${report.reachableFiles}/${report.totalFiles} reachable, ${report.unreachableFiles} unreachable\n`);
        console.log("| App / Area | Reachable | Unreachable | Total |");
        console.log("|---|---:|---:|---:|");
        for (const a of report.apps) {
            console.log(`| \`${a.app}\` | ${a.reachableCount} | ${a.unreachableCount} | ${a.total} |`);
        }
        console.log(`| **Total** | **${report.reachableFiles}** | **${report.unreachableFiles}** | **${report.totalFiles}** |`);
    }
}
