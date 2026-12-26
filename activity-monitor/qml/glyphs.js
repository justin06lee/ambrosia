.pragma library
// Activity Monitor's glyphs, drawn by hand on the shell's 24-unit grid (see
// shell/icons.js and settings/qml/glyphs.js): `stroke` is drawn `width`
// units wide (1.5 by default) with round caps, `fill` solid. Our own
// shapes; nothing is taken from Apple's.

function circle(cx, cy, r) {
    return `M${cx - r} ${cy}a${r} ${r} 0 1 0 ${2 * r} 0a${r} ${r} 0 1 0 ${-2 * r} 0z`;
}

const ring = circle(12, 12, 9);

var glyphs = {
    // Quit the process: a cross in an octagon (macOS 26 Activity Monitor).
    stop: { stroke: "M8.3 3.2h7.4l5.1 5.1v7.4l-5.1 5.1H8.3l-5.1-5.1V8.3zM9.2 9.2l5.6 5.6M14.8 9.2l-5.6 5.6", width: 1.55 },
    // About the process: an i in a ring.
    info: { stroke: ring + "M12 11.2v5.3", fill: circle(12, 7.9, 1.05) },
    // Which processes to list: three dots in a ring.
    more: { stroke: ring, fill: circle(7.9, 12, 1.15) + circle(12, 12, 1.15) + circle(16.1, 12, 1.15), width: 1.45 },
    chevronDown: { stroke: "M4.5 8.5L12 16l7.5-7.5", width: 2.7 },
    chevronRight: { stroke: "M8.5 4.5L16 12l-7.5 7.5", width: 2.7 },
    // Beside a graph's name that can be changed.
    chevronUpDown: { stroke: "M6.5 9.0L12 3.5l5.5 5.5M6.5 15.0L12 20.5l5.5-5.5", width: 2.6 },
    search: { stroke: circle(10.5, 10.5, 6.5) + "M15.3 15.3L20.5 20.5", width: 1.75 },
    cross: { stroke: "M8 8l8 8M16 8l-8 8", width: 2.6 },
    check: { stroke: "M5.5 12.5l4.2 4.2L18.5 7.5", width: 2.2 },
    // Show in Files: an arrow on a disc (the arrow is cut out by the caller
    // drawing it over the disc in the ground's color).
    disc: { fill: circle(12, 12, 10) },
    arrowRight: { stroke: "M7.5 12h9M12.6 8l4 4-4 4", width: 2.4 },
};
