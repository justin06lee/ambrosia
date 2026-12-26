import { describe, expect, test } from "bun:test";
import { lstatSync, readdirSync, readFileSync } from "fs";
import { join, relative } from "path";

const ROOT = join(import.meta.dir, "../..");

const SECURITY_PAGES = [
    "settings/qml/PrivacyPage.qml",
    "settings/qml/PrivacyAppsPage.qml",
    "settings/qml/NetworkPage.qml",
    "settings/qml/SharingPage.qml",
    "settings/qml/SoftwareUpdatePage.qml",
    "settings/qml/LockScreenPage.qml",
    "settings/qml/PasswordPage.qml",
    "settings/qml/UsersPage.qml",
    "settings/qml/BatteryPage.qml",
    "settings/qml/FocusPage.qml",
    "settings/qml/StoragePage.qml",
    "settings/qml/WallpaperPage.qml",
];

const CONSUMER_DIRS = [
    "settings/src", "shell", "session", "packaging", "files", "kit",
];

function collectConsumerTexts(): Map<string, string> {
    const out = new Map<string, string>();
    const skip = new Set(["build", "out", "dist", "node_modules", "__pycache__"]);
    function walk(dir: string) {
        let entries: string[];
        try {
            entries = readdirSync(dir);
        } catch {
            return;
        }
        for (const entry of entries) {
            if (skip.has(entry) || entry.startsWith(".")) continue;
            const full = join(dir, entry);
            const st = lstatSync(full);
            if (st.isSymbolicLink()) continue;
            if (st.isDirectory()) {
                walk(full);
            } else if (st.isFile() && /\.(qml|cpp|h|mjs|js|ts|sh|py|conf)$/.test(entry) && !entry.endsWith(".test.ts")) {
                out.set(relative(ROOT, full), readFileSync(full, "utf8"));
            }
        }
    }
    for (const d of CONSUMER_DIRS) walk(join(ROOT, d));
    return out;
}

describe("Settings security, privacy, sharing, firewall, update & account controls honesty", () => {
    test("every Preferences key used by a security/privacy/sharing/update/lock/user pane has a real runtime consumer outside Settings", () => {
        const consumers = collectConsumerTexts();
        const unbacked: string[] = [];

        for (const page of SECURITY_PAGES) {
            const src = readFileSync(join(ROOT, page), "utf8");
            const keys = new Set<string>();
            for (const m of src.matchAll(/Preferences\.all\.([A-Za-z0-9_]+)/g)) keys.add(m[1]!);
            for (const m of src.matchAll(/Preferences\.set\(\s*"([A-Za-z0-9_]+)"/g)) keys.add(m[1]!);

            for (const key of keys) {
                let hasConsumer = false;
                for (const [, text] of consumers) {
                    if (text.includes(key)) {
                        hasConsumer = true;
                        break;
                    }
                }
                if (!hasConsumer)
                    unbacked.push(`${page}: Preferences.${key} has no non-Settings runtime consumer`);
            }
        }
        expect(unbacked).toEqual([]);
    });

    test("Firewall backend never fabricates an active state when no firewall service is installed", () => {
        const netCpp = readFileSync(join(ROOT, "settings/src/network.cpp"), "utf8");
        expect(netCpp).toContain("if (m_firewallBackend.isEmpty())");
        expect(netCpp).not.toMatch(/if\s*\(\s*m_firewallBackend\.isEmpty\(\)\s*\)\s*\{\s*m_firewallActive\s*=\s*on;/);

        for (const page of ["settings/qml/NetworkPage.qml", "settings/qml/PrivacyPage.qml"]) {
            const qml = readFileSync(join(ROOT, page), "utf8");
            expect(qml).not.toContain("firewallEnabled");
            expect(qml).toContain("Network.firewallBackend !== \"\"");
        }
    });

    test("Disk Encryption reads real mountinfo + dm-crypt UUID and returns empty (Unknown) when unreadable", () => {
        const privCpp = readFileSync(join(ROOT, "settings/src/privacy.cpp"), "utf8");
        expect(privCpp).toContain("/proc/self/mountinfo");
        expect(privCpp).toContain("CRYPT-");
        expect(privCpp).toContain("return {};");

        const privQml = readFileSync(join(ROOT, "settings/qml/PrivacyPage.qml"), "utf8");
        expect(privQml).toContain("Privacy.diskEncryption");
        expect(privQml).toContain("qsTr(\"Unknown\")");
    });

    test("Sharing rows without a live system backend do not fall back to Preferences", () => {
        const sharingQml = readFileSync(join(ROOT, "settings/qml/SharingPage.qml"), "utf8");
        expect(sharingQml).not.toContain("Preferences.all[key]");
        expect(sharingQml).not.toContain("Preferences.all[infoSheet.prefKey]");
        expect(sharingQml).not.toContain("Preferences.set(row.key");
        expect(sharingQml).not.toContain("Preferences.set(infoSheet.prefKey");
    });

    test("Disk Utility EraseSecurityOptionsSheet only advertises backed 1-pass zero-fill (never unimplemented DOE/DoD multi-pass)", () => {
        const secQml = readFileSync(join(ROOT, "disk-utility/qml/EraseSecurityOptionsSheet.qml"), "utf8");
        expect(secQml).not.toContain("5220-22 M");
        expect(secQml).not.toContain("7 times");
        expect(secQml).not.toContain("US Department of Energy");
        expect(secQml).toContain("single pass of zeros");
    });
});
