import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Qt.labs.platform as Platform
import Ambrosia
import FontBook
import "fontbook.mjs" as Book

// File ▸ New Smart Collection… (⌥⌘N) / Edit Smart Collection… sheet,
// pixel-matched to macOS 27.3 Golden Gate Font Book (650×400 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property var window
    property bool dark: Look.dark
    property string editingId: ""
    property string collectionName: qsTr("Unnamed Collection")
    property string matchMode: "all"
    // Mirror of rulesModel for external inspection/tests without driving the Repeater.
    property var rules: [{ field: "family", op: "is", value: "" }]

    signal saved(string id, string name, string match, var rules)

    ListModel {
        id: rulesModel
    }

    function syncRulesSnapshot() {
        const out = [];
        for (let i = 0; i < rulesModel.count; ++i) {
            const row = rulesModel.get(i);
            out.push({ field: row.field, op: row.op, value: row.value });
        }
        rules = out;
    }

    function loadRules(list) {
        rulesModel.clear();
        const src = (Array.isArray(list) && list.length > 0)
            ? list
            : [{ field: "family", op: "is", value: "" }];
        for (let i = 0; i < src.length; ++i) {
            const r = src[i] || {};
            rulesModel.append({
                field: String(r.field || "family"),
                op: String(r.op || "is"),
                value: String(r.value ?? ""),
            });
        }
        syncRulesSnapshot();
    }

    function openNew() {
        editingId = "";
        collectionName = qsTr("Unnamed Collection");
        matchMode = "all";
        loadRules([{ field: "family", op: "is", value: "" }]);
        visible = true;
        nameInput.forceActiveFocus();
        nameInput.selectAll();
    }

    function openEdit(sc) {
        if (!sc)
            return;
        editingId = sc.id || "";
        collectionName = sc.name || qsTr("Unnamed Collection");
        matchMode = sc.match === "any" ? "any" : "all";
        const initial = (sc.rules && sc.rules.length > 0)
            ? sc.rules.map(r => ({ field: r.field || "family", op: r.op || "is", value: r.value || "" }))
            : [{ field: "family", op: "is", value: "" }];
        loadRules(initial);
        visible = true;
        nameInput.forceActiveFocus();
        nameInput.selectAll();
    }

    function dismiss() {
        visible = false;
        if (window && window.takeKeys)
            window.takeKeys();
    }

    // Mutate ListModel in place so the Repeater never destroys/recreates the
    // focused TextInput delegate on keystrokes.
    function updateRule(idx, patch) {
        if (idx < 0 || idx >= rulesModel.count || !patch)
            return;
        if (patch.field !== undefined)
            rulesModel.setProperty(idx, "field", String(patch.field));
        if (patch.op !== undefined)
            rulesModel.setProperty(idx, "op", String(patch.op));
        if (patch.value !== undefined)
            rulesModel.setProperty(idx, "value", String(patch.value));
        syncRulesSnapshot();
    }

    function addRuleAfter(idx) {
        const at = Math.max(0, Math.min(rulesModel.count, idx + 1));
        rulesModel.insert(at, { field: "family", op: "is", value: "" });
        syncRulesSnapshot();
    }

    function removeRuleAt(idx) {
        if (rulesModel.count <= 1 || idx < 0 || idx >= rulesModel.count)
            return;
        rulesModel.remove(idx);
        syncRulesSnapshot();
    }

    function submit() {
        const clean = collectionName.trim() || qsTr("Unnamed Collection");
        const payload = [];
        for (let i = 0; i < rulesModel.count; ++i) {
            const r = rulesModel.get(i);
            payload.push({ field: r.field, op: r.op, value: String(r.value ?? "").trim() });
        }
        const id = editingId;
        const mode = matchMode;
        saved(id, clean, mode, payload);
    }

    Component.onCompleted: {
        if (rulesModel.count === 0)
            loadRules(rules);
    }

    readonly property color cardBg: dark ? "#292424" : "#ffffff"
    readonly property color rowBg: dark ? "#2d2c2b" : "#ffffff"
    readonly property color boxBorder: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#413f3f" : "#e9e9e9")
    readonly property color rowSepTop: dark ? "#413f40" : "#f0f0f0"
    readonly property color rowSep: dark ? "#51504e" : "#dddddd"
    readonly property color controlFill: dark ? "#4b4949" : "#ececec"
    readonly property color controlPress: dark ? "#5a5858" : "#dcdcdc"
    readonly property color fieldBg: dark ? "#191919" : "#ffffff"
    readonly property color fieldBorder: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#3f3d3d" : "#e6e6e6")
    readonly property color focusRing: Theme.accentName === "blue"
        ? (dark ? "#276c9b" : "#97b7fb")
        : Qt.alpha(Theme.accent.bg, dark ? 0.55 : 0.42)
    readonly property color inkPrimary: dark ? "#e2e1e1" : "#262626"
    readonly property color inkRow: dark ? "#e5e5e5" : "#2c2c2c"

    anchors.fill: parent
    visible: false
    z: 60

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#4a000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 650
        height: 400
        radius: 14
        color: sheet.cardBg
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (sheet.dark ? "#92908e" : "#6e6e6e")
            : (sheet.dark ? "#454242" : "#d8d8d8")
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.5 : 0.24
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 44
        }

        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

        // Top row: "Collection name:" + focused text input
        Label {
            id: nameLbl
            anchors.left: parent.left
            anchors.leftMargin: 16
            y: 19.5
            text: qsTr("Collection name:")
            textFormat: Text.PlainText
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            color: sheet.inkPrimary
        }

        Rectangle {
            id: nameBox
            anchors.left: nameLbl.right
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 16.5
            y: 15.5
            height: 24
            radius: 5.5
            color: sheet.dark ? "#191818" : "#ffffff"
            border.width: 1
            border.color: nameInput.activeFocus ? "transparent" : sheet.fieldBorder

            Rectangle {
                visible: nameInput.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: parent.radius + 3
                color: "transparent"
                border.width: 3
                border.color: sheet.focusRing
            }

            TextInput {
                id: nameInput
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                text: sheet.collectionName
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, sheet.dark)
                color: sheet.dark ? "#fbfbfb" : "#111111"
                selectionColor: sheet.dark ? "#3f638b" : "#b3d7ff"
                selectedTextColor: sheet.dark ? "#ffffff" : "#111111"
                selectByMouse: true
                renderType: Text.NativeRendering
                onTextEdited: sheet.collectionName = text
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            nameInput.forceActiveFocus();
                            nameCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: nameCtxMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: nameInput.canUndo; onTriggered: { nameInput.undo(); sheet.collectionName = nameInput.text; } }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: nameInput.canRedo; onTriggered: { nameInput.redo(); sheet.collectionName = nameInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: nameInput.selectedText.length > 0; onTriggered: { nameInput.cut(); sheet.collectionName = nameInput.text; } }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: nameInput.canPaste; onTriggered: { nameInput.paste(); sheet.collectionName = nameInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: nameInput.text.length > 0; onTriggered: nameInput.selectAll() }
                }
            }
        }

        // Bordered NSRuleEditor well (x=15.5..634, y=55..343.5)
        Rectangle {
            id: ruleBox
            anchors.left: parent.left
            anchors.leftMargin: 15.5
            y: 55
            width: 618.5
            height: 288.5
            color: sheet.cardBg
            border.width: 1
            border.color: sheet.boxBorder
            clip: true

            // Compound header row (Row 0, height 40 pt)
            Rectangle {
                id: matchRow
                anchors.left: parent.left
                anchors.leftMargin: 1
                anchors.right: parent.right
                anchors.rightMargin: 1
                y: 1
                height: 39.5
                color: sheet.rowBg

                PrefPopup {
                    id: matchPop
                    anchors.left: parent.left
                    anchors.leftMargin: 6.5
                    y: 9.5
                    width: 74
                    small: true
                    dark: sheet.dark
                    color: sheet.controlFill
                    textInset: 9
                    items: [{ text: qsTr("All"), value: "all" }, { text: qsTr("Any"), value: "any" }]
                    current: sheet.matchMode
                    onChosen: (v) => sheet.matchMode = v
                }

                Label {
                    anchors.left: matchPop.right
                    anchors.leftMargin: 8
                    y: 12.5
                    text: qsTr("of the following are true")
                    textFormat: Text.PlainText
                    font.pixelSize: 11
                    font.weight: 400
                    font.letterSpacing: Theme.trackingFor(11, text)
                    font.variableAxes: Theme.axesFor(11, sheet.dark)
                    color: sheet.inkRow
                }

                // Right-aligned [ + ] button on Row 0 (adds a new criterion at end)
                Rectangle {
                    id: topAddBtn
                    anchors.right: parent.right
                    anchors.rightMargin: 9
                    y: 9.5
                    width: 32
                    height: 20
                    radius: 5
                    color: topAddTap.pressed ? sheet.controlPress : sheet.controlFill
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Add condition")
                    Keys.onSpacePressed: sheet.addRuleAfter(rulesModel.count - 1)
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.addRuleAfter(rulesModel.count - 1); }
                    Shape {
                        anchors.centerIn: parent
                        width: 10
                        height: 10
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeColor: sheet.dark ? "#e5e5e5" : "#444444"
                            strokeWidth: 1.15
                            fillColor: "transparent"
                            capStyle: ShapePath.RoundCap
                            startX: 5; startY: 1.5
                            PathLine { x: 5; y: 8.5 }
                        }
                        ShapePath {
                            strokeColor: sheet.dark ? "#e5e5e5" : "#444444"
                            strokeWidth: 1.15
                            fillColor: "transparent"
                            capStyle: ShapePath.RoundCap
                            startX: 1.5; startY: 5
                            PathLine { x: 8.5; y: 5 }
                        }
                    }
                    MouseArea {
                        id: topAddTap
                        anchors.fill: parent
                        onClicked: sheet.addRuleAfter(rulesModel.count - 1)
                    }
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 0.5
                    height: 0.5
                    color: sheet.rowSepTop
                }
                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 0.5
                    color: sheet.rowSep
                }
            }

            // Scrollable criterion rows inside the bordered well
            Flickable {
                anchors.left: parent.left
                anchors.leftMargin: 1
                anchors.right: parent.right
                anchors.rightMargin: 1
                y: matchRow.y + matchRow.height
                height: parent.height - y - 1
                contentWidth: width
                contentHeight: rowsCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: rowsCol
                    width: parent.width
                    spacing: 0

                    Repeater {
                        model: rulesModel
                        delegate: Rectangle {
                            id: ruleRow
                            required property int index
                            required property string field
                            required property string op
                            required property string value

                            width: rowsCol.width
                            height: 40
                            color: sheet.rowBg

                            PrefPopup {
                                id: fieldPop
                                anchors.left: parent.left
                                anchors.leftMargin: 36.5
                                y: 10
                                width: 119
                                small: true
                                dark: sheet.dark
                                color: sheet.controlFill
                                textInset: 9.5
                                items: Book.smartFields.map(it => {
                                    let lbl = it.text;
                                    switch (it.text) {
                                    case "Family name": lbl = qsTr("Family name"); break;
                                    case "Style name": lbl = qsTr("Style name"); break;
                                    case "Format": lbl = qsTr("Format"); break;
                                    case "Language": lbl = qsTr("Language"); break;
                                    case "Script": lbl = qsTr("Script"); break;
                                    case "Design style": lbl = qsTr("Design style"); break;
                                    }
                                    return { text: lbl, value: it.value };
                                })
                                current: ruleRow.field
                                onChosen: (v) => sheet.updateRule(ruleRow.index, { field: v })
                            }

                            PrefPopup {
                                id: opPop
                                anchors.left: fieldPop.right
                                anchors.leftMargin: 6
                                y: 10
                                width: Math.max(69, implicitWidth - 18)
                                small: true
                                dark: sheet.dark
                                color: sheet.controlFill
                                textInset: 9.5
                                items: Book.smartOps.map(it => {
                                    let lbl = it.text;
                                    switch (it.text) {
                                    case "contains": lbl = qsTr("contains"); break;
                                    case "does not contain": lbl = qsTr("does not contain"); break;
                                    case "is": lbl = qsTr("is"); break;
                                    case "is not": lbl = qsTr("is not"); break;
                                    case "begins with": lbl = qsTr("begins with"); break;
                                    case "ends with": lbl = qsTr("ends with"); break;
                                    }
                                    return { text: lbl, value: it.value };
                                })
                                current: ruleRow.op
                                onChosen: (v) => sheet.updateRule(ruleRow.index, { op: v })
                            }

                            Rectangle {
                                id: valBox
                                anchors.left: opPop.right
                                anchors.leftMargin: 5.5
                                anchors.right: rowRemoveBtn.visible ? rowRemoveBtn.left : rowAddBtn.left
                                anchors.rightMargin: 12
                                y: 10
                                height: 20
                                radius: 5
                                color: sheet.fieldBg
                                border.width: 1
                                border.color: valInput.activeFocus ? "transparent" : sheet.fieldBorder

                                Rectangle {
                                    visible: valInput.activeFocus
                                    anchors.fill: parent
                                    anchors.margins: -3
                                    radius: parent.radius + 3
                                    color: "transparent"
                                    border.width: 3
                                    border.color: sheet.focusRing
                                }

                                TextInput {
                                    id: valInput
                                    anchors.fill: parent
                                    anchors.leftMargin: 6
                                    anchors.rightMargin: 6
                                    verticalAlignment: TextInput.AlignVCenter
                                    clip: true
                                    text: ruleRow.value
                                    font.family: Theme.uiFont
                                    font.pixelSize: 11
                                    font.letterSpacing: Theme.trackingFor(11, text)
                                    font.variableAxes: Theme.axesFor(11, sheet.dark)
                                    color: sheet.dark ? "#e1e1e1" : "#262626"
                                    selectionColor: sheet.dark ? "#3f638b" : "#b3d7ff"
                                    selectedTextColor: sheet.dark ? "#ffffff" : "#111111"
                                    selectByMouse: true
                                    renderType: Text.NativeRendering
                                    onTextEdited: sheet.updateRule(ruleRow.index, { value: text })
                                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                                    Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                                    MouseArea {
                                        anchors.fill: parent
                                        acceptedButtons: Qt.RightButton
                                        onPressed: (mouse) => {
                                            if (mouse.button === Qt.RightButton) {
                                                valInput.forceActiveFocus();
                                                valCtxMenu.open();
                                            }
                                        }
                                    }
                                    Platform.Menu {
                                        id: valCtxMenu
                                        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                                        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                                        Platform.MenuItem { text: qsTr("Undo"); enabled: valInput.canUndo; onTriggered: { valInput.undo(); sheet.updateRule(ruleRow.index, { value: valInput.text }); } }
                                        Platform.MenuItem { text: qsTr("Redo"); enabled: valInput.canRedo; onTriggered: { valInput.redo(); sheet.updateRule(ruleRow.index, { value: valInput.text }); } }
                                        Platform.MenuSeparator {}
                                        Platform.MenuItem { text: qsTr("Cut"); enabled: valInput.selectedText.length > 0; onTriggered: { valInput.cut(); sheet.updateRule(ruleRow.index, { value: valInput.text }); } }
                                        Platform.MenuItem { text: qsTr("Copy"); enabled: valInput.selectedText.length > 0; onTriggered: valInput.copy() }
                                        Platform.MenuItem { text: qsTr("Paste"); enabled: valInput.canPaste; onTriggered: { valInput.paste(); sheet.updateRule(ruleRow.index, { value: valInput.text }); } }
                                        Platform.MenuSeparator {}
                                        Platform.MenuItem { text: qsTr("Select All"); enabled: valInput.text.length > 0; onTriggered: valInput.selectAll() }
                                    }
                                }
                            }

                            // [ − ] button (shown when more than one criterion exists)
                            Rectangle {
                                id: rowRemoveBtn
                                visible: rulesModel.count > 1
                                anchors.right: rowAddBtn.left
                                anchors.rightMargin: 6
                                y: 10
                                width: 32
                                height: 20
                                radius: 5
                                color: rmTap.pressed ? sheet.controlPress : sheet.controlFill
                                activeFocusOnTab: visible
                                Accessible.role: Accessible.Button
                                Accessible.name: qsTr("Remove condition")
                                Keys.onSpacePressed: sheet.removeRuleAt(ruleRow.index)
                                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.removeRuleAt(ruleRow.index); }
                                Shape {
                                    anchors.centerIn: parent
                                    width: 10
                                    height: 10
                                    preferredRendererType: Shape.CurveRenderer
                                    ShapePath {
                                        strokeColor: sheet.dark ? "#e5e5e5" : "#444444"
                                        strokeWidth: 1.15
                                        fillColor: "transparent"
                                        capStyle: ShapePath.RoundCap
                                        startX: 1; startY: 5
                                        PathLine { x: 9; y: 5 }
                                    }
                                }
                                MouseArea {
                                    id: rmTap
                                    anchors.fill: parent
                                    onClicked: sheet.removeRuleAt(ruleRow.index)
                                }
                            }

                            // [ + ] button
                            Rectangle {
                                id: rowAddBtn
                                anchors.right: parent.right
                                anchors.rightMargin: 9
                                y: 10
                                width: 32
                                height: 20
                                radius: 5
                                color: addTap.pressed ? sheet.controlPress : sheet.controlFill
                                activeFocusOnTab: true
                                Accessible.role: Accessible.Button
                                Accessible.name: qsTr("Add condition")
                                Keys.onSpacePressed: sheet.addRuleAfter(ruleRow.index)
                                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.addRuleAfter(ruleRow.index); }
                                Shape {
                                    anchors.centerIn: parent
                                    width: 10
                                    height: 10
                                    preferredRendererType: Shape.CurveRenderer
                                    ShapePath {
                                        strokeColor: sheet.dark ? "#e5e5e5" : "#444444"
                                        strokeWidth: 1.15
                                        fillColor: "transparent"
                                        capStyle: ShapePath.RoundCap
                                        startX: 5; startY: 1.5
                                        PathLine { x: 5; y: 8.5 }
                                    }
                                    ShapePath {
                                        strokeColor: sheet.dark ? "#e5e5e5" : "#444444"
                                        strokeWidth: 1.15
                                        fillColor: "transparent"
                                        capStyle: ShapePath.RoundCap
                                        startX: 1.5; startY: 5
                                        PathLine { x: 8.5; y: 5 }
                                    }
                                }
                                MouseArea {
                                    id: addTap
                                    anchors.fill: parent
                                    onClicked: sheet.addRuleAfter(ruleRow.index)
                                }
                            }

                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 0.5
                                height: 0.5
                                color: sheet.rowSepTop
                            }
                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: 0.5
                                color: sheet.rowSep
                            }
                        }
                    }
                }
            }
        }

        // Bottom buttons: Cancel (98×24) and OK (94×24)
        PushButton {
            anchors.right: okBtn.left
            anchors.rightMargin: 8
            y: 359.5
            width: 98
            height: 24
            text: qsTr("Cancel")
            onSheet: true
            onClicked: sheet.dismiss()
        }
        PushButton {
            id: okBtn
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: 359.5
            width: 94
            height: 24
            text: qsTr("OK")
            primary: true
            onClicked: sheet.submit()
        }
    }

    FocusTrap {
        target: card
        active: sheet.visible
        initialFocus: nameInput
        selectInitialText: true
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: sheet.dismiss()
    }
}
