.pragma library
// Notes' glyphs, drawn by hand on the shell's 24-unit grid (see
// shell/icons.js and settings/qml/glyphs.js): `stroke` is drawn `width`
// units wide (1.5 by default) with round caps, `fill` solid. Our own
// shapes; nothing is taken from Apple's.

function circle(cx, cy, r) {
    return `M${cx - r} ${cy}a${r} ${r} 0 1 0 ${2 * r} 0a${r} ${r} 0 1 0 ${-2 * r} 0z`;
}
function rect(x, y, w, h, r) {
    return `M${x + r} ${y}h${w - 2 * r}a${r} ${r} 0 0 1 ${r} ${r}v${h - 2 * r}a${r} ${r} 0 0 1 ${-r} ${r}h${-(w - 2 * r)}a${r} ${r} 0 0 1 ${-r} ${-r}v${-(h - 2 * r)}a${r} ${r} 0 0 1 ${r} ${-r}z`;
}
function ellipse(cx, cy, rx, ry, deg) {
    const rad = deg * Math.PI / 180;
    const dx = rx * Math.cos(rad), dy = rx * Math.sin(rad);
    const x1 = (cx - dx).toFixed(2), y1 = (cy - dy).toFixed(2);
    const x2 = (cx + dx).toFixed(2), y2 = (cy + dy).toFixed(2);
    return `M${x1} ${y1}A${rx} ${ry} ${deg} 1 0 ${x2} ${y2}A${rx} ${ry} ${deg} 1 0 ${x1} ${y1}Z`;
}

const folder = "M2.8 8a2.2 2.2 0 0 1 2.2-2.2h3.9l2 2.2h8.1a2.2 2.2 0 0 1 2.2 2.2v7.3a2.2 2.2 0 0 1-2.2 2.2H5a2.2 2.2 0 0 1-2.2-2.2z";

var glyphs = {
    // A window with its sidebar marked off (3 list rows in left pane).
    sidebar: { stroke: rect(2.4, 4.8, 19.2, 14.4, 3.2) + "M9.4 4.8v14.4M5.0 8.2h1.8M5.0 11.4h1.8M5.0 14.6h1.8", width: 1.5 },
    chevronRight: { stroke: "M9.5 6.5L15 12l-5.5 5.5", width: 2.2 },
    chevronLeft: { stroke: "M14.5 6.5L9 12l5.5 5.5", width: 2.2 },
    chevronDown: { stroke: "M6.5 9.5l5.5 5.5 5.5-5.5", width: 2.2 },
    check: { stroke: "M5.5 12.5l4.2 4.2L18.5 7.5", width: 2.2 },
    folder: { stroke: folder },
    // A Smart Folder: folder outline with a small gear wheel inside.
    smartFolder: {
        stroke: folder + "M12 10.6a2.3 2.3 0 1 0 0 4.6a2.3 2.3 0 1 0 0-4.6M12 9.2v1M12 15.6v1M8.8 12.9h1M14.2 12.9h1M9.7 10.6l.7.7M13.6 14.5l.7.7M14.3 10.6l-.7.7M10.4 14.5l-.7.7",
        width: 1.45,
    },
    // A folder with a plus in a disc at top-right (macOS 27 Notes).
    folderPlus: {
        stroke: "M20.2 13.0v3.8a2.3 2.3 0 0 1-2.3 2.3H5.2a2.3 2.3 0 0 1-2.3-2.3V7.6a2.3 2.3 0 0 1 2.3-2.3h3.6l1.9 2.0h3.1M2.9 10.0h10.8",
        fill: circle(18.2, 8.2, 3.9),
        cut: "M18.2 6.1v4.2M16.1 8.2h4.2",
        width: 1.5,
    },
    trash: { stroke: "M4.5 6.5h15M9.5 6.5V4.8a1 1 0 0 1 1-1h3a1 1 0 0 1 1 1v1.7M6.3 6.5l.9 12.6a1.6 1.6 0 0 0 1.6 1.4h6.4a1.6 1.6 0 0 0 1.6-1.4l.9-12.6M10 10v7M14 10v7" },
    more: { fill: circle(5.0, 12, 1.85) + circle(12, 12, 1.85) + circle(19.0, 12, 1.85) },
    search: { stroke: circle(10.5, 10.5, 6.6) + "M15.4 15.4L20.8 20.8", width: 1.45 },
    // A sheet with a crisp diagonal stylus across its top-right corner.
    compose: { stroke: "M12.2 5.0H7.2a2.8 2.8 0 0 0-2.8 2.8v9.0a2.8 2.8 0 0 0 2.8 2.8h9.0a2.8 2.8 0 0 0 2.8-2.8v-5.0M10.8 13.2L19.6 4.4M10.8 13.2l-0.9 1.3 1.3-0.9", width: 1.45 },
    // Two rows: a filled ticked disc and an open ring, each before a line.
    checklist: {
        stroke: circle(5.8, 17.2, 3.2) + "M12.0 6.8h8.8M12.0 17.2h8.8",
        fill: circle(5.8, 6.8, 3.6),
        cut: "M4.3 6.9l1.1 1.1 2.1-2.3",
        width: 1.5,
    },
    // 2-column x 3-row table grid (matching macOS 27.3 Notes).
    table: { stroke: rect(2.4, 4.3, 19.2, 15.4, 2.6) + "M2.4 9.4h19.2M2.4 14.6h19.2M12.0 4.3v15.4", width: 1.5 },
    // Paperclip (Attach), marker tip in circle (Markup), orbital loops + stylus (Writing Tools), Share tray.
    attach: { stroke: "M18.6 10.2l-7.8 7.8a4.1 4.1 0 0 1-5.8-5.8l8.6-8.6a2.7 2.7 0 0 1 3.8 3.8l-8.1 8.1a1.35 1.35 0 0 1-1.9-1.9l7.2-7.2", width: 1.45 },
    markup: { stroke: circle(12, 12, 8.6) + "M8.8 19.8L10.2 13.8H13.8L15.2 19.8M10.2 13.8L11.6 7.8a0.45 0.45 0 0 1 0.8 0L13.8 13.8M10.8 11.4H13.2", width: 1.5 },
    writingTools: {
        stroke: ellipse(12, 12, 8.6, 5.2, -32) + ellipse(12, 12, 8.6, 5.2, 32) + ellipse(12, 12, 8.2, 5.0, 90)
            + "M9.0 15.0L16.8 7.2M9.0 15.0l-0.9 1.5 1.5-0.9",
        fill: circle(18.6, 5.4, 1.05),
        width: 1.2,
    },
    share: { stroke: "M8.2 8.4H6.8a1.9 1.9 0 0 0-1.9 1.9v7.8a1.9 1.9 0 0 0 1.9 1.9h10.4a1.9 1.9 0 0 0 1.9-1.9v-7.8a1.9 1.9 0 0 0-1.9-1.9h-1.4M12 13.4V2.4M8.7 5.7L12 2.4 15.3 5.7", width: 1.5 },
    pin: { stroke: "M9 3.5h6M10 3.5v5.2l-2.6 3.6v1.4h9.2v-1.4L14 8.7V3.5M12 13.7v6.8" },
    lock: { stroke: rect(5.5, 10.5, 13, 9.5, 2.2) + "M8.2 10.5V7.8a3.8 3.8 0 0 1 7.6 0v2.7", width: 1.7 },
    unlock: { stroke: rect(5.5, 10.5, 13, 9.5, 2.2) + "M8.2 10.5V7.8a3.8 3.8 0 0 1 7.4-1.2", width: 1.7 },
    close: { stroke: "M7.5 7.5l9 9M16.5 7.5l-9 9", width: 2.6 },
    clear: { fill: circle(12, 12, 8.5) + "M8.9 9.9l1-1 2.1 2.1 2.1-2.1 1 1-2.1 2.1 2.1 2.1-1 1-2.1-2.1-2.1 2.1-1-1 2.1-2.1z" },
};
