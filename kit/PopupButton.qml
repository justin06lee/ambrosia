import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Effects
import QtQuick.Shapes
import QtQuick.Window
import Ambrosia

// Shared macOS 27.3 pop-up button (NSPopUpButton) for apps, kit sheets and shell
// dialogs. Opens a real menu with the current item ticked and positioned over
// the button (clamped to window bounds with scrolling for long lists), supports
// Up/Down/Home/End arrows, type-to-select, Return/Space to commit, Escape/Cmd+.
// and click-outside to close with no change, and restores focus to the button.
Rectangle {
    id: button

    // Accepts ["A", "B"] OR [{ text/label, value/key, swatch?, enabled?, separator? }].
    property var items: []
    property var current
    property bool dark: Theme.dark
    property bool small: false
    property bool activeControls: true
    property bool centerText: false
    property bool showSwatch: false
    property real textInset: small ? 8 : 12
    property real fontSize: small ? 12 : 13
    property int fontWeight: Font.Normal
    property string accessibleLabel: ""
    property color fillColor: dark ? "#3b3a3a" : "#efefef"
    property color pressedColor: dark ? "#4a4949" : "#dfdfdf"
    property color disabledFillColor: dark ? "#2f2f2f" : "#f7f7f7"
    property color inkColor: dark ? "#e5e5e5" : "#262626"
    property color disabledInkColor: dark ? "#6d6d6d" : "#a0a0a0"
    property color rimColor: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : "transparent"
    property real rimWidth: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
    property real menuMinWidth: 0
    property alias menuOpen: popup.visible
    property int highlightedIndex: -1

    signal chosen(var value)
    signal chosenIndex(int index, var value)

    readonly property var normalizedItems: {
        const src = (items && typeof items !== "string" && typeof items.length === "number") ? items : [];
        const out = [];
        for (let i = 0; i < src.length; ++i) {
            const raw = src[i];
            if (raw === null || raw === undefined) continue;
            if (typeof raw === "string" || typeof raw === "number") {
                const s = String(raw);
                out.push({ text: s, value: raw, swatch: "", enabled: true, separator: false });
            } else if (typeof raw === "object") {
                const sep = Boolean(raw.separator) || (raw.value === undefined && raw.key === undefined && !raw.text && !raw.label);
                const val = raw.value !== undefined ? raw.value : (raw.key !== undefined ? raw.key : (sep ? undefined : String(raw.text ?? raw.label ?? "")));
                const txt = String(raw.text ?? raw.label ?? (val !== undefined ? val : ""));
                out.push({
                    text: txt,
                    value: val,
                    swatch: String(raw.swatch ?? raw.hex ?? ""),
                    enabled: raw.enabled !== false && !sep,
                    separator: sep
                });
            }
        }
        return out;
    }

    readonly property int currentIndex: {
        const list = normalizedItems;
        for (let i = 0; i < list.length; ++i) {
            if (!list[i].separator && list[i].value === current)
                return i;
        }
        for (let i = 0; i < list.length; ++i) {
            if (!list[i].separator && String(list[i].value) === String(current))
                return i;
        }
        return -1;
    }

    readonly property var currentItem: currentIndex >= 0 && currentIndex < normalizedItems.length
        ? normalizedItems[currentIndex] : null
    readonly property string text: currentItem ? currentItem.text : (current !== undefined && current !== null ? String(current) : "")
    readonly property string currentSwatch: currentItem ? currentItem.swatch : ""

    implicitWidth: Math.max(60, label.implicitWidth + textInset + (showSwatch && currentSwatch !== "" ? 18 : 0) + (small ? 22 : 28))
    height: small ? 20 : 24
    radius: small ? 5 : 6
    color: !enabled ? disabledFillColor : (pressArea.pressed || popup.visible ? pressedColor : fillColor)
    border.width: rimWidth
    border.color: rimColor
    activeFocusOnTab: enabled
    Accessible.role: Accessible.ComboBox
    Accessible.name: accessibleLabel !== "" ? (accessibleLabel + ": " + text) : text

    Keys.onSpacePressed: (event) => { open(); event.accepted = true; }
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } open(); event.accepted = true; }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } open(); event.accepted = true; }
    Keys.onDownPressed: (event) => { open(); event.accepted = true; }
    Keys.onUpPressed: (event) => { open(); event.accepted = true; }

    Rectangle {
        visible: button.activeFocus
        anchors.fill: parent
        anchors.margins: -2
        radius: button.radius + 2
        color: "transparent"
        border.width: 2
        border.color: Theme.accent.bg
        z: 10
    }

    function isSelectable(i) {
        return i >= 0 && i < normalizedItems.length && !normalizedItems[i].separator && normalizedItems[i].enabled;
    }

    function firstSelectable() {
        for (let i = 0; i < normalizedItems.length; ++i)
            if (isSelectable(i)) return i;
        return -1;
    }

    function lastSelectable() {
        for (let i = normalizedItems.length - 1; i >= 0; --i)
            if (isSelectable(i)) return i;
        return -1;
    }

    function stepHighlight(delta) {
        const n = normalizedItems.length;
        if (n <= 0) return;
        let idx = highlightedIndex < 0 ? (delta > 0 ? -1 : n) : highlightedIndex;
        for (let k = 0; k < n; ++k) {
            idx = (idx + delta + n) % n;
            if (isSelectable(idx)) {
                highlightedIndex = idx;
                ensureHighlightedVisible();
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
        const list = normalizedItems;
        const n = list.length;
        if (n <= 0) return;
        const start = (_typeBuf.length === 1 && highlightedIndex >= 0) ? (highlightedIndex + 1) : 0;
        for (let k = 0; k < n; ++k) {
            const idx = (start + k) % n;
            if (isSelectable(idx) && list[idx].text.toLowerCase().startsWith(_typeBuf)) {
                highlightedIndex = idx;
                ensureHighlightedVisible();
                return;
            }
        }
        // Fallback: single-char restart if multi-char prefix missed
        if (_typeBuf.length > 1) {
            _typeBuf = lower;
            for (let k = 0; k < n; ++k) {
                const idx = ((highlightedIndex >= 0 ? highlightedIndex + 1 : 0) + k) % n;
                if (isSelectable(idx) && list[idx].text.toLowerCase().startsWith(lower)) {
                    highlightedIndex = idx;
                    ensureHighlightedVisible();
                    return;
                }
            }
        }
    }

    function ensureHighlightedVisible() {
        if (highlightedIndex < 0) return;
        const rowTop = rowOffset(highlightedIndex);
        const rowH = normalizedItems[highlightedIndex]?.separator ? 9 : 22;
        if (rowTop < menuFlick.contentY)
            menuFlick.contentY = rowTop;
        else if (rowTop + rowH > menuFlick.contentY + menuFlick.height)
            menuFlick.contentY = Math.max(0, rowTop + rowH - menuFlick.height);
    }

    function rowOffset(targetIdx) {
        let yOff = 0;
        const list = normalizedItems;
        const end = Math.min(targetIdx, list.length);
        for (let i = 0; i < end; ++i)
            yOff += list[i].separator ? 9 : 22;
        return yOff;
    }

    function totalRowsHeight() {
        return rowOffset(normalizedItems.length);
    }

    TextMetrics {
        id: measureText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
    }

    function estimatedMenuWidth() {
        let maxW = 0;
        const list = normalizedItems;
        for (let i = 0; i < list.length; ++i) {
            if (list[i].separator) continue;
            measureText.text = list[i].text;
            const extra = list[i].swatch !== "" ? 56 : 40;
            const w = Math.ceil(measureText.advanceWidth) + extra;
            if (w > maxW) maxW = w;
        }
        return maxW;
    }

    function open() {
        if (!button.enabled || normalizedItems.length === 0)
            return;
        if (popup.visible) {
            popup.close();
            return;
        }
        const ov = Controls.Overlay.overlay || (button.Window.window ? button.Window.window.contentItem : button.parent);
        if (!ov) return;
        popup.parent = ov;
        const pt = button.mapToItem(ov, 0, 0);
        const cur = currentIndex >= 0 ? currentIndex : firstSelectable();
        highlightedIndex = cur;
        _typeBuf = "";
        _typeAt = 0;

        const maxMenuH = Math.max(88, ov.height - 16);
        const contentH = totalRowsHeight();
        const pad = 5;
        const menuH = Math.min(maxMenuH, contentH + pad * 2);
        const menuW = Math.min(Math.max(120, ov.width - 16), Math.max(button.width + 20, menuMinWidth, estimatedMenuWidth() + pad * 2, menuRows.implicitWidth + pad * 2));

        // Position so the checked row's label lands directly over the button's label.
        const above = cur >= 0 ? rowOffset(cur) : 0;
        const rawX = Theme.isRtl ? (pt.x + button.width - menuW + 16) : (pt.x - 16);
        const rawY = pt.y + (button.height - 22) / 2 - pad - above;
        popup.width = menuW;
        popup.height = menuH;
        popup.x = Math.max(6, Math.min(Math.max(6, ov.width - menuW - 6), rawX));
        popup.y = Math.max(6, Math.min(Math.max(6, ov.height - menuH - 6), rawY));
        popup.open();
        ensureHighlightedVisible();
    }

    function close() {
        if (popup.visible)
            popup.close();
    }

    function commitIndex(idx) {
        if (!isSelectable(idx)) return;
        const val = normalizedItems[idx].value;
        popup.close();
        chosen(val);
        chosenIndex(idx, val);
    }

    // Active focus ring
    Rectangle {
        visible: button.activeFocus && !popup.visible
        anchors.fill: parent
        anchors.margins: -3
        radius: button.radius + 3
        color: "transparent"
        border.width: 2.5
        border.color: Theme.accentName === "blue"
            ? (button.dark ? "#286d9b" : "#97b7fb")
            : Qt.alpha(Theme.accent.bg, button.dark ? 0.55 : 0.42)
    }

    // Optional color swatch dot inside button
    Rectangle {
        visible: button.showSwatch && button.currentSwatch !== ""
        anchors.left: parent.left
        anchors.leftMargin: button.textInset
        anchors.verticalCenter: parent.verticalCenter
        width: 11; height: 11; radius: 5.5
        color: button.currentSwatch !== "" ? button.currentSwatch : "transparent"
        border.width: 0.5
        border.color: Qt.rgba(0, 0, 0, 0.2)
    }

    Text {
        id: label
        anchors.left: parent.left
        anchors.leftMargin: button.centerText ? 4 : (button.textInset + (button.showSwatch && button.currentSwatch !== "" ? 17 : 0))
        anchors.right: parent.right
        anchors.rightMargin: button.small ? 18 : 24
        horizontalAlignment: button.centerText ? Text.AlignHCenter : Text.AlignLeft
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 0.5
        elide: Text.ElideRight
        text: button.text
        textFormat: Text.PlainText
        color: button.enabled ? button.inkColor : button.disabledInkColor
        font.family: Theme.uiFont
        font.pixelSize: button.fontSize
        font.weight: button.fontWeight
        font.letterSpacing: Theme.trackingFor(button.fontSize, text)
        font.variableAxes: ({ opsz: button.fontSize })
        renderType: Text.NativeRendering
    }

    Shape {
        anchors.right: parent.right
        anchors.rightMargin: button.small ? 5 : 7
        y: (button.height - (button.small ? 10 : 12)) / 2
        width: button.small ? 10 : 12
        height: button.small ? 10 : 12
        opacity: button.enabled ? 1 : 0.45
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: button.enabled ? button.inkColor : button.disabledInkColor
            strokeWidth: button.small ? 1.35 : 1.5
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg {
                path: button.small
                    ? "M2.5 3.9L5.0 1.6l2.5 2.3M2.5 6.3L5.0 8.6l2.5-2.3"
                    : "M3.2 4.5L6 1.7l2.8 2.8M3.2 7.5L6 10.3l2.8-2.8"
            }
        }
    }

    MouseArea {
        id: pressArea
        anchors.fill: parent
        enabled: button.enabled
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: button.open()
    }

    Controls.Popup {
        id: popup
        objectName: button.objectName !== "" ? (button.objectName + "_menu") : "ambrosiaPopupMenu"
        padding: 5
        modal: false
        focus: true
        closePolicy: Controls.Popup.CloseOnEscape | Controls.Popup.CloseOnPressOutside

        onOpened: {
            const w = button.Window.window;
            if (w && w.menusOpen !== undefined) w.menusOpen++;
            menuKeyScope.forceActiveFocus();
        }
        onClosed: {
            const w = button.Window.window;
            if (w && w.menusOpen !== undefined) w.menusOpen = Math.max(0, w.menusOpen - 1);
            if (button.visible && button.enabled)
                button.forceActiveFocus();
        }

        background: Rectangle {
            radius: 10
            color: button.dark ? "#2c2b2a" : "#f7f7f7"
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1.5 : 1
            border.color: (Theme.increaseContrast || Theme.showBorders)
                ? (button.dark ? "#9a9a9a" : "#444444")
                : (button.dark ? "#474645" : "#d4d4d4")
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "black"
                shadowOpacity: button.dark ? 0.5 : 0.22
                shadowBlur: 0.75
                shadowVerticalOffset: 6
                blurMax: 24
            }
        }

        contentItem: FocusScope {
            id: menuKeyScope
            LayoutMirroring.enabled: Theme.isRtl
            LayoutMirroring.childrenInherit: true
            focus: true
            Keys.onUpPressed: (event) => { button.stepHighlight(-1); event.accepted = true; }
            Keys.onDownPressed: (event) => { button.stepHighlight(1); event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } button.commitIndex(button.highlightedIndex); event.accepted = true; }
            Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } button.commitIndex(button.highlightedIndex); event.accepted = true; }
            Keys.onSpacePressed: (event) => { button.commitIndex(button.highlightedIndex); event.accepted = true; }
            Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } popup.close(); event.accepted = true; }
            Keys.onPressed: (event) => {
                const cmd = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
                if (cmd && event.key === Qt.Key_Period) {
                    popup.close();
                    event.accepted = true;
                    return;
                }
                if (event.key === Qt.Key_Home) {
                    button.highlightedIndex = button.firstSelectable();
                    button.ensureHighlightedVisible();
                    event.accepted = true;
                    return;
                }
                if (event.key === Qt.Key_End) {
                    button.highlightedIndex = button.lastSelectable();
                    button.ensureHighlightedVisible();
                    event.accepted = true;
                    return;
                }
                if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier)) === 0
                    && event.text && event.text.length === 1 && event.text.charCodeAt(0) >= 32) {
                    button.typeAhead(event.text);
                    event.accepted = true;
                }
            }

            Flickable {
                id: menuFlick
                anchors.fill: parent
                contentWidth: width
                contentHeight: menuRows.implicitHeight
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                Column {
                    id: menuRows
                    width: menuFlick.width
                    spacing: 0

                    Repeater {
                        model: button.normalizedItems
                        delegate: Item {
                            id: rowItem
                            required property int index
                            required property var modelData
                            readonly property bool isSep: modelData.separator
                            readonly property bool isCur: !isSep && index === button.currentIndex
                            readonly property bool isLit: !isSep && modelData.enabled && index === button.highlightedIndex
                            objectName: button.objectName !== "" ? (button.objectName + "_item_" + index) : ("popupItem_" + index)
                            width: menuRows.width
                            height: isSep ? 9 : 22
                            implicitWidth: isSep ? 60 : (itemText.implicitWidth + (modelData.swatch !== "" ? 56 : 40))

                            // Separator
                            Rectangle {
                                visible: rowItem.isSep
                                anchors.verticalCenter: parent.verticalCenter
                                x: 10; width: parent.width - 20; height: 1
                                color: button.dark ? "#464544" : "#dcdcdc"
                            }

                            // Highlight pill
                            Rectangle {
                                visible: rowItem.isLit
                                anchors.fill: parent
                                radius: 5
                                color: Theme.accentName === "blue" ? "#017aff" : Theme.accent.bg
                            }

                            // Checkmark for currently selected item
                            Shape {
                                visible: rowItem.isCur
                                anchors.left: parent.left
                                anchors.leftMargin: 7
                                anchors.verticalCenter: parent.verticalCenter
                                width: 11; height: 10
                                preferredRendererType: Shape.CurveRenderer
                                ShapePath {
                                    strokeColor: rowItem.isLit ? "#ffffff" : (button.dark ? "#f0f0f0" : "#1d1d1f")
                                    strokeWidth: 1.7
                                    fillColor: "transparent"
                                    capStyle: ShapePath.RoundCap
                                    joinStyle: ShapePath.RoundJoin
                                    PathSvg { path: "M1.5 5.2L4.2 8.0L9.5 2.0" }
                                }
                            }

                            // Optional swatch dot
                            Rectangle {
                                visible: !rowItem.isSep && rowItem.modelData.swatch !== ""
                                anchors.left: parent.left
                                anchors.leftMargin: 22
                                anchors.verticalCenter: parent.verticalCenter
                                width: 10; height: 10; radius: 5
                                color: rowItem.modelData.swatch !== "" ? rowItem.modelData.swatch : "transparent"
                                border.width: 0.5
                                border.color: Qt.rgba(0, 0, 0, 0.22)
                            }

                            Text {
                                id: itemText
                                visible: !rowItem.isSep
                                anchors.left: parent.left
                                anchors.leftMargin: rowItem.modelData.swatch !== "" ? 38 : 22
                                anchors.right: parent.right
                                anchors.rightMargin: 10
                                horizontalAlignment: Text.AlignLeft
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                text: rowItem.modelData.text
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont
                                font.pixelSize: 13
                                font.weight: Font.Normal
                                font.letterSpacing: Theme.trackingFor(13, text)
                                color: !rowItem.modelData.enabled
                                    ? button.disabledInkColor
                                    : (rowItem.isLit ? "#ffffff" : (button.dark ? "#f0f0f0" : "#1d1d1f"))
                                renderType: Text.NativeRendering
                            }

                            MouseArea {
                                visible: !rowItem.isSep
                                anchors.fill: parent
                                hoverEnabled: true
                                enabled: rowItem.modelData.enabled
                                onEntered: button.highlightedIndex = rowItem.index
                                onClicked: button.commitIndex(rowItem.index)
                            }
                        }
                    }
                }
            }
        }
    }
}
