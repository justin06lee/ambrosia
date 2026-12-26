.pragma library
// Disk Utility's glyphs, drawn by hand on the shell's 24-unit grid (see
// shell/icons.js and settings/qml/glyphs.js): `stroke` is drawn `width`
// units wide (1.5 by default) with round caps, `fill` solid. Our own
// shapes; nothing is taken from Apple's.

function circle(cx, cy, r) {
    return `M${cx - r} ${cy}a${r} ${r} 0 1 0 ${2 * r} 0a${r} ${r} 0 1 0 ${-2 * r} 0z`;
}
function rect(x, y, w, h, r) {
    return `M${x + r} ${y}h${w - 2 * r}a${r} ${r} 0 0 1 ${r} ${r}v${h - 2 * r}a${r} ${r} 0 0 1 ${-r} ${r}h${-(w - 2 * r)}a${r} ${r} 0 0 1 ${-r} ${-r}v${-(h - 2 * r)}a${r} ${r} 0 0 1 ${r} ${-r}z`;
}

var glyphs = {
    // A window with its sidebar marked off (3-row sidebar glyph, macOS 26).
    sidebar: { stroke: rect(2.5, 4.5, 19, 15, 3.4) + "M9.2 4.5v15M5.2 8.2h1.7M5.2 11.4h1.7M5.2 14.6h1.7" },
    plus: { stroke: "M12 5.2v13.6M5.2 12h13.6", width: 1.7 },
    minus: { stroke: "M5.5 12h13", width: 1.7 },
    chevronRight: { stroke: "M8.5 4.5L16 12l-7.5 7.5", width: 2.7 },
    chevronDown: { stroke: "M4.5 8.5L12 16l7.5-7.5", width: 2.7 },
    check: { stroke: "M5.5 12.5l4.2 4.2L18.5 7.5", width: 2.2 },
    // A drive inside the computer: a flat box, its light at the right of a
    // strip along its foot.
    driveInternal: { stroke: rect(2.5, 6.5, 19, 11, 3) + "M2.5 13.2h19", fill: circle(18, 15.4, 0.95) },
    // One plugged in: the same box, taller in front, a slot under its top.
    driveExternal: { stroke: "M5.6 6h12.8a2 2 0 0 1 1.9 1.4l1.6 5.4v3.2a2 2 0 0 1-2 2H4.1a2 2 0 0 1-2-2v-3.2l1.6-5.4A2 2 0 0 1 5.6 6zM2.3 12.8h19.4", fill: circle(18, 15.4, 0.95) },
    // A volume group / container: three stacked diamond layers.
    volumeGroup: { stroke: "M12 3.2l8.4 4.8L12 12.8L3.6 8.0zM3.6 12.0L12 16.8l8.4-4.8M3.6 16.0L12 20.8l8.4-4.8", width: 1.55 },
    // A volume: a clean drive seen from the front with its right-side indicator dot.
    volume: { stroke: "M5.8 4.6h12.4a2.4 2.4 0 0 1 2.2 1.7l1.8 6.0v3.5a2.4 2.4 0 0 1-2.4 2.4H4.2a2.4 2.4 0 0 1-2.4-2.4v-3.5l1.8-6.0A2.4 2.4 0 0 1 5.8 4.6zM2.0 12.6h20.0", fill: circle(18.0, 15.4, 0.95), width: 1.55 },
    // A snapshot volume: flat internal drive outline with right-side status dot.
    snapshot: { stroke: "M5.8 4.6h12.4a2.4 2.4 0 0 1 2.2 1.7l1.8 6.0v3.5a2.4 2.4 0 0 1-2.4 2.4H4.2a2.4 2.4 0 0 1-2.4-2.4v-3.5l1.8-6.0A2.4 2.4 0 0 1 5.8 4.6zM2.0 12.6h20.0", fill: circle(18.0, 15.4, 0.95), width: 1.55 },
    // One that is locked: the same under a padlock.
    volumeLocked: { stroke: "M5.6 9.5h12.8a2 2 0 0 1 1.9 1.3l1.2 3.6v3.1a2 2 0 0 1-2 2H4.5a2 2 0 0 1-2-2v-3.1l1.2-3.6a2 2 0 0 1 1.9-1.3zM2.7 14.6h18.6M10 9.2V6.6a2 2 0 0 1 4 0v2.6", width: 1.4 },
    // Out with it: a bar under a triangle.
    eject: { fill: "M12 5.2l7 8.6H5zM5 16.2h14v2.6H5z" },
    // First Aid: a stethoscope, its two ear tubes curving out from top dots
    // down to a U-join, sweeping in an S-loop to the circular chest piece.
    firstAid: { stroke: "M6.6 3.6c-2.0 0-3.5 1.4-3.5 3.6c0 3.7 2.4 6.4 5.2 6.4s5.2-2.7 5.2-6.4c0-2.2-1.5-3.6-3.5-3.6M8.3 13.6v2.8a3.7 3.7 0 0 0 7.4 0v-3.8a2.3 2.3 0 0 1 4.6 0v1.8" + circle(20.3, 16.6, 2.2), fill: circle(6.8, 3.6, 1.15) + circle(9.8, 3.6, 1.15), width: 1.55 },
    // Partition: a pie chart circle split into three slices.
    partition: { stroke: circle(12, 12, 8.8) + "M12 12V3.2M12 12l7.6-4.4M12 12l6.2 6.2", width: 1.6 },
    // Erase: a drive with a filled badge containing a cut-out cross at its bottom-left.
    erase: { stroke: "M7.2 5.4h10.2a2.1 2.1 0 0 1 2 1.5l1.5 4.9v3.2a2.1 2.1 0 0 1-2.1 2.1h-7M11.6 12.2h9.2", fill: circle(18.0, 14.8, 1.0) + circle(6.4, 15.3, 4.6), cut: "M4.6 13.5l3.6 3.6M8.2 13.5l-3.6 3.6", cutWidth: 1.65, width: 1.5 },
    // Restore: counter-clockwise circular arrow.
    restore: { stroke: "M12 4.6a7.6 7.6 0 1 1-7.6 7.6M14.7 1.8L11.4 4.6l3.3 2.9", width: 1.55 },
    // Unmount and mount: triangles above and below twin bars (macOS 26 Disk Utility).
    unmount: { stroke: "M4.5 9.2L12 3.4l7.5 5.8zM4.5 11.4h15M4.5 13.8h15M4.5 16L12 21.4l7.5-5.4z", width: 1.45 },
    mount: { stroke: "M4.5 16L12 21.4l7.5-5.4zM4.5 13.8h15M4.5 11.4h15M4.5 9.2L12 3.4l7.5 5.8z", width: 1.45 },
    // About it: a serif i in a ring.
    info: { stroke: circle(12, 12, 9) + "M10.4 10.7h1.7v5.7M10 16.4h4.1", fill: circle(11.9, 7.5, 1.15), width: 1.5 },
    // Done, in a ring.
    done: { stroke: circle(12, 12, 9.2) + "M7.8 12.4l2.9 2.9 5.6-6.2", width: 1.7 },
    failed: { stroke: circle(12, 12, 9.2) + "M12 7.2v5.6", fill: circle(12, 16.2, 1.1), width: 1.7 },
};
