// Pure crash-safe scheduled-send queue processor for Ambrosia Mail.
// Processes due items one at a time, persisting after each attempt:
// - Ensures every item has a stable draftId before sending so retries never
//   leak duplicate drafts.
// - Successful sends are removed immediately so a mid-batch quit never re-sends them.
// - Failed sends stay saved with failed=true & lastError so no mail is lost and
//   the 1s timer will not hammer the server while keeping failures visible to retry.
// - Carries scheduledId through fallback / compose / undo-send so fixing and
//   sending a failed scheduled message removes the scheduled entry once sent.

export function dropScheduled(list, id, persistFn) {
    const items = Array.isArray(list) ? list.slice() : [];
    if (!id)
        return items;
    const next = items.filter(x => x && x.id !== id);
    if (next.length !== items.length && persistFn)
        persistFn(next);
    return next;
}

export function upsertScheduled(list, entry, persistFn) {
    const items = Array.isArray(list) ? list.slice() : [];
    if (!entry || !entry.id)
        return items;
    const filtered = items.filter(x => x && x.id !== entry.id);
    const next = filtered.concat([entry]).sort((a, b) => Number(a.sendAt) - Number(b.sendAt));
    if (persistFn)
        persistFn(next);
    return next;
}

export function updateScheduledContent(list, id, patch, persistFn) {
    const items = Array.isArray(list) ? list.slice() : [];
    if (!id || !patch || typeof patch !== "object")
        return { list: items, updated: false, item: null };
    let updated = false;
    let updatedItem = null;
    const next = items.map(x => {
        if (!x || x.id !== id)
            return x;
        updated = true;
        updatedItem = Object.assign({}, x, {
            draftId: (patch.draftId !== undefined && String(patch.draftId).trim() !== "")
                ? String(patch.draftId)
                : (x.draftId || ""),
            to: patch.to !== undefined ? String(patch.to) : (x.to || ""),
            cc: patch.cc !== undefined ? String(patch.cc) : (x.cc || ""),
            bcc: patch.bcc !== undefined ? String(patch.bcc) : (x.bcc || ""),
            subject: patch.subject !== undefined ? String(patch.subject) : (x.subject || ""),
            body: patch.body !== undefined ? String(patch.body) : (x.body || ""),
            attachments: Array.isArray(patch.attachments) ? patch.attachments.slice() : (Array.isArray(x.attachments) ? x.attachments.slice() : [])
        });
        return updatedItem;
    });
    if (updated && persistFn)
        persistFn(next);
    return { list: next, updated, item: updatedItem };
}

export function recoverInterruptedScheduled(list, persistFn) {
    const items = Array.isArray(list) ? list.slice() : [];
    let recovered = 0;
    const next = items.map(x => {
        if (!x || !x.attempted)
            return x;
        recovered++;
        return Object.assign({}, x, {
            attempted: false,
            failed: true,
            lastError: "Previous send was interrupted — check Sent before retrying.",
        });
    });
    if (recovered > 0 && persistFn)
        persistFn(next);
    return { list: next, recovered };
}

export function processDueScheduled(list, now, sendFn, persistFn, ensureDraftFn) {
    const items = Array.isArray(list) ? list.slice() : [];
    const due = items.filter(x => x && !x.failed && !x.attempted && Number(x.sendAt) <= now);
    if (due.length === 0)
        return { list: items, sent: 0, failed: 0, firstFail: null, firstErr: "", toast: "" };

    let current = items.slice();
    let sent = 0;
    let failed = 0;
    let firstFail = null;
    let firstErr = "";

    for (let i = 0; i < due.length; i++) {
        let it = due[i];
        if ((!it.draftId || String(it.draftId).trim() === "") && ensureDraftFn) {
            try {
                const ensured = String(ensureDraftFn(it) || "");
                if (ensured !== "") {
                    it = Object.assign({}, it, { draftId: ensured });
                    current = current.map(x => (x.id === it.id ? it : x));
                    if (persistFn)
                        persistFn(current);
                }
            } catch (e) {
                // Keep empty draftId if draft creation threw; sendFn will report error.
            }
        }
        // Persist attempted=true to disk BEFORE invoking SMTP/sendFn so a crash or quit
        // mid-send never causes the next launch to automatically re-send the same email.
        // If persisting fails (read-only / full disk / corrupt store), abort without sending!
        const markedAttempt = Object.assign({}, it, { attempted: true, attemptedAt: now, failed: false });
        const withAttempt = current.map(x => (x.id === it.id ? markedAttempt : x));
        if (persistFn && persistFn(withAttempt) === false) {
            const diskErr = "Couldn’t save scheduled send state to disk — message was not sent.";
            failed++;
            if (firstFail === null) {
                firstFail = Object.assign({}, it, { failed: true, lastError: diskErr, failedAt: now });
                firstErr = diskErr;
            }
            continue;
        }
        it = markedAttempt;
        current = withAttempt;

        let err = "";
        try {
            err = String(sendFn(it) || "");
        } catch (e) {
            err = String(e && e.message ? e.message : e || "Send failed");
        }
        if (err === "") {
            current = current.filter(x => x.id !== it.id);
            sent++;
        } else {
            const marked = Object.assign({}, it, { attempted: false, failed: true, lastError: err, failedAt: now });
            current = current.map(x => (x.id === it.id ? marked : x));
            failed++;
            if (firstFail === null) {
                firstFail = marked;
                firstErr = err;
            }
        }
        if (persistFn)
            persistFn(current);
    }

    let toast = "";
    if (failed > 0) {
        toast = sent > 0
            ? (sent + " scheduled sent; " + failed + " failed: " + firstErr)
            : (failed === 1
                ? ("Scheduled message failed: " + firstErr)
                : (failed + " scheduled messages failed: " + firstErr));
    } else if (sent > 0) {
        toast = sent === 1 ? "Scheduled message sent" : (sent + " scheduled messages sent");
    }

    return { list: current, sent, failed, firstFail, firstErr, toast };
}

export function sendScheduledNow(list, id, now, sendFn, persistFn, ensureDraftFn) {
    const items = Array.isArray(list) ? list.slice() : [];
    let item = items.find(x => x && x.id === id);
    if (!item)
        return { list: items, found: false, ok: false, err: "", item: null };

    let current = items.slice();
    if ((!item.draftId || String(item.draftId).trim() === "") && ensureDraftFn) {
        try {
            const ensured = String(ensureDraftFn(item) || "");
            if (ensured !== "") {
                item = Object.assign({}, item, { draftId: ensured });
                current = current.map(x => (x.id === id ? item : x));
                if (persistFn)
                    persistFn(current);
            }
        } catch (e) {
            // Continue to sendFn.
        }
    }

    const markedAttempt = Object.assign({}, item, { attempted: true, attemptedAt: now, failed: false });
    const withAttempt = current.map(x => (x.id === id ? markedAttempt : x));
    if (persistFn && persistFn(withAttempt) === false) {
        const diskErr = "Couldn’t save scheduled send state to disk — message was not sent.";
        return {
            list: current,
            found: true,
            ok: false,
            err: diskErr,
            item: Object.assign({}, item, { failed: true, lastError: diskErr, failedAt: now }),
        };
    }
    item = markedAttempt;
    current = withAttempt;

    let err = "";
    try {
        err = String(sendFn(item) || "");
    } catch (e) {
        err = String(e && e.message ? e.message : e || "Send failed");
    }
    if (err === "") {
        const next = current.filter(x => x.id !== id);
        if (persistFn)
            persistFn(next);
        return { list: next, found: true, ok: true, err: "", item };
    }
    const marked = Object.assign({}, item, { attempted: false, failed: true, lastError: err, failedAt: now });
    const next = current.map(x => (x.id === id ? marked : x));
    if (persistFn)
        persistFn(next);
    return { list: next, found: true, ok: false, err, item: marked };
}
