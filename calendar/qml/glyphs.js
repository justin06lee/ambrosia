.pragma library
// Calendar's glyphs, drawn by hand on the shell's 24-unit grid (see
// shell/icons.js and reminders/qml/glyphs.js): `stroke` is drawn `width`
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
    plus: { stroke: "M12 4.8v14.4M4.8 12h14.4", width: 1.9 },
    search: { stroke: circle(10.5, 10.5, 6.5) + "M15.3 15.3L20.5 20.5", width: 1.9 },
    clear: { fill: circle(12, 12, 8.5) + "M8.9 9.9l1-1 2.1 2.1 2.1-2.1 1 1-2.1 2.1 2.1 2.1-1 1-2.1-2.1-2.1 2.1-1-1 2.1-2.1z" },
    check: { stroke: "M5 12.8l4.4 4.4L19 6.8", width: 2.6 },
    chevronLeft: { stroke: "M14.8 5.6L8.4 12l6.4 6.4", width: 1.45 },
    chevronRight: { stroke: "M9.2 5.6L15.6 12l-6.4 6.4", width: 1.45 },
    // A calendar's leaf with thin header bar and day dots: the calendar list.
    calendars: {
        stroke: leaf,
        fill: "M3.4 7.8V7.4a3.0 3.0 0 0 1 3.0-3.0h11.2a3.0 3.0 0 0 1 3.0 3.0v0.4z" +
            circle(7.4, 11.4, 0.85) + circle(10.5, 11.4, 0.85) + circle(13.5, 11.4, 0.85) + circle(16.6, 11.4, 0.85) +
            circle(7.4, 14.4, 0.85) + circle(10.5, 14.4, 0.85) + circle(13.5, 14.4, 0.85) + circle(16.6, 14.4, 0.85) +
            circle(7.4, 17.4, 0.85) + circle(10.5, 17.4, 0.85) + circle(13.5, 17.4, 0.85),
        width: 1.55,
    },
    // An inbox tray with a recessed front dip: invitations.
    inbox: {
        stroke: "M5.4 5.5h13.2a2.2 2.2 0 0 1 2.1 1.6l1.3 5.4v4.4a2.4 2.4 0 0 1-2.4 2.4H4.4A2.4 2.4 0 0 1 2 16.9v-4.4l1.3-5.4a2.2 2.2 0 0 1 2.1-1.6zM2.3 12.6h5.5a1.2 1.2 0 0 1 1.1.7 3.2 3.2 0 0 0 6.2 0 1.2 1.2 0 0 1 1.1-.7h5.5",
        width: 1.6,
    },
    // Two arrows round: an event that comes again.
    repeat: { stroke: "M5 11V9.6A3.6 3.6 0 0 1 8.6 6H18M15.4 3.2L18.2 6l-2.8 2.8M19 13v1.4a3.6 3.6 0 0 1-3.6 3.6H6M8.6 20.8L5.8 18l2.8-2.8", width: 1.7 },
};
