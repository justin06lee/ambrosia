.pragma library
// Preview's glyphs, drawn by hand on the shell's 24-unit grid (see
// shell/icons.js and settings/qml/glyphs.js): `stroke` is drawn `width`
// units wide (1.5 by default) with round caps, `fill` solid. Our own
// shapes; nothing is taken from Apple's.

function circle(cx, cy, r) {
    return `M${cx - r} ${cy}a${r} ${r} 0 1 0 ${2 * r} 0a${r} ${r} 0 1 0 ${-2 * r} 0z`;
}

function rect(x, y, w, h, r) {
    return `M${x + r} ${y}h${w - 2 * r}a${r} ${r} 0 0 1 ${r} ${r}v${h - 2 * r}a${r} ${r} 0 0 1 ${-r} ${r}` +
        `h${2 * r - w}a${r} ${r} 0 0 1 ${-r} ${-r}v${2 * r - h}a${r} ${r} 0 0 1 ${r} ${-r}z`;
}

const lens = circle(10.5, 10.5, 6.5) + "M15.3 15.3L20.5 20.5";

var glyphs = {
    // A window with its sidebar marked off.
    sidebar: { stroke: rect(2.5, 4.5, 19, 15, 3.4) + "M9.2 4.5v15M5.2 8.6h1.6M5.2 11.4h1.6" },
    chevronDown: { stroke: "M7 10l5 5 5-5", width: 2.2 },
    zoomOut: { stroke: lens + "M7.7 10.5h5.6" },
    zoomIn: { stroke: lens + "M7.7 10.5h5.6M10.5 7.7v5.6" },
    // Actual size: a 1 in the lens.
    zoomActual: { stroke: lens + "M9.4 8.9l1.5-1.1v5.6" },
    rotateLeft: { stroke: rect(4.5, 10, 11, 10, 1.8) + "M19.5 15v-3a5.5 5.5 0 0 0-5.5-5.5h-3.5M13 4l-2.5 2.5L13 9" },
    search: { stroke: lens, width: 1.9 },
    cross: { stroke: "M8 8l8 8M16 8l-8 8", width: 2.6 },
    check: { stroke: "M5.5 12.5l4.2 4.2L18.5 7.5", width: 2.2 },
    // The inspector's tabs: a page with its lines (General Info), and
    // an i in a ring (More Info).
    page: { stroke: "M7.2 3.5h6.6l4.5 4.5v10.4a2.1 2.1 0 0 1-2.1 2.1H7.2a2.1 2.1 0 0 1-2.1-2.1V5.6a2.1 2.1 0 0 1 2.1-2.1zM13.6 3.7v4.5h4.5M8.6 12.6h6.8M8.6 16h6.8", width: 1.5 },
    info: { stroke: circle(12, 12, 8.6) + "M12 11.2v5.2", fill: circle(12, 7.9, 1.05), width: 1.6 },
    // Markup. The toolbar's button: a pen's nib in a ring. The bar's: a
    // part marked off by a broken line (the selection), a line drawn by
    // hand, a square and a circle (shapes), a T in a box (words), and
    // three lines each heavier than the last (how a line is drawn).
    markup: { stroke: circle(12, 12, 8.6) + "M12 6.6l2.9 5.6-1.5 4.6h-2.8l-1.5-4.6zM12 6.8v5.4", width: 1.5 },
    selectRect: { stroke: "M4.5 8V6.5a2 2 0 0 1 2-2H8M11 4.5h2M16 4.5h1.5a2 2 0 0 1 2 2V8M19.5 11v2M19.5 16v1.5a2 2 0 0 1-2 2H16M13 19.5h-2M8 19.5H6.5a2 2 0 0 1-2-2V16M4.5 13v-2", width: 1.6 },
    sketch: { stroke: "M3.8 16.2c1.6-6.4 4.3-9.6 6.2-8.4 2.1 1.4-2 7.6.6 8.6 2.2.8 3.4-4.2 5.6-5.2 1.6-.7 2.8.2 4 1.6", width: 1.7 },
    shapes: { stroke: rect(3.5, 3.5, 11, 11, 2.2) + circle(15.2, 15.2, 5.3), width: 1.5 },
    textBox: { stroke: rect(3.5, 4.5, 17, 15, 3.2) + "M8.6 9.3h6.8M12 9.3v6.2", width: 1.6 },
    lineWeight: { fill: "M4 5.4h16v1.1H4zM4 10.1h16v2.2H4zM4 15.6h16v3.6H4z" },
    lock: { stroke: "M6.82 11V7.2a5.18 5.18 0 0 1 10.36 0V11" + rect(4.5, 11, 15, 10.5, 2.6) },
};
