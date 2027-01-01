import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Effects
import Ambrosia
import Settings

// The menu a pop-up button opens (Files' PopupMenu.qml): the current choice
// checked and over the control; the pointer or the arrow keys light a row
// in the accent color, and a click, Return or Space chooses it.
Controls.Popup {
    id: menu

    // [{text, value}]; an item without a value is a separator.
    property var items: []
    property var current
    property int lit: -1
    // A pull-down opens with no row lit, its check alone marking the current one.
    property bool pullDown: false
    readonly property int currentIndex: items.findIndex(item => item.value === current)
    property real minimumWidth: 0
    signal chosen(var value)

    // Opens with the current row over the control (its text where the
    // control's is), as a Mac pop-up button's menu does.
    function openOver(control) {
        parent = control;
        pullDown = false;
        minimumWidth = control.width;
        const w = Math.max(minimumWidth, widest + 2 * padding);
        x = Theme.isRtl ? (control.width - w + 10) : -10;
        y = (control.height - Look.menuRow) / 2 - padding - Math.max(0, currentIndex) * Look.menuRow;
        open();
    }
    // Opens under a control, as a pull-down (a ⋯ button's) does, moved
    // left as far as it must to stay in the window.
    function openUnder(control) {
        parent = control;
        pullDown = true;
        x = Math.min(0, control.Window.width - Look.boxPadding - control.mapToItem(null, 0, 0).x - implicitWidth);
        y = control.height + 4;
        minimumWidth = 0;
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
                return;
            }
        }
    }
    function jump(first) {
        for (let k = 0; k < items.length; ++k) {
            const idx = first ? k : (items.length - 1 - k);
            if (items[idx].value !== undefined && items[idx].enabled !== false) {
                lit = idx;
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
                return;
            }
        }
    }

    padding: 5
    // Kept in the window, as a Mac keeps a menu on the screen: a long menu
    // opened on a row near the top (Lock Screen's Never, its current choice
    // last) would put its first rows above the window, out of reach.
    margins: 6
    focus: true
    // Modal, undimmed: a tap handler under a menu (a sheet's Done) would
    // take its clicks too, and a click outside only closes it, as on a Mac.
    modal: true
    dim: false
    closePolicy: Controls.Popup.CloseOnEscape | Controls.Popup.CloseOnPressOutside
    // As wide as its widest row asks (rows take the menu's width, so the
    // column's own would be circular), or the control's.
    readonly property real widest: {
        let widest = 0;
        for (const row of rows.children)
            widest = Math.max(widest, row.implicitWidth ?? 0);
        return widest;
    }
    implicitWidth: Math.max(minimumWidth, widest + 2 * padding)
    onOpened: {
        lit = pullDown ? -1 : currentIndex;
        rows.forceActiveFocus();
    }

    background: Rectangle {
        radius: 12
        color: Look.menu
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1.5 : 1
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (Look.dark ? "#9a9896" : "#636366") : Look.menuRim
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

    contentItem: Column {
        id: rows
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        focus: true
        Accessible.role: Accessible.PopupMenu
        Accessible.name: qsTr("Menu")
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

        Repeater {
            model: menu.items
            Item {
                id: row
                required property var modelData
                required property int index
                readonly property bool separator: modelData.value === undefined
                readonly property bool lit: !separator && menu.lit === index
                readonly property bool usable: !separator && modelData.enabled !== false
                // An item may carry an icon (Advanced…'s Auto-Join).
                readonly property bool hasIcon: !!modelData.glyph
                width: menu.availableWidth
                implicitWidth: label.implicitWidth + 34 + (hasIcon ? 21 : 0)
                height: separator ? 11 : Look.menuRow
                Accessible.role: separator ? Accessible.Separator : Accessible.MenuItem
                Accessible.name: separator ? "" : (modelData.text ?? "")
                Accessible.checked: !separator && menu.current === modelData.value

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
                    color: Look.accentBlue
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
                PaneIcon {
                    visible: row.hasIcon
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    anchors.verticalCenter: parent.verticalCenter
                    size: 15
                    glyph: row.modelData.glyph ?? ""
                    tint: row.modelData.tint ?? "gray"
                }
                Label {
                    id: label
                    visible: !row.separator
                    anchors.left: parent.left
                    anchors.leftMargin: row.hasIcon ? 41 : 20
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.modelData.text ?? ""
                    color: row.lit ? Theme.accent.fg : row.usable ? Theme.color.label.primary : Theme.color.label.tertiary
                }
                HoverHandler {
                    onHoveredChanged: if (hovered && row.usable) menu.lit = row.index
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: menu.choose(row.index)
                }
            }
        }
    }
}
