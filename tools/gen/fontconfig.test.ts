import { describe, expect, test } from "bun:test";
import { fontconfig } from "./targets/fontconfig";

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
});
