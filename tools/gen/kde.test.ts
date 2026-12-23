import { describe, expect, test } from "bun:test";
import { readFileSync } from "node:fs";
import { resolve as resolvePath } from "node:path";
import { resolve } from "./resolve";
import { kde, kdeglobals } from "./targets/kde";

const resolved = resolve();
const root = resolvePath(import.meta.dir, "../..");

describe("KDE palette & kdeglobals generation", () => {
  test("kde() generates distinct Light and Dark color schemes", () => {
    const light = kde(resolved, "light");
    const dark = kde(resolved, "dark");
    expect(light).toContain("ColorScheme=AmbrosiaLight");
    expect(dark).toContain("ColorScheme=AmbrosiaDark");
    expect(light).toContain("[Colors:Selection]");
    expect(dark).toContain("[Colors:Window]");
  });

  test("kdeglobals() configures macOS-compatible KStandardShortcut bindings and look-and-feel", () => {
    const cfg = kdeglobals(resolved);
    expect(cfg).toContain("LookAndFeelPackage=org.ambrosia.desktop");
    expect(cfg).toContain("Preferences=Ctrl+,");
    expect(cfg).toContain("FindNext=Ctrl+G; F3");
    expect(cfg).toContain("FindPrev=Ctrl+Shift+G; Shift+F3");
    expect(cfg).toContain("Replace=Ctrl+Alt+F; Ctrl+R");
  });

  test("every MIME type in session/xdg/mimeapps.list is declared in its target .desktop file", () => {
    const desktopMap: Record<string, string> = {
      "org.ambrosia.files.desktop": "files/org.ambrosia.files.desktop",
      "org.ambrosia.archive.desktop": "files/org.ambrosia.archive.desktop",
      "org.ambrosia.preview.desktop": "preview-app/org.ambrosia.preview.desktop",
      "org.ambrosia.textedit.desktop": "textedit/org.ambrosia.textedit.desktop",
      "org.ambrosia.fontbook.desktop": "fontbook/org.ambrosia.fontbook.desktop",
      "org.ambrosia.diskutility.desktop": "disk-utility/org.ambrosia.diskutility.desktop",
      "org.ambrosia.mail.desktop": "mail/org.ambrosia.mail.desktop",
      "org.ambrosia.calendar.desktop": "calendar/org.ambrosia.calendar.desktop",
      "org.ambrosia.messages.desktop": "messages/org.ambrosia.messages.desktop",
      "org.ambrosia.music.desktop": "music/org.ambrosia.music.desktop",
    };
    const declared = new Map<string, Set<string>>();
    for (const [id, rel] of Object.entries(desktopMap)) {
      const content = readFileSync(resolvePath(root, rel), "utf8");
      const m = /^MimeType=(.+)$/m.exec(content);
      expect(m, `${rel} must have MimeType=`).not.toBeNull();
      declared.set(id, new Set((m?.[1] ?? "").split(";").filter(Boolean)));
    }
    const mimeapps = readFileSync(resolvePath(root, "session/xdg/mimeapps.list"), "utf8");
    for (const raw of mimeapps.split("\n")) {
      const line = raw.trim();
      if (!line || line.startsWith("#") || line.startsWith("[")) continue;
      const eq = line.indexOf("=");
      if (eq < 0) continue;
      const mime = line.slice(0, eq).trim();
      const target = line.slice(eq + 1).replace(/;+$/, "").trim();
      const set = declared.get(target);
      expect(set, `Unknown desktop target ${target} in mimeapps.list`).toBeDefined();
      expect(set!.has(mime), `${target} must declare MimeType ${mime}`).toBe(true);
    }
  });
});
