import { describe, expect, test } from "bun:test";
import { addMessage, getItem, setVerdict, toMarkdown } from "./review";

describe("design review state", () => {
  test("stores verdicts and threads locally, guards prototype keys, and exports clean markdown", async () => {
    await setVerdict("__proto__", "approve");
    await setVerdict("constructor", "change");
    expect(getItem("__proto__")).toEqual({ thread: [] });
    expect(getItem("constructor")).toEqual({ thread: [] });

    await setVerdict("dock-glass", "approve");
    await addMessage("dock-glass", "  Specular rim looks sharp\nacross dark & light.  ");
    expect(getItem("dock-glass").verdict).toBe("approve");
    expect(getItem("dock-glass").thread[0]?.text).toBe("Specular rim looks sharp\nacross dark & light.");

    const md = toMarkdown(new Map([["dock-glass", "Dock Glass"], ["empty-item", "Empty"]]));
    expect(md).toContain("## Dock Glass (looks right)");
    expect(md).toContain("- **you:** Specular rim looks sharp across dark & light.");
    expect(md).not.toContain("Empty");
  });
});
