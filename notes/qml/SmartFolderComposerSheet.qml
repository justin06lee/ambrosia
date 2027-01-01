import QtQuick
import Qt.labs.platform as Platform
import Ambrosia

// Notes Smart Folder composer sheet (718x330 pt, measured offscreen from
// macOS 27.3 Notes.app FolderComposerViewController.nib).
Item {
    id: root
    objectName: "notesSmartComposer"
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property string folderName: "New Smart Folder"
    property bool makeSmart: false
    property string matchMode: "all"
    property bool activeControls: true
    property string editingId: ""
    property var rules: [{ kind: "tags", value: "" }]
    property bool _syncingSnapshot: false
    property int _openPopups: 0
    readonly property var ruleKindItems: ruleKinds.map(k => ({ text: k.label, value: k.id }))

    ListModel {
        id: rulesModel
    }

    function syncRulesSnapshot() {
        const out = [];
        for (let i = 0; i < rulesModel.count; ++i) {
            const r = rulesModel.get(i);
            out.push({ kind: r.kind, value: r.value });
        }
        _syncingSnapshot = true;
        rules = out;
        _syncingSnapshot = false;
    }

    function loadRules(list) {
        rulesModel.clear();
        const src = Array.isArray(list) && list.length > 0 ? list : [{ kind: "tags", value: "" }];
        for (let i = 0; i < src.length; ++i) {
            const r = src[i] || {};
            rulesModel.append({
                kind: String(r.kind || "tags"),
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

    readonly property var ruleKinds: [
        { id: "tags", label: qsTr("Tags"), placeholder: qsTr("work, travel (or empty = any #tag)") },
        { id: "pinned", label: qsTr("Pinned"), placeholder: "true" },
        { id: "checklists", label: qsTr("Checklists"), placeholder: qsTr("any / unchecked / checked") },
        { id: "attachments", label: qsTr("Attachments"), placeholder: qsTr("has attachments") },
        { id: "text", label: qsTr("Contains Text"), placeholder: qsTr("keyword or phrase") },
        { id: "modifiedDays", label: qsTr("Modified Within (days)"), placeholder: "7" }
    ]

    signal accepted(string name, bool smart, string matchMode)
    signal saved(string id, string name, bool smart, string matchMode, var rules)
    signal cancelled()

    function kindLabel(id) {
        const hit = ruleKinds.find(k => k.id === id);
        return hit ? hit.label : qsTr("Tags");
    }
    function kindPlaceholder(id) {
        const hit = ruleKinds.find(k => k.id === id);
        return hit ? hit.placeholder : "";
    }
    function setRuleKind(idx, kindId) {
        if (idx < 0 || idx >= rulesModel.count)
            return;
        const next = ruleKinds.find(k => k.id === kindId) || ruleKinds[0];
        rulesModel.setProperty(idx, "kind", next.id);
        let val = "";
        if (next.id === "pinned") val = "true";
        else if (next.id === "modifiedDays") val = "7";
        else if (next.id === "checklists") val = "any";
        else if (next.id === "attachments") val = "true";
        rulesModel.setProperty(idx, "value", val);
        syncRulesSnapshot();
    }
    function setRuleValue(idx, val) {
        if (idx < 0 || idx >= rulesModel.count)
            return;
        rulesModel.setProperty(idx, "value", String(val ?? ""));
        syncRulesSnapshot();
    }
    function addRule() {
        if (rulesModel.count >= 3)
            return;
        rulesModel.append({ kind: "text", value: "" });
        syncRulesSnapshot();
    }
    function removeRule(idx) {
        if (rulesModel.count <= 1 || idx < 0 || idx >= rulesModel.count)
            return;
        rulesModel.remove(idx);
        syncRulesSnapshot();
    }

    implicitWidth: 718
    implicitHeight: 330
    width: implicitWidth
    height: implicitHeight

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ink: dark ? "#e5e5e5" : "#262626"
    readonly property color subInk: dark ? "#dadada" : "#515151"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#3f3e3e" : "#e0e0e0")
    readonly property color divider: Theme.increaseContrast
        ? (dark ? "#7a7878" : "#8c8c8c")
        : (dark ? "#474646" : "#eaeaea")
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dadada"
    readonly property color chkOn: activeControls ? (Theme.accentName === "blue" ? "#017aff" : Theme.accent.bg) : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color chkOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20.5
            text: qsTr("New Folder")
            color: root.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 700
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        Text {
            id: sfNameLabel
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 56.5
            text: qsTr("Name:")
            color: root.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        // Folder name field (70.5, 51, 628.5x26, r=6)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: Math.max(70.5, 20 + sfNameLabel.implicitWidth + 10)
            anchors.right: parent.right
            anchors.rightMargin: 19
            y: 51
            height: 26
            radius: 6
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldRim
            TextInput {
                id: sfNameInput
                anchors.fill: parent
                anchors.topMargin: 1
                anchors.leftMargin: 7; anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: TextInput.AlignVCenter
                text: root.folderName
                onTextEdited: root.folderName = text
                color: root.headingInk
                selectionColor: Theme.textHighlight
                selectedTextColor: root.headingInk
                selectByMouse: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                    root.accepted(root.folderName, root.makeSmart, root.matchMode);
                    root.saved(root.editingId, root.folderName, root.makeSmart, root.matchMode, root.rules);
                }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                    root.accepted(root.folderName, root.makeSmart, root.matchMode);
                    root.saved(root.editingId, root.folderName, root.makeSmart, root.matchMode, root.rules);
                }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } root.cancelled(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            sfNameInput.forceActiveFocus();
                            sfNameCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: sfNameCtxMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: sfNameInput.canUndo; onTriggered: { sfNameInput.undo(); root.folderName = sfNameInput.text; } }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: sfNameInput.canRedo; onTriggered: { sfNameInput.redo(); root.folderName = sfNameInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: sfNameInput.selectedText.length > 0; onTriggered: { sfNameInput.cut(); root.folderName = sfNameInput.text; } }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: sfNameInput.selectedText.length > 0; onTriggered: sfNameInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: sfNameInput.canPaste; onTriggered: { sfNameInput.paste(); root.folderName = sfNameInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: sfNameInput.text.length > 0; onTriggered: sfNameInput.selectAll() }
                }
            }
        }

        // Make into Smart Folder checkbox (20, 92)
        Item {
            id: makeSmartCheck
            objectName: "notesSmartToggleCheck"
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 92; width: 280; height: 16
            activeFocusOnTab: true
            Accessible.role: Accessible.CheckBox
            Accessible.name: qsTr("Make into Smart Folder")
            Accessible.checked: root.makeSmart
            Keys.onSpacePressed: (event) => { root.makeSmart = !root.makeSmart; event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
                root.accepted(root.folderName, root.makeSmart, root.matchMode);
                root.saved(root.editingId, root.folderName, root.makeSmart, root.matchMode, root.rules);
                event.accepted = true;
            }
            Rectangle {
                anchors.left: parent.left
                width: 16; height: 16; radius: 4
                color: root.makeSmart ? root.chkOn : root.chkOff
                Rectangle {
                    visible: makeSmartCheck.activeFocus
                    anchors.fill: parent; anchors.margins: -3; radius: 7
                    color: "transparent"; border.width: 2.5
                    border.color: root.dark ? "#286d9b" : "#97b7fb"
                }
                Canvas {
                    visible: root.makeSmart; anchors.fill: parent
                    property color g: root.chkGlyph; onGChanged: requestPaint()
                    onPaint: {
                        var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                        c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                    }
                }
            }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 22
                y: 0.5
                text: qsTr("Make into Smart Folder")
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; onClicked: root.makeSmart = !root.makeSmart }
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 40
            y: 110.5
            text: qsTr("Organize using tags and other filters.")
            color: root.subInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        // Upper divider (20, 141.5, 678x1)
        Rectangle { anchors.left: parent.left; anchors.leftMargin: 20; y: 141.5; width: 678; height: 1; color: root.divider }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 159
            spacing: 8

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Include notes matching")
                color: root.headingInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }

            // all / any popup (69x24, r=6)
            PopupButton {
                objectName: "notesSmartMatchPopup"
                width: 69; height: 24; radius: 6
                dark: root.dark
                fillColor: root.btnBg
                pressedColor: root.btnPressed
                inkColor: root.ink
                accessibleLabel: qsTr("Match mode")
                items: [{ text: qsTr("all"), value: "all" }, { text: qsTr("any"), value: "any" }]
                current: root.matchMode
                onChosen: (v) => root.matchMode = v
                onMenuOpenChanged: root._openPopups += menuOpen ? 1 : -1
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("of the following filters:")
                color: root.headingInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
        }

        // Lower divider (20, 198.5, 678x1)
        Rectangle { anchors.left: parent.left; anchors.leftMargin: 20; y: 198.5; width: 678; height: 1; color: root.divider }

        // Live Smart Folder filter rules (shown when makeSmart is enabled)
        Column {
            visible: root.makeSmart
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 207
            width: 678
            spacing: 4
            Repeater {
                model: rulesModel
                Item {
                    id: ruleRow
                    required property int index
                    required property string kind
                    required property string value
                    width: 678
                    height: 24

                    PopupButton {
                        objectName: "notesSmartRuleKind_" + ruleRow.index
                        anchors.left: parent.left
                        y: 0; width: 168; height: 24; small: true; radius: 6
                        dark: root.dark
                        fillColor: root.btnBg
                        pressedColor: root.btnPressed
                        inkColor: root.ink
                        accessibleLabel: qsTr("Filter kind")
                        items: root.ruleKindItems
                        current: ruleRow.kind
                        onChosen: (v) => root.setRuleKind(ruleRow.index, v)
                        onMenuOpenChanged: root._openPopups += menuOpen ? 1 : -1
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 176
                        y: 0; width: 444; height: 24; radius: 6
                        color: root.fieldBg
                        border.width: 1
                        border.color: root.fieldRim
                        TextInput {
                            id: sfRuleInput
                            objectName: "notesSmartRuleInput_" + ruleRow.index
                            anchors.fill: parent
                            anchors.leftMargin: 7; anchors.rightMargin: 7
                            horizontalAlignment: TextInput.AlignLeft
                            verticalAlignment: TextInput.AlignVCenter
                            text: ruleRow.value
                            onTextEdited: root.setRuleValue(ruleRow.index, text)
                            color: root.ink
                            selectionColor: Theme.textHighlight
                            selectedTextColor: root.ink
                            selectByMouse: true
                            font.family: Theme.uiFont; font.pixelSize: 12
                            renderType: Text.NativeRendering
                            clip: true
                            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                                root.accepted(root.folderName, root.makeSmart, root.matchMode);
                                root.saved(root.editingId, root.folderName, root.makeSmart, root.matchMode, root.rules);
                            }
                            Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                                root.accepted(root.folderName, root.makeSmart, root.matchMode);
                                root.saved(root.editingId, root.folderName, root.makeSmart, root.matchMode, root.rules);
                            }
                            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } root.cancelled(); }
                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.RightButton
                                onPressed: (mouse) => {
                                    if (mouse.button === Qt.RightButton) {
                                        sfRuleInput.forceActiveFocus();
                                        sfRuleCtxMenu.open();
                                    }
                                }
                            }
                            Platform.Menu {
                                id: sfRuleCtxMenu
                                onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                                onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                                Platform.MenuItem { text: qsTr("Undo"); enabled: sfRuleInput.canUndo; onTriggered: { sfRuleInput.undo(); root.setRuleValue(ruleRow.index, sfRuleInput.text); } }
                                Platform.MenuItem { text: qsTr("Redo"); enabled: sfRuleInput.canRedo; onTriggered: { sfRuleInput.redo(); root.setRuleValue(ruleRow.index, sfRuleInput.text); } }
                                Platform.MenuSeparator {}
                                Platform.MenuItem { text: qsTr("Cut"); enabled: sfRuleInput.selectedText.length > 0; onTriggered: { sfRuleInput.cut(); root.setRuleValue(ruleRow.index, sfRuleInput.text); } }
                                Platform.MenuItem { text: qsTr("Copy"); enabled: sfRuleInput.selectedText.length > 0; onTriggered: sfRuleInput.copy() }
                                Platform.MenuItem { text: qsTr("Paste"); enabled: sfRuleInput.canPaste; onTriggered: { sfRuleInput.paste(); root.setRuleValue(ruleRow.index, sfRuleInput.text); } }
                                Platform.MenuSeparator {}
                                Platform.MenuItem { text: qsTr("Select All"); enabled: sfRuleInput.text.length > 0; onTriggered: sfRuleInput.selectAll() }
                            }
                            Text {
                                visible: parent.text === ""
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                horizontalAlignment: Text.AlignLeft
                                text: root.kindPlaceholder(ruleRow.kind)
                                color: root.dark ? "#777777" : "#999999"
                                font: parent.font
                                renderType: Text.NativeRendering
                            }
                        }
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 626
                        y: 0; width: 24; height: 24; radius: 6
                        color: addMa.pressed ? root.btnPressed : root.btnBg
                        opacity: rulesModel.count < 3 ? 1.0 : 0.4
                        Text { anchors.centerIn: parent; text: "+"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 14; renderType: Text.NativeRendering }
                        MouseArea { id: addMa; anchors.fill: parent; enabled: rulesModel.count < 3; onClicked: root.addRule() }
                    }
                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 654
                        y: 0; width: 24; height: 24; radius: 6
                        color: remMa.pressed ? root.btnPressed : root.btnBg
                        opacity: rulesModel.count > 1 ? 1.0 : 0.4
                        Text { anchors.centerIn: parent; text: "−"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 14; renderType: Text.NativeRendering }
                        MouseArea { id: remMa; anchors.fill: parent; enabled: rulesModel.count > 1; onClicked: root.removeRule(ruleRow.index) }
                    }
                }
            }
        }

        Rectangle {
            id: cancelBtn
            objectName: "notesSmartCancelBtn"
            anchors.left: parent.left
            anchors.leftMargin: 530
            y: 286; width: 80; height: 24; radius: 6
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: root.fieldRim
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Cancel")
            Keys.onSpacePressed: (event) => { root.cancelled(); event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.cancelled(); event.accepted = true; }
            Rectangle {
                visible: cancelBtn.activeFocus
                anchors.fill: parent; anchors.margins: -3; radius: 9
                color: "transparent"; border.width: 2.5
                border.color: root.dark ? "#286d9b" : "#97b7fb"
            }
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Cancel"); color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }

        Rectangle {
            id: okBtn
            objectName: "notesSmartOkBtn"
            anchors.left: parent.left
            anchors.leftMargin: 618
            y: 286; width: 80; height: 24; radius: 6
            color: okMa.pressed ? root.btnPressed : root.btnBg
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: root.fieldRim
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("OK")
            Keys.onSpacePressed: (event) => {
                root.accepted(root.folderName, root.makeSmart, root.matchMode);
                root.saved(root.editingId, root.folderName, root.makeSmart, root.matchMode, root.rules);
                event.accepted = true;
            }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
                root.accepted(root.folderName, root.makeSmart, root.matchMode);
                root.saved(root.editingId, root.folderName, root.makeSmart, root.matchMode, root.rules);
                event.accepted = true;
            }
            Rectangle {
                visible: okBtn.activeFocus
                anchors.fill: parent; anchors.margins: -3; radius: 9
                color: "transparent"; border.width: 2.5
                border.color: root.dark ? "#286d9b" : "#97b7fb"
            }
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("OK"); color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea {
                id: okMa; anchors.fill: parent
                onClicked: {
                    root.accepted(root.folderName, root.makeSmart, root.matchMode);
                    root.saved(root.editingId, root.folderName, root.makeSmart, root.matchMode, root.rules);
                }
            }
        }
    }

    FocusTrap {
        target: root
        active: root.visible
        paused: root._openPopups > 0
        initialFocus: sfNameInput
        selectInitialText: true
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (root._openPopups === 0) root.cancelled(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: root.visible && root._openPopups === 0
        onActivated: root.cancelled()
    }

}
