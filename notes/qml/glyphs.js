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

const folder = "M2.8 8a2.2 2.2 0 0 1 2.2-2.2h3.9l2 2.2h8.1a2.2 2.2 0 0 1 2.2 2.2v7.3a2.2 2.2 0 0 1-2.2 2.2H5a2.2 2.2 0 0 1-2.2-2.2z";

var glyphs = {
    // A window with its sidebar marked off (3 list rows in left pane).
    sidebar: { stroke: rect(2.2, 4.4, 19.6, 15.2, 3.4) + "M8.8 4.4v15.2M4.8 8.0h2.0M4.8 11.4h2.0M4.8 14.8h2.0", width: 1.5 },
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
        stroke: "M20.6 13.0v4.3a2.4 2.4 0 0 1-2.4 2.4H5.0a2.4 2.4 0 0 1-2.4-2.4V7.2a2.4 2.4 0 0 1 2.4-2.4h3.9l2 2.2h3.0M2.6 9.8h10.8",
        fill: circle(18.6, 7.6, 4.3),
        cut: "M18.6 5.3v4.6M16.3 7.6h4.6",
        width: 1.55,
    },
    trash: { stroke: "M4.5 6.5h15M9.5 6.5V4.8a1 1 0 0 1 1-1h3a1 1 0 0 1 1 1v1.7M6.3 6.5l.9 12.6a1.6 1.6 0 0 0 1.6 1.4h6.4a1.6 1.6 0 0 0 1.6-1.4l.9-12.6M10 10v7M14 10v7" },
    more: { fill: circle(5.0, 12, 1.85) + circle(12, 12, 1.85) + circle(19.0, 12, 1.85) },
    search: { stroke: circle(10.5, 10.5, 6.6) + "M15.4 15.4L20.8 20.8", width: 1.8 },
    // A sheet with a pencil laid across its corner.
    compose: { stroke: "M11.6 4.6H6.8a3.2 3.2 0 0 0-3.2 3.2v9.4a3.2 3.2 0 0 0 3.2 3.2h9.4a3.2 3.2 0 0 0 3.2-3.2v-4.8M20.0 3.1l1.0 1.0-8.6 8.6-2.2.8.8-2.2z", width: 1.55 },
    // Two rows: a filled ticked disc and an open ring, each before a line.
    checklist: {
        stroke: circle(5.6, 17.0, 3.3) + "M12.2 7.0h9.0M12.2 17.0h9.0",
        fill: circle(5.6, 7.0, 3.7),
        cut: "M4.1 7.1l1.1 1.1 2.1-2.3",
        width: 1.5,
    },
    // 2-column x 3-row table grid (matching macOS 27.3 Notes).
    table: { stroke: rect(2.8, 4.6, 18.4, 14.8, 2.8) + "M2.8 9.5h18.4M2.8 14.5h18.4M12.0 4.6v14.8", width: 1.5 },
    // Paperclip (Attach), marker tip in circle (Markup), orbital loops + wand (Writing Tools), Share tray.
    attach: { stroke: "M19.0 10.2l-8.0 8.0a4.4 4.4 0 0 1-6.2-6.2l8.8-8.8a2.9 2.9 0 0 1 4.1 4.1l-8.3 8.3a1.45 1.45 0 0 1-2.05-2.05l7.5-7.5", width: 1.55 },
    markup: { stroke: circle(12, 12, 9.0) + "M9.0 20.4L10.7 13.4H13.3L15.0 20.4M10.7 13.4L11.7 8.0a0.32 0.32 0 0 1 0.6 0L13.3 13.4", width: 1.55 },
    writingTools: {
        stroke: "M12 3.4c1.6 0 2.6 1.2 4.1 1.7s3.1.2 4.0 1.4.4 2.8.9 4.3 1.7 2.5 1.1 4.0-1.6 2.2-2.6 3.5-1.1 2.9-2.6 3.4-2.8-.5-4.4-.5-2.9 1.0-4.4.5-1.6-2.1-2.6-3.4-2.0-2.0-2.6-3.5.6-2.5.9-4.0 0-3.1.9-4.3 2.5-.9 4.0-1.4S10.4 3.4 12 3.4z"
            + "M8.3 15.7L16.3 7.7M8.3 15.7l-1.0 2.0 2.0-1.0",
        fill: circle(18.6, 5.4, 1.1),
        width: 1.45,
    },
    share: { stroke: "M7.2 9.8H5.8a2.0 2.0 0 0 0-2.0 2.0v7.2a2.0 2.0 0 0 0 2.0 2.0h12.4a2.0 2.0 0 0 0 2.0-2.0v-7.2a2.0 2.0 0 0 0-2.0-2.0h-1.4M12 14.5V2.9M8.3 6.6L12 2.9 15.7 6.6", width: 1.55 },
    pin: { stroke: "M9 3.5h6M10 3.5v5.2l-2.6 3.6v1.4h9.2v-1.4L14 8.7V3.5M12 13.7v6.8" },
    lock: { stroke: rect(5.5, 10.5, 13, 9.5, 2.2) + "M8.2 10.5V7.8a3.8 3.8 0 0 1 7.6 0v2.7", width: 1.7 },
    unlock: { stroke: rect(5.5, 10.5, 13, 9.5, 2.2) + "M8.2 10.5V7.8a3.8 3.8 0 0 1 7.4-1.2", width: 1.7 },
    close: { stroke: "M7.5 7.5l9 9M16.5 7.5l-9 9", width: 2.6 },
    clear: { fill: circle(12, 12, 8.5) + "M8.9 9.9l1-1 2.1 2.1 2.1-2.1 1 1-2.1 2.1 2.1 2.1-1 1-2.1-2.1-2.1 2.1-1-1 2.1-2.1z" },
};
