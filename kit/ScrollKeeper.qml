import QtQuick

// Preserves a ListView / GridView's scroll position (contentY) across JS-array
// model replacements when `scopeKey` stays unchanged (e.g. toggling read/flag,
// favoriting a track, adding/renaming a keyword, or refreshing live data), while
// resetting cleanly to the top when `scopeKey` actually changes (switching
// mailbox, folder, section, or search query).
Item {
    id: keeper

    property Flickable view: parent
    property string scopeKey: ""
    property bool active: true
    // When true, if the view was already scrolled to the bottom before a model
    // update (e.g. Messages transcript), stick to the bottom instead of the old Y.
    property bool stickToBottom: false

    property real _curY: 0
    property real _prevY: 0
    property bool _wasAtBottom: false
    property bool _prevAtBottom: false
    property string _lastScope: ""
    property bool _scopeInitialized: false
    property bool _restoring: false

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

    function resetSaved() {
        const lo = minY();
        _curY = lo;
        _prevY = lo;
        _wasAtBottom = false;
        _prevAtBottom = false;
    }

    function restoreNow() {
        if (!active || !view || view.dragging || view.flicking)
            return;
        const lo = minY();
        const hi = maxY();
        const atBottom = _wasAtBottom || _prevAtBottom;
        let target = _curY;
        if (target <= lo + 0.5 && _prevY > lo + 0.5)
            target = _prevY;
        if (stickToBottom && atBottom && hi > lo) {
            _restoring = true;
            view.contentY = hi;
            _curY = hi;
            _prevY = hi;
            _restoring = false;
            return;
        }
        if (target <= lo + 0.5)
            return;
        const clamped = Math.max(lo, Math.min(hi, target));
        _restoring = true;
        view.contentY = clamped;
        _curY = clamped;
        _prevY = clamped;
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
            if (!keeper.view || keeper._restoring)
                return;
            const y = keeper.view.contentY;
            const lo = keeper.minY();
            const hi = keeper.maxY();
            const atBot = hi > lo && (hi - y) <= 4;
            keeper._prevY = keeper._curY;
            keeper._curY = y;
            keeper._prevAtBottom = keeper._wasAtBottom;
            keeper._wasAtBottom = atBot;
            Qt.callLater(() => {
                if (!keeper._restoring) {
                    keeper._prevY = keeper._curY;
                    keeper._prevAtBottom = keeper._wasAtBottom;
                }
            });
        }

        function onModelChanged() {
            if (!keeper.active || !keeper.view)
                return;
            if (keeper.scopeKey !== keeper._lastScope) {
                keeper._lastScope = keeper.scopeKey;
                keeper.resetSaved();
                return;
            }
            const lo = keeper.minY();
            const savedTarget = (keeper._curY <= lo + 0.5 && keeper._prevY > lo + 0.5) ? keeper._prevY : keeper._curY;
            const savedBottom = keeper._wasAtBottom || keeper._prevAtBottom;
            keeper._prevY = savedTarget;
            keeper._curY = savedTarget;
            keeper._wasAtBottom = savedBottom;
            keeper._prevAtBottom = savedBottom;
            keeper.restoreNow();
            Qt.callLater(() => keeper.restoreNow());
        }
    }
}
