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
    sidebar: { stroke: rect(2.2, 4.5, 19.6, 15, 3.4) + "M8.8 4.5v15M4.8 8.0h1.8M4.8 11.2h1.8M4.8 14.4h1.8", width: 1.55 },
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
    // A folder with a plus in a disc at top-right (macOS 26 Notes).
    folderPlus: {
        stroke: "M21.2 12.6v4.7a2.2 2.2 0 0 1-2.2 2.2H5a2.2 2.2 0 0 1-2.2-2.2V7.6A2.2 2.2 0 0 1 5 5.4h3.9l2 2.2h3.4M2.8 10.2h11.6",
        fill: circle(18.5, 7.6, 4.2),
        cut: "M18.5 5.4v4.4M16.3 7.6h4.4",
        width: 1.6,
    },
    trash: { stroke: "M4.5 6.5h15M9.5 6.5V4.8a1 1 0 0 1 1-1h3a1 1 0 0 1 1 1v1.7M6.3 6.5l.9 12.6a1.6 1.6 0 0 0 1.6 1.4h6.4a1.6 1.6 0 0 0 1.6-1.4l.9-12.6M10 10v7M14 10v7" },
    more: { fill: circle(4.8, 12, 1.8) + circle(12, 12, 1.8) + circle(19.2, 12, 1.8) },
    search: { stroke: circle(10.5, 10.5, 6.5) + "M15.3 15.3L20.5 20.5", width: 1.9 },
    // A sheet with a pencil laid across its corner.
    compose: { stroke: "M11.5 4.6H7a3 3 0 0 0-3 3V17a3 3 0 0 0 3 3h9.4a3 3 0 0 0 3-3v-4.5M19.6 3.4l1.1 1.1-8.2 8.3-2 .8.8-2z" },
    // Two rows: a ticked ring and an empty one, each before a line.
    checklist: { stroke: circle(5.6, 7.2, 3.1) + circle(5.6, 16.8, 3.1) + "M4.3 7.3l1 1 1.7-2.1M12.2 7.2h8.6M12.2 16.8h8.6", width: 1.5 },
    table: { stroke: rect(3.2, 5, 17.6, 14, 3) + "M3.2 9.7h17.6M3.2 14.3h17.6M9.1 5v14M14.9 5v14", width: 1.5 },
    // Paperclip (Attach), pen nib in circle (Markup), rosette + pen (Writing Tools), Share tray.
    attach: { stroke: "M18.6 10.6l-7.5 7.5a4.2 4.2 0 0 1-6-6l8.3-8.3a2.8 2.8 0 0 1 4 4L9.1 16a1.4 1.4 0 0 1-2-2l7.1-7.1", width: 1.65 },
    markup: { stroke: circle(12, 12, 8.6) + "M12 6.6l2.9 5.6-1.5 4.6h-2.8l-1.5-4.6zM12 6.8v5.4", width: 1.55 },
    writingTools: { stroke: "M12 4.5a3 3 0 0 1 5.2 2.1 3 3 0 0 1 2.1 5.4 3 3 0 0 1-2.1 5.4 3 3 0 0 1-5.2 2.1 3 3 0 0 1-5.2-2.1 3 3 0 0 1-2.1-5.4 3 3 0 0 1 2.1-5.4A3 3 0 0 1 12 4.5zM10.2 15.6l6.2-6.2 1.8 1.8-6.2 6.2-2.4.6z", width: 1.45 },
    share: { stroke: "M6.5 10.5H5.5a1.8 1.8 0 0 0-1.8 1.8v6.8a1.8 1.8 0 0 0 1.8 1.8h13a1.8 1.8 0 0 0 1.8-1.8v-6.8a1.8 1.8 0 0 0-1.8-1.8h-1M12 14.5V3.5M8.5 7L12 3.5 15.5 7", width: 1.7 },
    pin: { stroke: "M9 3.5h6M10 3.5v5.2l-2.6 3.6v1.4h9.2v-1.4L14 8.7V3.5M12 13.7v6.8" },
    lock: { stroke: rect(5.5, 10.5, 13, 9.5, 2.2) + "M8.2 10.5V7.8a3.8 3.8 0 0 1 7.6 0v2.7", width: 1.7 },
    unlock: { stroke: rect(5.5, 10.5, 13, 9.5, 2.2) + "M8.2 10.5V7.8a3.8 3.8 0 0 1 7.4-1.2", width: 1.7 },
    close: { stroke: "M7.5 7.5l9 9M16.5 7.5l-9 9", width: 2.6 },
    clear: { fill: circle(12, 12, 8.5) + "M8.9 9.9l1-1 2.1 2.1 2.1-2.1 1 1-2.1 2.1 2.1 2.1-1 1-2.1-2.1-2.1 2.1-1-1 2.1-2.1z" },
};
