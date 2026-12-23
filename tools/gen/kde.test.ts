import { describe, expect, test } from "bun:test";
import { resolve } from "./resolve";
import { kde, kdeglobals } from "./targets/kde";

const resolved = resolve();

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
});
