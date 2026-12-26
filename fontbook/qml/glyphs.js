.pragma library
// Font Book's glyphs, drawn by hand on the shell's 24-unit grid (see
// shell/icons.js and settings/qml/glyphs.js): `stroke` is drawn `width`
// units wide (1.5 by default) with round caps, `fill` solid. Our own
// shapes; nothing is taken from Apple's.

function circle(cx, cy, r) {
    return `M${cx - r} ${cy}a${r} ${r} 0 1 0 ${2 * r} 0a${r} ${r} 0 1 0 ${-2 * r} 0z`;
}
function rect(x, y, w, h, r) {
    return `M${x + r} ${y}h${w - 2 * r}a${r} ${r} 0 0 1 ${r} ${r}v${h - 2 * r}a${r} ${r} 0 0 1 ${-r} ${r}h${-(w - 2 * r)}a${r} ${r} 0 0 1 ${-r} ${-r}v${-(h - 2 * r)}a${r} ${r} 0 0 1 ${r} ${-r}z`;
}
// A gear of `teeth` teeth around a hole (settings/qml/glyphs.js): tooth
// tops at `outer`, the rim between them at `inner`.
function gear(cx, cy, outer, inner, teeth, hole) {
    const step = (2 * Math.PI) / teeth;
    const at = (radius, angle) => `${(cx + radius * Math.cos(angle)).toFixed(2)} ${(cy + radius * Math.sin(angle)).toFixed(2)}`;
    let path = "";
    for (let i = 0; i < teeth; ++i) {
        const a = i * step - Math.PI / 2;
        path += (i === 0 ? "M" : "L") + at(inner, a - step * 0.32) + "L" + at(outer, a - step * 0.2) + "L" + at(outer, a + step * 0.2) + "L" + at(inner, a + step * 0.32);
    }
    return path + "Z" + circle(cx, cy, hole);
}

var glyphs = {
    // A window with its sidebar marked off (3 left list rows).
    sidebar: { stroke: rect(2.2, 4.5, 19.6, 15, 3.4) + "M8.8 4.5v15M4.8 8.0h1.8M4.8 11.2h1.8M4.8 14.4h1.8", width: 1.8 },
    // Filter funnel bars (macOS 27.3 Font Book).
    filter: { stroke: "M3.4 7.5h17.2M6.4 12h11.2M9.4 16.5h5.2", width: 1.75 },
    chevronLeft: { stroke: "M15.5 4.5L8 12l7.5 7.5", width: 2.6 },
    chevronRight: { stroke: "M8.5 4.5L16 12l-7.5 7.5", width: 2.6 },
    chevronDown: { stroke: "M4.5 8.5L12 16l7.5-7.5", width: 2.6 },
    chevronUpDown: { stroke: "M6.5 9.0L12 3.5l5.5 5.5M6.5 15.0L12 20.5l5.5-5.5", width: 2.6 },
    // The three views: cards, samples one under another, a list.
    viewGrid: { stroke: rect(2.5, 2.5, 7.5, 7.5, 1.8) + rect(14.0, 2.5, 7.5, 7.5, 1.8) + rect(2.5, 14.0, 7.5, 7.5, 1.8) + rect(14.0, 14.0, 7.5, 7.5, 1.8), width: 1.8 },
    viewSamples: { stroke: rect(0.6, 2.5, 22.8, 7.5, 2.0) + rect(0.6, 14.0, 22.8, 7.5, 2.0), width: 1.85 },
    viewList: { stroke: "M7.2 4.8h15.2M7.2 12h15.2M7.2 19.2h15.2", fill: circle(2.6, 4.8, 1.5) + circle(2.6, 12, 1.5) + circle(2.6, 19.2, 1.5), width: 2.0 },
    // A typeface's page as a specimen: lines of text.
    viewSpecimen: { stroke: "M2.8 5.6h18.4M2.8 9.9h18.4M2.8 14.1h18.4M2.8 18.4h11.6", width: 1.85 },
    // About the typeface: classic vertical serif i (macOS 27.3 Font Book).
    info: { stroke: "M12 9.4v9.8M9.5 9.4h2.5M9.0 19.2h6.0", fill: circle(12, 4.6, 1.45), width: 1.85 },
    infoRing: { stroke: circle(12, 12, 9.6) + "M10.4 10.7h1.7v5.8M9.8 16.5h4.5", fill: circle(12.0, 7.3, 1.4), width: 1.95 },
    search: { stroke: circle(10.5, 10.5, 6.5) + "M15.3 15.3L20.5 20.5", width: 1.9 },
    cross: { stroke: "M8 8l8 8M16 8l-8 8", width: 2.6 },
    check: { stroke: "M5.5 12.5l4.2 4.2L18.5 7.5", width: 2.2 },
    // A font the system holds: it can't be removed.
    lock: { stroke: "M7.6 11V8a4.4 4.4 0 0 1 8.8 0v3", fill: rect(5, 10.6, 14, 10.4, 2.6), width: 1.9 },
    // The sidebar: every font (cards), the user's own (a head in a ring),
    // a collection (one sheet on another), a collection that fills itself
    // (a gear).
    grid: { stroke: rect(2.8, 2.8, 7.4, 7.4, 1.8) + rect(13.8, 2.8, 7.4, 7.4, 1.8) + rect(2.8, 13.8, 7.4, 7.4, 1.8) + rect(13.8, 13.8, 7.4, 7.4, 1.8), width: 1.7 },
    person: { stroke: circle(12, 12, 9.4), fill: circle(12, 8.9, 3.1) + "M6.2 18.3a6.2 4.9 0 0 1 11.6 0a9.3 9.3 0 0 1-11.6 0z", width: 2.0 },
    collection: { stroke: rect(6.6, 6.8, 14.4, 14.2, 2.6) + "M16.8 4.0a2.2 2.2 0 0 0-1.6-.7H5.4a2.6 2.6 0 0 0-2.6 2.6v9.6a2.2 2.2 0 0 0 .9 1.8", width: 2.15 },
    gear: { stroke: gear(12, 12, 9.8, 7.5, 8, 3.2), width: 1.65 },
    // A language's two letters stand in this frame.
    badge: { stroke: rect(2.2, 5.2, 19.6, 13.6, 3.4), width: 1.5 },
};
