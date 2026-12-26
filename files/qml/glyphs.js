.pragma library
// Files' line glyphs, drawn by hand on the shell's 24-unit grid (see
// shell/icons.js): `stroke` is drawn `width` units wide (1.5 by default) with
// round caps, `fill` solid. Our own shapes; nothing is taken from Apple's.

function circle(cx, cy, r) {
    return `M${cx - r} ${cy}a${r} ${r} 0 1 0 ${2 * r} 0a${r} ${r} 0 1 0 ${-2 * r} 0z`;
}

function rect(x, y, w, h, r) {
    return `M${x + r} ${y}h${w - 2 * r}a${r} ${r} 0 0 1 ${r} ${r}v${h - 2 * r}a${r} ${r} 0 0 1 ${-r} ${r}` +
        `h${2 * r - w}a${r} ${r} 0 0 1 ${-r} ${-r}v${2 * r - h}a${r} ${r} 0 0 1 ${r} ${-r}z`;
}

var glyphs = {
    back: { stroke: "M14.5 5L7.5 12l7 7", width: 2 },
    forward: { stroke: "M9.5 5l7 7-7 7", width: 2 },
    viewIcons: { stroke: rect(4, 4, 6.5, 6.5, 1.6) + rect(13.5, 4, 6.5, 6.5, 1.6) + rect(4, 13.5, 6.5, 6.5, 1.6) + rect(13.5, 13.5, 6.5, 6.5, 1.6), width: 1.8 },
    viewList: {
        stroke: "M8.2 5.2h12.4M8.2 12h12.4M8.2 18.8h12.4",
        fill: circle(4.0, 5.2, 1.5) + circle(4.0, 12, 1.5) + circle(4.0, 18.8, 1.5),
        width: 1.95,
    },
    viewColumns: { stroke: rect(1.8, 3.6, 20.4, 16.8, 2.8) + "M8.6 3.6v16.8M15.4 3.6v16.8", width: 1.95 },
    viewGallery: {
        stroke: rect(1.8, 3.0, 20.4, 12.6, 2.6),
        fill: rect(1.8, 17.8, 3.1, 3.2, 0.8) + rect(6.125, 17.8, 3.1, 3.2, 0.8) + rect(10.45, 17.8, 3.1, 3.2, 0.8) +
            rect(14.775, 17.8, 3.1, 3.2, 0.8) + rect(19.1, 17.8, 3.1, 3.2, 0.8),
        width: 1.95,
    },
    group: {
        stroke: "M3 4.5h18M3 13.5h18" +
            rect(3.2, 7.2, 4.4, 3.8, 0.8) + rect(9.8, 7.2, 4.4, 3.8, 0.8) + rect(16.4, 7.2, 4.4, 3.8, 0.8) +
            rect(3.2, 16.2, 4.4, 3.8, 0.8) + rect(9.8, 16.2, 4.4, 3.8, 0.8) + rect(16.4, 16.2, 4.4, 3.8, 0.8),
        width: 1.65,
    },
    chevronDown: { stroke: "M4.5 8.5L12 16l7.5-7.5", width: 2.6 },
    share: { stroke: "M8.0 8.8H6.2a2.2 2.2 0 0 0-2.2 2.2v8.8a2.2 2.2 0 0 0 2.2 2.2h11.6a2.2 2.2 0 0 0 2.2-2.2V11a2.2 2.2 0 0 0-2.2-2.2H16M12 1.6v13.2M8.0 5.6L12 1.6l4.0 4.0", width: 1.75 },
    tag: {
        stroke: "M21.8 9.6V3.8a1.6 1.6 0 0 0-1.6-1.6h-5.8a2.0 2.0 0 0 0-1.41.59l-9.8 9.8a2.0 2.0 0 0 0 0 2.82l5.4 5.4a2.0 2.0 0 0 0 2.82 0l9.8-9.8a2.0 2.0 0 0 0 .59-1.41z",
        fill: circle(17.1, 6.9, 1.5),
        width: 1.7,
    },
    // The preview's quick actions: Rotate Left, Markup and More….
    // A square, and over its top right corner an arm turning back to the
    // left to a solid head (as a Mac's Quick Look draws Rotate Left).
    rotateLeft: { stroke: rect(3.5, 7.6, 12, 12.9, 1.6) + "M19.8 9.4V7.3a4 4 0 0 0-4-4H15.6", width: 1.45, fill: "M12.4 3.3L16.2 1.1V5.5Z" },
    // A ring round a solid pen nib standing on it, a slit up its middle.
    markup: { stroke: circle(12, 12.7, 8.47), width: 1.41, fill: "M12 8L15 15.9V21.1H13.4V16.9H10.6V21.1H9V15.9Z" },
    moreCircle: {
        stroke: circle(12, 12, 8.75),
        fill: circle(8.2, 12, 1.15) + circle(12, 12, 1.15) + circle(15.8, 12, 1.15),
    },
    more: { fill: circle(5, 12, 1.7) + circle(12, 12, 1.7) + circle(19, 12, 1.7) },
    search: { stroke: circle(10.5, 10.5, 6.5) + "M15.3 15.3L20.5 20.5", width: 2.05 },
    recents: { stroke: circle(12, 12, 8.6) + "M12 7.2v5.0l3.3 2.0", width: 1.5 },
    shared: { stroke: circle(8.4, 7.8, 3.1) + "M1.6 19.2a6.8 6.8 0 0 1 13.6 0" + circle(17.0, 8.8, 2.6) + "M15.6 13.8a5.6 5.6 0 0 1 6.8 5.4", width: 1.7 },
    // Applications: an A of three strokes.
    applications: { stroke: "M3.2 20.2L11.1 3.8M20.8 20.2L12.6 2.8M5.4 15.0h13.6", width: 1.7 },
    desktop: { stroke: rect(2.2, 3.8, 19.6, 16.4, 2.8) + "M2.2 15.2h19.6", width: 1.6 },
    folder: { stroke: "M3.0 7.2a2.2 2.2 0 0 1 2.2-2.2h4.4l2.0 2.2h7.2a2.2 2.2 0 0 1 2.2 2.2v8.4a2.2 2.2 0 0 1-2.2 2.2h-13.6a2.2 2.2 0 0 1-2.2-2.2z", width: 1.6 },
    gear: { stroke: circle(12, 12, 3.1) + circle(12, 12, 7.1) + "M12 2.6v2.2M12 19.2v2.2M2.6 12h2.2M19.2 12h2.2M5.4 5.4l1.6 1.6M17 17l1.6 1.6M18.6 5.4L17 7M7 17l-1.6 1.6", width: 1.55 },
    documents: { stroke: "M5.8 2.8h7.6l4.8 4.8v11.8a1.7 1.7 0 0 1-1.7 1.7h-10.7A1.7 1.7 0 0 1 4.1 19.4V4.5a1.7 1.7 0 0 1 1.7-1.7zM13.4 2.8V7.6H18.2", width: 1.55 },
    downloads: { stroke: circle(12, 12, 8.6) + "M12 7.2v9.2M8.3 12.8l3.7 3.7 3.7-3.7", width: 1.5 },
    // Favorites that Files' Settings can add to the sidebar: a strip of
    // film, a note, a picture.
    movies: { stroke: rect(3, 5, 18, 14, 2.2) + "M7.2 5v14M16.8 5v14M3 9.7h4.2M3 14.3h4.2M16.8 9.7H21M16.8 14.3H21M7.2 12h9.6" },
    music: { stroke: "M9.5 17.2V6.2l9-2v11", fill: circle(7.2, 17.4, 2.5) + circle(16.2, 15.4, 2.5) },
    pictures: { stroke: rect(3, 5, 18, 14, 2.5) + "M3.4 16.6l4.9-4.6 3.6 3.3 2.6-2.3 6.1 5.2", fill: circle(15.6, 9.4, 1.5) },
    home: { stroke: "M2.8 11.2L12 3.2l9.2 8.0M5.4 9.0V19.6a1.1 1.1 0 0 0 1.1 1.1h3.7v-5.6h3.6v5.6h3.7a1.1 1.1 0 0 0 1.1-1.1V9.0", width: 1.7 },
    cloud: { stroke: "M6.0 18.8h12.2a4.3 4.3 0 0 0 .5-8.55A6.1 6.1 0 0 0 6.5 9.1a4.7 4.7 0 0 0-.5 9.7z", width: 1.45 },
    icloud: { stroke: "M6.0 18.8h12.2a4.3 4.3 0 0 0 .5-8.55A6.1 6.1 0 0 0 6.5 9.1a4.7 4.7 0 0 0-.5 9.7z", width: 1.45 },
    network: {
        stroke: circle(12, 12, 9.2) + "M2.8 12h18.4M4.2 7.5h15.6M4.2 16.5h15.6M12 2.8a12.5 12.5 0 0 1 0 18.4M12 2.8a12.5 12.5 0 0 0 0 18.4",
        width: 1.45,
    },
    people: { stroke: circle(8.4, 7.8, 3.2) + "M2.0 19.2a6.4 6.4 0 0 1 12.8 0" + circle(16.6, 8.8, 2.7) + "M15.4 13.8a5.4 5.4 0 0 1 6.4 5.4", width: 1.7 },
    optical: { stroke: circle(12, 12, 8.2) + circle(12, 12, 2.4) + "M7.5 7.5l2.3 2.3M14.2 14.2l2.3 2.3" },
    airdrop: {
        stroke: "M4.4 19.2a10.0 10.0 0 1 1 15.2 0M7.0 16.6a6.8 6.8 0 1 1 10.0 0M9.6 14.0a3.5 3.5 0 1 1 4.8 0",
        fill: circle(12, 12.2, 1.6),
        width: 1.65,
    },
    bonjour: { stroke: "M7.5 7.5l4.5 4.5 4.5-4.5M12 12v5.5M6.5 15.5l5.5-3.5 5.5 3.5", fill: circle(7.5, 7.5, 1.5) + circle(16.5, 7.5, 1.5) + circle(12, 17.5, 1.5) },
    server: { stroke: rect(3.2, 4.8, 17.6, 12.2, 2) + "M8 20h8M12 17v3M6.8 9.2h3.5M6.8 12.2h6.2" },
    recentTags: { stroke: circle(9.4, 12, 5.1) + circle(14.6, 12, 5.1) },
    drive: { stroke: "M5.2 6.0h13.6a2.6 2.6 0 0 1 2.5 2.0l.9 5.0v3.2a2.6 2.6 0 0 1-2.6 2.6H4.4a2.6 2.6 0 0 1-2.6-2.6V13l.9-5.0A2.6 2.6 0 0 1 5.2 6.0zM2.2 13.4h19.6M5.8 16.2h5.2", fill: circle(17.5, 16.2, 1.15), width: 1.45 },
    disk: { stroke: "M5.2 6.0h13.6a2.6 2.6 0 0 1 2.5 2.0l.9 5.0v3.2a2.6 2.6 0 0 1-2.6 2.6H4.4a2.6 2.6 0 0 1-2.6-2.6V13l.9-5.0A2.6 2.6 0 0 1 5.2 6.0zM2.2 13.4h19.6M5.8 16.2h5.2", fill: circle(17.5, 16.2, 1.15), width: 1.45 },
    // A disk that isn't the computer's own, and the button that ejects it.
    external: {
        stroke: "M6.1 6.3L3 13.4v3.4A2.2 2.2 0 0 0 5.2 19h13.6a2.2 2.2 0 0 0 2.2-2.2v-3.4l-3.1-7.1A2.2 2.2 0 0 0 15.9 5H8.1a2.2 2.2 0 0 0-2 1.3zM3.2 13.4h17.6",
        fill: circle(17, 16.2, 1),
    },
    eject: {
        fill: "M12 4.4a1.2 1.2 0 0 1 .95.47l6.4 8.1a1.2 1.2 0 0 1-.95 1.93H5.6a1.2 1.2 0 0 1-.95-1.93l6.4-8.1A1.2 1.2 0 0 1 12 4.4z" + rect(4.6, 16.4, 14.8, 2.8, 1.4),
    },
    trash: { stroke: "M3.6 6.0h16.8M9.0 6.0V4.0a1.2 1.2 0 0 1 1.2-1.2h3.6a1.2 1.2 0 0 1 1.2 1.2v2.0M5.4 6.0l1.1 14.0a1.8 1.8 0 0 0 1.8 1.6h7.4a1.8 1.8 0 0 0 1.8-1.6l1.1-14.0M9.6 9.8v8.0M14.4 9.8v8.0", width: 1.6 },
    disclosure: { stroke: "M8.5 6.0L14.5 12l-6.0 6.0", width: 2.2 },
    columnDisclosure: { stroke: "M8.5 5.5L15.0 12l-6.5 6.5", width: 1.7 },
    sortUp: { stroke: "M5.0 15.0L12 8.0l7.0 7.0", width: 2.0 },
    sortDown: { stroke: "M5.0 9.0L12 16.0l7.0-7.0", width: 2.0 },
    pathSeparator: { stroke: "M9 6l6 6-6 6", width: 3.2 },
    check: { stroke: "M5.5 12.5l4.2 4.2L18.5 7.5", width: 2.2 },
    chevronUpDown: { stroke: "M7.0 9.5L12 4.5l5.0 5.0M7.0 14.5L12 19.5l5.0-5.0", width: 2.3 },
    overflow: { stroke: "M6.5 6.5l5.5 5.5-5.5 5.5M12.5 6.5l5.5 5.5-5.5 5.5", width: 2 },
    // In the shortcut menu's tag dots: add the tag, or take it away.
    plus: { stroke: "M12 6v12M6 12h12", width: 2.6 },
    close: { stroke: "M7.5 7.5l9 9M16.5 7.5l-9 9", width: 2.6 },
};
