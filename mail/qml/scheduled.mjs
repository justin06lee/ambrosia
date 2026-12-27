// Pure crash-safe scheduled-send queue processor for Ambrosia Mail.
// Processes due items one at a time, persisting after each attempt:
// - Successful sends are removed immediately so a mid-batch quit never re-sends them.
// - Failed sends stay saved with failed=true & lastError so no mail is lost and
//   the 1s timer will not hammer the server while keeping failures visible to retry.

export function processDueScheduled(list, now, sendFn, persistFn) {
    const items = Array.isArray(list) ? list.slice() : [];
    const due = items.filter(x => x && !x.failed && Number(x.sendAt) <= now);
    if (due.length === 0)
        return { list: items, sent: 0, failed: 0, firstFail: null, firstErr: "", toast: "" };

    let current = items.slice();
    let sent = 0;
    let failed = 0;
    let firstFail = null;
    let firstErr = "";

    for (let i = 0; i < due.length; i++) {
        const it = due[i];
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
            const marked = Object.assign({}, it, { failed: true, lastError: err, failedAt: now });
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

export function sendScheduledNow(list, id, now, sendFn, persistFn) {
    const items = Array.isArray(list) ? list.slice() : [];
    const item = items.find(x => x && x.id === id);
    if (!item)
        return { list: items, found: false, ok: false, err: "", item: null };

    let err = "";
    try {
        err = String(sendFn(item) || "");
    } catch (e) {
        err = String(e && e.message ? e.message : e || "Send failed");
    }
    if (err === "") {
        const next = items.filter(x => x.id !== id);
        if (persistFn)
            persistFn(next);
        return { list: next, found: true, ok: true, err: "", item };
    }
    const marked = Object.assign({}, item, { failed: true, lastError: err, failedAt: now });
    const next = items.map(x => (x.id === id ? marked : x));
    if (persistFn)
        persistFn(next);
    return { list: next, found: true, ok: false, err, item: marked };
}
