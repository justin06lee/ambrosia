// Shared Undo/Redo stack helper for native Ambrosia apps.
//
// Each apply(entry, direction) callback ("undo" | "redo") returns either:
//   - "ok" (or { status: "ok", entry?: updatedEntry }):
//       action succeeded; entry moves to the opposite stack.
//   - "gone" (or { status: "gone" }):
//       target no longer exists (erased message, permanently deleted note,
//       deleted playlist/album/font); drop this stale entry and automatically
//       continue to the next entry so Cmd+Z never gets stuck.
//   - "conflict" (or { status: "conflict" }):
//       target was modified elsewhere or collides with a newer item of the
//       same name/id; drop this entry and STOP without reverting any
//       unrelated earlier action in the same keypress.
//   - "refused" (or { status: "refused" }):
//       transient / read-only / full-disk save failure; keep the entry on
//       top of the stack and stop so the user can retry once writable.

export function createState(limit = 50) {
    const cap = Number(limit);
    return { undo: [], redo: [], limit: Number.isFinite(cap) && cap > 0 ? Math.floor(cap) : 50 };
}

export function push(state, entry) {
    const limit = state && state.limit > 0 ? state.limit : 50;
    const prev = state && Array.isArray(state.undo) ? state.undo : [];
    return {
        undo: prev.concat([entry]).slice(-limit),
        redo: [],
        limit: limit,
    };
}

export function canUndo(state) {
    return Boolean(state && Array.isArray(state.undo) && state.undo.length > 0);
}

export function canRedo(state) {
    return Boolean(state && Array.isArray(state.redo) && state.redo.length > 0);
}

export function undoLabel(state) {
    return canUndo(state) ? String(state.undo[state.undo.length - 1]?.label ?? "") : "";
}

export function redoLabel(state) {
    return canRedo(state) ? String(state.redo[state.redo.length - 1]?.label ?? "") : "";
}

function step(state, fromKey, toKey, direction, apply) {
    const limit = state && state.limit > 0 ? state.limit : 50;
    let from = state && Array.isArray(state[fromKey]) ? state[fromKey].slice() : [];
    let to = state && Array.isArray(state[toKey]) ? state[toKey].slice() : [];
    let dropped = 0;

    while (from.length > 0) {
        const entry = from[from.length - 1];
        const raw = apply(entry, direction);
        const status = typeof raw === "string" ? raw : (raw && typeof raw.status === "string" ? raw.status : "refused");
        const nextEntry = (raw && typeof raw === "object" && raw.entry !== undefined) ? raw.entry : entry;
        if (status === "ok") {
            from = from.slice(0, -1);
            to = to.concat([nextEntry]).slice(-limit);
            return {
                applied: true,
                status: "ok",
                dropped: dropped,
                state: {
                    undo: fromKey === "undo" ? from : to,
                    redo: fromKey === "redo" ? from : to,
                    limit: limit,
                },
            };
        }
        if (status === "gone") {
            from = from.slice(0, -1);
            dropped += 1;
            continue;
        }
        if (status === "conflict") {
            from = from.slice(0, -1);
            dropped += 1;
            return {
                applied: false,
                status: "conflict",
                dropped: dropped,
                state: {
                    undo: fromKey === "undo" ? from : to,
                    redo: fromKey === "redo" ? from : to,
                    limit: limit,
                },
            };
        }
        return {
            applied: false,
            status: "refused",
            dropped: dropped,
            state: {
                undo: fromKey === "undo" ? from : to,
                redo: fromKey === "redo" ? from : to,
                limit: limit,
            },
        };
    }

    return {
        applied: false,
        status: dropped > 0 ? "gone" : "empty",
        dropped: dropped,
        state: {
            undo: fromKey === "undo" ? from : to,
            redo: fromKey === "redo" ? from : to,
            limit: limit,
        },
    };
}

export function undo(state, apply) {
    return step(state, "undo", "redo", "undo", apply);
}

export function redo(state, apply) {
    return step(state, "redo", "undo", "redo", apply);
}
