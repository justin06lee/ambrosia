.pragma library
// The shell's line icons, on the same 24-unit grid and with the same paths as
// the preview's sprite (preview/index.html): `stroke` is drawn 1.5 units wide
// (or `width`) with round caps, `fill` solid with the nonzero rule, so
// overlapping shapes drawn the same way round merge into one.

function circle(cx, cy, r) {
    return `M${cx - r} ${cy}a${r} ${r} 0 1 0 ${2 * r} 0a${r} ${r} 0 1 0 ${-2 * r} 0z`;
}

function rect(x, y, w, h, r) {
    return `M${x + r} ${y}h${w - 2 * r}a${r} ${r} 0 0 1 ${r} ${r}v${h - 2 * r}a${r} ${r} 0 0 1 ${-r} ${r}` +
        `h${2 * r - w}a${r} ${r} 0 0 1 ${-r} ${-r}v${2 * r - h}a${r} ${r} 0 0 1 ${r} ${-r}z`;
}

// The app icon outline: a continuous-curvature superellipse rounded square
// fitted to live macOS 27.2.1 (turn-in R = 0.300 * s, expn = 2.45; 0.14 pt RMS),
// as tools/gen/targets/shared.ts and preview.js draw it.
function squircle(x, y, s, ratio, expn) {
    const r = s * (ratio !== undefined ? ratio : 0.3);
    const p = 2 / (expn !== undefined ? expn : 2.45);
    const steps = 24;
    const pts = [];
    const corners = [
        [x + s - r, y + r, (c, sn) => [r * sn, -r * c]],
        [x + s - r, y + s - r, (c, sn) => [r * c, r * sn]],
        [x + r, y + s - r, (c, sn) => [-r * sn, r * c]],
        [x + r, y + r, (c, sn) => [-r * c, -r * sn]],
    ];
    for (let k = 0; k < 4; k++) {
        const cx = corners[k][0], cy = corners[k][1], off = corners[k][2];
        for (let i = 0; i <= steps; i++) {
            const u = (i / steps) * (Math.PI / 2);
            const d = off(Math.pow(Math.cos(u), p), Math.pow(Math.sin(u), p));
            pts.push((cx + d[0]).toFixed(2) + " " + (cy + d[1]).toFixed(2));
        }
    }
    return "M" + pts.join("L") + "Z";
}

var glyphs = {
    // The Ambrosia mark ("the scoop"): two half circles, the smaller one on
    // top with a round bite out of the top right. `fillSmall` opens the gap
    // between the halves for 24px and under (the menu bar).
    scoop: {
        fill: "M5.388 9.826A0.52 0.52 0 0 1 4.87 9.265A7.152 7.152 0 0 1 14.923 3.299A0.24 0.24 0 0 1 15.058 3.575A3.835 3.835 0 0 0 18.796 8.332A0.24 0.24 0 0 1 19.033 8.529A7.152 7.152 0 0 1 19.13 9.265A0.52 0.52 0 0 1 18.612 9.826ZM2.534 11.326H21.466A0.52 0.52 0 0 1 21.985 11.875A10 10 0 0 1 2.015 11.875A0.52 0.52 0 0 1 2.534 11.326Z",
        fillSmall: "M5.89 9.326A0.52 0.52 0 0 1 5.372 8.762A6.652 6.652 0 0 1 14.706 3.249A0.24 0.24 0 0 1 14.841 3.525A3.567 3.567 0 0 0 18.308 7.937A0.24 0.24 0 0 1 18.544 8.134A6.652 6.652 0 0 1 18.628 8.762A0.52 0.52 0 0 1 18.11 9.326ZM2.534 11.326H21.466A0.52 0.52 0 0 1 21.985 11.875A10 10 0 0 1 2.015 11.875A0.52 0.52 0 0 1 2.534 11.326Z",
    },
    // macOS 26 measured menu bar glyphs (4x zoomed pixel match on 24-unit grid):
    // Wi-Fi: 2 bold rounded concentric arcs + bold wedge dot (16.0x12.0pt at 18pt).
    wifi: {
        stroke: "M2.5 8.6a13.4 13.4 0 0 1 19.0 0M6.1 12.8a8.2 8.2 0 0 1 11.8 0",
        fill: "M12 19.5L8.9 16.2a4.3 4.3 0 0 1 6.2 0Z",
        width: 2.95,
    },
    battery: { stroke: rect(2.5, 7.5, 17, 9, 2.5) + "M21.5 10.5v3", fill: rect(4.5, 9.5, 10.5, 5, 1) },
    // Control Center: 18.5x19.0 grid -> exact 12.5x13.0pt at 16pt (verified at 2x against macOS 26):
    // top hollow pill (0.97pt stroke) with crisp 0.8pt dark gap around 4.3x2.1pt left solid knob;
    // bottom solid pill with matching wide right cutout (1.05pt outer rim).
    controls: {
        stroke: rect(3.475, 3.225, 17.05, 6.75, 3.375),
        fill: rect(5.4, 5.05, 6.4, 3.1, 1.55),
        evenOddFill: rect(2.75, 13.3, 18.5, 8.2, 4.1) + rect(11.8, 14.9, 7.9, 5.0, 2.5),
        width: 1.45,
    },
    // Search: crisp medium-bold magnifying glass matching macOS 26 (12.5x12.5pt at 16pt).
    search: { stroke: circle(10.2, 10.4, 6.3) + "M14.9 15.1l5.2 5.2", width: 2.25 },
    right: { stroke: "M9.5 6l6 6-6 6" },
    close: { stroke: "M6 6l12 12M18 6l-12 12", width: 2.2 },
    check: { stroke: "M5.5 12.5l4 4 9-9", width: 2 },
    bluetooth: { stroke: "M7 7.5l10 9-5 4.5V3l5 4.5-10 9" },
    moon: { stroke: "M19.5 14.5A8 8 0 0 1 9.5 4.5a8 8 0 1 0 10 10z" },
    moonSolid: { fill: "M19.5 14.5A8 8 0 0 1 9.5 4.5a8 8 0 1 0 10 10z" },
    speakerLow: { fill: "M4.5 8.8h4L13.8 4.4v15.2L8.5 15.2h-4a1 1 0 0 1-1-1v-4.4a1 1 0 0 1 1-1z" },
    speakerHigh: {
        fill: "M3 9.2h3.4L11 5v14l-4.6-4.2H3a1 1 0 0 1-1-1v-3.6a1 1 0 0 1 1-1z",
        stroke: "M14.2 9.2a4 4 0 0 1 0 5.6M16.8 6.8a7.4 7.4 0 0 1 0 10.4M19.4 4.6a10.6 10.6 0 0 1 0 14.8",
    },
    speakerSlash: {
        fill: "M5 9.2h3.6L13.2 5v14l-4.6-4.2H5a1 1 0 0 1-1-1v-3.6a1 1 0 0 1 1-1z",
        stroke: "M3.5 3.5l17 17",
    },
    display: { stroke: rect(3.5, 4.5, 17, 11.5, 2) + "M8.5 19.5h7M12 16v3.5" },
    laptop: { stroke: rect(4.5, 5.5, 15, 10.5, 1.8) + "M2 18.2h20" },
    sun: {
        stroke: circle(12, 12, 4) +
            "M12 2.5v2M12 19.5v2M2.5 12h2M19.5 12h2M5.3 5.3l1.4 1.4M17.3 17.3l1.4 1.4M5.3 18.7l1.4-1.4M17.3 6.7l1.4-1.4",
    },
    sunMin: {
        fill: circle(12, 12, 3.6) +
            circle(12, 4.8, 1.25) + circle(12, 19.2, 1.25) +
            circle(4.8, 12, 1.25) + circle(19.2, 12, 1.25) +
            circle(6.9, 6.9, 1.25) + circle(17.1, 17.1, 1.25) +
            circle(6.9, 17.1, 1.25) + circle(17.1, 6.9, 1.25),
    },
    sunMax: {
        fill: circle(12, 12, 3.8),
        stroke: "M12 3v2.6M12 18.4V21M3 12h2.6M18.4 12H21M5.6 5.6l1.9 1.9M16.5 16.5l1.9 1.9M5.6 18.4l1.9-1.9M16.5 7.5l1.9-1.9",
        width: 1.5,
    },
    speaker: { stroke: "M4 9.5h3.5L12 5.5v13l-4.5-4H4zM15.5 9a4 4 0 0 1 0 6M18 6.5a7.5 7.5 0 0 1 0 11" },
    speakerOff: { stroke: "M4 9.5h3.5L12 5.5v13l-4.5-4H4zM15.5 9.5l5 5M20.5 9.5l-5 5" },
    contrast: {
        stroke: circle(12, 12, 8.2),
        fill: "M12 3.8A8.2 8.2 0 0 0 12 20.2V15.4A3.4 3.4 0 0 1 12 8.6Z"
            + "M12 8.6A3.4 3.4 0 0 1 12 15.4Z",
    },
    // Rounded media transport icons matching macOS 26 SF Symbols (play.fill, pause.fill, forward.fill, backward.fill).
    play: { fill: "M6.5 6.4Q6.5 4.3 8.3 5.3L18.4 10.9Q20.2 12 18.4 13.1L8.3 18.7Q6.5 19.7 6.5 17.6Z" },
    pause: { fill: rect(6.5, 5.5, 3.6, 13, 1.3) + rect(13.9, 5.5, 3.6, 13, 1.3) },
    forward: { fill: "M2.5 7.7Q2.5 6.0 4.0 6.9L10.8 11.1Q12.2 12 10.8 12.9L4.0 17.1Q2.5 18.0 2.5 16.3ZM12.3 7.7Q12.3 6.0 13.8 6.9L20.6 11.1Q22.0 12 20.6 12.9L13.8 17.1Q12.3 18.0 12.3 16.3Z" },
    back: { fill: "M21.5 7.7Q21.5 6.0 20.0 6.9L13.2 11.1Q11.8 12 13.2 12.9L20.0 17.1Q21.5 18.0 21.5 16.3ZM11.7 7.7Q11.7 6.0 10.2 6.9L3.4 11.1Q2.0 12 3.4 12.9L10.2 17.1Q11.7 18.0 11.7 16.3Z" },
    screenshot: {
        stroke: "M4 8.5V6.5a2.5 2.5 0 0 1 2.5-2.5h2M15.5 4h2A2.5 2.5 0 0 1 20 6.5v2M20 15.5v2a2.5 2.5 0 0 1-2.5 2.5h-2M8.5 20h-2A2.5 2.5 0 0 1 4 17.5v-2" +
            circle(12, 12, 3),
    },
    nightlight: { stroke: "M3 17h18M7 17a5 5 0 0 1 10 0M12 6.5V9M5.6 10.6l1.2 1.2M18.4 10.6l-1.2 1.2M8 20.5h8" },
    airdrop: {
        stroke: "M7.6 17.8a7.4 7.4 0 1 1 8.8 0M9.5 15.8a4.8 4.8 0 1 1 5 0M11.1 13.7a2.1 2.1 0 1 1 1.8 0",
        fill: circle(12, 12.2, 1.3),
    },
    stageManager: {
        stroke: rect(9.2, 6, 11.3, 12, 2.2),
        width: 1.25,
        fill: rect(3.5, 6.2, 3.2, 3.2, 0.8) + rect(3.5, 10.4, 3.2, 3.2, 0.8) + rect(3.5, 14.6, 3.2, 3.2, 0.8),
    },
    screenMirroring: {
        stroke: "M5.5 15.2a2 2 0 0 1-2-2V7.2a2 2 0 0 1 2-2h9.2a2 2 0 0 1 2 2v1.6" + rect(7.6, 9.2, 12.9, 9.6, 2),
        width: 1.35,
    },
    headphones: { stroke: "M4 14v-2a8 8 0 0 1 16 0v2" + rect(3.5, 13.5, 4, 7, 1.5) + rect(16.5, 13.5, 4, 7, 1.5) },
    music: {
        fill: "M9 17.5a2.6 2 0 1 1-5.2 0a2.6 2 0 1 1 5.2 0ZM19.5 15.8a2.6 2 0 1 1-5.2 0a2.6 2 0 1 1 5.2 0ZM7.4 6.8L19.5 4.4V7.2L7.4 9.6Z",
        stroke: "M8.3 17.2V7.2M18.8 15.5V5.0"
    },
    mic: { stroke: rect(9, 3.5, 6, 10, 3) + "M6.5 11.5a5.5 5.5 0 0 0 11 0M12 17v3.5M9 20.5h6" },
    speakerbox: { stroke: rect(6.5, 3.5, 11, 17, 2.5) + circle(12, 14.5, 2.5), fill: circle(12, 7.5, 1) },
    airplayAudio: {
        stroke: "M6.5 16.5a7.5 7.5 0 1 1 11 0M9 14a4 4 0 1 1 6 0",
        fill: "M12 14.5l4.4 5.5H7.6z" + circle(12, 11.2, 1.3),
        width: 1.65,
    },
    gear: {
        // Crisp 12-tooth spoked gear (our own vector) filling a 16.8x16.8 box (12pt @ size 16).
        stroke: circle(12, 12, 2.2) + circle(12, 12, 6.4) +
            "M12 9.8L12 5.6M10.1 13.1L6.5 15.2M13.9 13.1L17.5 15.2" +
            "M12 3.6v1.9M12 18.5v1.9M3.6 12h1.9M18.5 12h1.9" +
            "M7.8 4.7l0.95 1.65M15.25 17.65l0.95 1.65" +
            "M4.7 7.8l1.65 0.95M17.65 15.25l1.65 0.95" +
            "M4.7 16.2l1.65-0.95M17.65 8.75l1.65-0.95" +
            "M7.8 19.3l0.95-1.65M15.25 6.35l0.95-1.65",
        width: 1.35,
    },
    // Compact desktop computer glyph for "About This Computer" (our own vector, 14x6.4pt @ size 16).
    computer: {
        evenOddFill: rect(1.5, 7.2, 21, 9.6, 2.7) + rect(5.0, 11.1, 7.2, 1.8, 0.9) + circle(18.0, 12.0, 1.25),
    },
    appstore: {
        stroke: "M6.5 18.2L12.5 6.0M17.5 18.2L11.5 6.0M4.8 14.8h14.4",
        width: 1.85,
    },
    folder: { stroke: "M3.5 7.5a2 2 0 0 1 2-2h4l2 2h7a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-13a2 2 0 0 1-2-2z" },
    download: { stroke: circle(12, 12, 8.5) + "M12 7.5v8M8.5 12.5 12 16l3.5-3.5" },
    trash: { stroke: "M5 7h14M9.5 7V5h5v2M6.5 7l1 12.5h9l1-12.5M10 10.5v6M14 10.5v6" },
    lock: { stroke: rect(5, 10.5, 14, 10, 2.5) + "M8 10.5V8a4 4 0 0 1 8 0v2.5" },
    // The installer's (Installer.qml): a disk inside a computer, with its
    // light, and a warning's triangle.
    drive: { stroke: rect(3.5, 6.5, 17, 11, 2.5) + "M3.5 13.5h17M15 15.5h2.5", width: 1.2 },
    warning: { stroke: "M12 4.5 3.5 19h17zM12 10v4.5M12 16.8v.2", width: 1.4 },
    power: { stroke: "M12 3.5v8M7.2 6.3a7.5 7.5 0 1 0 9.6 0" },
    globe: {
        stroke: circle(12, 12, 8.5) +
            "M3.5 12h17M12 3.5c2.4 2.5 3.5 5.5 3.5 8.5s-1.1 6-3.5 8.5c-2.4-2.5-3.5-5.5-3.5-8.5s1.1-6 3.5-8.5z",
    },
    // The emoji picker's groups (EmojiPicker.qml), in its order: lately
    // used, faces and people, animals, food, sport, places, things, signs,
    // flags. Our own drawings, as every glyph here is.
    clock: { stroke: circle(12, 12, 8.8) + "M12 6.8V12H7.6", width: 1.75 },
    face: {
        stroke: circle(12, 12, 8.8) + "M7.5 13.0h9.0a4.5 4.5 0 0 1-9.0 0zM8.3 15.1h7.4",
        fill: circle(9.0, 9.6, 1.25) + circle(15.0, 9.6, 1.25),
        width: 1.75,
    },
    faceFilled: {
        evenOddFill: circle(12, 12, 9.1) + circle(9.0, 9.6, 1.35) + circle(15.0, 9.6, 1.35) +
            "M7.1 12.9h9.8a4.9 4.9 0 0 1-9.8 0z",
    },
    dog: {
        // Light-mode outline puppy face with solid floppy ears, bold eye, eye-patch with glint, nose & tongue (readable at 1x)
        stroke: "M6.5 8.8c.5-2.7 2.5-4.3 5.5-4.3s5.0 1.6 5.5 4.3l.6 4.4c.2 2.9-1.7 4.9-4.7 5.2H10.6c-3.0-.3-4.9-2.3-4.7-5.2z" +
            "M10.4 18.4v1.4a1.6 1.6 0 0 0 3.2 0v-1.4",
        evenOddFill:
            "M5.7 7.1C3.3 7.8 2.0 10.1 2.1 13.0c.1 1.4.8 2.2 1.7 2.2.8 0 1.3-.6 1.5-1.6l.5-4.5z" +
            "M18.3 7.1c2.4.7 3.7 3.0 3.6 5.9-.1 1.4-.8 2.2-1.7 2.2-.8 0-1.3-.6-1.5-1.6l-.5-4.5z" +
            "M9.4 10.9a1.25 1.7 0 1 0 0 3.4a1.25 1.7 0 1 0 0-3.4z" +
            "M14.7 9.6a2.3 2.8 0 1 0 0 5.6a2.3 2.8 0 1 0 0-5.6z" +
            "M14.7 11.4a0.95 1.15 0 1 0 0 2.3a0.95 1.15 0 1 0 0-2.3z" +
            "M10.7 15.6c0-.6.6-1.0 1.3-1.0s1.3.4 1.3 1.0c0 .7-.6 1.4-1.3 1.4s-1.3-.7-1.3-1.4z",
        width: 1.65,
    },
    dogFilled: {
        evenOddFill:
            "M6.5 8.8c.5-2.7 2.5-4.3 5.5-4.3s5.0 1.6 5.5 4.3l.6 4.4c.2 2.9-1.7 4.9-4.7 5.2H10.6c-3.0-.3-4.9-2.3-4.7-5.2z" +
            "M5.5 7.4C3.3 8.0 2.0 10.2 2.1 13.0c.1 1.4.8 2.2 1.7 2.2.8 0 1.3-.6 1.5-1.6l.5-4.2z" +
            "M18.5 7.4c2.2.6 3.5 2.8 3.4 5.6-.1 1.4-.8 2.2-1.7 2.2-.8 0-1.3-.6-1.5-1.6l-.5-4.2z" +
            "M10.4 18.6v1.2a1.6 1.6 0 0 0 3.2 0v-1.2z" +
            "M9.4 10.9a1.25 1.7 0 1 0 0 3.4a1.25 1.7 0 1 0 0-3.4z" +
            "M14.7 9.6a2.3 2.8 0 1 0 0 5.6a2.3 2.8 0 1 0 0-5.6z" +
            "M14.7 11.4a0.95 1.15 0 1 0 0 2.3a0.95 1.15 0 1 0 0-2.3z" +
            "M10.7 15.6c0-.6.6-1.0 1.3-1.0s1.3.4 1.3 1.0c0 .7-.6 1.4-1.3 1.4s-1.3-.7-1.3-1.4z",
    },
    appleFruit: {
        stroke: "M12 7.5c-1.7-1.3-5.2-1.0-6.5 1.6-1.4 2.9-.5 7.6 1.8 10.2 1.1 1.2 2.4 1.6 3.5 1.1.7-.3 1.7-.3 2.4 0 1.1.5 2.4.1 3.5-1.1 2.3-2.6 3.2-7.3 1.8-10.2-1.3-2.6-4.8-2.9-6.5-1.6z" +
            "M12 7.2c.2-1.6 1.0-2.8 2.2-3.5M12.3 5.5c1.3-.3 2.5.2 3.1 1.3",
        width: 1.65,
    },
    soccer: {
        stroke: circle(12, 12, 8.8) +
            "M12 8.2V5.4M15.6 10.8l2.8-.9M14.2 15.0l1.8 2.4M9.8 15.0l-1.8 2.4M8.4 10.8l-2.8-.9",
        fill: "M12 8.1l3.7 2.7-1.4 4.3H9.7l-1.4-4.3z" +
            "M9.0 3.7a8.8 8.8 0 0 1 6.0 0L13.5 5.8H10.5z" +
            "M20.3 8.2a8.8 8.8 0 0 1 .4 5.2l-2.6-1.4-.4-2.5z" +
            "M18.4 18.1a8.8 8.8 0 0 1-4.8 2.5l.6-2.8 2.2-1.2z" +
            "M10.4 20.6a8.8 8.8 0 0 1-4.8-2.5l2.0-1.5 2.2 1.2z" +
            "M3.3 13.4a8.8 8.8 0 0 1 .4-5.2l2.6 1.3-.4 2.5z",
        width: 1.65,
    },
    paw: {
        stroke: circle(6.6, 10.6, 1.6) + circle(10, 6.6, 1.6) + circle(14, 6.6, 1.6) + circle(17.4, 10.6, 1.6) +
            "M12 11.8c-2.6 0-5 2.6-5 4.9 0 1.6 1.2 2.3 2.5 2.3 1 0 1.6-.5 2.5-.5s1.5.5 2.5.5c1.3 0 2.5-.7 2.5-2.3 0-2.3-2.4-4.9-5-4.9z",
    },
    cup: { stroke: "M5.5 9.5h11V14a5.5 5.5 0 0 1-11 0zM16.5 11h1.3a2.2 2.2 0 0 1 0 4.4h-1.6M5 20.5h12M9 6.5V4.5M13 6.5V4.5" },
    ball: { stroke: circle(12, 12, 8.5) + "M3.5 12h17M12 3.5v17M6 6c2.6 3.4 2.6 8.6 0 12M18 6c-2.6 3.4-2.6 8.6 0 12" },
    car: {
        stroke: "M5.2 16.5H3.8a1.2 1.2 0 0 1-1.2-1.2v-2.2c0-1.0.7-1.9 1.7-2.1l2.8-.6 2.3-3.5A2.4 2.4 0 0 1 11.4 5.8h4.2a2.6 2.6 0 0 1 2.3 1.4l2.1 4.1.6.4a1.4 1.4 0 0 1 .7 1.2v2.4a1.2 1.2 0 0 1-1.2 1.2h-1.2M9.6 16.5h4.8" +
            circle(7.4, 16.5, 2.2) + circle(16.6, 16.5, 2.2) + "M8.8 11.2h8.8",
        width: 1.6,
    },
    bulb: { stroke: "M9.4 17.6h5.2M10.4 20.6h3.2M8.8 14.8a6.2 6.2 0 1 1 6.4 0c-.6.6-.6 1.3-.6 2.8H9.4c0-1.5 0-2.2-.6-2.8z", width: 1.65 },
    heart: { stroke: "M12 19.8s-7.8-4.6-7.8-10.0A4.2 4.2 0 0 1 12 7.4a4.2 4.2 0 0 1 7.8 2.4c0 5.4-7.8 10.0-7.8 10.0z", width: 1.7 },
    flag: { stroke: "M5.8 20.8v-16.6M5.8 5.4c4.2-2.0 7.4 2.0 12.2 0v8.4c-4.8 2.0-8.0-2.0-12.2 0", width: 1.7 },
    help: { stroke: circle(12, 12, 8.5) + "M9.6 9.3a2.5 2.5 0 0 1 4.8.9c0 1.6-2.4 2-2.4 3.4", fill: circle(12, 16.8, 1.0) },
    lightbulb: { stroke: "M8.4 15.2c-.9-1.2-2.5-2.6-2.5-5.3a6.1 6.1 0 1 1 12.2 0c0 2.7-1.6 4.1-2.5 5.3-.4.5-.6 1.1-.6 1.8H9.0c0-.7-.2-1.3-.6-1.8ZM9.4 19.3h5.2M10.3 21.3h3.4M12 15.5V10.8M10.3 10.5h3.4", width: 1.6 },
    // macOS 27 Spotlight floating scope buttons (Applications, Actions, Clipboard).
    appsGrid: {
        stroke: rect(4.2, 4.2, 6.2, 6.2, 1.8) + rect(13.6, 4.2, 6.2, 6.2, 1.8) +
            rect(4.2, 13.6, 6.2, 6.2, 1.8) + rect(13.6, 13.6, 6.2, 6.2, 1.8),
        width: 1.55,
    },
    actionsSpark: {
        stroke: "M12 4.2L19.2 9.4 12 14.6 4.8 9.4Z M6.4 13.8L12 17.8 17.6 13.8",
        width: 1.65,
    },
    clipboard: {
        stroke: rect(5.5, 5.2, 13, 15.2, 2.2) + rect(8.6, 3.4, 6.8, 3.2, 1.2) + "M8.8 11.4h6.4M8.8 15.2h4.4",
        width: 1.55,
    },
    bed: {
        stroke: "M3.5 18.5V8.5M20.5 18.5V13.5a2 2 0 0 0-2-2H9.5v4.5M3.5 16h17",
        fill: circle(6.8, 12.6, 1.5),
        width: 1.65,
    },
};
