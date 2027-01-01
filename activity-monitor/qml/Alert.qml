import QtQuick
import QtQuick.Effects
import Ambrosia
import ActivityMonitor

// The window asking before a process is ended, as macOS 27's Activity
// Monitor does: the window dims and a card 260 wide asks, its words from
// the left and its buttons one under another. Return presses the first,
// Escape the one marked `cancel`.
Rectangle {
    id: alert
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property var window
    property string title
    property string detail
    // [{ text, role, primary, cancel }]
    property var buttons: []
    property var then: null
    property int focusedIndex: -1
    property var queue: []
    property string currentTag: ""
    property var _savedFocus: null

    function _isInsideAlert(item) {
        let cur = item;
        while (cur) {
            if (cur === alert) return true;
            cur = cur.parent;
        }
        return false;
    }
    function _capturePreviousFocus() {
        if (_savedFocus !== null) return;
        const cur = window && window.activeFocusItem ? window.activeFocusItem : null;
        if (cur && !_isInsideAlert(cur))
            _savedFocus = cur;
    }
    function _restorePreviousFocus() {
        const prev = _savedFocus;
        _savedFocus = null;
        if (prev) {
            try {
                if (prev.visible && prev.enabled && typeof prev.forceActiveFocus === "function") {
                    prev.forceActiveFocus();
                    return;
                }
            } catch (e) {}
        }
        if (window && typeof window.takeKeys === "function")
            window.takeKeys();
    }

    function clearQueue() {
        queue = [];
    }
    function showNext() {
        while (!visible && queue.length > 0) {
            const next = queue[0];
            queue = queue.slice(1);
            if (typeof next.stillNeeded === "function" && !next.stillNeeded())
                continue;
            alert.title = next.title;
            alert.detail = next.detail;
            alert.buttons = next.buttons;
            alert.then = next.then;
            alert.currentTag = next.tag || "";
            alert.focusedIndex = -1;
            visible = true;
            card.forceActiveFocus();
            return;
        }
        if (!visible)
            _restorePreviousFocus();
    }
    function ask(title, detail, buttons, then, tag, stillNeeded, combine) {
        const t = tag || "";
        if (t !== "") {
            if (visible && currentTag === t) {
                if (typeof combine === "function")
                    alert.then = combine(alert.then, then);
                else if (!alert.then && typeof then === "function")
                    alert.then = then;
                return;
            }
            const idx = queue.findIndex(item => item.tag === t);
            if (idx >= 0) {
                const updated = queue.slice();
                const existing = Object.assign({}, updated[idx]);
                if (typeof combine === "function")
                    existing.then = combine(existing.then, then);
                else if (!existing.then && typeof then === "function")
                    existing.then = then;
                updated[idx] = existing;
                queue = updated;
                return;
            }
        }
        if (visible) {
            queue = queue.concat([{ title: title, detail: detail, buttons: buttons, then: then, tag: t, stillNeeded: stillNeeded || null }]);
            return;
        }
        _capturePreviousFocus();
        alert.title = title;
        alert.detail = detail;
        alert.buttons = buttons;
        alert.then = then;
        alert.currentTag = t;
        alert.focusedIndex = -1;
        visible = true;
        card.forceActiveFocus();
    }
    function answer(role) {
        const fn = alert.then;
        alert.then = null;
        alert.currentTag = "";
        visible = false;
        if (fn)
            fn(role);
        if (!visible)
            showNext();
    }
    // Quit a process ({ pid, name, user, uid }): Quit asks it to, Force
    // Quit ends it at once. Another user's needs an administrator.
    function quit(process) {
        const mine = process.uid === Sampler.me;
        ask(qsTr("Are you sure you want to quit this process?"),
            (mine ? "" : qsTr("The process “%1” is owned by %2.\n\n").arg(process.name).arg(process.user)) + qsTr("Do you really want to quit “%1”?").arg(process.name),
            [{ text: qsTr("Quit"), role: "quit", primary: true }, { text: qsTr("Force Quit"), role: "force" }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
            (role) => {
                if (role === "cancel")
                    return;
                // 1 is the kernel's "not permitted".
                if (Sampler.quit(process.pid, role === "force") === 1)
                    Sampler.quitAsAdministrator(process.pid, role === "force");
            });
    }
    function confirmSignal(process, sigNum, sigName) {
        const mine = process.uid === Sampler.me;
        ask(qsTr("Send %1?").arg(sigName),
            (mine ? "" : qsTr("The process “%1” is owned by %2.\n\n").arg(process.name).arg(process.user)) + qsTr("Do you want to send %1 to “%2” (PID %3)?").arg(sigName).arg(process.name).arg(process.pid),
            [{ text: qsTr("Send"), role: "send", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
            (role) => {
                if (role !== "send")
                    return;
                if (Sampler.sendSignal(process.pid, sigNum) === 1)
                    Sampler.sendSignalAsAdministrator(process.pid, sigNum);
            });
    }
    function quitMany(list) {
        if (!list || list.length === 0)
            return;
        if (list.length === 1)
            return quit(list[0]);
        ask(qsTr("Are you sure you want to quit %1 processes?").arg(list.length),
            qsTr("Do you really want to quit the %1 selected processes?").arg(list.length),
            [{ text: qsTr("Quit"), role: "quit", primary: true }, { text: qsTr("Force Quit"), role: "force" }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
            (role) => {
                if (role === "cancel")
                    return;
                for (const process of list) {
                    if (Sampler.quit(process.pid, role === "force") === 1)
                        Sampler.quitAsAdministrator(process.pid, role === "force");
                }
            });
    }
    function confirmSignalMany(list, sigNum, sigName) {
        if (!list || list.length === 0)
            return;
        if (list.length === 1)
            return confirmSignal(list[0], sigNum, sigName);
        ask(qsTr("Send %1 to %2 processes?").arg(sigName).arg(list.length),
            qsTr("Do you want to send %1 to the %2 selected processes?").arg(sigName).arg(list.length),
            [{ text: qsTr("Send"), role: "send", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
            (role) => {
                if (role !== "send")
                    return;
                for (const process of list) {
                    if (Sampler.sendSignal(process.pid, sigNum) === 1)
                        Sampler.sendSignalAsAdministrator(process.pid, sigNum);
                }
            });
    }

    visible: false
    radius: window.corner
    color: Theme.dark ? "#20000000" : "#2d000000"
    // Nothing under the card takes a click while it asks.
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: (wheel) => wheel.accepted = true }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 260
        height: column.y + column.height + 16
        radius: 26
        color: Theme.dark ? "#464646" : "#f2f2f2"
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1.5 : 1
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (Theme.dark ? "#b0b0b0" : "#444444") : (Theme.dark ? "#797979" : "#ffffff")
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.3
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 48
        }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } alert.answer(alert.buttons[0].role); }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } alert.answer(alert.buttons[0].role); }
        Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
            const cancel = alert.buttons.find(button => button.cancel);
            if (cancel)
                alert.answer(cancel.role);
        }
        Keys.onPressed: (event) => {
            const cmd = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
            const n = alert.buttons.length;
            if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
                if (n > 0) {
                    const back = event.key === Qt.Key_Backtab || (event.modifiers & Qt.ShiftModifier) !== 0;
                    alert.focusedIndex = alert.focusedIndex < 0 ? (back ? n - 1 : 0) : (alert.focusedIndex + (back ? -1 : 1) + n) % n;
                }
                event.accepted = true;
                return;
            }
            if (event.key === Qt.Key_Space && alert.focusedIndex >= 0 && alert.focusedIndex < n) {
                const idx = n === 2 ? (alert.focusedIndex === 0 ? 1 : 0) : alert.focusedIndex;
                alert.answer(alert.buttons[idx].role);
                event.accepted = true;
                return;
            }
            if (cmd && event.key === Qt.Key_Period) {
                const cancel = alert.buttons.find(button => button.cancel);
                if (cancel) alert.answer(cancel.role);
                event.accepted = true;
            } else if (cmd && event.key === Qt.Key_C) {
                copyHelper.text = [alert.title, alert.detail].filter(s => s && s.length > 0).join("\n\n");
                copyHelper.selectAll();
                copyHelper.copy();
                event.accepted = true;
            }
        }
        TextEdit { id: copyHelper; visible: false }

        Column {
            id: column
            readonly property bool centered: titleText.lineCount <= 1 && (alert.detail === "" || detailText.lineCount <= 1)
            anchors.left: parent.left
            anchors.leftMargin: 22
            anchors.right: parent.right
            anchors.rightMargin: 22
            y: 20
            spacing: 0
            Label {
                id: titleText
                width: parent.width
                wrapMode: Text.Wrap
                horizontalAlignment: column.centered ? Text.AlignHCenter : Text.AlignLeft
                text: alert.title
                style: Theme.text.headline
                font.weight: 700
                lineHeight: 16
                lineHeightMode: Text.FixedHeight
                color: Theme.dark ? "#e4e4e4" : "#272727"
            }
            Item { visible: alert.detail !== ""; width: 1; height: 10 }
            Label {
                id: detailText
                width: parent.width
                visible: alert.detail !== ""
                wrapMode: Text.Wrap
                horizontalAlignment: column.centered ? Text.AlignHCenter : Text.AlignLeft
                text: alert.detail
                style: Theme.text.body
                lineHeight: 16
                lineHeightMode: Text.FixedHeight
                color: Theme.dark ? "#e4e4e4" : "#272727"
            }
            Item { width: 1; height: 16 }
            Row {
                anchors.left: parent.left
                anchors.leftMargin: -6
                anchors.right: parent.right
                anchors.rightMargin: -6
                spacing: 8
                visible: alert.buttons.length === 2
                PushButton {
                    width: 110
                    height: 28
                    radius: 14
                    onAlert: true
                    text: alert.buttons.length === 2 ? alert.buttons[1].text : ""
                    primary: alert.buttons.length === 2 && !!alert.buttons[1].primary
                    onClicked: if (alert.buttons.length === 2) alert.answer(alert.buttons[1].role)
                    Rectangle { visible: alert.focusedIndex === 0; anchors.fill: parent; anchors.margins: -3; radius: 17; color: "transparent"; border.width: 2.5; border.color: Qt.alpha(Theme.accent.bg, 0.7) }
                }
                PushButton {
                    width: 110
                    height: 28
                    radius: 14
                    onAlert: true
                    text: alert.buttons.length === 2 ? alert.buttons[0].text : ""
                    primary: alert.buttons.length === 2 && !!alert.buttons[0].primary
                    onClicked: if (alert.buttons.length === 2) alert.answer(alert.buttons[0].role)
                    Rectangle { visible: alert.focusedIndex === 1; anchors.fill: parent; anchors.margins: -3; radius: 17; color: "transparent"; border.width: 2.5; border.color: Qt.alpha(Theme.accent.bg, 0.7) }
                }
            }
            Column {
                anchors.left: parent.left
                anchors.leftMargin: -6
                anchors.right: parent.right
                anchors.rightMargin: -6
                spacing: 6
                visible: alert.buttons.length !== 2
                Repeater {
                    model: alert.buttons.length !== 2 ? alert.buttons : []
                    PushButton {
                        required property var modelData
                        required property int index
                        width: 228
                        height: 28
                        radius: 14
                        onAlert: true
                        text: modelData.text
                        primary: !!modelData.primary
                        onClicked: alert.answer(modelData.role)
                        Rectangle { visible: alert.focusedIndex === index; anchors.fill: parent; anchors.margins: -3; radius: 17; color: "transparent"; border.width: 2.5; border.color: Qt.alpha(Theme.accent.bg, 0.7) }
                    }
                }
            }
        }
    }
}
