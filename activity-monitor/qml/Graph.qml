import QtQuick
import ActivityMonitor

// One of the panel's graphs, the newest reading at its right edge and each
// older one a step to the left. "stack": two shares of `most`, the lower one
// (`down`) in its color from the floor and the other on it (the
// processor's system and user load). "area": one number filled under its
// line. "mirror": one number upward from the middle and one downward
// (what comes in and what goes out). A reading is a number, or
// { up, down }. (`most`, not `top`: an item's top is its anchor.)
Canvas {
    id: graph

    property var history: []
    property string kind: "area"
    // The reading that reaches the graph's top (each half's, mirrored).
    property real most: 100
    property color up: Look.blue
    property color down: Look.red
    // Optional explicit fill color for "area" graphs (defaults to translucent `up`).
    property color fillUp: "transparent"
    // How many readings fit across.
    property int across: 60

    onHistoryChanged: requestPaint()
    onKindChanged: requestPaint()
    onMostChanged: requestPaint()
    onUpChanged: requestPaint()
    onDownChanged: requestPaint()
    onFillUpChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        if (!ctx) return;
        ctx.reset();
        const n = Math.min(history.length, across);
        const from = history.length - n;
        const w = width, h = height;
        const step = w / (across - 1);
        const x = (i) => w - (n - 1 - i) * step;
        const share = (v) => Math.max(0, Math.min(1, (v > 0 ? v : 0) / (most > 0 ? most : 1)));
        const soft = (color) => Qt.rgba(color.r, color.g, color.b, 0.42);
        // A filled shape between two lines of points, and a line along one.
        const fill = (upper, lower, color) => {
            if (n < 1)
                return;
            ctx.beginPath();
            ctx.moveTo(x(0), lower(0));
            for (let i = 0; i < n; ++i)
                ctx.lineTo(x(i), upper(i));
            for (let i = n - 1; i >= 0; --i)
                ctx.lineTo(x(i), lower(i));
            ctx.closePath();
            ctx.fillStyle = color;
            ctx.fill();
        };
        const line = (points, color) => {
            if (n < 1)
                return;
            ctx.beginPath();
            // A single reading still shows: a short stroke at the edge.
            ctx.moveTo(n === 1 ? x(0) - step : x(0), points(0));
            for (let i = 0; i < n; ++i)
                ctx.lineTo(x(i), points(i));
            ctx.lineWidth = 1;
            ctx.strokeStyle = color;
            ctx.stroke();
        };
        const at = (i) => history[from + i];

        if (kind === "stack") {
            const floor = h - 0.5;
            const low = (i) => Math.min(floor, h - share(at(i).down) * (h - 1));
            const high = (i) => Math.min(floor, h - share(at(i).down + at(i).up) * (h - 1));
            fill(low, () => floor, soft(down));
            fill(high, low, soft(up));
            line(low, down);
            line(high, up);
        } else if (kind === "mirror") {
            const middle = Math.round(h / 2) + 0.5;
            const reach = middle - 2;
            const upVal = (i) => { const v = at(i); return v ? (v.up ?? 0) : 0; };
            const dnVal = (i) => { const v = at(i); return v ? (v.down ?? 0) : 0; };
            let first = 0;
            while (first < n && !(upVal(first) > 0 || dnVal(first) > 0))
                ++first;
            if (first < n) {
                const start = Math.max(0, first - 1);
                const above = (i) => middle - share(upVal(i)) * reach;
                const below = (i) => middle + share(dnVal(i)) * reach;
                const drawHalf = (pts, color) => {
                    ctx.beginPath();
                    ctx.moveTo(x(start), middle);
                    for (let i = start; i < n; ++i)
                        ctx.lineTo(x(i), pts(i));
                    ctx.lineTo(x(n - 1), middle);
                    ctx.closePath();
                    ctx.fillStyle = soft(color);
                    ctx.fill();
                    ctx.beginPath();
                    ctx.moveTo(x(start), pts(start));
                    for (let i = start + 1; i < n; ++i)
                        ctx.lineTo(x(i), pts(i));
                    ctx.lineWidth = 1;
                    ctx.strokeStyle = color;
                    ctx.stroke();
                };
                drawHalf(above, up);
                drawHalf(below, down);
            }
        } else {
            const floor = h - 0.5;
            const rawAt = (i) => {
                const v = at(i);
                return typeof v === "number" ? v : (v ? v.up : 0);
            };
            let first = 0;
            while (first < n && !(rawAt(first) > 0))
                ++first;
            if (first < n) {
                const level = (i) => Math.min(floor, h - share(rawAt(i)) * (h - 1));
                const leadX = Math.max(0.5, x(first) - step);
                const rightX = Math.min(w - 0.5, x(n - 1));
                ctx.beginPath();
                ctx.moveTo(leadX, floor);
                for (let i = first; i < n; ++i)
                    ctx.lineTo(Math.min(rightX, x(i)), level(i));
                ctx.lineTo(rightX, floor);
                ctx.closePath();
                ctx.fillStyle = fillUp.a > 0 ? fillUp : Qt.rgba(up.r, up.g, up.b, Look.dark ? 0.36 : 0.34);
                ctx.fill();
                ctx.lineWidth = 0.75;
                ctx.strokeStyle = up;
                ctx.stroke();
            }
        }
    }
}
