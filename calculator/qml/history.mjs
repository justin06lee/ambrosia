// Calculator's history, apart from its window so it can be tested
// (calculator/history.test.ts): the sums = has worked out, newest first,
// each { asked, shown, value, at } (the sum as the display wrote it, its
// result as shown and as a number, when), and how the sidebar lists them
// under the days they were made on.

const months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
const day = 86400000;

// One more, in front; no more kept than `most`.
export function added(list, entry, most = 300) {
    return [entry].concat(list).slice(0, most);
}

export function removed(list, index) {
    return list.filter((entry, at) => at !== index);
}

function midnight(at) {
    const date = new Date(at);
    return new Date(date.getFullYear(), date.getMonth(), date.getDate()).getTime();
}

// The heading a time stands under, seen from now.
export function heading(at, now) {
    const days = Math.round((midnight(now) - midnight(at)) / day);
    if (days <= 0)
        return "Today";
    if (days === 1)
        return "Yesterday";
    if (days <= 7)
        return "Previous 7 Days";
    if (days <= 30)
        return "Previous 30 Days";
    const date = new Date(at);
    return date.getFullYear() === new Date(now).getFullYear() ? months[date.getMonth()] : String(date.getFullYear());
}

// The sidebar's rows from top to bottom: a heading ({ heading }), then
// the sums made under it ({ entry, index }: where it is in the list).
export function rows(list, now) {
    const out = [];
    let last = "";
    list.forEach((entry, index) => {
        const title = heading(entry.at, now);
        if (title !== last) {
            out.push({ heading: title });
            last = title;
        }
        out.push({ entry: entry, index: index });
    });
    return out;
}

// A sum chosen in the sidebar, as a state of calc.mjs to go on from: its
// result under what gave it. `kept` is the memory and the angle's unit.
export function restored(entry, kept) {
    return Object.assign({ tokens: [], result: entry.value, asked: entry.asked }, kept);
}

// The list as kept on disk, and read back (anything else: none).
export function written(list) {
    return JSON.stringify(list);
}
export function read(text) {
    try {
        const list = JSON.parse(text);
        if (!Array.isArray(list))
            return [];
        return list.filter(entry => entry && typeof entry.asked === "string" && typeof entry.shown === "string"
                           && typeof entry.value === "number" && typeof entry.at === "number");
    } catch (error) {
        return [];
    }
}
