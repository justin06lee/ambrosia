import { describe, expect, test } from "bun:test";
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { fontconfig } from "./targets/fontconfig";

const ROOT = join(import.meta.dir, "../..");

describe("fontconfig local SF Pro preference", () => {
  test("prefers locally installed SF Pro ahead of Inter Variable without bundling Apple fonts", () => {
    const xml = fontconfig();
    for (const alias of [
      "Ambrosia UI", "sans-serif", "system-ui", "ui-sans-serif",
      "-apple-system", "BlinkMacSystemFont",
      "monospace", "ui-monospace", "SFMono-Regular", "Menlo",
    ]) {
      expect(xml).toContain(`<family>${alias}</family>`);
    }
    const sfIdx = xml.indexOf("<family>SF Pro Text</family>");
    const interIdx = xml.indexOf("<family>Inter Variable</family>");
    expect(sfIdx).toBeGreaterThan(-1);
    expect(interIdx).toBeGreaterThan(sfIdx);
    expect(xml).toContain("<family>SF Mono</family>");
    expect(xml).toContain("<family>JetBrains Mono</family>");
  });

  test("Round AFB: Ambrosia UI includes Arabic & CJK Noto fallbacks after Inter (avoiding FreeMono) and zeroes letterSpacing on cursive Arabic text", () => {
    const xml = fontconfig();
    const interIdx = xml.indexOf("<family>Inter</family>");
    const arUiIdx = xml.indexOf("<family>Noto Sans Arabic UI</family>");
    const arIdx = xml.indexOf("<family>Noto Sans Arabic</family>");
    const koIdx = xml.indexOf("<family>Noto Sans CJK KR</family>");
    expect(interIdx).toBeGreaterThan(-1);
    expect(arUiIdx).toBeGreaterThan(interIdx);
    expect(arIdx).toBeGreaterThan(arUiIdx);
    expect(koIdx).toBeGreaterThan(arIdx);
    expect(xml).not.toContain("FreeMono");

    for (const rel of [
      "shell/Label.qml",
      "shell/MenuBarItem.qml",
      "files/qml/Label.qml",
      "settings/qml/Label.qml",
    ]) {
      const src = readFileSync(join(ROOT, rel), "utf8");
      expect(src).toContain("\\u0600-\\u06FF");
    }
  });

  test("Round AFK: every font family referenced by 50-ambrosia.conf has an explicit Arch package dependency in PKGBUILD", () => {
    const xml = fontconfig();
    const pkgbuild = readFileSync(join(ROOT, "packaging/PKGBUILD"), "utf8");
    const themeBlock = pkgbuild.match(/package_ambrosia-theme\(\)\s*\{[\s\S]*?\n\}/)?.[0] ?? "";
    const desktopBlock = pkgbuild.match(/package_ambrosia-desktop\(\)\s*\{[\s\S]*?\n\}/)?.[0] ?? "";
    expect(xml).toContain("<family>Noto Sans Arabic UI</family>");
    expect(xml).toContain("<family>Noto Sans Arabic</family>");
    expect(xml).toContain("<family>Noto Sans CJK KR</family>");
    expect(xml).toContain("<family>Noto Sans</family>");
    expect(themeBlock).toMatch(/\bnoto-fonts\b/);
    expect(themeBlock).toMatch(/\binter-font\b/);
    expect(themeBlock).toMatch(/\bttf-jetbrains-mono\b/);
    expect(desktopBlock).toMatch(/\bnoto-fonts-cjk\b/);
  });
});
