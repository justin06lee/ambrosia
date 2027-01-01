import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// File ▸ New Smart Album… (⌥⌘N), pixel-matched to macOS 27.3 Photos'
// IPXSmartAlbumEditorView.nib (634×145 pt base sheet expanding with live
// predicate rows).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    objectName: "photosSmartAlbumSheet"

    implicitWidth: 634
    implicitHeight: sheetHeight
    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool showRules: true
    property bool matchNib: false
    property alias cardItem: card

    property string editingId: ""
    property string albumName: ""
    property string matchMode: "all" // "all" | "any"
    property var rules: [{ field: "Photo", op: "is", value: "favorite" }]
    property bool _syncingSnapshot: false
    property int _openPopups: 0

    ListModel {
        id: rulesModel
    }

    function syncRulesSnapshot() {
        const out = [];
        for (let i = 0; i < rulesModel.count; ++i) {
            const r = rulesModel.get(i);
            out.push({ field: r.field, op: r.op, value: r.value });
        }
        _syncingSnapshot = true;
        rules = out;
        _syncingSnapshot = false;
    }

    function loadRules(list) {
        rulesModel.clear();
        const src = Array.isArray(list) && list.length > 0 ? list : [{ field: "Photo", op: "is", value: "favorite" }];
        for (let i = 0; i < src.length; ++i) {
            const r = src[i] || {};
            rulesModel.append({
                field: String(r.field || "Photo"),
                op: String(r.op || "is"),
                value: String(r.value ?? ""),
            });
        }
        syncRulesSnapshot();
    }

    onRulesChanged: {
        if (!_syncingSnapshot)
            loadRules(rules);
    }

    Component.onCompleted: {
        if (rulesModel.count === 0)
            loadRules(rules);
    }

    readonly property var fieldChoices: [
        { text: qsTr("Photo"), value: "Photo" },
        { text: qsTr("Keyword"), value: "Keyword" },
        { text: qsTr("Title"), value: "Title" },
        { text: qsTr("Filename"), value: "Filename" },
        { text: qsTr("Date Captured"), value: "Date Captured" },
        { text: qsTr("Camera Model"), value: "Camera Model" },
        { text: qsTr("Aperture"), value: "Aperture" },
        { text: qsTr("ISO"), value: "ISO" }
    ]
    readonly property var opChoices: [
        { text: qsTr("is"), value: "is" },
        { text: qsTr("is not"), value: "is not" },
        { text: qsTr("contains"), value: "contains" },
        { text: qsTr("does not contain"), value: "does not contain" },
        { text: qsTr("begins with"), value: "begins with" },
        { text: qsTr("ends with"), value: "ends with" }
    ]

    readonly property int extraHeight: showRules ? (Math.max(1, rulesModel.count) * 32 + 8) : 0
    readonly property int sheetHeight: 145 + extraHeight

    signal created(string name, string matchMode, var rules)
    signal updated(string id, string name, string matchMode, var rules)

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color boxFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#3f3e3e" : "#e0e0e0")
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open() {
        editingId = "";
        albumName = qsTr("Untitled Smart Album");
        nameInput.text = albumName;
        matchMode = "all";
        loadRules([{ field: "Photo", op: "is", value: "favorite" }]);
        visible = true;
        Qt.callLater(() => {
            nameInput.forceActiveFocus();
            nameInput.selectAll();
        });
    }

    function openEdit(album) {
        if (!album || !album.id)
            return;
        editingId = album.id;
        albumName = album.name || qsTr("Untitled Smart Album");
        nameInput.text = albumName;
        matchMode = album.matchMode === "any" ? "any" : "all";
        const src = Array.isArray(album.rules) && album.rules.length > 0 ? album.rules : [{ field: "Photo", op: "is", value: "favorite" }];
        loadRules(src);
        visible = true;
        Qt.callLater(() => {
            nameInput.forceActiveFocus();
            nameInput.selectAll();
        });
    }

    function dismiss() {
        visible = false;
    }

    function addRule(afterIndex) {
        const at = Math.max(0, Math.min(rulesModel.count, afterIndex + 1));
        rulesModel.insert(at, { field: "Keyword", op: "contains", value: "" });
        syncRulesSnapshot();
    }

    function removeRule(idx) {
        if (rulesModel.count <= 1 || idx < 0 || idx >= rulesModel.count) return;
        rulesModel.remove(idx);
        syncRulesSnapshot();
    }

    function setRuleField(idx, val) {
        if (idx < 0 || idx >= rulesModel.count) return;
        rulesModel.setProperty(idx, "field", String(val || "Photo"));
        syncRulesSnapshot();
    }

    function setRuleOp(idx, val) {
        if (idx < 0 || idx >= rulesModel.count) return;
        rulesModel.setProperty(idx, "op", String(val || "is"));
        syncRulesSnapshot();
    }

    function setRuleValue(idx, val) {
        if (idx < 0 || idx >= rulesModel.count) return;
        rulesModel.setProperty(idx, "value", String(val ?? ""));
        syncRulesSnapshot();
    }

    function submit() {
        const nm = nameInput.text.trim() || qsTr("Untitled Smart Album");
        const r = [];
        for (let i = 0; i < rulesModel.count; ++i) {
            const it = rulesModel.get(i);
            r.push({ field: String(it.field || "Photo"), op: String(it.op || "is"), value: String(it.value ?? "") });
        }
        const m = matchMode;
        const editId = editingId;
        dismiss();
        if (editId !== "")
            updated(editId, nm, m, r);
        else
            created(nm, m, r);
    }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        visible: !sheet.matchNib
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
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
        width: 634
        height: sheet.sheetHeight
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // Row 1: Smart Album Name
        Text {
            id: smartAlbumNameLabel
            anchors.left: parent.left; anchors.leftMargin: 20
            y: 16.5; height: 24
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Smart Album Name:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: Math.max(148, smartAlbumNameLabel.implicitWidth + 28)
            y: 16; width: Math.min(349, parent.width - anchors.leftMargin - 20); height: 24; radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: nameInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: nameInput
                anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                text: sheet.albumName
                onTextEdited: sheet.albumName = text
                font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
                color: sheet.headingInk
                selectionColor: Theme.textHighlight; selectedTextColor: sheet.headingInk
                selectByMouse: true
                clip: true
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            nameInput.forceActiveFocus();
                            saNameCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: saNameCtxMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: nameInput.canUndo; onTriggered: { nameInput.undo(); sheet.albumName = nameInput.text; } }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: nameInput.canRedo; onTriggered: { nameInput.redo(); sheet.albumName = nameInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: nameInput.selectedText.length > 0; onTriggered: { nameInput.cut(); sheet.albumName = nameInput.text; } }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: nameInput.canPaste; onTriggered: { nameInput.paste(); sheet.albumName = nameInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: nameInput.text.length > 0; onTriggered: nameInput.selectAll() }
                }
            }
        }

        // Row 2: Match condition label (or real [all|any] PopupButton when multiple rules exist)
        Text {
            visible: !(sheet.showRules && rulesModel.count > 1)
            anchors.left: parent.left; anchors.leftMargin: 20
            y: 48.5; width: 340
            text: qsTr("Match the following condition:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Row {
            visible: sheet.showRules && rulesModel.count > 1
            anchors.left: parent.left; anchors.leftMargin: 20
            y: 45; spacing: 6
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Match")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.headingInk
                renderType: Text.NativeRendering
            }
            PopupButton {
                objectName: "photosSmartMatchPopup"
                width: 64; height: 22; small: true; radius: 6
                anchors.verticalCenter: parent.verticalCenter
                dark: sheet.dark
                fillColor: sheet.ctrlFill
                pressedColor: sheet.ctrlPressed
                inkColor: sheet.labelInk
                accessibleLabel: qsTr("Match mode")
                items: [
                    { text: qsTr("all"), value: "all" },
                    { text: qsTr("any"), value: "any" }
                ]
                current: sheet.matchMode
                onChosen: (v) => sheet.matchMode = v
                onMenuOpenChanged: sheet._openPopups += menuOpen ? 1 : -1
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("of the following conditions:")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.headingInk
                renderType: Text.NativeRendering
            }
        }

        // Rule container box (x=23, y=73.5, w=588, h=10 empty / expands with rows)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 23; y: 73.5; width: 588; height: 10 + sheet.extraHeight
            radius: 5
            color: sheet.boxFill

            Column {
                visible: sheet.showRules
                anchors.fill: parent
                anchors.margins: 8
                spacing: 8
                Repeater {
                    model: rulesModel
                    delegate: Item {
                        id: ruleRow
                        required property int index
                        required property string field
                        required property string op
                        required property string value
                        width: parent.width; height: 24

                        // Field selector pop-up
                        PopupButton {
                            id: fieldPop
                            objectName: "photosSmartRuleField_" + ruleRow.index
                            anchors.left: parent.left; y: 0; width: 132; height: 24; small: true; radius: 6.5
                            dark: sheet.dark
                            fillColor: sheet.ctrlFill
                            pressedColor: sheet.ctrlPressed
                            inkColor: sheet.labelInk
                            accessibleLabel: qsTr("Condition field")
                            items: sheet.fieldChoices
                            current: ruleRow.field
                            onChosen: (v) => sheet.setRuleField(ruleRow.index, v)
                            onMenuOpenChanged: sheet._openPopups += menuOpen ? 1 : -1
                        }

                        // Operator selector pop-up
                        PopupButton {
                            id: opPop
                            objectName: "photosSmartRuleOp_" + ruleRow.index
                            anchors.left: fieldPop.right; anchors.leftMargin: 8; y: 0; width: 132; height: 24; small: true; radius: 6.5
                            dark: sheet.dark
                            fillColor: sheet.ctrlFill
                            pressedColor: sheet.ctrlPressed
                            inkColor: sheet.labelInk
                            accessibleLabel: qsTr("Condition operator")
                            items: sheet.opChoices
                            current: ruleRow.op
                            onChosen: (v) => sheet.setRuleOp(ruleRow.index, v)
                            onMenuOpenChanged: sheet._openPopups += menuOpen ? 1 : -1
                        }

                        // Value field
                        Rectangle {
                            id: valBox
                            anchors.left: opPop.right; anchors.leftMargin: 8; y: 0; width: 232; height: 24; radius: 6.5
                            color: sheet.fieldFill
                            border.width: 1; border.color: saValInput.activeFocus ? "#017aff" : sheet.fieldRim
                            TextInput {
                                id: saValInput
                                objectName: "photosSmartRuleInput_" + ruleRow.index
                                anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                                horizontalAlignment: TextInput.AlignLeft
                                verticalAlignment: Text.AlignVCenter
                                text: ruleRow.value
                                onTextEdited: sheet.setRuleValue(ruleRow.index, text)
                                font.family: Theme.uiFont; font.pixelSize: 12
                                color: sheet.headingInk
                                selectionColor: Theme.textHighlight; selectedTextColor: sheet.headingInk
                                selectByMouse: true
                                clip: true
                                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                                MouseArea {
                                    anchors.fill: parent
                                    acceptedButtons: Qt.RightButton
                                    onPressed: (mouse) => {
                                        if (mouse.button === Qt.RightButton) {
                                            saValInput.forceActiveFocus();
                                            saValCtxMenu.open();
                                        }
                                    }
                                }
                                Platform.Menu {
                                    id: saValCtxMenu
                                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                                    Platform.MenuItem { text: qsTr("Undo"); enabled: saValInput.canUndo; onTriggered: { saValInput.undo(); sheet.setRuleValue(ruleRow.index, saValInput.text); } }
                                    Platform.MenuItem { text: qsTr("Redo"); enabled: saValInput.canRedo; onTriggered: { saValInput.redo(); sheet.setRuleValue(ruleRow.index, saValInput.text); } }
                                    Platform.MenuSeparator {}
                                    Platform.MenuItem { text: qsTr("Cut"); enabled: saValInput.selectedText.length > 0; onTriggered: { saValInput.cut(); sheet.setRuleValue(ruleRow.index, saValInput.text); } }
                                    Platform.MenuItem { text: qsTr("Copy"); enabled: saValInput.selectedText.length > 0; onTriggered: saValInput.copy() }
                                    Platform.MenuItem { text: qsTr("Paste"); enabled: saValInput.canPaste; onTriggered: { saValInput.paste(); sheet.setRuleValue(ruleRow.index, saValInput.text); } }
                                    Platform.MenuSeparator {}
                                    Platform.MenuItem { text: qsTr("Select All"); enabled: saValInput.text.length > 0; onTriggered: saValInput.selectAll() }
                                }
                            }
                        }

                        // Remove (-) and Add (+) buttons
                        Rectangle {
                            id: rmBtn
                            anchors.left: valBox.right; anchors.leftMargin: 8; y: 2; width: 22; height: 20; radius: 10
                            color: sheet.ctrlFill
                            opacity: rulesModel.count > 1 ? 1.0 : 0.45
                            Text { anchors.centerIn: parent; text: "−"; font.pixelSize: 13; color: sheet.labelInk }
                            MouseArea { anchors.fill: parent; onClicked: sheet.removeRule(ruleRow.index) }
                        }
                        Rectangle {
                            anchors.left: rmBtn.right; anchors.leftMargin: 6; y: 2; width: 22; height: 20; radius: 10
                            color: sheet.ctrlFill
                            Text { anchors.centerIn: parent; text: "+"; font.pixelSize: 13; color: sheet.labelInk }
                            MouseArea { anchors.fill: parent; onClicked: sheet.addRule(ruleRow.index) }
                        }
                    }
                }
            }
        }

        // Bottom-left match count (at runtime)
        Text {
            visible: sheet.showRules
            anchors.left: parent.left; anchors.leftMargin: 20
            y: card.height - 40; width: 266
            text: rulesModel.count === 1 ? qsTr("1 condition active") : qsTr("%1 conditions active").arg(rulesModel.count)
            font.family: Theme.uiFont; font.pixelSize: 12; font.weight: 400; font.variableAxes: ({ opsz: 12 })
            color: sheet.dark ? "#9a9a9a" : "#707070"
            renderType: Text.NativeRendering
        }

        // Bottom-right Cancel & OK
        Rectangle {
            id: cancelBtn
            objectName: "photosSmartCancelBtn"
            anchors.right: parent.right; anchors.rightMargin: 102
            y: card.height - 44; width: 70; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Cancel")
            Keys.onSpacePressed: (event) => { sheet.dismiss(); event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); event.accepted = true; }
            Rectangle {
                visible: cancelBtn.activeFocus
                anchors.fill: parent; anchors.margins: -3; radius: 10
                color: "transparent"; border.width: 2.5
                border.color: sheet.dark ? "#286d9b" : "#97b7fb"
            }
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        Rectangle {
            id: okBtn
            objectName: "photosSmartOkBtn"
            anchors.right: parent.right; anchors.rightMargin: 20
            y: card.height - 44; width: 70; height: 24; radius: 7
            color: okMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed)
                : sheet.primaryFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("OK")
            Keys.onSpacePressed: (event) => { sheet.submit(); event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.submit(); event.accepted = true; }
            Rectangle {
                visible: okBtn.activeFocus
                anchors.fill: parent; anchors.margins: -3; radius: 10
                color: "transparent"; border.width: 2.5
                border.color: sheet.dark ? "#286d9b" : "#97b7fb"
            }
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    FocusTrap {
        target: card
        active: sheet.visible && !sheet.matchNib
        paused: sheet._openPopups > 0
        initialFocus: nameInput
        selectInitialText: true
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (sheet._openPopups === 0) sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib && sheet._openPopups === 0
        onActivated: sheet.dismiss()
    }

}
