import { existsSync, mkdirSync, readdirSync, statSync, utimesSync } from "fs";
import { cpus } from "os";
import { join } from "path";
import { spawnSync } from "child_process";

export const MAC_BUILD_ROOT = "/tmp/ambrosia-mac-build";

export const MAC_BUILDABLE_APPS = [
    "calculator",
    "calendar",
    "reminders",
    "mail",
    "messages",
    "fontbook",
    "notes",
    "textedit",
    "disk-utility",
] as const;

const SKIP_DIRS = new Set([".git", "build", "node_modules"]);

/**
 * Recursively finds the newest file mtime (in milliseconds) across the given
 * files and directories. Nonexistent paths are ignored; returns 0 if no files exist.
 */
export function newestMtimeMs(paths: readonly string[]): number {
    let newest = 0;
    const visit = (p: string): void => {
        if (!existsSync(p)) return;
        let st;
        try {
            st = statSync(p);
        } catch {
            return;
        }
        if (st.isFile()) {
            if (st.mtimeMs > newest) newest = st.mtimeMs;
            return;
        }
        if (!st.isDirectory()) return;
        let entries;
        try {
            entries = readdirSync(p, { withFileTypes: true });
        } catch {
            return;
        }
        for (const entry of entries) {
            if (entry.name === ".DS_Store") continue;
            if (entry.isDirectory() && SKIP_DIRS.has(entry.name)) continue;
            visit(join(p, entry.name));
        }
    };
    for (const p of paths) visit(p);
    return newest;
}

/**
 * Returns the source paths that affect a compiled app binary:
 * `<app>/src`, `<app>/qml`, `<app>/CMakeLists.txt`, `kit/`, and matching
 * `translations/ambrosia-<app>_*.ts` (+ `translations/ambrosia-kit_*.ts`).
 */
export function appSourcePaths(rootDir: string, app: string): string[] {
    const out = [
        join(rootDir, app, "src"),
        join(rootDir, app, "qml"),
        join(rootDir, app, "CMakeLists.txt"),
        join(rootDir, "kit"),
    ];
    const trDir = join(rootDir, "translations");
    if (existsSync(trDir)) {
        const appPrefix = `ambrosia-${app}_`;
        const kitPrefix = "ambrosia-kit_";
        try {
            for (const name of readdirSync(trDir)) {
                if (!name.endsWith(".ts")) continue;
                if (name.startsWith(appPrefix) || name.startsWith(kitPrefix)) {
                    out.push(join(trDir, name));
                }
            }
        } catch {
            // ignore unreadable translations dir
        }
    }
    return out;
}

/**
 * Returns true if the compiled binary for `app` under `buildRoot` is missing
 * or older than any source file in `<app>/{src,qml,CMakeLists.txt}`, `kit/`,
 * or `translations/ambrosia-<app>_*.ts`.
 */
export function isAppBuildStale(
    rootDir: string,
    app: string,
    buildRoot: string = MAC_BUILD_ROOT,
): boolean {
    const bin = join(buildRoot, app, `ambrosia-${app}`);
    if (!existsSync(bin)) return true;
    let binMtime = 0;
    try {
        binMtime = statSync(bin).mtimeMs;
    } catch {
        return true;
    }
    const srcMtime = newestMtimeMs(appSourcePaths(rootDir, app));
    return srcMtime > binMtime;
}

/**
 * Ensures each requested compiled app binary exists and is fresh under buildRoot.
 * Compares each binary's mtime against `<app>/{src,qml,CMakeLists.txt}`, `kit/`,
 * and `translations/ambrosia-<app>_*.ts`, running a fast incremental `cmake --build`
 * only for missing or stale apps (and remaining a fast no-op when already current).
 * Throws loudly if cmake/ninja/Qt6 is missing or build fails so tests never
 * silently turn green by skipping.
 *
 * Returns the list of apps that were rebuilt (empty when all were current).
 */
export function ensureBuiltApps(
    rootDir: string,
    apps: readonly string[],
    buildRoot: string = MAC_BUILD_ROOT,
): string[] {
    const stale = apps.filter((app) => isAppBuildStale(rootDir, app, buildRoot));
    if (stale.length === 0) return [];

    const cmake = spawnSync("which", ["cmake"], { encoding: "utf8" });
    if (cmake.status !== 0) {
        throw new Error(`Missing or stale compiled binaries (${stale.join(", ")}) and cmake is not installed.`);
    }
    const hasNinja = spawnSync("which", ["ninja"], { encoding: "utf8" }).status === 0;
    const prefixPaths = [
        "/opt/homebrew/opt/qt",
        "/opt/homebrew",
        "/usr/local/opt/qt",
        "/usr",
    ].filter((p) => existsSync(p));
    const jobs = String(Math.max(2, Math.min(6, cpus().length || 2)));

    mkdirSync(buildRoot, { recursive: true });
    for (const app of stale) {
        const srcDir = join(rootDir, app);
        const bldDir = join(buildRoot, app);
        const hasCache = existsSync(join(bldDir, "CMakeCache.txt"));
        if (!hasCache) {
            const cfgArgs = [
                "-S", srcDir,
                "-B", bldDir,
                ...(hasNinja ? ["-G", "Ninja"] : []),
                "-DCMAKE_BUILD_TYPE=RelWithDebInfo",
                ...(prefixPaths.length > 0 ? [`-DCMAKE_PREFIX_PATH=${prefixPaths.join(";")}`] : []),
            ];
            const cfg = spawnSync("cmake", cfgArgs, { encoding: "utf8", timeout: 120000 });
            if (cfg.status !== 0) {
                throw new Error(`CMake configure failed for ${app}:\n${cfg.stderr || cfg.stdout}`);
            }
        }
        const bld = spawnSync("cmake", ["--build", bldDir, "-j", jobs], { encoding: "utf8", timeout: 300000 });
        if (bld.status !== 0) {
            throw new Error(`CMake build failed for ${app}:\n${bld.stderr || bld.stdout}`);
        }
        const bin = join(bldDir, `ambrosia-${app}`);
        if (!existsSync(bin)) {
            throw new Error(`Expected built binary not found after build: ${bin}`);
        }
        // If only a non-CMake-tracked file (e.g. a translation .ts or an unused kit/ file)
        // triggered the check and ninja had no relink work, bump the binary mtime to now
        // so subsequent runs stay a fast no-op until a source file changes again.
        const srcMtime = newestMtimeMs(appSourcePaths(rootDir, app));
        if (statSync(bin).mtimeMs < srcMtime) {
            const now = new Date(Math.max(Date.now(), Math.ceil(srcMtime) + 1));
            utimesSync(bin, now, now);
        }
    }
    return stale;
}
