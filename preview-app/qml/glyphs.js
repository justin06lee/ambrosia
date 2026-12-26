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
    // A window with its sidebar marked off (3 list rows inside left pane).
    sidebar: { stroke: rect(2.2, 4.5, 19.6, 15, 3.4) + "M8.8 4.5v15M4.8 8.0h1.8M4.8 11.2h1.8M4.8 14.4h1.8", width: 1.55 },
    chevronDown: { stroke: "M5.0 9.0L12 15.8l7.0-6.8", width: 2.6 },
    zoomOut: { stroke: lens + "M7.7 10.5h5.6", width: 1.8 },
    zoomIn: { stroke: lens + "M7.7 10.5h5.6M10.5 7.7v5.6", width: 1.8 },
    // Actual size: a 1 in the lens.
    zoomActual: { stroke: lens + "M9.4 8.9l1.5-1.1v5.6", width: 1.8 },
    rotateLeft: {
        stroke: rect(3.6, 8.8, 11.4, 11.4, 1.9) + "M19.0 10.6V8.6a3.6 3.6 0 0 0-3.6-3.6h-1.2",
        fill: "M15.8 2.4L12.1 5.0l3.7 2.6Z",
        width: 1.75,
    },
    search: { stroke: lens, width: 1.8 },
    cross: { stroke: "M8 8l8 8M16 8l-8 8", width: 2.6 },
    check: { stroke: "M5.5 12.5l4.2 4.2L18.5 7.5", width: 2.2 },
    // The inspector's tabs: a page with its lines (General Info), and
    // an i in a ring (More Info).
    page: { stroke: "M7.2 3.5h6.6l4.5 4.5v10.4a2.1 2.1 0 0 1-2.1 2.1H7.2a2.1 2.1 0 0 1-2.1-2.1V5.6a2.1 2.1 0 0 1 2.1-2.1zM13.6 3.7v4.5h4.5M8.6 12.6h6.8M8.6 16h6.8", width: 1.5 },
    pageBlank: { stroke: "M7.2 3.5h6.6l4.5 4.5v10.4a2.1 2.1 0 0 1-2.1 2.1H7.2a2.1 2.1 0 0 1-2.1-2.1V5.6a2.1 2.1 0 0 1 2.1-2.1zM13.6 3.7v4.5h4.5", width: 1.6 },
    info: { stroke: circle(12, 12, 8.6) + "M12 11.2v5.2", fill: circle(12, 7.9, 1.05), width: 1.6 },
    // Classic serif "i" used in the macOS 26 Preview toolbar Info+Share capsule.
    infoSerif: { stroke: "M12 10.2v8.2M10.0 10.2h2.0M9.6 18.4h4.8", fill: circle(12, 5.5, 1.3), width: 1.75 },
    // Share tray with upward arrow.
    share: { stroke: "M6.5 10.5H5.5a1.8 1.8 0 0 0-1.8 1.8v6.8a1.8 1.8 0 0 0 1.8 1.8h13a1.8 1.8 0 0 0 1.8-1.8v-6.8a1.8 1.8 0 0 0-1.8-1.8h-1M12 14.5V3.5M8.5 7L12 3.5 15.5 7", width: 1.7 },
    // Highlight marker over underline (macOS 26 Preview Highlight & Notes split button).
    highlighter: { stroke: "M3.2 20.6h16.6M7.6 17.2L5.2 17.8l.7-2.5 9.4-9.4a1.9 1.9 0 0 1 2.7 0l1.2 1.2a1.9 1.9 0 0 1 0 2.7l-9.4 9.4zM13.2 7.8l3.9 3.9", width: 1.55 },
    // Background/subject mask (rounded frame with diagonal hatch & center circle).
    removeBg: { stroke: rect(3, 5.5, 18, 13, 2.4) + circle(12, 12, 3.6) + "M4.5 10.2L9.2 5.5M4.5 16.8L8.4 12.9M14.8 18.5l4.7-4.7M15.6 10.9L19.5 7", width: 1.55 },
    // PDF AutoFill / Form Filling (rounded field with dots + angled pencil).
    formFill: { stroke: "M17.2 12.2v4a2 2 0 0 1-2 2H4.2a2 2 0 0 1-2-2V9.8a2 2 0 0 1 2-2h7.6M13.6 13.6l6.2-6.2a1.4 1.4 0 0 1 2 2l-6.2 6.2-2.6.6z", fill: circle(6.0, 13.0, 1.0) + circle(9.0, 13.0, 1.0) + circle(12.0, 13.0, 1.0), width: 1.55 },
    // Double right chevron for toolbar overflow (>>).
    overflow: { stroke: "M5.8 5.8L12.0 12l-6.2 6.2M12.2 5.8L18.4 12l-6.2 6.2", width: 1.85 },
    // Markup. The toolbar's button: a pen's nib in a ring. The bar's: a
    // part marked off by a broken line (the selection), a line drawn by
    // hand, a square and a circle (shapes), a T in a box (words), and
    // three lines each heavier than the last (how a line is drawn).
    markup: { stroke: circle(12, 12, 8.6) + "M12 6.6l2.9 5.6-1.5 4.6h-2.8l-1.5-4.6zM12 6.8v5.4", width: 1.5 },
    selectRect: { stroke: "M4.5 8V6.5a2 2 0 0 1 2-2H8M11 4.5h2M16 4.5h1.5a2 2 0 0 1 2 2V8M19.5 11v2M19.5 16v1.5a2 2 0 0 1-2 2H16M13 19.5h-2M8 19.5H6.5a2 2 0 0 1-2-2V16M4.5 13v-2", width: 1.4 },
    selectOval: { stroke: "M6.2 6.8a8.2 6.2 0 0 1 4.3-1.7M13.5 5.1a8.2 6.2 0 0 1 4.3 1.7M19.6 9.6a6.2 6.2 0 0 1 0 4.8M17.8 17.2a8.2 6.2 0 0 1-4.3 1.7M10.5 18.9a8.2 6.2 0 0 1-4.3-1.7M4.4 14.4a6.2 6.2 0 0 1 0-4.8", width: 1.4 },
    selectLasso: { stroke: "M12 5.2c4.4 0 7.8 2.4 7.8 5.4s-3.4 5.4-7.8 5.4-7.8-2.4-7.8-5.4 3.4-5.4 7.8-5.4zM8.5 15.6c0 1.9-1.2 3.4-2.8 4.0M10.4 16.0c.5 1.4 1.6 2.5 3.1 3.0", width: 1.4 },
    sketch: { stroke: "M3.8 16.2c1.6-6.4 4.3-9.6 6.2-8.4 2.1 1.4-2 7.6.6 8.6 2.2.8 3.4-4.2 5.6-5.2 1.6-.7 2.8.2 4 1.6", width: 1.45 },
    // Instant Alpha (starburst rays), Draw/Pen nib, Signature, Adjust Color (3 sliders),
    // Adjust Size (resize frame), Note (speech bubble with quotes), and Crop.
    magicWand: { stroke: "M12 3.8v3.2M12 16.8v3.0M3.8 12h3.2M16.8 12h3.0M6.2 6.2l2.3 2.3M17.8 6.2l-2.3 2.3M8.5 15.5l-2.3 2.3M14.2 14.2l5.8 5.8", width: 1.45 },
    penNib: { stroke: "M12 4.5l4.4 8.2-1.8 6.8H9.4l-1.8-6.8zM12 4.8v6.2", fill: circle(12, 12.2, 1.0), width: 1.35 },
    signature: { stroke: "M2.5 17.5h19M3.6 14.8l2.4-2.4M6.0 14.8l-2.4-2.4M8.5 10.2c0-3.2 2.2-5.4 3.6-5.4 1.2 0 1.4 1.8.8 5.2l-1.2 6.4c-.5 2.4-1.8 3.4-2.8 2.8-.8-.5-.4-2.4 1.4-3.8l4.2-3.0c.8-.6 1.5-.1 1.3 1.0l-.4 2.0c-.2.9.6 1.3 1.5.5l1.6-1.5c.6-.5 1.3-.1 1.2.8l-.2 1.1c-.1.7.7 1.0 1.7.4", width: 1.2 },
    adjustColor: { stroke: "M4 7h3.2M11.6 7H20M4 12h8.6M17.0 12H20M4 17h4.2M12.6 17H20" + circle(9.4, 7, 2.2) + circle(14.8, 12, 2.2) + circle(10.4, 17, 2.2), width: 1.35 },
    adjustSize: { stroke: rect(3.2, 4.6, 17.6, 14.2, 2.2) + "M3.2 9.6h9.0a1.6 1.6 0 0 1 1.6 1.6v7.6", width: 1.35 },
    noteQuote: { stroke: "M5.2 4.8h13.6a2.2 2.2 0 0 1 2.2 2.2v8.2a2.2 2.2 0 0 1-2.2 2.2h-7.4L7.2 20.6v-3.2H5.2A2.2 2.2 0 0 1 3.0 15.2V7.0a2.2 2.2 0 0 1 2.2-2.2z", fill: circle(9.4, 10.0, 1.35) + "M10.7 10.2L10.3 12.4L8.8 13.3L8.4 12.6L9.6 11.7Z" + circle(14.6, 10.0, 1.35) + "M15.9 10.2L15.5 12.4L14.0 13.3L13.6 12.6L14.8 11.7Z", width: 1.35 },
    crop: { stroke: "M7.5 3.5v13h13M3.5 7.5h13v13", width: 1.4 },
    shapes: { stroke: "M8.6 13.4A4.9 4.9 0 1 1 13.4 8.6" + rect(8.8, 8.8, 11.4, 11.4, 2.2), width: 1.35 },
    textBox: { stroke: "M5.6 5.2h12.8a2.2 2.2 0 0 1 2.2 2.2v1.8M20.6 14.8v1.8a2.2 2.2 0 0 1-2.2 2.2H5.6a2.2 2.2 0 0 1-2.2-2.2v-1.8M3.4 9.2V7.4a2.2 2.2 0 0 1 2.2-2.2M9.0 15.2L12.0 8.8L15.0 15.2M10.1 13.1h3.8", fill: rect(2.4, 11.0, 2.0, 2.0, 0.5) + rect(19.6, 11.0, 2.0, 2.0, 0.5), width: 1.35 },
    lineWeight: { fill: "M4 5.4h16v1.1H4zM4 10.1h16v2.2H4zM4 15.6h16v3.6H4z" },
    lock: { stroke: "M6.82 11V7.2a5.18 5.18 0 0 1 10.36 0V11" + rect(4.5, 11, 15, 10.5, 2.6) },
    // Slideshow HUD glyphs.
    chevronLeft: { stroke: "M15.5 4.5L8 12l7.5 7.5", width: 2.6 },
    chevronRight: { stroke: "M8.5 4.5L16 12l-7.5 7.5", width: 2.6 },
    play: { fill: "M8.2 5.8L18.4 12L8.2 18.2Z" },
    pause: { fill: "M7.2 5.8h3.4v12.4H7.2zM13.4 5.8h3.4v12.4h-3.4z" },
    indexSheet: { stroke: rect(3.5, 4.5, 7, 6, 1.3) + rect(13.5, 4.5, 7, 6, 1.3) + rect(3.5, 13.5, 7, 6, 1.3) + rect(13.5, 13.5, 7, 6, 1.3), width: 1.5 },
};
