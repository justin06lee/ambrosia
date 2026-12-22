import { describe, expect, test } from "bun:test";
import { readdirSync, readFileSync, statSync } from "node:fs";
import { join, relative } from "node:path";

const ROOT = join(import.meta.dir, "../..");

function collectQml(dir: string, out: string[] = []): string[] {
    let entries: string[];
    try {
        entries = readdirSync(dir);
    } catch {
        return out;
    }
    for (const entry of entries) {
        if (entry === "out" || entry === "dist" || entry === "node_modules" || entry.startsWith(".")) continue;
        const full = join(dir, entry);
        let st;
        try {
            st = statSync(full);
        } catch {
            continue;
        }
        if (st.isDirectory()) collectQml(full, out);
        else if (entry.endsWith(".qml")) out.push(full);
    }
    return out;
}

describe("QML runtime hygiene", () => {
    test("no QML file declares a property alias targeting a capitalized Singleton", () => {
        const offenders: string[] = [];
        const re = /^\s*property\s+alias\s+\w+\s*:\s*([A-Z][A-Za-z0-9_]*)\./;
        for (const file of collectQml(ROOT)) {
            const lines = readFileSync(file, "utf8").split("\n");
            lines.forEach((line, idx) => {
                if (re.test(line)) {
                    offenders.push(`${relative(ROOT, file)}:${idx + 1}: ${line.trim()}`);
                }
            });
        }
        expect(offenders).toEqual([]);
    });

    test("no QML file calls nonexistent About.open (use About.show)", () => {
        const offenders: string[] = [];
        for (const file of collectQml(ROOT)) {
            const lines = readFileSync(file, "utf8").split("\n");
            lines.forEach((line, idx) => {
                if (/\bAbout\.open\s*\(/.test(line)) {
                    offenders.push(`${relative(ROOT, file)}:${idx + 1}: ${line.trim()}`);
                }
            });
        }
        expect(offenders).toEqual([]);
    });
});
