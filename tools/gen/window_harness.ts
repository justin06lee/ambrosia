import { spawnSync } from "node:child_process";
import { existsSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, symlinkSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { basename, join, resolve } from "node:path";

export interface FakeTypeSpec {
    name: string;
    singleton?: boolean;
    source: string;
}

export interface AppModuleBuild {
    rootTmpDir: string;
    moduleDir: string;
    moduleName: string;
    cleanup: () => void;
}

/**
 * Builds a real offscreen QML module directory for an Ambrosia app by reading
 * its CMakeLists.txt, symlinking EVERY real .qml/.js/.mjs file (including
 * ../kit/ aliases and singletons), and injecting only fake C++ backend QML types.
 *
 * This lets qmltestrunner load the REAL app windows (InfoWindow, EditorWindow,
 * PreviewWindow, InspectorWindow, MailWindow, SettingsWindow, etc.) offscreen,
 * drive them with real mouse/keyboard/menu events, and assert what reached the
 * fake backends.
 */
export function buildAppModule(
    repoRoot: string,
    appDirName: string,
    moduleName: string,
    fakeCppTypes: FakeTypeSpec[],
    parentTmpDir?: string,
): AppModuleBuild {
    const rootTmpDir = parentTmpDir ?? mkdtempSync(join(tmpdir(), `ambrosia-winharness-${appDirName}-`));
    const moduleDir = join(rootTmpDir, moduleName);
    mkdirSync(moduleDir, { recursive: true });

    const appDir = join(repoRoot, appDirName);
    const cmakePath = join(appDir, "CMakeLists.txt");
    const cmake = existsSync(cmakePath) ? readFileSync(cmakePath, "utf8") : "";

    const singletons = new Set<string>();
    const aliases = new Map<string, { target: string; typeName: string; aliasFile: string }>();

    // Parse set_source_files_properties(file1 [file2 ...] PROPERTIES ...) from CMakeLists.txt
    const propRe = /set_source_files_properties\(\s*([\s\S]*?)\s+PROPERTIES\s+([^)]+)\)/g;
    let m: RegExpExecArray | null;
    while ((m = propRe.exec(cmake)) !== null) {
        const srcListRaw = m[1];
        const props = m[2];
        if (!srcListRaw || !props)
            continue;
        const srcList = srcListRaw.trim().split(/\s+/).filter(Boolean);
        const isSingleton = /QT_QML_SINGLETON_TYPE\s+TRUE/.test(props);
        const aliasMatch = props.match(/QT_RESOURCE_ALIAS\s+([^\s)]+)/);
        const typeMatch = props.match(/QT_QML_SOURCE_TYPENAME\s+([^\s)]+)/);
        for (const srcRel of srcList) {
            const aliasFile = (srcList.length === 1 && aliasMatch?.[1]) ? basename(aliasMatch[1]) : basename(srcRel);
            const typeName = (srcList.length === 1 && typeMatch?.[1]) ? typeMatch[1] : aliasFile.replace(/\.qml$/, "");
            const absTarget = resolve(appDir, srcRel);
            if (existsSync(absTarget)) {
                aliases.set(aliasFile, { target: absTarget, typeName, aliasFile });
                if (isSingleton)
                    singletons.add(typeName);
            }
        }
    }

    const qmldirLines: string[] = [`module ${moduleName}`];
    const registeredTypes = new Set<string>();
    const linkedFiles = new Set<string>();

    const fakeNames = new Set(fakeCppTypes.map((f) => f.name));

    // 1. Write fake C++ backend types first (so they take priority if anything collides)
    for (const fake of fakeCppTypes) {
        const fileName = `${fake.name}.qml`;
        const content = fake.singleton && !fake.source.trimStart().startsWith("pragma Singleton")
            ? `pragma Singleton\n${fake.source}`
            : fake.source;
        writeFileSync(join(moduleDir, fileName), content);
        linkedFiles.add(fileName);
        registeredTypes.add(fake.name);
        qmldirLines.push(`${fake.singleton ? "singleton " : ""}${fake.name} 1.0 ${fileName}`);
    }

    const cfgExpr = "StandardPaths.writableLocation(StandardPaths.GenericConfigLocation)";
    const linkOrSandboxQml = (srcPath: string, dstPath: string) => {
        if (srcPath.endsWith(".qml")) {
            const text = readFileSync(srcPath, "utf8");
            if (text.includes(cfgExpr)) {
                const sandboxCfg = join(rootTmpDir, ".sandbox-home", ".config");
                mkdirSync(sandboxCfg, { recursive: true });
                writeFileSync(dstPath, text.replaceAll(cfgExpr, JSON.stringify(`file://${sandboxCfg}`)));
                return;
            }
        }
        symlinkSync(srcPath, dstPath);
    };

    // 2. Symlink ../kit/ and aliased files from CMakeLists.txt
    for (const [, info] of aliases) {
        if (linkedFiles.has(info.aliasFile) || fakeNames.has(info.typeName))
            continue;
        linkOrSandboxQml(info.target, join(moduleDir, info.aliasFile));
        linkedFiles.add(info.aliasFile);
        if (info.aliasFile.endsWith(".qml") && !registeredTypes.has(info.typeName)) {
            registeredTypes.add(info.typeName);
            qmldirLines.push(`${singletons.has(info.typeName) ? "singleton " : ""}${info.typeName} 1.0 ${info.aliasFile}`);
        }
    }

    // Also inspect QML_FILES block for any ../kit/*.qml without explicit alias
    const kitRefRe = /\.\.\/kit\/([A-Za-z0-9_.-]+\.(?:qml|mjs|js))/g;
    while ((m = kitRefRe.exec(cmake)) !== null) {
        const fn = m[1];
        if (!fn || linkedFiles.has(fn))
            continue;
        const abs = resolve(appDir, "../kit", fn);
        if (!existsSync(abs))
            continue;
        const typeName = fn.replace(/\.qml$/, "");
        if (fakeNames.has(typeName))
            continue;
        symlinkSync(abs, join(moduleDir, fn));
        linkedFiles.add(fn);
        if (fn.endsWith(".qml") && !registeredTypes.has(typeName)) {
            registeredTypes.add(typeName);
            qmldirLines.push(`${singletons.has(typeName) ? "singleton " : ""}${typeName} 1.0 ${fn}`);
        }
    }

    // 3. Symlink all real .qml / .js / .mjs files in appDir/qml/
    // If a .mjs/.js file imports "../../kit/...", rewrite to "../kit/..." and
    // symlink repoRoot/kit at rootTmpDir/kit so relative ES module imports work
    // identically to the real source tree.
    const kitLinkPath = join(rootTmpDir, "kit");
    const repoKitDir = join(repoRoot, "kit");
    const qmlDir = join(appDir, "qml");
    if (existsSync(qmlDir)) {
        for (const entry of readdirSync(qmlDir).sort()) {
            if (!/\.(qml|js|mjs)$/.test(entry))
                continue;
            if (linkedFiles.has(entry))
                continue;
            const typeName = entry.replace(/\.qml$/, "");
            if (entry.endsWith(".qml") && fakeNames.has(typeName))
                continue;
            const srcPath = join(qmlDir, entry);
            const dstPath = join(moduleDir, entry);
            if (/\.(m?js)$/.test(entry)) {
                let text = readFileSync(srcPath, "utf8");
                const relRe = /\.\.\/\.\.\/([A-Za-z0-9_.-]+)\//g;
                let rewritten = false;
                let rm: RegExpExecArray | null;
                while ((rm = relRe.exec(text)) !== null) {
                    const top = rm[1];
                    if (!top) continue;
                    const repoSub = join(repoRoot, top);
                    const linkSub = join(rootTmpDir, top);
                    if (existsSync(repoSub)) {
                        if (!existsSync(linkSub))
                            symlinkSync(repoSub, linkSub);
                        rewritten = true;
                    }
                }
                if (rewritten) {
                    writeFileSync(dstPath, text.replace(/\.\.\/\.\.\/([A-Za-z0-9_.-]+)\//g, "../$1/"));
                } else {
                    symlinkSync(srcPath, dstPath);
                }
            } else if (entry.endsWith(".qml")) {
                const text = readFileSync(srcPath, "utf8");
                if (text.includes(cfgExpr)) {
                    const sandboxCfg = join(rootTmpDir, ".sandbox-home", ".config");
                    mkdirSync(sandboxCfg, { recursive: true });
                    writeFileSync(dstPath, text.replaceAll(cfgExpr, JSON.stringify(`file://${sandboxCfg}`)));
                } else {
                    symlinkSync(srcPath, dstPath);
                }
            } else {
                symlinkSync(srcPath, dstPath);
            }
            linkedFiles.add(entry);
            if (entry.endsWith(".qml") && !registeredTypes.has(typeName)) {
                registeredTypes.add(typeName);
                qmldirLines.push(`${singletons.has(typeName) ? "singleton " : ""}${typeName} 1.0 ${entry}`);
            }
        }
    }

    writeFileSync(join(moduleDir, "qmldir"), qmldirLines.join("\n") + "\n");

    return {
        rootTmpDir,
        moduleDir,
        moduleName,
        cleanup: () => rmSync(rootTmpDir, { recursive: true, force: true }),
    };
}

/**
 * Shared QML helper snippet for traversing both visual items and Window children
 * by objectName inside TestCase functions.
 */
export const QML_FIND_HELPER = `
    function findByName(node, name) {
        if (!node) return null;
        if (node.objectName === name) return node;
        if (node.contentItem && node.contentItem !== node) {
            const hit = findByName(node.contentItem, name);
            if (hit) return hit;
        }
        const kids = node.children || [];
        for (let i = 0; i < kids.length; ++i) {
            const hit = findByName(kids[i], name);
            if (hit) return hit;
        }
        const res = node.data || [];
        for (let i = 0; i < res.length; ++i) {
            const item = res[i];
            if (item && item !== node) {
                const hit = findByName(item, name);
                if (hit) return hit;
            }
        }
        return null;
    }
    function typeText(tc, str) {
        for (let i = 0; i < str.length; ++i)
            tc.keyClick(str.charAt(i));
    }
`;

export function runQmlWindowTest(
    repoRoot: string,
    testDir: string,
    testFileName: string,
    testQmlSource: string,
    extraImportDirs: string[] = [],
    timeoutMs = 45000,
): { status: number | null; stdout: string; stderr: string } {
    const runner = "/opt/homebrew/bin/qmltestrunner";
    writeFileSync(join(testDir, testFileName), testQmlSource);
    const args = [
        "-platform", "offscreen",
        "-import", join(repoRoot, "dist/qml"),
        "-import", join(repoRoot, "tools/qmlshot/stubs"),
        "-import", testDir,
    ];
    for (const dir of extraImportDirs)
        args.push("-import", dir);
    args.push("-input", join(testDir, testFileName));

    const fakeHome = join(testDir, ".sandbox-home");
    const fakeCfg = join(fakeHome, ".config");
    const fakeData = join(fakeHome, ".local", "share");
    const fakeCache = join(fakeHome, ".cache");
    mkdirSync(fakeCfg, { recursive: true });
    mkdirSync(fakeData, { recursive: true });
    mkdirSync(fakeCache, { recursive: true });

    const res = spawnSync(runner, args, {
        encoding: "utf8",
        timeout: timeoutMs,
        env: {
            ...process.env,
            HOME: fakeHome,
            XDG_CONFIG_HOME: fakeCfg,
            XDG_DATA_HOME: fakeData,
            XDG_CACHE_HOME: fakeCache,
        },
    });
    return { status: res.status, stdout: res.stdout ?? "", stderr: res.stderr ?? "" };
}
