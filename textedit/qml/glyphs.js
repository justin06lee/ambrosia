.pragma library
// TextEdit's glyphs, drawn by hand on the shell's 24-unit grid (see
// shell/icons.js and settings/qml/glyphs.js): `stroke` is drawn `width`
// units wide (1.5 by default) with round caps, `fill` solid. Our own
// shapes; nothing is taken from Apple's.

function circle(cx, cy, r) {
    return `M${cx - r} ${cy}a${r} ${r} 0 1 0 ${2 * r} 0a${r} ${r} 0 1 0 ${-2 * r} 0z`;
}

var glyphs = {
    chevronDown: { stroke: "M5.5 9.2L12 15.7l6.5-6.5", width: 2.35 },
    chevronUpDown: { stroke: "M6.5 9.0L12 3.5l5.5 5.5M6.5 15.0L12 20.5l5.5-5.5", width: 2.35 },
    chevronLeft: { stroke: "M15.5 4.5L8 12l7.5 7.5", width: 2.6 },
    chevronRight: { stroke: "M8.5 4.5L16 12l-7.5 7.5", width: 2.6 },
    italicI: { stroke: "M10.4 5.8h5.6M8.0 18.2h5.6M13.2 5.8L10.8 18.2", width: 1.65 },
    alignLeft: { stroke: "M4 5.5h16M4 10h11M4 14.5h16M4 19h11", width: 1.35 },
    alignCenter: { stroke: "M4 5.5h16M6.5 10h11M4 14.5h16M6.5 19h11", width: 1.35 },
    alignRight: { stroke: "M4 5.5h16M9 10h11M4 14.5h16M9 19h11", width: 1.35 },
    alignJustify: { stroke: "M4 5.5h16M4 10h16M4 14.5h16M4 19h16", width: 1.35 },
    list: { stroke: "M9.0 6.5h11.0M9.0 12h11.0M9.0 17.5h11.0M5.0 5.1v2.8M3.8 5.8l2.4 1.4M6.2 5.8l-2.4 1.4M5.0 10.6v2.8M3.8 11.3l2.4 1.4M6.2 11.3l-2.4 1.4M5.0 16.1v2.8M3.8 16.8l2.4 1.4M6.2 16.8l-2.4 1.4", width: 1.25 },
    search: { stroke: circle(10.5, 10.5, 6.5) + "M15.3 15.3L20.5 20.5", width: 1.9 },
    cross: { stroke: "M8 8l8 8M16 8l-8 8", width: 2.6 },
    check: { stroke: "M5.5 12.5l4.2 4.2L18.5 7.5", width: 2.2 },
    // The Spacing sheet's signs before a line height: exactly, at least,
    // at most (as AppKit's own: equal, and an angle over a line).
    equal: { stroke: "M6 9.5h12M6 14.5h12", width: 1.8 },
    atLeast: { stroke: "M7 5.5l10 4.5-10 4.5M7 18.5h10", width: 1.8 },
    atMost: { stroke: "M17 5.5L7 10l10 4.5M7 18.5h10", width: 1.8 },
    // The Styles sheet's steps through a document's styles: to the first,
    // back, the one where the selection is, on, to the last.
    stepFirst: { stroke: "M5 6.5v11M19.5 12H9M13.5 7.5L9 12l4.5 4.5", width: 1.8 },
    stepBack: { stroke: "M18.5 12H6M10.5 7.5L6 12l4.5 4.5", width: 1.8 },
    stepHere: { fill: "M8.5 8.5h7v7h-7z" },
    stepOn: { stroke: "M5.5 12H18M13.5 7.5L18 12l-4.5 4.5", width: 1.8 },
    stepLast: { stroke: "M19 6.5v11M4.5 12H15M10.5 7.5L15 12l-4.5 4.5", width: 1.8 },
    // The Table panel's four ways a cell's text stands upright: against
    // the line it goes to, an arrow.
    uprightTop: { stroke: "M5 4.5h14M12 20V9M8 12.5l4-4 4 4", width: 1.8 },
    uprightBaseline: { stroke: "M5 4.5h14M5 8h14M12 20v-8M8 15.5l4-4 4 4", width: 1.8 },
    uprightMiddle: { stroke: "M5 12h14M12 3v5.5M9.2 6l2.8 2.8L14.8 6M12 21v-5.5M9.2 18l2.8-2.8 2.8 2.8", width: 1.8 },
    uprightBottom: { stroke: "M5 19.5h14M12 4v11M8 11.5l4 4 4-4", width: 1.8 },
    // Format bar right-hand quick actions (Highlight / Styles, matching macOS 26 TextEdit).
    highlighter: { stroke: "M6 17.5l2.8-.7 9.2-9.2-2.2-2.2-9.2 9.2-.6 2.9zM13.5 7.6l2.2 2.2M4.5 21h15", width: 1.5 },
    stylesRing: {
        fill: Array.from({ length: 16 }, (_, i) => {
            const a = i * Math.PI / 8;
            return circle(12 + 7.8 * Math.cos(a), 12 + 7.8 * Math.sin(a), 0.95);
        }).join("")
    },
};
