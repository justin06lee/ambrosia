pragma Singleton
import QtQuick
import QtCore

// What Preview's Settings window sets (Preview > Settings… on a Mac), kept
// in ~/.config/ambrosia/preview.conf and read live by every window: the
// ground behind a picture or a PDF's pages, whether pictures opened
// together share a window, what a PDF's actual size is, and whether a PDF
// opens on the page it was left at. Only what our Preview does is here (a
// Mac's has annotations' names, a picture's scale, page layouts, logical
// page numbers and 3D too).
QtObject {
    id: prefs

    // "" is Preview's own ground (Look.ground).
    property alias ground: saved.ground
    property alias separate: saved.separate
    // A PDF at actual size is as large as on paper (the screen's own
    // density); otherwise a point of the page is a point of the screen.
    property alias printout: saved.printout
    property alias lastPage: saved.lastPage
    property alias addAnnotationName: saved.addAnnotationName
    property alias annotationName: saved.annotationName
    property alias imagePrintout: saved.imagePrintout
    property alias pdfViewMode: saved.pdfViewMode
    property alias pdfBookCover: saved.pdfBookCover
    property alias logicalPages: saved.logicalPages
    property alias show3DBounds: saved.show3DBounds
    property alias signaturesJson: saved.signaturesJson

    // Where PDFs were left, by file: kept as text, the latest 200.
    property var places: ({})
    // Per-document PDF layout mode ("continuous", "single", "two"), latest 200.
    property var modes: ({})
    // Per-document PDF bookmarks ({ file: [{ page, label }] }), latest 200.
    property var bookmarks: ({})
    // Per-document PDF text highlights ({ file: [{ id, page, style, text, rects }] }), latest 100.
    property var highlights: ({})
    function highlightsFor(file) {
        if (!file) return [];
        const list = highlights[file];
        return Array.isArray(list) ? list : [];
    }
    function addHighlight(file, page, rects, style, text) {
        if (!file || page < 0 || !Array.isArray(rects) || rects.length === 0)
            return "";
        const id = String(Date.now()) + "-" + Math.floor(Math.random() * 10000);
        const cleanRects = rects.map(r => ({ x: Number(r.x) || 0, y: Number(r.y) || 0, width: Number(r.width) || 0, height: Number(r.height) || 0 }));
        const entry = {
            id: id,
            page: page,
            style: style || "yellow",
            text: String(text || "").slice(0, 200),
            rects: cleanRects,
        };
        const cur = highlightsFor(file);
        const next = {};
        const names = Object.keys(highlights).filter(n => n !== file);
        for (const n of names.slice(Math.max(0, names.length - 99)))
            next[n] = highlights[n];
        next[file] = cur.concat([entry]);
        highlights = next;
        saved.highlights = JSON.stringify(next);
        return id;
    }
    function removeHighlight(file, id) {
        if (!file || !id) return;
        const cur = highlightsFor(file);
        const updated = cur.filter(h => h.id !== id);
        if (updated.length === cur.length) return;
        const next = Object.assign({}, highlights);
        if (updated.length > 0) next[file] = updated;
        else delete next[file];
        highlights = next;
        saved.highlights = JSON.stringify(next);
    }
    function setHighlightStyle(file, id, style) {
        if (!file || !id || !style) return;
        const cur = highlightsFor(file);
        let changed = false;
        const updated = cur.map(h => {
            if (h.id !== id || h.style === style) return h;
            changed = true;
            return Object.assign({}, h, { style: style });
        });
        if (!changed) return;
        const next = Object.assign({}, highlights);
        next[file] = updated;
        highlights = next;
        saved.highlights = JSON.stringify(next);
    }
    function clearHighlights(file) {
        if (!file || !highlights[file]) return;
        const next = Object.assign({}, highlights);
        delete next[file];
        highlights = next;
        saved.highlights = JSON.stringify(next);
    }
    function bookmarksFor(file) {
        if (!file) return [];
        const list = bookmarks[file];
        return Array.isArray(list) ? list : [];
    }
    function isBookmarked(file, page) {
        return bookmarksFor(file).some(b => b.page === page);
    }
    function toggleBookmark(file, page, label) {
        if (!file || page < 0) return false;
        const cur = bookmarksFor(file);
        const exists = cur.some(b => b.page === page);
        const updated = exists
            ? cur.filter(b => b.page !== page)
            : cur.concat([{ page: page, label: label || qsTr("Page %1").arg(page + 1) }]).sort((a, b) => a.page - b.page);
        const next = {};
        const names = Object.keys(bookmarks).filter(n => n !== file);
        for (const n of names.slice(Math.max(0, names.length - 199)))
            next[n] = bookmarks[n];
        if (updated.length > 0)
            next[file] = updated;
        bookmarks = next;
        saved.bookmarks = JSON.stringify(next);
        return !exists;
    }
    function removeBookmark(file, page) {
        if (isBookmarked(file, page))
            toggleBookmark(file, page, "");
    }
    function clearBookmarks(file) {
        if (!file || !bookmarks[file]) return;
        const next = Object.assign({}, bookmarks);
        delete next[file];
        bookmarks = next;
        saved.bookmarks = JSON.stringify(next);
    }
    function pageFor(file) {
        const page = places[file];
        return lastPage && typeof page === "number" ? page : 0;
    }
    function remember(file, page) {
        if (!lastPage || file === "" || places[file] === page)
            return;
        const next = {};
        const names = Object.keys(places).filter(name => name !== file);
        for (const name of names.slice(Math.max(0, names.length - 199)))
            next[name] = places[name];
        if (page > 0)
            next[file] = page;
        places = next;
        saved.places = JSON.stringify(next);
    }
    function modeFor(file) {
        const m = modes[file];
        if (m === "continuous" || m === "single" || m === "two")
            return m;
        return (pdfViewMode === "single" || pdfViewMode === "two") ? pdfViewMode : "continuous";
    }
    function rememberMode(file, mode) {
        if (file === "" || (mode !== "continuous" && mode !== "single" && mode !== "two") || modes[file] === mode)
            return;
        const next = {};
        const names = Object.keys(modes).filter(name => name !== file);
        for (const name of names.slice(Math.max(0, names.length - 199)))
            next[name] = modes[name];
        next[file] = mode;
        modes = next;
        saved.modes = JSON.stringify(next);
    }

    property Settings store: Settings {
        id: saved
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/preview.conf"
        property string ground: ""
        property bool separate: false
        property bool printout: true
        property bool lastPage: true
        property bool addAnnotationName: true
        property string annotationName: ""
        property bool imagePrintout: false
        property string pdfViewMode: "continuous"
        property bool pdfBookCover: false
        property bool logicalPages: true
        property bool show3DBounds: false
        property string signaturesJson: "[]"
        property string places: "{}"
        property string modes: "{}"
        property string bookmarks: "{}"
        property string highlights: "{}"
    }
    Component.onCompleted: {
        try {
            const read = JSON.parse(saved.places || "{}");
            const next = {};
            for (const name of Object.keys(read)) {
                if (typeof read[name] === "number")
                    next[name] = read[name];
            }
            places = next;
        } catch (error) {
            places = {};
        }
        try {
            const readModes = JSON.parse(saved.modes || "{}");
            const nextModes = {};
            for (const name of Object.keys(readModes)) {
                if (readModes[name] === "continuous" || readModes[name] === "single" || readModes[name] === "two")
                    nextModes[name] = readModes[name];
            }
            modes = nextModes;
        } catch (error) {
            modes = {};
        }
        try {
            const readBm = JSON.parse(saved.bookmarks || "{}");
            const nextBm = {};
            for (const name of Object.keys(readBm)) {
                if (Array.isArray(readBm[name])) {
                    const clean = readBm[name].filter(b => b && typeof b.page === "number").map(b => ({
                        page: b.page,
                        label: typeof b.label === "string" && b.label !== "" ? b.label : qsTr("Page %1").arg(b.page + 1),
                    }));
                    if (clean.length > 0)
                        nextBm[name] = clean;
                }
            }
            bookmarks = nextBm;
        } catch (error) {
            bookmarks = {};
        }
        try {
            const readHl = JSON.parse(saved.highlights || "{}");
            const nextHl = {};
            for (const name of Object.keys(readHl)) {
                if (Array.isArray(readHl[name])) {
                    const clean = readHl[name].filter(h => h && typeof h.page === "number" && Array.isArray(h.rects) && h.rects.length > 0);
                    if (clean.length > 0)
                        nextHl[name] = clean;
                }
            }
            highlights = nextHl;
        } catch (error) {
            highlights = {};
        }
    }
}
