import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Effects
import Ambrosia
import TextEditor

// A menu that drops from a control inside the window (Preview's and Files'
// PopupMenu.qml), scrolling when it is longer than the window has room
// for, as the list of fonts is: the current choice checked; the pointer or
// the arrow keys light a row in the accent color, and a click, Return or
// Space chooses it.
Controls.Popup {
    id: menu

    // [{text, value}]; an item without a value is a separator.
    property var items: []
    property var current
    property int lit: -1
    readonly property int currentIndex: items.findIndex(item => item.value === current)
    property real minimumWidth: 0
    property real maximumHeight: 420
    signal chosen(var value)

    // Opens under the control, a little below it.
    function openUnder(control) {
        parent = control;
        x = 0;
        y = control.height + 4;
        open();
    }
    function openAt(item, atX, atY) {
        parent = item;
        x = atX;
        y = atY;
        open();
    }
    function choose(i) {
        const item = items[i];
        if (!item || item.value === undefined || item.enabled === false)
            return;
        close();
        chosen(item.value);
    }
    function step(by) {
        if (items.length <= 0)
            return;
        let i = lit < 0 ? (by > 0 ? -1 : items.length) : lit;
        for (let k = 0; k < items.length; ++k) {
            i = (i + by + items.length) % items.length;
            if (items[i].value !== undefined && items[i].enabled !== false) {
                lit = i;
                rows.positionViewAtIndex(i, ListView.Contain);
                return;
            }
        }
    }
    function jump(first) {
        for (let k = 0; k < items.length; ++k) {
            const idx = first ? k : (items.length - 1 - k);
            if (items[idx].value !== undefined && items[idx].enabled !== false) {
                lit = idx;
                rows.positionViewAtIndex(idx, ListView.Contain);
                return;
            }
        }
    }
    property string _typeBuf: ""
    property double _typeAt: 0
    function typeAhead(ch) {
        const lower = String(ch || "").toLowerCase();
        if (!lower || lower.length !== 1) return;
        const now = Date.now();
        _typeBuf = (now - _typeAt < 650) ? (_typeBuf + lower) : lower;
        _typeAt = now;
        const start = _typeBuf.length === 1 && lit >= 0 ? lit + 1 : 0;
        for (let k = 0; k < items.length; ++k) {
            const idx = (start + k) % items.length;
            const it = items[idx];
            if (it && it.value !== undefined && it.enabled !== false && String(it.text || "").toLowerCase().startsWith(_typeBuf)) {
                lit = idx;
                rows.positionViewAtIndex(idx, ListView.Contain);
                return;
            }
        }
    }

    padding: 5
    margins: 6
    focus: true
    closePolicy: Controls.Popup.CloseOnEscape | Controls.Popup.CloseOnPressOutside
    // As wide as its longest row: the check mark's room, the text, a margin.
    readonly property real widest: Math.max(0, ...items.map(item => metrics.advanceWidth(item.text ?? "")))
    implicitWidth: Math.max(minimumWidth, Math.ceil(widest) + 40 + 2 * padding)
    implicitHeight: Math.min(rows.contentHeight, maximumHeight) + 2 * padding
    FontMetrics {
        id: metrics
        font.family: Theme.uiFont
        font.pixelSize: Theme.text.body.size
        font.weight: Theme.text.body.weight
        font.letterSpacing: Theme.isRtl ? 0 : Theme.trackingFor(13)
    }
    onOpened: {
        lit = currentIndex;
        if (currentIndex >= 0)
            rows.positionViewAtIndex(currentIndex, ListView.Center);
        rows.forceActiveFocus();
    }

    background: Rectangle {
        radius: 12
        color: Look.menu
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1.5 : 1
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (Theme.dark ? "#9a9a9a" : "#444444") : Look.menuRim
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.5 : 0.2
            shadowBlur: 0.8
            shadowVerticalOffset: 4
            blurMax: 24
        }
    }

    contentItem: ListView {
        id: rows
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        focus: true
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: menu.items
        Keys.onUpPressed: menu.step(-1)
        Keys.onDownPressed: menu.step(1)
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } menu.choose(menu.lit); }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } menu.choose(menu.lit); }
        Keys.onSpacePressed: menu.choose(menu.lit)
        Keys.onPressed: (event) => {
            if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) { menu.close(); event.accepted = true; return; }
            if (event.key === Qt.Key_Home) { menu.jump(true); event.accepted = true; return; }
            if (event.key === Qt.Key_End) { menu.jump(false); event.accepted = true; return; }
            if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier)) === 0
                && event.text && event.text.length === 1 && event.text.charCodeAt(0) >= 32) {
                menu.typeAhead(event.text);
                event.accepted = true;
            }
        }
        Controls.ScrollBar.vertical: ScrollThumb {}

        delegate: Item {
            id: row
            required property var modelData
            required property int index
            readonly property bool separator: modelData.value === undefined
            readonly property bool lit: !separator && menu.lit === index
            readonly property bool usable: !separator && modelData.enabled !== false
            width: ListView.view.width
            height: separator ? 11 : Look.menuRow

            Rectangle {
                visible: row.separator
                anchors.centerIn: parent
                width: parent.width - 18
                height: 1
                color: Look.menuRule
            }
            Rectangle {
                visible: row.lit
                anchors.fill: parent
                radius: 7
                color: Theme.accent.bg
            }
            Glyph {
                visible: !row.separator && menu.current === row.modelData.value
                anchors.left: parent.left
                anchors.leftMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                name: "check"
                size: 13
                color: row.lit ? Theme.accent.fg : Theme.color.label.primary
            }
            Label {
                visible: !row.separator
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.text ?? ""
                color: row.lit ? Theme.accent.fg : row.usable ? Theme.color.label.primary : Theme.color.label.tertiary
            }
            HoverHandler {
                onHoveredChanged: if (hovered && row.usable) menu.lit = row.index
            }
            // Not a TapHandler: a tap would reach what lies under the
            // menu too (Files' ContextMenu.qml).
            MouseArea {
                anchors.fill: parent
                onClicked: menu.choose(row.index)
            }
        }
    }
}
