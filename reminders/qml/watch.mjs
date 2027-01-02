// What the watch asks (src/watch.cpp: Reminders run with --watch, from
// login, with no window): which reminders fell due, when the next one
// will, and a list's file with one reminder done or put off. Files go in
// and come out as the Store has them ({ id, text, stamp }); what they say
// is reminders.mjs's.

import * as Logic from "./reminders.mjs";

function read(files) {
    return files.map(file => Logic.parseList(file.text, file.id, file.stamp));
}

// What fell due after `after` and up to `until`: [{ key, title, body }],
// earliest first; nothing older than a week (a computer back from a long
// rest doesn't tell of everything it missed). `dayTime` is when a day's
// reminders are told of ("09:00"; none: they aren't).
export function due(files, after, until, dayTime, earlyLabels) {
    const from = Math.max(after, until - 7 * 86400000);
    return Logic.fallingDue(read(files), from, until, dayTime).map(each => {
        const first = each.notes.split("\n").find(line => line.trim() !== "");
        const baseBody = first === undefined ? each.list : first.trim();
        const label = (earlyLabels && each.earlyLabel && earlyLabels[each.earlyLabel]) ? String(earlyLabels[each.earlyLabel]) : each.earlyLabel;
        return { key: each.key, title: each.title, body: each.early ? (label + " · " + baseBody) : baseBody };
    });
}

// The number on Reminders' icon in the Dock: what Today holds (due
// today or before, not done), as a Mac's badge counts.
export function badge(files, now) {
    return Logic.counts(read(files), now).today;
}

export function next(files, now, dayTime) {
    return Logic.nextDue(read(files), now, dayTime);
}

function changed(text, id, uid, now, deed) {
    const list = Logic.parseList(text, id, now);
    const reminder = list.reminders.find(each => each.uid === uid);
    if (reminder === undefined)
        return "";
    deed(reminder);
    Logic.touch(reminder, now);
    return Logic.writeList(list);
}

// A list's file with the reminder done; nothing when it isn't there.
export function completed(text, id, uid, now) {
    const list = Logic.parseList(text, id, now);
    const reminder = list.reminders.find(each => each.uid === uid);
    if (reminder === undefined)
        return "";
    // (One that repeats comes due again.)
    Logic.complete(list, reminder, now);
    return Logic.writeList(list);
}

// The same with the reminder due an hour from now.
export function later(text, id, uid, now) {
    const then = now + 3600000;
    return changed(text, id, uid, now, (reminder) => reminder.due = { date: Logic.dayOf(then), time: Logic.timeOf(then) });
}
