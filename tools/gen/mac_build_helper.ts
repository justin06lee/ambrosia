import { existsSync, mkdirSync } from "fs";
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

/**
 * Ensures each requested compiled app binary exists under MAC_BUILD_ROOT.
 * If missing (e.g. after a reboot clears /tmp), configures and builds it with
 * CMake + Ninja (-j 2). Throws loudly if cmake/ninja/Qt6 is missing or build fails
 * so tests never silently turn green by skipping.
 */
export function ensureBuiltApps(rootDir: string, apps: readonly string[]): void {
    const missing = apps.filter((app) => !existsSync(join(MAC_BUILD_ROOT, app, `ambrosia-${app}`)));
    if (missing.length === 0) return;

    const cmake = spawnSync("which", ["cmake"], { encoding: "utf8" });
    if (cmake.status !== 0) {
        throw new Error(`Missing compiled binaries (${missing.join(", ")}) and cmake is not installed.`);
    }
    const hasNinja = spawnSync("which", ["ninja"], { encoding: "utf8" }).status === 0;
    const prefixPaths = [
        "/opt/homebrew/opt/qt",
        "/opt/homebrew",
        "/usr/local/opt/qt",
        "/usr",
    ].filter((p) => existsSync(p));

    mkdirSync(MAC_BUILD_ROOT, { recursive: true });
    for (const app of missing) {
        const srcDir = join(rootDir, app);
        const bldDir = join(MAC_BUILD_ROOT, app);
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
        const bld = spawnSync("cmake", ["--build", bldDir, "-j", "2"], { encoding: "utf8", timeout: 300000 });
        if (bld.status !== 0) {
            throw new Error(`CMake build failed for ${app}:\n${bld.stderr || bld.stdout}`);
        }
        const bin = join(bldDir, `ambrosia-${app}`);
        if (!existsSync(bin)) {
            throw new Error(`Expected built binary not found after build: ${bin}`);
        }
    }
}
