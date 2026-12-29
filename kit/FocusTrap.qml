import QtQuick
import QtQuick.Window
import Ambrosia

// Modal keyboard focus trap for sheets and dialogs:
// - Saves Window.activeFocusItem when `active` becomes true and restores it on close.
// - Moves initial focus to `initialFocus` (or the first enabled visible text input / focusable control).
// - Traps Tab and Shift+Tab strictly inside `target` in visual reading order (top-to-bottom, left-to-right).
// - Automatically yields when a nested modal/popup takes focus outside `target`.
Item {
    id: trap

    property Item target: parent
    property bool active: false
    property bool paused: false
    property Item initialFocus: null
    property bool selectInitialText: false
    property bool returnFocusOnClose: true

    property var _savedFocus: null
    property bool _wasActive: false

    visible: false
    width: 0
    height: 0

    readonly property Item _winActiveItem: Window.window ? Window.window.activeFocusItem : null
    readonly property bool hasFocusInside: _winActiveItem !== null && isInsideTarget(_winActiveItem)
    readonly property bool menusBusy: Window.window && Window.window.menusOpen !== undefined && Window.window.menusOpen > 0
    readonly property bool imeComposing: Boolean(_winActiveItem && _winActiveItem.inputMethodComposing)

    function isInsideTarget(item) {
        let cur = item;
        while (cur) {
            if (cur === target)
                return true;
            cur = cur.parent;
        }
        return false;
    }

    function isVisiblyEnabled(item) {
        let cur = item;
        while (cur) {
            if (!cur.visible || !cur.enabled || cur.opacity <= 0.001)
                return false;
            if (cur === target)
                return true;
            cur = cur.parent;
        }
        return false;
    }

    function isTextControl(item) {
        if (!item) return false;
        const s = String(item);
        if (s.indexOf("QQuickTextInput") >= 0 || s.indexOf("QQuickTextEdit") >= 0)
            return !item.readOnly;
        return false;
    }

    function isFocusableControl(item) {
        if (!item || item === target || item === trap)
            return false;
        if (item.width <= 0 || item.height <= 0)
            return false;
        if (!isVisiblyEnabled(item))
            return false;
        if (isTextControl(item))
            return true;
        return Boolean(item.activeFocusOnTab);
    }

    function collectFocusables() {
        const list = [];
        if (!target) return list;
        const seen = [];
        function walk(node) {
            if (!node || !node.visible || !node.enabled)
                return;
            if (node !== target && isFocusableControl(node)) {
                const pt = node.mapToItem(target, 0, 0);
                list.push({ item: node, x: pt.x, y: pt.y, order: seen.length });
                seen.push(node);
            }
            const kids = node.children || [];
            for (let i = 0; i < kids.length; ++i)
                walk(kids[i]);
            if (node.contentItem && node.contentItem !== node)
                walk(node.contentItem);
        }
        walk(target);
        // Visual reading order: group rows within 10 pt vertically, then left-to-right.
        list.sort((a, b) => {
            if (Math.abs(a.y - b.y) > 10)
                return a.y - b.y;
            if (Math.abs(a.x - b.x) > 2)
                return a.x - b.x;
            return a.order - b.order;
        });
        return list.map(e => e.item);
    }

    function focusFirst() {
        if (!active || !target) return;
        if (initialFocus && isVisiblyEnabled(initialFocus)) {
            initialFocus.forceActiveFocus();
            if (selectInitialText && typeof initialFocus.selectAll === "function")
                initialFocus.selectAll();
            return;
        }
        const list = collectFocusables();
        for (let i = 0; i < list.length; ++i) {
            if (isTextControl(list[i])) {
                list[i].forceActiveFocus();
                if (selectInitialText && typeof list[i].selectAll === "function")
                    list[i].selectAll();
                return;
            }
        }
        if (list.length > 0) {
            list[0].forceActiveFocus();
            return;
        }
        target.forceActiveFocus();
    }

    function stepTab(back) {
        if (!active || paused || menusBusy || !target)
            return false;
        const list = collectFocusables();
        if (list.length === 0)
            return false;
        const cur = Window.window ? Window.window.activeFocusItem : null;
        let idx = -1;
        for (let i = 0; i < list.length; ++i) {
            if (list[i] === cur) {
                idx = i;
                break;
            }
        }
        let nextIdx;
        if (idx < 0)
            nextIdx = back ? (list.length - 1) : 0;
        else
            nextIdx = (idx + (back ? -1 : 1) + list.length) % list.length;
        list[nextIdx].forceActiveFocus();
        if (isTextControl(list[nextIdx]) && typeof list[nextIdx].selectAll === "function")
            list[nextIdx].selectAll();
        return true;
    }

    function restoreSavedFocus() {
        const prev = _savedFocus;
        _savedFocus = null;
        if (!returnFocusOnClose || !prev || menusBusy)
            return;
        const cur = Window.window ? Window.window.activeFocusItem : null;
        if (cur && !isInsideTarget(cur))
            return;
        try {
            if (prev.visible && prev.enabled && typeof prev.forceActiveFocus === "function")
                prev.forceActiveFocus();
        } catch (e) {
            // Ignored if previous item was destroyed while sheet was open.
        }
    }

    onActiveChanged: {
        if (active && !_wasActive) {
            _wasActive = true;
            const cur = Window.window ? Window.window.activeFocusItem : null;
            _savedFocus = (cur && !isInsideTarget(cur)) ? cur : null;
            Qt.callLater(() => {
                if (trap.active && !trap.paused && !trap.menusBusy && !trap.hasFocusInside)
                    trap.focusFirst();
            });
        } else if (!active && _wasActive) {
            _wasActive = false;
            Qt.callLater(() => {
                if (!trap.active)
                    trap.restoreSavedFocus();
            });
        }
    }

    Component.onCompleted: {
        if (active && !_wasActive) {
            _wasActive = true;
            Qt.callLater(() => {
                if (trap.active && !trap.paused && !trap.menusBusy && !trap.hasFocusInside)
                    trap.focusFirst();
            });
        }
    }

    Shortcut {
        sequence: "Tab"
        enabled: trap.active && !trap.paused && !trap.menusBusy && !trap.imeComposing && trap.hasFocusInside
        onActivated: trap.stepTab(false)
    }

    Shortcut {
        sequences: ["Shift+Tab", "Backtab"]
        enabled: trap.active && !trap.paused && !trap.menusBusy && !trap.imeComposing && trap.hasFocusInside
        onActivated: trap.stepTab(true)
    }
}
