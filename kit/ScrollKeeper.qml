import QtQuick

// Preserves a ListView / GridView's viewport across JS-array model replacements
// when `scopeKey` stays unchanged, matching macOS Mail / Messages / Notes:
// - When scrolled to the top, stays at the top so newly arrived items appear there.
// - When scrolled down and `keyRole` (or `keyFn`) is set, anchors to the first
//   visible row's stable key + exact sub-row pixel offset so items inserted or
//   removed above never shift the rows the user is reading.
// - Falls back to clamped `contentY` when no anchor key survives or no key is set.
// - When `stickToBottom` is true and the view was already at the bottom, stays at
//   the new bottom.
// - Resets cleanly to the top whenever `scopeKey` changes.
// NOTE: All Qt ItemView geometry queries (`indexAt`, `itemAtIndex`,
// `positionViewAtIndex`) MUST run via `Qt.callLater`, never synchronously inside
// `onModelChanged` or `onContentYChanged` (Qt 6.12 can emit both mid-`setModel`
// while internal delegate pointers are transitioning).
Item {
    id: keeper

    property Flickable view: parent
    property string scopeKey: ""
    // Property name identifying a row in JS-array modelData (e.g. "id", "guid",
    // "path", "family", "name"), or "$self" for primitive string arrays.
    property string keyRole: ""
    property var keyFn: null
    property bool active: true
    property bool stickToBottom: false

    property real _curY: 0
    property real _prevY: 0
    property var _settledAnchors: []
    property bool _wasAtBottom: false
    property bool _prevAtBottom: false
    property string _lastScope: ""
    property bool _scopeInitialized: false
    property bool _restoring: false
    property bool _restorePending: false
    property int _modelGen: 0

    visible: false
    width: 0
    height: 0

    function minY() {
        if (!view) return 0;
        return (view.originY || 0) - (view.topMargin || 0);
    }

    function maxY() {
        if (!view) return 0;
        const lo = minY();
        const hi = (view.originY || 0) + (view.contentHeight || 0) + (view.bottomMargin || 0) - (view.height || 0);
        return Math.max(lo, hi);
    }

    function keyOf(entry) {
        if (entry === null || entry === undefined)
            return "";
        if (typeof keyFn === "function") {
            const k = keyFn(entry);
            return (k === null || k === undefined) ? "" : String(k);
        }
        if (keyRole === "$self")
            return String(entry);
        if (keyRole !== "" && typeof entry === "object") {
            const v = entry[keyRole];
            return (v === null || v === undefined) ? "" : String(v);
        }
        return "";
    }

    function captureAnchorsSafe() {
        if (!view || !view.visible || view.count <= 0 || view.height <= 0 || view.width <= 0)
            return [];
        if (keyRole === "" && typeof keyFn !== "function")
            return [];
        const m = view.model;
        const len = (m && typeof m.length === "number") ? m.length : 0;
        if (len === 0)
            return [];
        if (typeof view.indexAt !== "function" || typeof view.itemAtIndex !== "function")
            return [];
        const probeX = Math.max(1, Math.min(16, view.width * 0.5));
        const probeY = view.contentY + (view.topMargin || 0) + 1;
        let firstIdx = view.indexAt(probeX, probeY);
        if (firstIdx < 0)
            firstIdx = view.indexAt(probeX, probeY + 12);
        if (firstIdx < 0 || firstIdx >= len)
            return [];
        const anchors = [];
        for (let i = firstIdx; i < len && anchors.length < 3; ++i) {
            const k = keyOf(m[i]);
            if (k === "")
                continue;
            const item = view.itemAtIndex(i);
            const offset = (i === firstIdx && item) ? Math.max(0, view.contentY - item.y) : 0;
            anchors.push({ key: k, offset: offset });
        }
        return anchors;
    }

    function resetSaved() {
        const lo = minY();
        _curY = lo;
        _prevY = lo;
        _settledAnchors = [];
        _wasAtBottom = false;
        _prevAtBottom = false;
        _restorePending = false;
    }

    function findAnchorIndex(anchors) {
        if (!view || !Array.isArray(anchors) || anchors.length === 0)
            return null;
        const m = view.model;
        const len = (m && typeof m.length === "number") ? m.length : 0;
        if (len === 0)
            return null;
        for (let a = 0; a < anchors.length; ++a) {
            const wanted = anchors[a].key;
            for (let i = 0; i < len; ++i) {
                if (keyOf(m[i]) === wanted)
                    return { index: i, offset: anchors[a].offset };
            }
        }
        return null;
    }

    function restoreDeferred(gen, savedTarget, savedBottom, savedAnchors) {
        if (gen !== _modelGen)
            return;
        _restorePending = false;
        if (!active || !view || view.dragging || view.flicking)
            return;
        const lo = minY();
        const hi = maxY();
        if (stickToBottom && savedBottom && hi > lo) {
            _restoring = true;
            view.contentY = hi;
            _curY = hi;
            _prevY = hi;
            _settledAnchors = captureAnchorsSafe();
            _restoring = false;
            return;
        }
        if (savedTarget <= lo + 0.5) {
            _settledAnchors = captureAnchorsSafe();
            return;
        }

        // Prefer anchoring to the first surviving visible row + exact sub-row offset.
        const hit = findAnchorIndex(savedAnchors);
        if (hit !== null && view.count > hit.index && typeof view.positionViewAtIndex === "function") {
            _restoring = true;
            view.positionViewAtIndex(hit.index, ListView.Beginning);
            const item = typeof view.itemAtIndex === "function" ? view.itemAtIndex(hit.index) : null;
            const rawY = item ? (item.y + hit.offset) : (view.contentY + hit.offset);
            const clamped = Math.max(lo, Math.min(maxY(), rawY));
            view.contentY = clamped;
            _curY = clamped;
            _prevY = clamped;
            _settledAnchors = captureAnchorsSafe();
            _restoring = false;
            return;
        }

        const clamped = Math.max(lo, Math.min(hi, savedTarget));
        _restoring = true;
        view.contentY = clamped;
        _curY = clamped;
        _prevY = clamped;
        _settledAnchors = captureAnchorsSafe();
        _restoring = false;
    }

    onScopeKeyChanged: {
        if (!_scopeInitialized) {
            _scopeInitialized = true;
            _lastScope = scopeKey;
            return;
        }
        if (scopeKey !== _lastScope) {
            _lastScope = scopeKey;
            _modelGen++;
            resetSaved();
            if (active && view) {
                _restoring = true;
                view.contentY = minY();
                _restoring = false;
            }
        }
    }

    Component.onCompleted: {
        _scopeInitialized = true;
        _lastScope = scopeKey;
        if (view) {
            _curY = view.contentY;
            _prevY = view.contentY;
        }
    }

    Connections {
        target: keeper.view
        ignoreUnknownSignals: true

        function onContentYChanged() {
            if (!keeper.view || keeper._restoring || keeper._restorePending)
                return;
            const y = keeper.view.contentY;
            const lo = keeper.minY();
            const hi = keeper.maxY();
            const atBot = hi > lo && (hi - y) <= 4;
            keeper._prevY = keeper._curY;
            keeper._curY = y;
            keeper._prevAtBottom = keeper._wasAtBottom;
            keeper._wasAtBottom = atBot;
            const gen = keeper._modelGen;
            Qt.callLater(() => {
                if (!keeper._restoring && !keeper._restorePending && gen === keeper._modelGen) {
                    keeper._prevY = keeper._curY;
                    keeper._prevAtBottom = keeper._wasAtBottom;
                    if (keeper._curY <= keeper.minY() + 0.5)
                        keeper._settledAnchors = [];
                    else
                        keeper._settledAnchors = keeper.captureAnchorsSafe();
                }
            });
        }

        function onModelChanged() {
            if (!keeper.active || !keeper.view)
                return;
            if (keeper.scopeKey !== keeper._lastScope) {
                keeper._lastScope = keeper.scopeKey;
                keeper._modelGen++;
                keeper.resetSaved();
                return;
            }
            const lo = keeper.minY();
            const snappedToTop = keeper._curY <= lo + 0.5 && keeper._prevY > lo + 0.5;
            const savedTarget = snappedToTop ? keeper._prevY : keeper._curY;
            const savedBottom = keeper._wasAtBottom || keeper._prevAtBottom;
            const savedAnchors = keeper._settledAnchors ? keeper._settledAnchors.slice() : [];
            keeper._modelGen++;
            const gen = keeper._modelGen;
            keeper._restorePending = true;
            Qt.callLater(() => keeper.restoreDeferred(gen, savedTarget, savedBottom, savedAnchors));
        }
    }
}
