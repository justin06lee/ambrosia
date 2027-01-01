import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Mail

// Mailbox ▸ New Smart Mailbox…, pixel-matched to macOS 27.3 Mail's
// NewSmartMailbox.nib (647×194 pt sheet: Smart Mailbox Name field,
// "Contains messages that match [any|all] of the following conditions:",
// 607×28 conditions rule box, Trash/Sent checkboxes, Cancel / OK buttons).
Item {
    id: sheet
    objectName: "mailSmartMailboxSheet"

    implicitWidth: 647
    implicitHeight: 194
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool showRules: true
    property alias cardItem: card
    property string matchMode: "any"
    property bool matchMenuOpen: false
    property int _openPopups: 0
    readonly property var fieldOptions: [
        { text: qsTr("From"), value: "From" },
        { text: qsTr("To"), value: "To" },
        { text: qsTr("Subject"), value: "Subject" },
        { text: qsTr("Entire Message"), value: "Entire Message" },
        { text: qsTr("Date Received"), value: "Date Received" }
    ]
    readonly property var opOptions: [
        { text: qsTr("contains"), value: "contains" },
        { text: qsTr("does not contain"), value: "does not contain" },
        { text: qsTr("begins with"), value: "begins with" },
        { text: qsTr("ends with"), value: "ends with" },
        { text: qsTr("is equal to"), value: "is equal to" }
    ]
    property bool includeTrash: false
    property bool includeSent: false
    property var rules: [{ field: "From", op: "contains", value: "" }]
    property string editingId: ""
    signal created(string name, string matchMode, var rules, bool includeTrash, bool includeSent)
    signal updated(string id, string name, string matchMode, var rules, bool includeTrash, bool includeSent)

    ListModel {
        id: rulesModel
    }

    function syncRulesSnapshot() {
        const out = [];
        for (let i = 0; i < rulesModel.count; ++i) {
            const r = rulesModel.get(i);
            out.push({ field: r.field, op: r.op, value: r.value });
        }
        rules = out;
    }

    function loadRules(list) {
        rulesModel.clear();
        const src = Array.isArray(list) && list.length > 0 ? list : [{ field: "From", op: "contains", value: "" }];
        for (let i = 0; i < src.length; ++i) {
            const r = src[i] || {};
            rulesModel.append({
                field: String(r.field || "From"),
                op: String(r.op || "contains"),
                value: String(r.value || ""),
            });
        }
        syncRulesSnapshot();
    }

    Component.onCompleted: {
        if (rulesModel.count === 0)
            loadRules(rules);
    }

    readonly property bool canConfirm: nameInput.text.trim().length > 0
    readonly property int extraRowsHeight: showRules ? Math.max(0, (Math.max(1, rulesModel.count) - 1) * 28) : 0
    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#3f3e3e" : "#e0e0e0")
    readonly property color boxBorder: Theme.increaseContrast
        ? (dark ? "#767676" : "#8c8c8c")
        : (dark ? "#3e3e3e" : "#eaeaea")
    readonly property color chkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color btnFace: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color btnDisabled: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color disabledInk: dark ? "#6d6d6d" : "#c3c3c3"

    function open() {
        editingId = "";
        nameInput.text = "";
        matchMode = "any";
        matchMenuOpen = false;
        includeTrash = false;
        includeSent = false;
        loadRules([{ field: "From", op: "contains", value: "" }]);
        visible = true;
        nameInput.forceActiveFocus();
    }

    function openEdit(smb) {
        if (!smb) return;
        editingId = String(smb.id || "");
        nameInput.text = String(smb.name || "");
        matchMode = smb.matchMode === "all" ? "all" : "any";
        matchMenuOpen = false;
        includeTrash = Boolean(smb.includeTrash);
        includeSent = Boolean(smb.includeSent);
        const src = Array.isArray(smb.rules) && smb.rules.length > 0 ? smb.rules : [{ field: "From", op: "contains", value: "" }];
        loadRules(src);
        visible = true;
        nameInput.forceActiveFocus();
        nameInput.selectAll();
    }

    function dismiss() {
        matchMenuOpen = false;
        editingId = "";
        visible = false;
    }

    function submit() {
        const trimmed = nameInput.text.trim();
        if (trimmed === "") return;
        const id = editingId;
        const copyRules = [];
        for (let i = 0; i < rulesModel.count; ++i) {
            const r = rulesModel.get(i);
            copyRules.push({ field: String(r.field || "From"), op: String(r.op || "contains"), value: String(r.value || "") });
        }
        matchMenuOpen = false;
        editingId = "";
        visible = false;
        if (id !== "")
            updated(id, trimmed, matchMode, copyRules, includeTrash, includeSent);
        else
            created(trimmed, matchMode, copyRules, includeTrash, includeSent);
    }

    function setRuleValue(idx, val) {
        if (idx < 0 || idx >= rulesModel.count) return;
        rulesModel.setProperty(idx, "value", String(val ?? ""));
        syncRulesSnapshot();
    }

    function addRule(afterIdx) {
        const at = Math.max(0, Math.min(rulesModel.count, afterIdx + 1));
        rulesModel.insert(at, { field: "Subject", op: "contains", value: "" });
        syncRulesSnapshot();
    }

    function removeRule(idx) {
        if (rulesModel.count <= 1 || idx < 0 || idx >= rulesModel.count) return;
        rulesModel.remove(idx);
        syncRulesSnapshot();
    }

    function setRuleField(idx, val) {
        if (idx < 0 || idx >= rulesModel.count) return;
        rulesModel.setProperty(idx, "field", String(val || "From"));
        syncRulesSnapshot();
    }

    function setRuleOp(idx, val) {
        if (idx < 0 || idx >= rulesModel.count) return;
        rulesModel.setProperty(idx, "op", String(val || "contains"));
        syncRulesSnapshot();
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
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        anchors.centerIn: sheet.matchNib ? undefined : parent
        anchors.left: sheet.matchNib ? parent.left : undefined
        anchors.top: sheet.matchNib ? parent.top : undefined
        width: 647
        height: 194 + sheet.extraRowsHeight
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
            onPressed: sheet.matchMenuOpen = false
        }

        // "Smart Mailbox Name:" label (x=20, y=24.5, 13 pt Regular)
        Text {
            id: smartNameLabel
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 24.5
            text: qsTr("Smart Mailbox Name:")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Smart Mailbox Name field (x=156.5, y=19, w=471.5, h=26, r=7.5)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: Math.max(156.5, smartNameLabel.implicitWidth + 28)
            anchors.right: parent.right
            anchors.rightMargin: 19
            y: 19; height: 26; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: nameInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: nameInput
                objectName: "mailSmartNameInput"
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: TextInput.NativeRendering
                color: sheet.ink
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.ink
                selectByMouse: true
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            nameInput.forceActiveFocus();
                            smbNameCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: smbNameCtxMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: nameInput.canUndo; onTriggered: nameInput.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: nameInput.canRedo; onTriggered: nameInput.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: nameInput.canPaste; onTriggered: nameInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: nameInput.text.length > 0; onTriggered: nameInput.selectAll() }
                }
            }
        }

        // "Contains messages that match [any|all] of the following conditions:" (x=20, y=56)
        Row {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 56
            spacing: 8

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Contains messages that match")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.ink
                renderType: Text.NativeRendering
            }

            PopupButton {
                id: matchBtn
                objectName: "mailSmartMatchPopup"
                width: sheet.matchNib ? 69 : 116; height: 24; radius: 7
                anchors.verticalCenter: parent.verticalCenter
                dark: sheet.dark
                fillColor: sheet.btnFace
                pressedColor: sheet.btnPressed
                inkColor: sheet.bodyInk
                accessibleLabel: qsTr("Match mode")
                items: [
                    { text: qsTr("any"), value: "any" },
                    { text: qsTr("all"), value: "all" }
                ]
                current: sheet.matchMode
                onChosen: (v) => sheet.matchMode = v
                onMenuOpenChanged: sheet._openPopups += menuOpen ? 1 : -1
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("of the following conditions:")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.ink
                renderType: Text.NativeRendering
            }
        }

        // Bordered conditions box (x=20, y=92, w=607, h=28 + extraRowsHeight)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 92; width: 607; height: 28 + sheet.extraRowsHeight
            color: sheet.dark ? "#1e1e1e" : "#ffffff"
            border.width: 1
            border.color: sheet.boxBorder
            clip: true

            Column {
                visible: sheet.showRules
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 3 }
                spacing: 4
                Repeater {
                    model: rulesModel
                    delegate: Row {
                        id: ruleRow
                        required property int index
                        required property string field
                        required property string op
                        required property string value
                        height: 22
                        spacing: 6

                        PopupButton {
                            objectName: "mailSmartRuleField_" + ruleRow.index
                            width: 124; height: 20; small: true; radius: 5
                            anchors.verticalCenter: parent.verticalCenter
                            dark: sheet.dark
                            fillColor: sheet.btnFace
                            pressedColor: sheet.btnPressed
                            inkColor: sheet.bodyInk
                            accessibleLabel: qsTr("Condition field")
                            items: sheet.fieldOptions
                            current: ruleRow.field
                            onChosen: (v) => sheet.setRuleField(ruleRow.index, v)
                            onMenuOpenChanged: sheet._openPopups += menuOpen ? 1 : -1
                        }

                        PopupButton {
                            objectName: "mailSmartRuleOp_" + ruleRow.index
                            width: 120; height: 20; small: true; radius: 5
                            anchors.verticalCenter: parent.verticalCenter
                            dark: sheet.dark
                            fillColor: sheet.btnFace
                            pressedColor: sheet.btnPressed
                            inkColor: sheet.bodyInk
                            accessibleLabel: qsTr("Condition operator")
                            items: sheet.opOptions
                            current: ruleRow.op
                            onChosen: (v) => sheet.setRuleOp(ruleRow.index, v)
                            onMenuOpenChanged: sheet._openPopups += menuOpen ? 1 : -1
                        }

                        Rectangle {
                            width: 285; height: 20; radius: 5
                            anchors.verticalCenter: parent.verticalCenter
                            color: sheet.fieldFill
                            border.width: 1
                            border.color: ruleValInput.activeFocus ? "#017aff" : sheet.fieldRim
                            TextInput {
                                id: ruleValInput
                                objectName: "mailSmartRuleInput_" + ruleRow.index
                                anchors.fill: parent
                                anchors.leftMargin: 6; anchors.rightMargin: 6
                                verticalAlignment: Text.AlignVCenter
                                font.family: Theme.uiFont; font.pixelSize: 12
                                color: sheet.ink
                                selectionColor: Theme.textHighlight
                                selectedTextColor: sheet.ink
                                selectByMouse: true
                                clip: true
                                text: ruleRow.value
                                onTextEdited: sheet.setRuleValue(ruleRow.index, text)
                                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                                MouseArea {
                                    anchors.fill: parent
                                    acceptedButtons: Qt.RightButton
                                    onPressed: (mouse) => {
                                        if (mouse.button === Qt.RightButton) {
                                            ruleValInput.forceActiveFocus();
                                            ruleValCtxMenu.open();
                                        }
                                    }
                                }
                                Platform.Menu {
                                    id: ruleValCtxMenu
                                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                                    Platform.MenuItem { text: qsTr("Undo"); enabled: ruleValInput.canUndo; onTriggered: { ruleValInput.undo(); sheet.setRuleValue(ruleRow.index, ruleValInput.text); } }
                                    Platform.MenuItem { text: qsTr("Redo"); enabled: ruleValInput.canRedo; onTriggered: { ruleValInput.redo(); sheet.setRuleValue(ruleRow.index, ruleValInput.text); } }
                                    Platform.MenuSeparator {}
                                    Platform.MenuItem { text: qsTr("Cut"); enabled: ruleValInput.selectedText.length > 0; onTriggered: { ruleValInput.cut(); sheet.setRuleValue(ruleRow.index, ruleValInput.text); } }
                                    Platform.MenuItem { text: qsTr("Copy"); enabled: ruleValInput.selectedText.length > 0; onTriggered: ruleValInput.copy() }
                                    Platform.MenuItem { text: qsTr("Paste"); enabled: ruleValInput.canPaste; onTriggered: { ruleValInput.paste(); sheet.setRuleValue(ruleRow.index, ruleValInput.text); } }
                                    Platform.MenuSeparator {}
                                    Platform.MenuItem { text: qsTr("Select All"); enabled: ruleValInput.text.length > 0; onTriggered: ruleValInput.selectAll() }
                                }
                            }
                        }

                        Rectangle {
                            width: 20; height: 20; radius: 10
                            anchors.verticalCenter: parent.verticalCenter
                            color: rulesModel.count > 1 ? sheet.btnFace : sheet.btnDisabled
                            Text {
                                anchors.centerIn: parent; text: "−"
                                font.family: Theme.uiFont; font.pixelSize: 13
                                color: rulesModel.count > 1 ? sheet.bodyInk : sheet.disabledInk
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                anchors.fill: parent
                                enabled: rulesModel.count > 1
                                onClicked: sheet.removeRule(ruleRow.index)
                            }
                        }

                        Rectangle {
                            width: 20; height: 20; radius: 10
                            anchors.verticalCenter: parent.verticalCenter
                            color: sheet.btnFace
                            Text {
                                anchors.centerIn: parent; text: "+"
                                font.family: Theme.uiFont; font.pixelSize: 13
                                color: sheet.bodyInk
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: sheet.addRule(ruleRow.index)
                            }
                        }
                    }
                }
            }
        }

        // Checkbox helper
        component SheetCheck: Item {
            property string label: ""
            property bool checked: false
            signal toggled()
            width: 210; height: 16
            activeFocusOnTab: true
            Accessible.role: Accessible.CheckBox
            Accessible.name: label
            Accessible.checked: checked
            Keys.onSpacePressed: (event) => { toggled(); event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.submit(); event.accepted = true; }

            Rectangle {
                anchors.left: parent.left
                y: 0; width: 16; height: 16; radius: 4.5
                color: parent.checked ? "#017aff" : sheet.chkFill
                Rectangle {
                    visible: parent.parent.activeFocus
                    anchors.fill: parent; anchors.margins: -3; radius: 7
                    color: "transparent"; border.width: 2.5
                    border.color: sheet.dark ? "#286d9b" : "#97b7fb"
                }
                Canvas {
                    visible: parent.parent.checked
                    anchors.fill: parent
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = "#ffffff";
                        ctx.lineWidth = 1.8;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(4.0, 8.2);
                        ctx.lineTo(6.8, 11.2);
                        ctx.lineTo(12.2, 4.8);
                        ctx.stroke();
                    }
                }
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: parent.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.checkInk
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                onClicked: parent.toggled()
            }
        }

        // Include messages from Trash (x=20, y=132)
        SheetCheck {
            objectName: "mailSmartTrashCheck"
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 132 + sheet.extraRowsHeight
            label: qsTr("Include messages from Trash")
            checked: sheet.includeTrash
            onToggled: sheet.includeTrash = !sheet.includeTrash
        }

        // Include messages from Sent (x=20, y=154)
        SheetCheck {
            objectName: "mailSmartSentCheck"
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 154 + sheet.extraRowsHeight
            label: qsTr("Include messages from Sent")
            checked: sheet.includeSent
            onToggled: sheet.includeSent = !sheet.includeSent
        }

        // Cancel button (x=475, y=150, w=70, h=24, r=7)
        Rectangle {
            id: cancelBtn
            objectName: "mailSmartCancelBtn"
            anchors.right: parent.right
            anchors.rightMargin: 102
            y: 150 + sheet.extraRowsHeight; width: 70; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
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
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: cancelMa
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // OK button (x=557, y=150, w=70, h=24, r=7)
        Rectangle {
            id: okBtn
            objectName: "mailSmartOkBtn"
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 150 + sheet.extraRowsHeight; width: 70; height: 24; radius: 7
            enabled: sheet.canConfirm
            color: !sheet.activeControls ? sheet.btnFace
                : !sheet.canConfirm ? sheet.btnDisabled
                : okMa.pressed ? "#0066d6" : "#017aff"
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            activeFocusOnTab: sheet.canConfirm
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
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: (sheet.activeControls && sheet.canConfirm) ? 500 : 400
                font.variableAxes: ({ opsz: 13 })
                color: !sheet.activeControls ? sheet.bodyInk
                    : sheet.canConfirm ? "#ffffff" : sheet.disabledInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa
                anchors.fill: parent
                enabled: sheet.canConfirm
                onClicked: sheet.submit()
            }
        }
    }

    FocusTrap {
        target: card
        active: sheet.visible && !sheet.matchNib
        paused: sheet._openPopups > 0
        initialFocus: nameInput
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (sheet._openPopups === 0) sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib && sheet._openPopups === 0
        onActivated: sheet.dismiss()
    }

}
