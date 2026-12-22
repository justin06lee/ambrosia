.pragma library
// Photos' glyphs, drawn by hand on the shell's 24-unit grid (see
// shell/icons.js and calendar/qml/glyphs.js): `stroke` is drawn `width`
// units wide (1.5 by default) with round caps, `fill` solid. Our own
// shapes; nothing is taken from Apple's.

function circle(cx, cy, r) {
    return `M${cx - r} ${cy}a${r} ${r} 0 1 0 ${2 * r} 0a${r} ${r} 0 1 0 ${-2 * r} 0z`;
}
function rect(x, y, w, h, r) {
    return `M${x + r} ${y}h${w - 2 * r}a${r} ${r} 0 0 1 ${r} ${r}v${h - 2 * r}a${r} ${r} 0 0 1 ${-r} ${r}h${-(w - 2 * r)}a${r} ${r} 0 0 1 ${-r} ${-r}v${-(h - 2 * r)}a${r} ${r} 0 0 1 ${r} ${-r}z`;
}

const heart = "M12 19.6s-7.6-4.5-7.6-9.8A4.1 4.1 0 0 1 12 7.5a4.1 4.1 0 0 1 7.6 2.3c0 5.3-7.6 9.8-7.6 9.8z";
// A picture: a frame, a sun, and a hill's line across its foot.
const picture = rect(3.2, 5, 17.6, 14, 3) + "M3.6 16.2l4.3-4.2a1.4 1.4 0 0 1 2 0l3 3 1.7-1.7a1.4 1.4 0 0 1 2 0l3.8 3.7";

var glyphs = {
    plus: { stroke: "M12 4.8v14.4M4.8 12h14.4", width: 1.9 },
    search: { stroke: circle(10.5, 10.5, 6.5) + "M15.3 15.3L20.5 20.5", width: 1.9 },
    clear: { fill: circle(12, 12, 8.5) + "M8.9 9.9l1-1 2.1 2.1 2.1-2.1 1 1-2.1 2.1 2.1 2.1-1 1-2.1-2.1-2.1 2.1-1-1 2.1-2.1z" },
    // A slideshow's controls.
    play: { fill: "M8.6 5.5v13a.9.9 0 0 0 1.4.8l10.2-6.5a.9.9 0 0 0 0-1.6L10 4.7a.9.9 0 0 0-1.4.8z" },
    pause: { fill: rect(6.4, 5, 4.2, 14, 1.3) + rect(13.4, 5, 4.2, 14, 1.3) },
    close: { stroke: "M6.8 6.8l10.4 10.4M17.2 6.8L6.8 17.2", width: 2.1 },
    chevronLeft: { stroke: "M14.5 6.5L9 12l5.5 5.5", width: 2.2 },
    chevronRight: { stroke: "M9.5 6.5L15 12l-5.5 5.5", width: 2.2 },
    sidebar: { stroke: rect(2.5, 4.5, 19, 15, 3.4) + "M9.2 4.5v15M5.2 8.6h1.6M5.2 11.4h1.6" },
    info: { stroke: circle(12, 12, 8.7) + "M12 11v5.6", fill: circle(12, 7.7, 1.1), width: 1.6 },
    heart: { stroke: heart, width: 1.7 },
    heartFill: { fill: heart, stroke: heart, width: 1.2 },
    // A picture's frame with an arrow going round its corner: a quarter
    // turn to the left.
    rotate: { stroke: rect(4.5, 10, 11, 10, 1.8) + "M19.5 15v-3a5.5 5.5 0 0 0-5.5-5.5h-3.5M13 4l-2.5 2.5L13 9", width: 1.6 },
    // The slider's ends: a small picture and a large one.
    small: { stroke: rect(7, 8, 10, 8, 2), width: 1.6 },
    large: { stroke: rect(3.5, 5.5, 17, 13, 3), width: 1.6 },
    // The sidebar's rows.
    library: { stroke: picture + circle(8.6, 9.6, 1.5), width: 1.6 },
    recents: { stroke: circle(12, 12, 8.6) + "M12 7.2V12l3.2 2", width: 1.6 },
    // Four corners and a dot: what was on the screen.
    screenshots: { stroke: "M4 8.5V7a3 3 0 0 1 3-3h1.5M15.5 4H17a3 3 0 0 1 3 3v1.5M20 15.5V17a3 3 0 0 1-3 3h-1.5M8.5 20H7a3 3 0 0 1-3-3v-1.5" + circle(12, 12, 3), width: 1.6 },
    // A film camera: its body, and the lens's cone at its side.
    video: { stroke: rect(3, 6.8, 12.4, 10.4, 2.6) + "M15.4 10.6l4.3-2.5a.6.6 0 0 1 .9.5v6.8a.6.6 0 0 1-.9.5l-4.3-2.5", width: 1.6 },
    // A loudspeaker, sounding and silent.
    speaker: { fill: "M4 9.6h2.9l3.9-3.3a.6.6 0 0 1 1 .5v10.4a.6.6 0 0 1-1 .5l-3.9-3.3H4a.6.6 0 0 1-.6-.6v-3.6a.6.6 0 0 1 .6-.6z", stroke: "M15.2 9.2a4 4 0 0 1 0 5.6M17.6 6.9a7.3 7.3 0 0 1 0 10.2", width: 1.7 },
    speakerOff: { fill: "M4 9.6h2.9l3.9-3.3a.6.6 0 0 1 1 .5v10.4a.6.6 0 0 1-1 .5l-3.9-3.3H4a.6.6 0 0 1-.6-.6v-3.6a.6.6 0 0 1 .6-.6z", stroke: "M15.6 9.6l4.8 4.8M20.4 9.6l-4.8 4.8", width: 1.7 },
    // Rounded loop arrows for video repeat.
    repeat: { stroke: "M17 6.5h-8.5a4 4 0 0 0-4 4v1.2M14.8 4.2L17.3 6.5l-2.5 2.3M7 17.5h8.5a4 4 0 0 0 4-4v-1.2M9.2 19.8L6.7 17.5l2.5-2.3", width: 1.65 },
    // Picture in Picture: outer display frame with nested inset mini-window.
    pip: { stroke: rect(2.8, 4.8, 18.4, 14.4, 2.8), fill: rect(11.6, 11.4, 7.2, 5.4, 1.3), width: 1.65 },
    pipExit: { stroke: rect(2.8, 4.8, 18.4, 14.4, 2.8) + "M13.5 14.5L7.6 8.6M7.6 12.6V8.6h4", width: 1.65 },
    // An eye with a line through it.
    hidden: { stroke: "M3.2 12s3.2-5.6 8.8-5.6S20.8 12 20.8 12s-3.2 5.6-8.8 5.6S3.2 12 3.2 12z" + circle(12, 12, 2.5) + "M5 19L19 5", width: 1.6 },
    // Two overlapping photo frames for Duplicates.
    duplicates: { stroke: rect(3.2, 4.5, 13, 12.2, 2.4) + "M8.8 19.5h9.6a2.4 2.4 0 0 0 2.4-2.4V9.5a2.4 2.4 0 0 0-2.4-2.4H16.2", width: 1.6 },
    // Two leaves, one behind the other.
    album: { stroke: rect(3.4, 8, 17.2, 12, 2.6) + "M6.4 5h11.2", width: 1.6 },
    smartAlbum: { stroke: circle(12, 12, 3.2) + "M12 4.5v2.2M12 17.3v2.2M4.5 12h2.2M17.3 12h2.2M6.7 6.7l1.6 1.6M15.7 15.7l1.6 1.6M17.3 6.7l-1.6 1.6M8.3 15.7l-1.6 1.6", width: 1.6 },
    folder: { stroke: "M3.5 7.5a2 2 0 0 1 2-2h4l2 2h7a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-13a2 2 0 0 1-2-2z", width: 1.6 },
};
