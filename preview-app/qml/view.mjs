// Preview's arithmetic: zoom steps, fitting a picture or a page to a view,
// where a PDF's pages lie one under another, and the window a document
// opens in. A module so that bun can test it (preview-app/view.test.ts);
// the QML imports it.

// One press of Zoom In: two of them double the size.
export const step = Math.SQRT2;

export function clamp(value, least, most) {
    return Math.min(most, Math.max(least, value));
}

// The zoom at which w by h just fits a view (1 when there is nothing to fit).
export function fit(w, h, viewW, viewH) {
    if (!(w > 0 && h > 0 && viewW > 0 && viewH > 0))
        return 1;
    return Math.min(viewW / w, viewH / h);
}

// One step in (direction > 0) or out, stopping at actual size on the way
// past it, within the limits.
export function zoomed(zoom, direction, least, most) {
    const cur = Number.isFinite(zoom) && zoom > 0 ? zoom : 1;
    let next = direction > 0 ? cur * step : cur / step;
    const close = Math.abs(Math.log(next)) < 0.02;
    if (close || (cur < 1 && next > 1) || (cur > 1 && next < 1))
        next = 1;
    return clamp(next, least, most);
}

// The size a page shows at: its own, or lying on its side after a quarter
// turn or three.
export function turned(size, turns) {
    return turns % 2 !== 0 ? { width: size.height, height: size.width } : { width: size.width, height: size.height };
}

// Pages one under another, `gap` apart: each one's top and left, the
// widest row, and the whole height. `sizes` are in points, `turns`
// quarter turns by page. `across` 2 lays them two to a row (a last one
// alone keeps the left place; with `cover` true, page 0 sits alone on the
// right as a book cover, then 1–2, 3–4, …), each centered on its row's
// height. `only` a row lays that row alone, as Single Page and Two Pages
// show one at a time: the others' tops are 0 and they aren't counted.
export function layout(sizes, turns, zoom, gap, across = 1, only = -1, cover = false) {
    const cols = Math.max(1, Math.floor(across || 1));
    const tops = [], lefts = [], rows = [];
    let y = 0, width = 0;
    const book = cols === 2 && cover;
    let first = 0, rowIndex = 0;
    while (first < sizes.length) {
        const count = book && rowIndex === 0 ? 1 : Math.min(cols, sizes.length - first);
        const rightCover = book && rowIndex === 0;
        const laid = only < 0 || only === rowIndex;
        const row = { first: first, widths: [], heights: [], tall: 0, wide: 0, rightCover: rightCover };
        for (let i = first; i < first + count; ++i) {
            const size = turned(sizes[i], turns[i] ?? 0);
            row.widths.push(Math.round(size.width * zoom));
            row.heights.push(Math.round(size.height * zoom));
        }
        let tall = 0;
        for (const h of row.heights)
            if (h > tall) tall = h;
        row.tall = tall;
        // A row one short is as wide as if its page had a twin.
        row.wide = row.widths.reduce((sum, w) => sum + w, 0) + (cols - row.widths.length) * row.widths[0] + (cols - 1) * gap;
        row.y = laid ? y : 0;
        row.laid = laid;
        rows.push(row);
        if (laid) {
            y += row.tall + gap;
            width = Math.max(width, row.wide);
        }
        first += count;
        ++rowIndex;
    }
    for (const row of rows) {
        let x = Math.round((Math.max(width, row.wide) - row.wide) / 2);
        if (row.rightCover && row.widths.length === 1)
            x += row.widths[0] + gap;
        for (let i = 0; i < row.widths.length; ++i) {
            tops.push(row.y + Math.round((row.tall - row.heights[i]) / 2));
            lefts.push(x);
            x += row.widths[i] + gap;
        }
    }
    return { tops: tops, lefts: lefts, width: width, height: Math.max(0, y - gap) };
}

// How many rows `count` pages make, `across` to a row (or with a solo cover).
export function rowCount(count, across, cover = false) {
    if (count <= 0)
        return 0;
    const cols = Math.max(1, Math.floor(across || 1));
    if (cols === 2 && cover)
        return 1 + Math.ceil((count - 1) / 2);
    return Math.ceil(count / cols);
}

// Which row holds `page` (0-based).
export function rowOf(page, across, cover = false) {
    if (page <= 0)
        return 0;
    const cols = Math.max(1, Math.floor(across || 1));
    if (cols === 2 && cover)
        return 1 + Math.floor((page - 1) / 2);
    return Math.floor(page / cols);
}

// The [first, last] 0-based page indices on `row`.
export function rowRange(row, count, across, cover = false) {
    if (count <= 0)
        return [0, 0];
    const cols = Math.max(1, Math.floor(across || 1));
    if (cols === 2 && cover) {
        if (row <= 0)
            return [0, 0];
        const first = Math.min(count - 1, 2 * row - 1);
        return [first, Math.min(count - 1, first + 1)];
    }
    const first = Math.max(0, Math.min(count - 1, row * cols));
    return [first, Math.min(count - 1, first + cols - 1)];
}

// What fits a row whole: the widest any row is and the tallest, in points
// (`gap` is in pixels at any zoom: it is left out here and taken off the
// view by whoever fits).
export function rowSize(sizes, turns, across, first, countOverride = 0) {
    const cols = Math.max(1, Math.floor(across || 1));
    let wide = 0, tall = 0, count = 0, firstWidth = 0;
    const limit = countOverride > 0 ? Math.min(sizes.length, first + countOverride) : Math.min(sizes.length, first + cols);
    for (let i = first; i < limit; ++i) {
        const size = turned(sizes[i], turns[i] ?? 0);
        if (count === 0)
            firstWidth = size.width;
        wide += size.width;
        tall = Math.max(tall, size.height);
        ++count;
    }
    return { width: wide + (count > 0 ? (cols - count) * firstWidth : 0), height: tall };
}

// The page at a height: the last whose top is at or above it.
export function pageAt(tops, y) {
    if (!tops || tops.length === 0)
        return 0;
    let low = 0, high = tops.length - 1;
    while (low < high) {
        const middle = (low + high + 1) >> 1;
        if (tops[middle] <= y)
            low = middle;
        else
            high = middle - 1;
    }
    return Math.max(0, low);
}

// Where a view must scroll to so that the point `fraction` of the way along
// what it shows (now `extent` long, starting at `origin`) stays under
// `point` of the view, without leaving the content.
export function hold(fraction, extent, origin, point, viewport, content) {
    return clamp(fraction * extent + origin - point, 0, Math.max(0, content - viewport));
}

// The window a picture opens in: at its own size when the screen has room
// (a picture point for each of the screen's), else as large as fits, with
// `margin` of the view's ground above and below it.
export function pictureWindow(size, screen, chrome) {
    const roomW = screen.width - chrome.side, roomH = screen.height - chrome.toolbar - 2 * chrome.margin;
    const zoom = Math.min(1, fit(size.width, size.height, roomW, roomH));
    return {
        zoom: zoom,
        width: Math.max(chrome.minWidth, Math.round(size.width * zoom) + chrome.side),
        height: Math.max(chrome.minHeight, Math.round(size.height * zoom) + chrome.toolbar + 2 * chrome.margin),
    };
}

// The window a PDF opens in: its first page at actual size with `beside`
// of ground around it, as tall as the pages need or the screen has.
export function pagesWindow(page, pagesHeight, screen, chrome) {
    const roomW = screen.width - chrome.side - chrome.beside;
    const zoom = page.width > 0 ? Math.min(1, roomW / page.width) : 1;
    return {
        zoom: zoom,
        width: Math.max(chrome.minWidth, Math.round(page.width * zoom) + chrome.side + chrome.beside),
        height: clamp(Math.round(pagesHeight * zoom) + chrome.toolbar, chrome.minHeight, screen.height),
    };
}

// The windows a launch's files open in: pictures together in one, each PDF
// in its own. `isPdf` says which a file is.
export function groups(files, isPdf, separately) {
    const pictures = files.filter(file => !isPdf(file));
    const windows = files.filter(isPdf).map(file => [file]);
    // Each picture in a window of its own when asked (Preview's Settings).
    if (separately)
        return pictures.map(file => [file]).concat(windows);
    if (pictures.length > 0)
        windows.unshift(pictures);
    return windows;
}

// What a PDF's actual size is when it is to be as large as on paper: the
// screen's points to an inch over a page's 72. A screen that tells no
// density worth believing (under 50 or over 400 to the inch) gives 1.
export function printScale(pointsPerMillimetre) {
    const perInch = pointsPerMillimetre * 25.4;
    return perInch >= 50 && perInch <= 400 ? perInch / 72 : 1;
}
