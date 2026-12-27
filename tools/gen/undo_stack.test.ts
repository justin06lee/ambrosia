import { describe, expect, test } from "bun:test";
// @ts-ignore JS module imported by native QML apps
import * as Undo from "../../kit/undo.mjs";

describe("kit/undo.mjs shared Undo/Redo stack", () => {
    test("pushes entries, enforces limit, clears redo on new push, and exposes labels", () => {
        let s = Undo.createState(3);
        expect(Undo.canUndo(s)).toBe(false);
        expect(Undo.canRedo(s)).toBe(false);
        expect(Undo.undoLabel(s)).toBe("");

        s = Undo.push(s, { id: 1, label: "First" });
        s = Undo.push(s, { id: 2, label: "Second" });
        s = Undo.push(s, { id: 3, label: "Third" });
        s = Undo.push(s, { id: 4, label: "Fourth" });
        expect(s.undo.map((e: any) => e.id)).toEqual([2, 3, 4]);
        expect(Undo.undoLabel(s)).toBe("Fourth");

        const r1 = Undo.undo(s, () => "ok");
        expect(r1.applied).toBe(true);
        expect(r1.status).toBe("ok");
        s = r1.state;
        expect(Undo.undoLabel(s)).toBe("Third");
        expect(Undo.redoLabel(s)).toBe("Fourth");

        // Pushing a new action clears redo stack
        s = Undo.push(s, { id: 5, label: "Fifth" });
        expect(Undo.canRedo(s)).toBe(false);
        expect(Undo.undoLabel(s)).toBe("Fifth");
    });

    test("drops stale 'gone' entries and cascades to the next valid entry without getting stuck", () => {
        let s = Undo.createState(50);
        s = Undo.push(s, { id: "valid-old", label: "Archive" });
        s = Undo.push(s, { id: "erased-1", label: "Delete 1" });
        s = Undo.push(s, { id: "erased-2", label: "Delete 2" });

        const seen: string[] = [];
        const res = Undo.undo(s, (entry: any) => {
            seen.push(entry.id);
            return entry.id.startsWith("erased-") ? "gone" : "ok";
        });
        expect(res.applied).toBe(true);
        expect(res.status).toBe("ok");
        expect(res.dropped).toBe(2);
        expect(seen).toEqual(["erased-2", "erased-1", "valid-old"]);
        expect(Undo.canUndo(res.state)).toBe(false);
        expect(Undo.canRedo(res.state)).toBe(true);
        expect(Undo.redoLabel(res.state)).toBe("Archive");
    });

    test("drops all stale 'gone' entries cleanly when nothing valid remains", () => {
        let s = Undo.createState(50);
        s = Undo.push(s, { id: "gone-a", label: "A" });
        s = Undo.push(s, { id: "gone-b", label: "B" });

        const res = Undo.undo(s, () => "gone");
        expect(res.applied).toBe(false);
        expect(res.status).toBe("gone");
        expect(res.dropped).toBe(2);
        expect(Undo.canUndo(res.state)).toBe(false);
        expect(Undo.canRedo(res.state)).toBe(false);
    });

    test("keeps 'refused' entry on top so user can retry once writable, and supports updated entry return", () => {
        let s = Undo.createState(50);
        s = Undo.push(s, { id: "older", label: "Older" });
        s = Undo.push(s, { id: "top", label: "Top", key: "trash/1" });

        let readOnly = true;
        const refused = Undo.undo(s, () => (readOnly ? "refused" : "ok"));
        expect(refused.applied).toBe(false);
        expect(refused.status).toBe("refused");
        expect(refused.dropped).toBe(0);
        s = refused.state;
        // Entry MUST stay on top of undo stack (not dropped, not moved to redo)!
        expect(Undo.undoLabel(s)).toBe("Top");
        expect(Undo.canRedo(s)).toBe(false);

        // Once writable, retry succeeds and updates entry key cleanly for Redo!
        readOnly = false;
        const ok = Undo.undo(s, (entry: any) => ({ status: "ok", entry: { ...entry, key: "notes/1" } }));
        expect(ok.applied).toBe(true);
        s = ok.state;
        expect(Undo.undoLabel(s)).toBe("Older");
        expect(Undo.redoLabel(s)).toBe("Top");
        expect((s.redo[0] as any).key).toBe("notes/1");
    });

    test("drops a 'conflict' entry and STOPS without cascading to unrelated earlier actions (Round WY)", () => {
        let s = Undo.createState(50);
        s = Undo.push(s, { id: "earlier-ok", label: "Earlier" });
        s = Undo.push(s, { id: "conflicted", label: "Conflicted" });

        const seen: string[] = [];
        const res = Undo.undo(s, (entry: any) => {
            seen.push(entry.id);
            return entry.id === "conflicted" ? "conflict" : "ok";
        });
        expect(res.applied).toBe(false);
        expect(res.status).toBe("conflict");
        expect(res.dropped).toBe(1);
        // MUST NOT have touched "earlier-ok"!
        expect(seen).toEqual(["conflicted"]);
        expect(Undo.canUndo(res.state)).toBe(true);
        expect(Undo.undoLabel(res.state)).toBe("Earlier");
        expect(Undo.canRedo(res.state)).toBe(false);

        // Next explicit Cmd+Z now undoes "earlier-ok" cleanly!
        const r2 = Undo.undo(res.state, (entry: any) => {
            seen.push(entry.id);
            return "ok";
        });
        expect(r2.applied).toBe(true);
        expect(seen).toEqual(["conflicted", "earlier-ok"]);
    });
});
