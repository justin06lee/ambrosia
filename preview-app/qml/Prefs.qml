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
    }
}
