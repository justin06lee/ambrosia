// What the watch asks (src/watch.cpp: Calendar run with --watch, from
// login, with no window): which events' alerts came due, and when the
// next one will. Files go in as the Store has them ({ id, text, stamp });
// what they say is calendar.mjs's.

import * as Logic from "./calendar.mjs";

// What knows the named zones (the watch's own, by Qt's): given once.
export function useZones(source) {
    Logic.useZones({ here: source.here, offset: (name, at) => source.offset(name, at) });
}

function read(files) {
    return files.map(file => Logic.parseCalendar(file.text, file.id, file.stamp));
}

// The alerts for after `after` and up to `until`: [{ key, title, body,
// day }], earliest first; none older than a day (a computer back from a
// long rest doesn't tell of all it missed). `day` is the day the event
// starts: where Calendar opens when the banner is clicked.
export function due(files, after, until, hour24, defaultTitle, labels) {
    const from = Math.max(after, until - 86400000);
    return Logic.alertsDue(read(files), from, until).map(each => ({
        key: each.key,
        title: each.title === "" ? (defaultTitle || "New Event") : each.title,
        body: Logic.alertBody(each, until, hour24, labels),
        day: each.start.date,
    }));
}

export function next(files, now) {
    return Logic.nextAlert(read(files), now);
}
