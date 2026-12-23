// Markup's arithmetic: the marks drawn over a picture (a line, an arrow, a
// rectangle, a rounded one, an oval, a sketch by hand, words), what a
// press lands on, and what a drag makes of one. The window keeps the
// marks and draws them from `outline` and `head`; the C++ App draws the
// same shapes into the picture when it is saved (app.cpp `draw`: change
// the one, change the other). Shared with bun (preview-app/markup.test.ts),
// so it keeps to what QML's JavaScript runs.
//
// A mark is { kind, color, width } and: for "line" and "arrow" x1, y1, x2,
// y2; for "rect", "round" and "oval" x, y, w, h and `fill` ("" for none);
// for "sketch" `points`, x and y in turn; for "text" x, y, w, h, `text`
// and `size`. All in the picture's pixels.

export const kinds = ["line", "arrow", "rect", "round", "oval", "star", "polygon", "bubble", "mask", "loupe", "signature", "sketch", "text"];

export function isLine(mark) {
    return mark.kind === "line" || mark.kind === "arrow";
}
export function isBox(mark) {
    return mark.kind === "rect" || mark.kind === "round" || mark.kind === "oval"
        || mark.kind === "star" || mark.kind === "polygon" || mark.kind === "bubble";
}

function copy(mark, more) {
    const made = {};
    for (const key of Object.keys(mark))
        made[key] = mark[key];
    for (const key of Object.keys(more || {}))
        made[key] = more[key];
    return made;
}

// The box a mark lies in (a line's and a sketch's: around their points).
export function bounds(mark) {
    if (isLine(mark)) {
        const x = Math.min(mark.x1, mark.x2), y = Math.min(mark.y1, mark.y2);
        return { x: x, y: y, w: Math.abs(mark.x2 - mark.x1), h: Math.abs(mark.y2 - mark.y1) };
    }
    if (mark.kind === "sketch") {
        const p = mark.points || [];
        if (p.length < 2)
            return { x: 0, y: 0, w: 0, h: 0 };
        let x1 = p[0], y1 = p[1], x2 = p[0], y2 = p[1];
        for (let at = 2; at + 1 < p.length; at += 2) {
            x1 = Math.min(x1, p[at]);
            x2 = Math.max(x2, p[at]);
            y1 = Math.min(y1, p[at + 1]);
            y2 = Math.max(y2, p[at + 1]);
        }
        return { x: x1, y: y1, w: x2 - x1, h: y2 - y1 };
    }
    return { x: mark.x, y: mark.y, w: mark.w, h: mark.h };
}

// A new mark in the middle of what is seen: `span` is how much of the
// picture it takes across, `style` its { color, width, fill, size, dash, ends, bold, italic, underline, align, font }.
export function made(kind, cx, cy, span, style) {
    const mark = { kind: kind, color: style.color, width: style.width };
    if (style.dash && style.dash !== "solid")
        mark.dash = style.dash;
    if (kind === "line" || kind === "arrow") {
        mark.x1 = Math.round(cx - span / 2);
        mark.y1 = Math.round(cy);
        mark.x2 = Math.round(cx + span / 2);
        mark.y2 = Math.round(cy);
        if (kind === "arrow")
            mark.ends = style.ends === "both" ? "both" : "end";
        else if (style.ends && style.ends !== "none")
            mark.ends = style.ends;
    } else if (kind === "text") {
        mark.x = Math.round(cx - span / 2);
        mark.y = Math.round(cy - style.size * 0.6);
        mark.w = Math.round(span);
        mark.h = Math.round(style.size * 1.25);
        mark.text = "Text";
        mark.size = style.size;
        if (style.bold) mark.bold = true;
        if (style.italic) mark.italic = true;
        if (style.underline) mark.underline = true;
        if (style.align && style.align !== "left") mark.align = style.align;
        if (style.font && style.font !== "sans") mark.font = style.font;
    } else if (kind === "loupe") {
        const d = Math.round(span * 0.75);
        mark.x = Math.round(cx - d / 2);
        mark.y = Math.round(cy - d / 2);
        mark.w = d;
        mark.h = d;
        mark.zoom = 2.0;
    } else if (kind === "mask") {
        const tall = span * 2 / 3;
        mark.x = Math.round(cx - span / 2);
        mark.y = Math.round(cy - tall / 2);
        mark.w = Math.round(span);
        mark.h = Math.round(tall);
    } else if (kind === "star" || kind === "polygon") {
        const d = Math.round(span * 0.8);
        mark.x = Math.round(cx - d / 2);
        mark.y = Math.round(cy - d / 2);
        mark.w = d;
        mark.h = d;
        mark.fill = style.fill || "";
    } else {
        const tall = span * 2 / 3;
        mark.x = Math.round(cx - span / 2);
        mark.y = Math.round(cy - tall / 2);
        mark.w = Math.round(span);
        mark.h = Math.round(tall);
        mark.fill = style.fill || "";
    }
    return mark;
}

// Create a scalable vector signature mark from normalized strokes ([[x0,y0,...], ...]).
export function madeSignature(cx, cy, span, strokes, style) {
    const w = Math.round(span);
    const h = Math.round(span * 0.42);
    return {
        kind: "signature",
        color: style.color || "#000000",
        width: style.width || 2.5,
        x: Math.round(cx - w / 2),
        y: Math.round(cy - h / 2),
        w: w,
        h: h,
        strokes: strokes || [],
    };
}

// Normalize raw pixel strokes from a signature pad into [0..1]x[0..1] bounding box.
export function normalizeSignature(rawStrokes) {
    let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;
    for (const stroke of rawStrokes || []) {
        for (let i = 0; i + 1 < stroke.length; i += 2) {
            minX = Math.min(minX, stroke[i]);
            minY = Math.min(minY, stroke[i + 1]);
            maxX = Math.max(maxX, stroke[i]);
            maxY = Math.max(maxY, stroke[i + 1]);
        }
    }
    if (!isFinite(minX))
        return [];
    const w = Math.max(1, maxX - minX);
    const h = Math.max(1, maxY - minY);
    const out = [];
    for (const stroke of rawStrokes || []) {
        if (stroke.length < 2)
            continue;
        const norm = [];
        for (let i = 0; i + 1 < stroke.length; i += 2) {
            norm.push(Math.round(((stroke[i] - minX) / w) * 1000) / 1000);
            norm.push(Math.round(((stroke[i + 1] - minY) / h) * 1000) / 1000);
        }
        out.push(norm);
    }
    return out;
}

// A rounded rectangle's corner.
export function radius(mark) {
    return mark.kind === "round" ? Math.min(mark.w, mark.h) * 0.2 : 0;
}

// Which ends of a line/arrow draw arrowheads: "none", "end", or "both".
export function arrowEnds(mark) {
    if (!mark || !isLine(mark))
        return "none";
    if (mark.ends)
        return mark.ends;
    return mark.kind === "arrow" ? "end" : "none";
}

function headAt(x1, y1, x2, y2, width) {
    const dx = x2 - x1, dy = y2 - y1;
    const length = Math.hypot(dx, dy) || 1;
    const ux = dx / length, uy = dy / length;
    const long = Math.min(width * 4 + 6, Math.max(length, 1)), half = long * 0.45;
    const bx = x2 - ux * long, by = y2 - uy * long;
    return {
        tip: [x2, y2],
        left: [bx - uy * half, by + ux * half],
        right: [bx + uy * half, by - ux * half],
        base: [x2 - ux * long * 0.8, y2 - uy * long * 0.8],
    };
}

// An arrow's head: its point at the line's end, as long as four of the
// line's widths and six more, half as wide each side. { tip, left, right,
// base } (base: where the line itself stops, inside the head).
export function head(mark) {
    return headAt(mark.x1, mark.y1, mark.x2, mark.y2, mark.width);
}

function n(value) {
    return Math.round(value * 100) / 100;
}

// What is stroked, as an SVG path: a line (trimmed inside any arrowheads),
// a box, an oval, or a sketch drawn through its points' midpoints.
export function outline(mark) {
    if (isLine(mark)) {
        const ends = arrowEnds(mark);
        const start = ends === "both" ? headAt(mark.x2, mark.y2, mark.x1, mark.y1, mark.width).base : [mark.x1, mark.y1];
        const finish = ends === "end" || ends === "both" ? headAt(mark.x1, mark.y1, mark.x2, mark.y2, mark.width).base : [mark.x2, mark.y2];
        return "M" + n(start[0]) + " " + n(start[1]) + "L" + n(finish[0]) + " " + n(finish[1]);
    }
    if (mark.kind === "rect")
        return "M" + n(mark.x) + " " + n(mark.y) + "h" + n(mark.w) + "v" + n(mark.h) + "h" + n(-mark.w) + "z";
    if (mark.kind === "round") {
        const r = n(radius(mark)), w = n(mark.w - 2 * r), h = n(mark.h - 2 * r);
        return "M" + n(mark.x + r) + " " + n(mark.y) + "h" + w + "a" + r + " " + r + " 0 0 1 " + r + " " + r + "v" + h
            + "a" + r + " " + r + " 0 0 1 " + (-r) + " " + r + "h" + (-w) + "a" + r + " " + r + " 0 0 1 " + (-r) + " " + (-r)
            + "v" + (-h) + "a" + r + " " + r + " 0 0 1 " + r + " " + (-r) + "z";
    }
    if (mark.kind === "oval" || mark.kind === "loupe") {
        const rx = n(mark.w / 2), ry = n(mark.h / 2);
        return "M" + n(mark.x) + " " + n(mark.y + mark.h / 2) + "a" + rx + " " + ry + " 0 1 0 " + n(mark.w) + " 0"
            + "a" + rx + " " + ry + " 0 1 0 " + n(-mark.w) + " 0z";
    }
    if (mark.kind === "mask")
        return "M" + n(mark.x) + " " + n(mark.y) + "h" + n(mark.w) + "v" + n(mark.h) + "h" + n(-mark.w) + "z";
    if (mark.kind === "star") {
        const cx = mark.x + mark.w / 2, cy = mark.y + mark.h / 2;
        const rx = mark.w / 2, ry = mark.h / 2;
        const irx = rx * 0.4, iry = ry * 0.4;
        let path = "";
        for (let i = 0; i < 10; ++i) {
            const ang = -Math.PI / 2 + (i * Math.PI) / 5;
            const px = cx + Math.cos(ang) * (i % 2 === 0 ? rx : irx);
            const py = cy + Math.sin(ang) * (i % 2 === 0 ? ry : iry);
            path += (i === 0 ? "M" : "L") + n(px) + " " + n(py);
        }
        return path + "z";
    }
    if (mark.kind === "polygon") {
        const cx = mark.x + mark.w / 2, cy = mark.y + mark.h / 2;
        const rx = mark.w / 2, ry = mark.h / 2;
        let path = "";
        for (let i = 0; i < 6; ++i) {
            const ang = -Math.PI / 2 + (i * Math.PI) / 3;
            const px = cx + Math.cos(ang) * rx;
            const py = cy + Math.sin(ang) * ry;
            path += (i === 0 ? "M" : "L") + n(px) + " " + n(py);
        }
        return path + "z";
    }
    if (mark.kind === "bubble") {
        const bodyH = mark.h * 0.78;
        const r = n(Math.min(mark.w, bodyH) * 0.18);
        const x0 = mark.x, y0 = mark.y, x1 = mark.x + mark.w, y1 = mark.y + bodyH;
        const tailBase1 = x0 + mark.w * 0.22;
        const tailBase2 = x0 + mark.w * 0.38;
        const tailTipX = x0 + mark.w * 0.14;
        const tailTipY = mark.y + mark.h;
        return "M" + n(x0 + r) + " " + n(y0)
            + "L" + n(x1 - r) + " " + n(y0)
            + "Q" + n(x1) + " " + n(y0) + " " + n(x1) + " " + n(y0 + r)
            + "L" + n(x1) + " " + n(y1 - r)
            + "Q" + n(x1) + " " + n(y1) + " " + n(x1 - r) + " " + n(y1)
            + "L" + n(tailBase2) + " " + n(y1)
            + "L" + n(tailTipX) + " " + n(tailTipY)
            + "L" + n(tailBase1) + " " + n(y1)
            + "L" + n(x0 + r) + " " + n(y1)
            + "Q" + n(x0) + " " + n(y1) + " " + n(x0) + " " + n(y1 - r)
            + "L" + n(x0) + " " + n(y0 + r)
            + "Q" + n(x0) + " " + n(y0) + " " + n(x0 + r) + " " + n(y0) + "z";
    }
    if (mark.kind === "signature") {
        let path = "";
        for (const s of mark.strokes || []) {
            if (s.length < 2)
                continue;
            const px = (i) => n(mark.x + s[i] * mark.w);
            const py = (i) => n(mark.y + s[i + 1] * mark.h);
            path += "M" + px(0) + " " + py(0);
            if (s.length === 2) {
                path += "l0.01 0";
                continue;
            }
            for (let at = 2; at + 3 < s.length; at += 2) {
                const mx = n(mark.x + ((s[at] + s[at + 2]) / 2) * mark.w);
                const my = n(mark.y + ((s[at + 1] + s[at + 3]) / 2) * mark.h);
                path += "Q" + px(at) + " " + py(at) + " " + mx + " " + my;
            }
            path += "L" + px(s.length - 2) + " " + py(s.length - 2);
        }
        return path;
    }
    if (mark.kind === "sketch") {
        const p = mark.points || [];
        if (p.length < 2)
            return "";
        let path = "M" + n(p[0]) + " " + n(p[1]);
        if (p.length === 2)
            return path + "l0.01 0";
        for (let at = 2; at + 3 < p.length; at += 2)
            path += "Q" + n(p[at]) + " " + n(p[at + 1]) + " " + n((p[at] + p[at + 2]) / 2) + " " + n((p[at + 1] + p[at + 3]) / 2);
        return path + "L" + n(p[p.length - 2]) + " " + n(p[p.length - 1]);
    }
    return "";
}

// Arrowhead(s), filled (supports "end" and "both" on lines/arrows).
export function headPath(mark) {
    const ends = arrowEnds(mark);
    if (ends === "none")
        return "";
    const tri = (h) => "M" + n(h.tip[0]) + " " + n(h.tip[1]) + "L" + n(h.left[0]) + " " + n(h.left[1]) + "L" + n(h.right[0]) + " " + n(h.right[1]) + "z";
    let d = "";
    if (ends === "end" || ends === "both")
        d += tri(headAt(mark.x1, mark.y1, mark.x2, mark.y2, mark.width));
    if (ends === "both")
        d += tri(headAt(mark.x2, mark.y2, mark.x1, mark.y1, mark.width));
    return d;
}

function fromSegment(x, y, x1, y1, x2, y2) {
    const dx = x2 - x1, dy = y2 - y1, square = dx * dx + dy * dy;
    const t = square > 0 ? Math.max(0, Math.min(1, ((x - x1) * dx + (y - y1) * dy) / square)) : 0;
    return Math.hypot(x - (x1 + t * dx), y - (y1 + t * dy));
}

// Whether a point is on a mark, `slack` to spare: on a line, on a box's or
// an oval's edge (anywhere in it when it is filled), in words' box.
export function on(mark, x, y, slack) {
    const reach = (mark.width || 0) / 2 + slack;
    if (isLine(mark))
        return fromSegment(x, y, mark.x1, mark.y1, mark.x2, mark.y2) <= Math.max(reach, mark.kind === "arrow" ? slack + 2 * (mark.width || 1) : 0);
    if (mark.kind === "sketch") {
        const p = mark.points || [];
        if (p.length === 2)
            return Math.hypot(x - p[0], y - p[1]) <= reach;
        for (let at = 0; at + 3 < p.length; at += 2) {
            if (fromSegment(x, y, p[at], p[at + 1], p[at + 2], p[at + 3]) <= reach)
                return true;
        }
        return false;
    }
    const inside = x >= mark.x - reach && y >= mark.y - reach && x <= mark.x + mark.w + reach && y <= mark.y + mark.h + reach;
    if (mark.kind === "text" || mark.kind === "signature" || mark.kind === "loupe" || mark.kind === "mask")
        return inside;
    if (mark.kind === "oval") {
        const a = mark.w / 2, b = mark.h / 2;
        if (a <= 0 || b <= 0)
            return inside;
        const r = Math.hypot((x - mark.x - a) / a, (y - mark.y - b) / b);
        return mark.fill ? r <= 1 + reach / Math.min(a, b) : Math.abs(r - 1) * Math.min(a, b) <= reach;
    }
    if (!inside)
        return false;
    if (mark.fill)
        return true;
    return !(x > mark.x + reach && y > mark.y + reach && x < mark.x + mark.w - reach && y < mark.y + mark.h - reach);
}

// The topmost mark at a point (the last drawn), or -1.
export function hit(marks, x, y, slack) {
    for (let at = marks.length - 1; at >= 0; --at) {
        if (on(marks[at], x, y, slack))
            return at;
    }
    return -1;
}

// The handles a chosen mark is reshaped by: a line's two ends; words' two
// sides; anything else's corners and sides.
export function handles(mark) {
    if (isLine(mark))
        return [{ name: "a", x: mark.x1, y: mark.y1 }, { name: "b", x: mark.x2, y: mark.y2 }];
    const box = bounds(mark);
    if (mark.kind === "text")
        return [{ name: "w", x: box.x, y: box.y + box.h / 2 }, { name: "e", x: box.x + box.w, y: box.y + box.h / 2 }];
    const made = [];
    for (const [name, fx, fy] of [["nw", 0, 0], ["n", 0.5, 0], ["ne", 1, 0], ["e", 1, 0.5], ["se", 1, 1], ["s", 0.5, 1], ["sw", 0, 1], ["w", 0, 0.5]])
        made.push({ name: name, x: box.x + fx * box.w, y: box.y + fy * box.h });
    return made;
}

export function moved(mark, dx, dy) {
    if (isLine(mark))
        return copy(mark, { x1: mark.x1 + dx, y1: mark.y1 + dy, x2: mark.x2 + dx, y2: mark.y2 + dy });
    if (mark.kind === "sketch") {
        const points = (mark.points || []).slice();
        for (let at = 0; at + 1 < points.length; at += 2) {
            points[at] += dx;
            points[at + 1] += dy;
        }
        return copy(mark, { points: points });
    }
    return copy(mark, { x: mark.x + dx, y: mark.y + dy });
}

// A mark with one of its handles taken to a point. A side never passes
// the one across from it. When `constrain` is true (Shift held) or the mark
// is a loupe, lines snap to 45° multiples and corner-resized shapes keep 1:1.
export function resized(mark, name, x, y, constrain = false) {
    if (isLine(mark)) {
        let tx = x, ty = y;
        if (constrain) {
            const ax = name === "a" ? mark.x2 : mark.x1;
            const ay = name === "a" ? mark.y2 : mark.y1;
            const dx = x - ax, dy = y - ay;
            const len = Math.hypot(dx, dy);
            if (len > 0) {
                const ang = Math.round(Math.atan2(dy, dx) / (Math.PI / 4)) * (Math.PI / 4);
                tx = Math.round(ax + Math.cos(ang) * len);
                ty = Math.round(ay + Math.sin(ang) * len);
            }
        }
        return name === "a" ? copy(mark, { x1: tx, y1: ty }) : copy(mark, { x2: tx, y2: ty });
    }
    const box = bounds(mark);
    const least = mark.kind === "text" ? Math.max(8, (mark.size || 12)) : 1;
    let x1 = box.x, y1 = box.y, x2 = box.x + box.w, y2 = box.y + box.h;
    if (name.includes("w")) x1 = Math.min(x, x2 - least);
    if (name.includes("e")) x2 = Math.max(x, x1 + least);
    if (mark.kind !== "text") {
        if (name.includes("n")) y1 = Math.min(y, y2 - least);
        if (name.includes("s")) y2 = Math.max(y, y1 + least);
    }
    const lockSquare = mark.kind === "loupe" || (constrain && mark.kind !== "text" && name.length === 2);
    if (lockSquare) {
        const w = x2 - x1, h = y2 - y1;
        const side = Math.max(least, Math.max(w, h));
        if (name.includes("w")) x1 = x2 - side;
        else x2 = x1 + side;
        if (name.includes("n")) y1 = y2 - side;
        else y2 = y1 + side;
    }
    if (mark.kind === "sketch") {
        const sx = box.w > 0 ? (x2 - x1) / box.w : 1, sy = box.h > 0 ? (y2 - y1) / box.h : 1;
        const points = (mark.points || []).slice();
        for (let at = 0; at + 1 < points.length; at += 2) {
            points[at] = x1 + (points[at] - box.x) * sx;
            points[at + 1] = y1 + (points[at + 1] - box.y) * sy;
        }
        return copy(mark, { points: points });
    }
    return copy(mark, { x: x1, y: y1, w: x2 - x1, h: y2 - y1 });
}

// A sketch's points thinned: none nearer than `least` to the one kept
// before it, the last always kept.
export function thinned(points, least) {
    if (points.length <= 4)
        return points.slice();
    const kept = [points[0], points[1]];
    for (let at = 2; at + 1 < points.length; at += 2) {
        const last = at + 2 >= points.length;
        if (last || Math.hypot(points[at] - kept[kept.length - 2], points[at + 1] - kept[kept.length - 1]) >= least) {
            kept.push(points[at]);
            kept.push(points[at + 1]);
        }
    }
    return kept;
}

// A mark with one of its looks changed: a line's width/dash/ends, the color,
// a box's fill, or text's size/bold/italic/underline/align/font (only what the kind has).
export function styled(mark, key, value) {
    if (!mark || key === "__proto__" || key === "constructor" || key === "prototype")
        return mark;
    if (key === "fill" && !isBox(mark))
        return mark;
    if ((key === "size" || key === "bold" || key === "italic" || key === "underline" || key === "align" || key === "font") && mark.kind !== "text")
        return mark;
    if ((key === "width" || key === "dash") && mark.kind === "text")
        return mark;
    if (key === "ends" && !isLine(mark))
        return mark;
    if (key === "zoom") {
        if (mark.kind !== "loupe")
            return mark;
        const z = Math.max(1.25, Math.min(4.0, Number(value) || 2.0));
        return copy(mark, { zoom: z });
    }
    const more = {};
    more[key] = value;
    return copy(mark, more);
}

// Bounding rectangle { x, y, w, h } of a flat [x0, y0, ...] lasso polygon,
// clamped to [0..maxW, 0..maxH] when provided.
export function lassoBounds(points, maxW, maxH) {
    if (!points || points.length < 4)
        return { x: 0, y: 0, w: 0, h: 0 };
    let x1 = Infinity, y1 = Infinity, x2 = -Infinity, y2 = -Infinity;
    for (let i = 0; i + 1 < points.length; i += 2) {
        const px = points[i], py = points[i + 1];
        if (px < x1) x1 = px;
        if (py < y1) y1 = py;
        if (px > x2) x2 = px;
        if (py > y2) y2 = py;
    }
    if (maxW !== undefined && maxW > 0) {
        x1 = Math.max(0, Math.min(maxW, x1));
        x2 = Math.max(0, Math.min(maxW, x2));
    }
    if (maxH !== undefined && maxH > 0) {
        y1 = Math.max(0, Math.min(maxH, y1));
        y2 = Math.max(0, Math.min(maxH, y2));
    }
    const left = Math.floor(x1), top = Math.floor(y1);
    const right = Math.ceil(x2), bottom = Math.ceil(y2);
    return { x: left, y: top, w: Math.max(0, right - left), h: Math.max(0, bottom - top) };
}

// SVG path string for a lasso polygon scaled by `zoom`.
export function lassoSvgPath(points, zoom, closed) {
    if (!points || points.length < 4)
        return "";
    const z = zoom || 1;
    let d = `M${(points[0] * z).toFixed(1)} ${(points[1] * z).toFixed(1)}`;
    for (let i = 2; i + 1 < points.length; i += 2)
        d += `L${(points[i] * z).toFixed(1)} ${(points[i + 1] * z).toFixed(1)}`;
    return closed ? d + "Z" : d;
}
