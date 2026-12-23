.pragma library
// Reminders' glyphs, drawn by hand on the shell's 24-unit grid (see
// shell/icons.js and notes/qml/glyphs.js): `stroke` is drawn `width`
// units wide (1.5 by default) with round caps, `fill` solid. Our own
// shapes; nothing is taken from Apple's.

function circle(cx, cy, r) {
    return `M${cx - r} ${cy}a${r} ${r} 0 1 0 ${2 * r} 0a${r} ${r} 0 1 0 ${-2 * r} 0z`;
}
function rect(x, y, w, h, r) {
    return `M${x + r} ${y}h${w - 2 * r}a${r} ${r} 0 0 1 ${r} ${r}v${h - 2 * r}a${r} ${r} 0 0 1 ${-r} ${r}h${-(w - 2 * r)}a${r} ${r} 0 0 1 ${-r} ${-r}v${-(h - 2 * r)}a${r} ${r} 0 0 1 ${r} ${-r}z`;
}

const leaf = rect(3.4, 4.4, 17.2, 16, 3.8);

var glyphs = {
    // A window with its sidebar marked off (Notes').
    sidebar: { stroke: rect(2.5, 4.5, 19, 15, 3.4) + "M9.2 4.5v15M5.2 8.6h1.6M5.2 11.4h1.6" },
    plus: { stroke: "M12 4.8v14.4M4.8 12h14.4", width: 1.9 },
    // A list on a card, a plus over its corner.
    listPlus: {
        stroke: "M19 12V8a3.6 3.6 0 0 0-3.6-3.6H6.6A3.6 3.6 0 0 0 3 8v8.4A3.6 3.6 0 0 0 6.6 20H12M10.4 9.3h4.8M10.4 13.6h2.6M19 15.4v6M16 18.4h6",
        fill: circle(7.2, 9.3, 1.05) + circle(7.2, 13.6, 1.05),
    },
    search: { stroke: circle(10.5, 10.5, 6.5) + "M15.3 15.3L20.5 20.5", width: 1.9 },
    clear: { fill: circle(12, 12, 8.5) + "M8.9 9.9l1-1 2.1 2.1 2.1-2.1 1 1-2.1 2.1 2.1 2.1-1 1-2.1-2.1-2.1 2.1-1-1 2.1-2.1z" },
    check: { stroke: "M5 12.8l4.4 4.4L19 6.8", width: 2 },
    chevronRight: { stroke: "M9.5 6.5L15 12l-5.5 5.5", width: 2.2 },
    // A calendar's leaf: Today's holds the day's number (the tile writes
    // it), Scheduled's its days as dots.
    today: { stroke: leaf + "M3.4 9.4h17.2" },
    scheduled: {
        stroke: leaf + "M3.4 9.4h17.2",
        fill: circle(8, 13, 1) + circle(12, 13, 1) + circle(16, 13, 1) + circle(8, 16.7, 1) + circle(12, 16.7, 1) + circle(16, 16.7, 1),
    },
    // A tray with what was put in it.
    tray: {
        stroke: "M2.6 13.2l2.3-6.7A2.1 2.1 0 0 1 6.9 5h10.2a2.1 2.1 0 0 1 2 1.5l2.3 6.7M2.6 13.2v4.2a2.2 2.2 0 0 0 2.2 2.2h14.4a2.2 2.2 0 0 0 2.2-2.2v-4.2M2.6 13.2h5.3a1 1 0 0 1 1 .8 3.2 3.2 0 0 0 6.2 0 1 1 0 0 1 1-.8h5.3",
    },
    flag: {
        stroke: "M5.6 3.8v17",
        fill: "M5.6 4.5c2.2-1 4.2-1 6.3 0s4 1 6.5 0v8.8c-2.5 1-4.4 1-6.5 0s-4.1-1-6.3 0z",
        width: 1.8,
    },
    info: { stroke: circle(12, 12, 8.7) + "M12 11v5.6", fill: circle(12, 7.7, 1.1), width: 1.6 },
    // Three lines, a dot before each: a list's own mark.
    list: { stroke: "M9.6 7.4h9M9.6 12h9M9.6 16.6h9", fill: circle(5.4, 7.4, 1.25) + circle(5.4, 12, 1.25) + circle(5.4, 16.6, 1.25), width: 1.9 },
    // A folder for list groups in the sidebar.
    folder: { stroke: "M3.5 7.5a2 2 0 0 1 2-2h4l2 2h7a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-13a2 2 0 0 1-2-2z", width: 1.7 },
    chevronDown: { stroke: "M6.5 9.5L12 15l5.5-5.5", width: 2.2 },
    // A calendar's leaf and a clock, small, beside a date and a time.
    clock: { stroke: circle(12, 12, 8.6) + "M12 7.2V12l3.2 2", width: 1.6 },
    // A gear for Custom Smart Lists.
    smart: { stroke: circle(12, 12, 3.6) + "M12 3.8v2.4M12 17.8v2.4M3.8 12h2.4M17.8 12h2.4M6.2 6.2l1.7 1.7M16.1 16.1l1.7 1.7M17.8 6.2l-1.7 1.7M7.9 16.1l-1.7 1.7", width: 1.8 },
};
