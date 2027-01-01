import QtQuick
import QtQuick.Window
import QtQuick.Controls.Basic as Controls
import Ambrosia
import Preview
import "view.mjs" as View

// A PDF's pages, one under another on the window's ground, as Preview's
// continuous scroll: 10 apart, each drawn only while it is near the view
// and redrawn sharp a moment after the zoom settles. A drag over a page
// selects its text; what the toolbar's search found is marked on the pages.
// View ▸ Single Page and Two Pages show one page or two side by side at
// a time: scrolling past its end turns to the next.
Item {
    id: view

    required property Window window
    required property Document doc
    Accessible.role: Accessible.Document
    Accessible.name: qsTr("%1, page %2 of %3").arg(window.title || qsTr("PDF Document")).arg(currentPage + 1).arg(pageCount)

    // 1 is actual size: a point of the page for a point of the screen.
    property real zoom: 1
    // "width": the zoom follows the view's width, as a new window's does
    // until it is zoomed by hand; "page": the page in view fits whole
    // (Zoom to Fit); "": it stays as set.
    property string fitting: "width"
    // The zoom the pages are drawn for: `zoom`, a moment later.
    property real renderZoom: zoom
    // Quarter turns clockwise, by page.
    property var turns: ({})
    readonly property real least: 0.1
    readonly property real most: 8
    // "continuous", "single" or "two" (View's three): every page down
    // the view, or one row of them at a time, a page or two across.
    property string mode: Prefs.modeFor(window.files[0] ?? "")
    property bool bookCover: Prefs.pdfBookCover
    readonly property bool paged: mode !== "continuous"
    readonly property int across: mode === "two" ? 2 : 1
    // The row that shows while paged, and how many there are.
    property int row: 0
    readonly property int rows: View.rowCount(doc.pageCount, across, bookCover)
    readonly property var plan: View.layout(doc.pageSizes, turns, zoom, Look.pageGap, across, paged ? row : -1, bookCover)
    readonly property int pageCount: doc.pageCount
    readonly property var activeRange: paged ? View.rowRange(row, pageCount, across, bookCover)
        : [View.pageAt(plan.tops, flick.contentY - pages.y + flick.height / 2), View.pageAt(plan.tops, flick.contentY - pages.y + flick.height / 2)]
    // The page across the middle of the view; the row's first while paged.
    readonly property int currentPage: activeRange[0]
    // The pages in view while paged: [first, last].
    readonly property var shownPages: activeRange
    function setMode(next) {
        if (next === mode)
            return;
        const page = currentPage;
        mode = next;
        Prefs.rememberMode(file, next);
        if (pageCount <= 0)
            return;
        row = View.rowOf(page, across, bookCover);
        // A page or two at a time show whole; every page down the view,
        // as wide as the view.
        fitting = paged ? "page" : "width";
        refit();
        goToPage(page);
    }
    function toggleBookCover() {
        const page = currentPage;
        bookCover = !bookCover;
        Prefs.pdfBookCover = bookCover;
        if (pageCount <= 0)
            return;
        row = View.rowOf(page, across, bookCover);
        refit();
        goToPage(page);
    }

    // Persistent per-PDF text highlights (Tools ▸ Highlight Text & context menu).
    readonly property var docHighlights: (Prefs.highlights, Prefs.highlightsFor(file))
    property string contextHighlightId: ""
    function highlightColor(style) {
        if (style === "green") return Qt.rgba(0.30, 0.85, 0.39, 0.34);
        if (style === "blue") return Qt.rgba(0.20, 0.67, 1.00, 0.32);
        if (style === "pink") return Qt.rgba(1.00, 0.35, 0.65, 0.32);
        if (style === "purple") return Qt.rgba(0.75, 0.45, 0.98, 0.32);
        return Qt.rgba(1.00, 0.86, 0.12, 0.40);
    }
    function highlightRectsOn(pageIdx) {
        const out = [];
        for (const h of docHighlights) {
            if (h.page !== pageIdx) continue;
            for (const r of (h.rects ?? []))
                out.push({ id: h.id, style: h.style || "yellow", x: r.x, y: r.y, width: r.width, height: r.height });
        }
        return out;
    }
    function highlightAt(pageIdx, px, py) {
        for (let i = docHighlights.length - 1; i >= 0; --i) {
            const h = docHighlights[i];
            if (h.page !== pageIdx) continue;
            for (const r of (h.rects ?? [])) {
                if (px >= r.x && py >= r.y && px <= r.x + r.width && py <= r.y + r.height)
                    return h.id;
            }
        }
        return "";
    }
    function highlightSelection(style) {
        if (selectedPage < 0 || selectedRects.length === 0 || selectedText.trim() === "")
            return;
        Prefs.addHighlight(file, selectedPage, selectedRects, style || "yellow", selectedText);
        clearSelection();
    }

    // The text selected: on one page, or all of every page.
    property int selectedPage: -1
    property var selectedRects: []
    property string selectedText: ""
    property bool allSelected: false
    readonly property bool hasSelection: allSelected || selectedText !== ""
    readonly property bool canSelectAll: true
    readonly property bool canFind: true

    // The match the search is at (an index into the document's), -1 before
    // any is found; and the page the search began on.
    property int currentMatch: -1
    property int findFrom: 0

    function widest() {
        let most = 0;
        for (let i = 0; i < doc.pageSizes.length; ++i)
            most = Math.max(most, View.turned(doc.pageSizes[i], turns[i] ?? 0).width);
        return most;
    }
    function fitted() {
        const between = (across - 1) * Look.pageGap;
        if (fitting === "width") {
            const wide = widest() * across;
            return wide > 0 ? (flick.width - Look.pagesBeside - between) / wide : zoom;
        }
        if (fitting === "page" && doc.pageSizes.length > 0) {
            const range = View.rowRange(row, doc.pageSizes.length, across, bookCover);
            const size = View.rowSize(doc.pageSizes, turns, across, range[0], range[1] - range[0] + 1);
            return View.fit(size.width, size.height, flick.width - between, flick.height);
        }
        return zoom;
    }
    function refit() {
        if (fitting !== "" && flick.width > 0 && flick.height > 0)
            setZoom(fitted());
    }
    // Zooms about a point of the view (its middle unless given).
    function setZoom(next, px, py) {
        if (!Number.isFinite(next))
            return;
        next = View.clamp(next, least, most);
        if (Math.abs(next - zoom) < 1e-6)
            return;
        const x = px ?? flick.width / 2, y = py ?? flick.height / 2;
        const fx = pages.width > 0 ? (flick.contentX + x - pages.x) / pages.width : 0.5;
        const fy = pages.height > 0 ? (flick.contentY + y - pages.y) / pages.height : 0;
        zoom = next;
        flick.contentX = View.hold(fx, pages.width, pages.x, x, flick.width, flick.contentWidth);
        flick.contentY = View.hold(fy, pages.height, pages.y, y, flick.height, flick.contentHeight);
        settle.restart();
    }
    function zoomIn() {
        fitting = "";
        setZoom(View.zoomed(zoom, 1, least, most));
    }
    function zoomOut() {
        fitting = "";
        setZoom(View.zoomed(zoom, -1, least, most));
    }
    // As large as on paper, or a point for a point (Preview's Settings).
    function actualSize() {
        fitting = "";
        const dpr = Math.max(0.5, Screen.devicePixelRatio || 1);
        setZoom(Prefs.printout ? View.printScale(Screen.pixelDensity / dpr) : 1);
    }
    function zoomToFit() {
        fitting = "page";
        refit();
        goToPage(currentPage);
    }
    // Turns the page in view a quarter: -1 to the left, 1 to the right.
    function rotate(direction) {
        if (pageCount <= 0 || currentPage < 0)
            return;
        const page = currentPage;
        const next = Object.assign({}, turns);
        next[page] = ((turns[page] ?? 0) + direction + 4) % 4;
        turns = next;
        refit();
        goToPage(page);
    }
    function goToPage(page, y) {
        if (page < 0 || page >= pageCount)
            return;
        if (paged) {
            row = View.rowOf(page, across, bookCover);
            if (fitting === "page")
                refit();
        }
        flick.contentY = View.clamp(pages.y + (plan.tops[page] ?? 0) + (y ?? 0) * zoom, 0, Math.max(0, flick.contentHeight - flick.height));
    }
    // A jump (a link, the table of contents, Go to Page…) remembers where
    // it left from: Go ▸ Back returns there, Forward goes again.
    property var cameFrom: []
    property var wentTo: []
    readonly property bool canGoBack: cameFrom.length > 0
    readonly property bool canGoForward: wentTo.length > 0
    readonly property bool canUndo: false
    readonly property bool canRedo: false
    readonly property string undoLabel: ""
    readonly property string redoLabel: ""
    function jump(page, y) {
        if (page < 0 || page >= pageCount)
            return;
        cameFrom = cameFrom.concat([here()]).slice(-50);
        wentTo = [];
        goToPage(page, y);
    }
    // A place to come back to: the row (while paged) and how far down.
    function here() {
        return { row: row, y: flick.contentY };
    }
    function goBackTo(place) {
        if (!place)
            return;
        if (paged) {
            row = Math.max(0, Math.min(Math.max(0, rows - 1), place.row));
            if (fitting === "page")
                refit();
        }
        flick.contentY = View.clamp(place.y, 0, Math.max(0, flick.contentHeight - flick.height));
    }
    function back() {
        if (!canGoBack)
            return;
        const places = cameFrom.slice(), to = places.pop();
        wentTo = wentTo.concat([here()]).slice(-50);
        cameFrom = places;
        goBackTo(to);
    }
    function forward() {
        if (!canGoForward)
            return;
        const places = wentTo.slice(), to = places.pop();
        cameFrom = cameFrom.concat([here()]).slice(-50);
        wentTo = places;
        goBackTo(to);
    }
    // A link clicked: to its place in the document, or out to what opens
    // its address.
    function follow(link) {
        if (!link)
            return;
        if (link.page >= 0) {
            jump(link.page, link.top);
        } else {
            const u = String(link.url ?? "").trim();
            if (/^(https?:\/\/|mailto:|tel:)/i.test(u))
                Qt.openUrlExternally(u);
        }
    }
    function undo() {}
    // A PDF opens on the page it was left at (Preview's Settings), once
    // its pages are laid out; the page in view is kept as it changes.
    property bool placed: false
    readonly property string file: window.files[0] ?? ""
    onPageCountChanged: if (pageCount > 0 && !placed) place.restart()
    Component.onCompleted: if (pageCount > 0 && !placed) place.restart()
    onCurrentPageChanged: if (placed) Prefs.remember(file, currentPage)
    Timer {
        id: place
        interval: 120
        onTriggered: {
            const page = Prefs.pageFor(view.file);
            if (page > 0 && page < view.pageCount)
                view.goToPage(page);
            view.placed = true;
        }
    }

    function scroll(dx, dy) {
        const end = Math.max(0, flick.contentHeight - flick.height);
        // Paged, a step past the row's end turns to the next.
        if (paged && dy > 0 && flick.contentY >= end - 0.5 && turn(1))
            return;
        if (paged && dy < 0 && flick.contentY <= 0.5 && turn(-1))
            return;
        flick.contentX = View.clamp(flick.contentX + dx, 0, Math.max(0, flick.contentWidth - flick.width));
        flick.contentY = View.clamp(flick.contentY + dy, 0, end);
    }
    // To the next row (1) at its top or the one before (-1) at its foot.
    // False at the document's ends.
    function turn(direction) {
        if (!paged || row + direction < 0 || row + direction >= rows)
            return false;
        row += direction;
        if (fitting === "page")
            refit();
        flick.contentY = direction > 0 ? 0 : Math.max(0, flick.contentHeight - flick.height);
        return true;
    }
    // Two fingers pulling the row past its end (../kit/scrolling.h lets
    // it give like rubber) turn it, once a pull: the kit is told to let
    // go, and the row that comes lies at its top or foot at once.
    property bool pulledOver: false
    function pulled() {
        if (!paged || pulledOver)
            return;
        const over = flick.contentY - Math.max(0, flick.contentHeight - flick.height);
        const direction = over > 36 ? 1 : flick.contentY < -36 ? -1 : 0;
        if (direction === 0 || row + direction < 0 || row + direction >= rows)
            return;
        pulledOver = true;
        lifted.restart();
        flick.letGo = true;
        turn(direction);
    }
    // What the kit's scrolling doesn't move turns rows too: a mouse's
    // wheel at a row's end (a notch has no phase and is Qt's to scroll
    // by), and two fingers on a row that fits the view whole (nothing to
    // scroll, so the kit leaves it): a push of 60 turns once, and the
    // next turn waits for the fingers to lift.
    property real pushed: 0
    property bool pushedOver: false
    function wheeled(event) {
        const end = Math.max(0, flick.contentHeight - flick.height);
        if (event.phase === Qt.NoScrollPhase) {
            if (event.angleDelta.y < 0 && flick.contentY >= end - 0.5)
                turn(1);
            else if (event.angleDelta.y > 0 && flick.contentY <= 0.5)
                turn(-1);
            return;
        }
        if (event.phase === Qt.ScrollEnd) {
            pushed = 0;
            pushedOver = false;
            pulledOver = false;
            return;
        }
        lifted.restart();
        if (pulledOver || end > 0.5)
            return;
        if (Math.abs(event.pixelDelta.y) < Math.abs(event.pixelDelta.x))
            return;
        pushed += event.pixelDelta.y;
        if (!pushedOver && Math.abs(pushed) > 60) {
            pushedOver = true;
            turn(pushed < 0 ? 1 : -1);
        }
    }
    // (Should the fingers' lifting go unheard.)
    Timer {
        id: lifted
        interval: 400
        onTriggered: {
            view.pushed = 0;
            view.pushedOver = false;
            view.pulledOver = false;
        }
    }
    function arrow(dx, dy) {
        scroll(dx * 40, dy * 40);
    }
    function pageStep(direction) {
        scroll(0, direction * Math.max(40, flick.height - 40));
    }
    function toStart() {
        if (paged)
            goToPage(0);
        flick.contentY = 0;
    }
    function toEnd() {
        if (paged)
            goToPage(pageCount - 1);
        flick.contentY = Math.max(0, flick.contentHeight - flick.height);
    }

    function select(page, from, to) {
        const got = doc.select(page, from, to);
        allSelected = false;
        selectedPage = page;
        selectedRects = got.rects ?? [];
        selectedText = got.text ?? "";
    }
    function selectAll() {
        clearSelection();
        allSelected = true;
    }
    function clearSelection() {
        allSelected = false;
        selectedPage = -1;
        selectedRects = [];
        selectedText = "";
    }
    function copy() {
        if (allSelected)
            App.copy(doc.allText());
        else if (selectedText !== "")
            App.copy(selectedText);
    }

    // Shows a match a third of the way down the view.
    function reveal(index) {
        const at = doc.match(index);
        if (!at || at.page === undefined)
            return;
        const turned = (turns[at.page] ?? 0) !== 0;
        if (paged) {
            row = View.rowOf(at.page, across, bookCover);
            if (fitting === "page")
                refit();
        }
        flick.contentY = View.clamp(pages.y + (plan.tops[at.page] ?? 0) + (turned ? 0 : at.y * zoom) - flick.height / 3, 0, Math.max(0, flick.contentHeight - flick.height));
    }
    function showMatch(index) {
        if (index < 0 || index >= doc.matchCount)
            return;
        currentMatch = index;
        reveal(index);
    }
    function findNext(direction) {
        const count = doc.matchCount;
        if (count === 0)
            return;
        currentMatch = currentMatch < 0 ? Math.max(0, doc.matchFrom(currentPage)) : (currentMatch + direction + count) % count;
        reveal(currentMatch);
    }
    Connections {
        target: view.doc
        function onFindChanged() {
            view.currentMatch = -1;
            view.findFrom = view.currentPage;
        }
        function onMatchesChanged() {
            if (view.currentMatch >= 0 || view.doc.matchCount === 0)
                return;
            // The first match on or after the page the search began on; one
            // before it only once every page has been gone through.
            const first = view.doc.matchFrom(view.findFrom);
            if (first < 0 || (view.doc.searching && view.doc.match(first).page < view.findFrom))
                return;
            view.currentMatch = first;
            view.reveal(first);
        }
    }

    Timer {
        id: settle
        interval: 140
        onTriggered: view.renderZoom = view.zoom
    }

    onWidthChanged: refit()
    onHeightChanged: if (fitting === "page") refit()
    Connections {
        target: view.doc
        function onLoaded() {
            view.turns = ({});
            view.row = 0;
            view.clearSelection();
            Qt.callLater(view.refit);
        }
    }

    Flickable {
        id: flick
        anchors.fill: parent
        contentWidth: Math.max(width, view.plan.width)
        contentHeight: Math.max(height, view.plan.height)
        boundsBehavior: Flickable.StopAtBounds
        acceptedButtons: Qt.NoButton // the mouse selects text; it doesn't drag the pages
        clip: true
        // Set true to have the trackpad's scrolling let go of it
        // (../kit/scrolling.h).
        property bool letGo: false
        onContentYChanged: view.pulled()
        // What the kit's scrolling leaves alone (wheeled, above).
        WheelHandler {
            enabled: view.paged
            target: null
            blocking: false
            acceptedDevices: PointerDevice.AllDevices
            onWheel: (event) => view.wheeled(event)
        }

        Controls.ScrollBar.vertical: ScrollThumb {}
        Controls.ScrollBar.horizontal: ScrollThumb {}

        // The ground: a click on it lets the selection go.
        Item {
            width: flick.contentWidth
            height: flick.contentHeight
            TapHandler { onTapped: view.clearSelection() }
        }

        Item {
            id: pages
            readonly property real trackInset: flick.contentHeight > flick.height ? 17 : 0
            x: Math.round((Math.max(flick.contentWidth - trackInset, width) - width) / 2)
            y: Math.round(Math.max(0, (flick.height - height) / 2))
            width: view.plan.width
            height: view.plan.height

            Repeater {
                model: view.doc.pageCount

                Item {
                    id: slot
                    required property int index
                    readonly property size points: view.doc.pageSizes[index] ?? Qt.size(612, 792)
                    readonly property int quarter: view.turns[index] ?? 0
                    readonly property bool sideways: quarter % 2 !== 0
                    // Near enough the view to be worth drawing.
                    readonly property bool shown: !view.paged || View.rowOf(index, view.across, view.bookCover) === view.row
                    readonly property bool near: shown && y + height > flick.contentY - pages.y - 900 && y < flick.contentY - pages.y + flick.height + 900

                    visible: shown
                    x: view.plan.lefts[index] ?? 0
                    y: view.plan.tops[index] ?? 0
                    // A page on its side is as much wider than tall by an
                    // even count, so that turned about its middle its
                    // picture lands on whole pixels.
                    width: {
                        const across = Math.round((sideways ? points.height : points.width) * view.zoom);
                        return sideways && (across - height) % 2 !== 0 ? across + 1 : across;
                    }
                    height: Math.round((sideways ? points.width : points.height) * view.zoom)

                    // Soft macOS 26 page drop shadow in Light mode so white pages lift off #f5f5f5 canvas.
                    Repeater {
                        model: !Look.dark ? [{ pad: 3, dy: 2, col: "#06000000" }, { pad: 1.5, dy: 1, col: "#0b000000" }] : []
                        Rectangle {
                            required property var modelData
                            x: -modelData.pad
                            y: -modelData.pad + modelData.dy
                            width: slot.width + modelData.pad * 2
                            height: slot.height + modelData.pad * 2
                            color: modelData.col
                        }
                    }
                    Rectangle { anchors.fill: parent; color: "white" }

                    // The page as it lies before any turn; what is marked on
                    // it turns with it.
                    Item {
                        id: sheet
                        anchors.centerIn: parent
                        width: slot.sideways ? parent.height : parent.width
                        height: slot.sideways ? parent.width : parent.height
                        rotation: slot.quarter * 90

                        Loader {
                            anchors.fill: parent
                            active: slot.near
                            sourceComponent: PageImage {
                                base: "image://page/" + view.doc.id + "/" + slot.index
                                pixelWidth: Math.round(slot.points.width * view.renderZoom * Math.max(0.5, Screen.devicePixelRatio || 1))
                                pixelHeight: Math.round(slot.points.height * view.renderZoom * Math.max(0.5, Screen.devicePixelRatio || 1))
                            }
                        }

                        // What the search found here.
                        Repeater {
                            model: {
                                view.doc.matchRevision;
                                return slot.near && view.doc.find !== "" ? view.doc.matchesOn(slot.index) : [];
                            }
                            Rectangle {
                                required property var modelData
                                readonly property bool current: modelData.match === view.currentMatch
                                x: modelData.x * view.zoom - 1
                                y: modelData.y * view.zoom - 1
                                width: modelData.width * view.zoom + 2
                                height: modelData.height * view.zoom + 2
                                radius: 2
                                color: current ? Look.foundCurrent : Look.found
                            }
                        }
                        // Persistent PDF text highlights, underlines & strikethroughs.
                        Repeater {
                            model: slot.near ? view.highlightRectsOn(slot.index) : []
                            Item {
                                required property var modelData
                                readonly property string st: modelData.style || "yellow"
                                x: modelData.x * view.zoom
                                y: modelData.y * view.zoom
                                width: modelData.width * view.zoom
                                height: modelData.height * view.zoom
                                Rectangle {
                                    visible: parent.st !== "underline" && parent.st !== "strike"
                                    anchors.fill: parent
                                    radius: 2
                                    color: view.highlightColor(parent.st)
                                }
                                Rectangle {
                                    visible: parent.st === "underline"
                                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                                    height: Math.max(1.5, view.zoom * 1.4)
                                    color: "#ff3b30"
                                }
                                Rectangle {
                                    visible: parent.st === "strike"
                                    anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                                    height: Math.max(1.5, view.zoom * 1.4)
                                    color: "#ff3b30"
                                }
                            }
                        }
                        // The text selected here.
                        Repeater {
                            model: view.selectedPage === slot.index ? view.selectedRects
                                : view.allSelected && slot.near ? (view.doc.selectAll(slot.index).rects ?? []) : []
                            Rectangle {
                                required property var modelData
                                x: modelData.x * view.zoom
                                y: modelData.y * view.zoom
                                width: modelData.width * view.zoom
                                height: modelData.height * view.zoom
                                color: Qt.alpha(Theme.accent.bg, 0.35)
                            }
                        }

                        MouseArea {
                            id: pageMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            // Over a link the pointer is a hand, and a
                            // click that didn't drag follows it.
                            readonly property var links: slot.near ? view.doc.linksOn(slot.index) : []
                            property var over: null
                            property var pressedOn: null
                            property bool dragged: false
                            cursorShape: over ? Qt.PointingHandCursor : Qt.IBeamCursor
                            property point from
                            function linkAt(x, y) {
                                const z = Math.max(0.01, view.zoom);
                                const px = x / z, py = y / z;
                                for (const link of links) {
                                    if (px >= link.x && py >= link.y && px <= link.x + link.width && py <= link.y + link.height)
                                        return link;
                                }
                                return null;
                            }
                            onPressed: (mouse) => {
                                view.window.takeKeys();
                                const z = Math.max(0.01, view.zoom);
                                if (mouse.button === Qt.RightButton) {
                                    const pt = pageMouse.mapToItem(view, mouse.x, mouse.y);
                                    view.contextHighlightId = view.highlightAt(slot.index, mouse.x / z, mouse.y / z);
                                    view.openPdfContextMenu(pt.x, pt.y);
                                    return;
                                }
                                from = Qt.point(mouse.x / z, mouse.y / z);
                                pressedOn = linkAt(mouse.x, mouse.y);
                                dragged = false;
                                view.clearSelection();
                            }
                            onPositionChanged: (mouse) => {
                                if (pressed && (mouse.buttons & Qt.LeftButton)) {
                                    const z = Math.max(0.01, view.zoom);
                                    const to = Qt.point(mouse.x / z, mouse.y / z);
                                    if (Math.abs(to.x - from.x) + Math.abs(to.y - from.y) > 3 / z)
                                        dragged = true;
                                    if (dragged || !pressedOn)
                                        view.select(slot.index, from, to);
                                } else {
                                    over = linkAt(mouse.x, mouse.y);
                                }
                            }
                            onReleased: (mouse) => {
                                if (mouse.button !== Qt.LeftButton)
                                    return;
                                const link = pressedOn;
                                pressedOn = null;
                                if (link && !dragged)
                                    view.follow(link);
                            }
                            onCanceled: {
                                pressedOn = null;
                                dragged = false;
                            }
                            onExited: over = null
                        }
                    }
                }
            }
        }
    }

    function openPdfContextMenu(vx, vy) {
        const items = [];
        const sel = (view.selectedText || "").trim();
        if (view.hasSelection) {
            items.push({ text: qsTr("Copy"), value: "copy" });
            if (sel !== "") {
                const shortTxt = sel.length > 22 ? (sel.slice(0, 22) + "…") : sel;
                items.push({ text: qsTr("Look Up “%1”").arg(shortTxt), value: "lookup" });
                items.push({ text: qsTr("Search with DuckDuckGo"), value: "searchWeb" });
                items.push({ text: qsTr("Start Speaking"), value: "speak" });
                if (view.selectedPage >= 0 && view.selectedRects.length > 0) {
                    items.push({});
                    items.push({ text: qsTr("Highlight (Yellow)"), value: "hl:yellow" });
                    items.push({ text: qsTr("Highlight (Green)"), value: "hl:green" });
                    items.push({ text: qsTr("Highlight (Blue)"), value: "hl:blue" });
                    items.push({ text: qsTr("Highlight (Pink)"), value: "hl:pink" });
                    items.push({ text: qsTr("Highlight (Purple)"), value: "hl:purple" });
                    items.push({ text: qsTr("Underline"), value: "hl:underline" });
                    items.push({ text: qsTr("Strikethrough"), value: "hl:strike" });
                }
            }
            items.push({});
        }
        if (view.contextHighlightId !== "") {
            items.push({ text: qsTr("Remove Highlight"), value: "hl:remove" });
            items.push({});
        }
        items.push({ text: view.window.currentPageBookmarked ? qsTr("Remove Bookmark") : qsTr("Add Bookmark"), value: "bookmark" });
        items.push({});
        items.push({ text: qsTr("Continuous Scroll"), value: "mode:continuous" });
        items.push({ text: qsTr("Single Page"), value: "mode:single" });
        items.push({ text: qsTr("Two Pages"), value: "mode:two" });
        items.push({});
        items.push({ text: qsTr("Actual Size"), value: "actualSize" });
        items.push({ text: qsTr("Zoom to Fit"), value: "zoomToFit" });
        items.push({ text: qsTr("Zoom In"), value: "zoomIn" });
        items.push({ text: qsTr("Zoom Out"), value: "zoomOut" });
        items.push({});
        items.push({ text: qsTr("Rotate Left"), value: "rotateLeft" });
        items.push({ text: qsTr("Rotate Right"), value: "rotateRight" });
        items.push({});
        items.push({ text: qsTr("Slideshow"), value: "slideshow" });
        items.push({ text: qsTr("Show in Files"), value: "reveal" });
        items.push({});
        items.push({ text: view.window.inspecting ? qsTr("Hide Inspector") : qsTr("Show Inspector"), value: "inspect" });
        pdfContextMenu.current = "mode:" + view.mode;
        pdfContextMenu.items = items;
        const estH = items.reduce((h, it) => h + (it.value === undefined ? 11 : Look.menuRow), 10);
        pdfContextMenu.x = Math.max(6, Math.min(view.width - Math.max(pdfContextMenu.implicitWidth, 196) - 6, vx));
        pdfContextMenu.y = Math.max(6, Math.min(view.height - estH - 6, vy));
        pdfContextMenu.open();
    }

    PopupMenu {
        id: pdfContextMenu
        parent: view
        minimumWidth: 196
        onChosen: (value) => {
            const sel = (view.selectedText || "").trim();
            if (value === "copy") view.copy();
            else if (value === "hl:remove" && view.contextHighlightId !== "") { Prefs.removeHighlight(view.file, view.contextHighlightId); view.contextHighlightId = ""; }
            else if (value.startsWith("hl:")) view.highlightSelection(value.slice(3));
            else if (value === "lookup" && sel !== "") Qt.openUrlExternally("https://en.wiktionary.org/wiki/" + encodeURIComponent(sel.split(/\s+/)[0]));
            else if (value === "searchWeb" && sel !== "") Qt.openUrlExternally("https://duckduckgo.com/?q=" + encodeURIComponent(sel));
            else if (value === "speak" && sel !== "") App.speak(sel);
            else if (value === "bookmark") view.window.toggleBookmark();
            else if (value === "mode:continuous") view.setMode("continuous");
            else if (value === "mode:single") view.setMode("single");
            else if (value === "mode:two") view.setMode("two");
            else if (value === "actualSize") view.actualSize();
            else if (value === "zoomToFit") view.zoomToFit();
            else if (value === "zoomIn") view.zoomIn();
            else if (value === "zoomOut") view.zoomOut();
            else if (value === "rotateLeft") view.rotate(-1);
            else if (value === "rotateRight") view.rotate(1);
            else if (value === "slideshow") view.window.toggleSlideshow();
            else if (value === "reveal") view.window.revealDocument();
            else if (value === "inspect") view.window.inspect();
        }
    }

    // Two fingers apart or together on the trackpad zoom about them.
    PinchHandler {
        target: null
        onScaleChanged: (delta) => {
            if (!Number.isFinite(delta) || delta <= 0)
                return;
            view.fitting = "";
            view.setZoom(view.zoom * delta, centroid.position.x, centroid.position.y);
        }
    }
}
