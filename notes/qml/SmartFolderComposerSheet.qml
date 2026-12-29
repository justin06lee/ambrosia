import QtQuick
import Qt.labs.platform as Platform
import Ambrosia

// Notes Smart Folder composer sheet (718x330 pt, measured offscreen from
// macOS 27.3 Notes.app FolderComposerViewController.nib).
Item {
    id: root
    objectName: "notesSmartComposer"

    property bool dark: Theme.dark
    property string folderName: "New Smart Folder"
    property bool makeSmart: false
    property string matchMode: "all"
    property bool activeControls: true
    property string editingId: ""
    property var rules: [{ kind: "tags", value: "" }]
    property bool _syncingSnapshot: false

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
        { id: "tags", label: "Tags", placeholder: "work, travel (or empty = any #tag)" },
        { id: "pinned", label: "Pinned", placeholder: "true" },
        { id: "checklists", label: "Checklists", placeholder: "any / unchecked / checked" },
        { id: "attachments", label: "Attachments", placeholder: "has attachments" },
        { id: "text", label: "Contains Text", placeholder: "keyword or phrase" },
        { id: "modifiedDays", label: "Modified Within (days)", placeholder: "7" }
    ]

    signal accepted(string name, bool smart, string matchMode)
    signal saved(string id, string name, bool smart, string matchMode, var rules)
    signal cancelled()

    function kindLabel(id) {
        const hit = ruleKinds.find(k => k.id === id);
        return hit ? hit.label : "Tags";
    }
    function kindPlaceholder(id) {
        const hit = ruleKinds.find(k => k.id === id);
        return hit ? hit.placeholder : "";
    }
    function cycleKind(idx) {
        if (idx < 0 || idx >= rulesModel.count)
            return;
        const cur = ruleKinds.findIndex(k => k.id === rulesModel.get(idx).kind);
        const next = ruleKinds[(cur + 1) % ruleKinds.length];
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
            x: 20; y: 20.5
            text: "New Folder"
            color: root.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 700
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        Text {
            x: 20; y: 56.5
            text: "Name:"
            color: root.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        // Folder name field (70.5, 51, 628.5x26, r=6)
        Rectangle {
            x: 70.5; y: 51
            width: 628.5; height: 26
            radius: 6
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldRim
            TextInput {
                id: sfNameInput
                anchors.fill: parent
                anchors.topMargin: 1
                anchors.leftMargin: 7; anchors.rightMargin: 7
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
                Keys.onReturnPressed: {
                    root.accepted(root.folderName, root.makeSmart, root.matchMode);
                    root.saved(root.editingId, root.folderName, root.makeSmart, root.matchMode, root.rules);
                }
                Keys.onEnterPressed: {
                    root.accepted(root.folderName, root.makeSmart, root.matchMode);
                    root.saved(root.editingId, root.folderName, root.makeSmart, root.matchMode, root.rules);
                }
                Keys.onEscapePressed: root.cancelled()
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
                    Platform.MenuItem { text: "Undo"; enabled: sfNameInput.canUndo; onTriggered: { sfNameInput.undo(); root.folderName = sfNameInput.text; } }
                    Platform.MenuItem { text: "Redo"; enabled: sfNameInput.canRedo; onTriggered: { sfNameInput.redo(); root.folderName = sfNameInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: "Cut"; enabled: sfNameInput.selectedText.length > 0; onTriggered: { sfNameInput.cut(); root.folderName = sfNameInput.text; } }
                    Platform.MenuItem { text: "Copy"; enabled: sfNameInput.selectedText.length > 0; onTriggered: sfNameInput.copy() }
                    Platform.MenuItem { text: "Paste"; enabled: sfNameInput.canPaste; onTriggered: { sfNameInput.paste(); root.folderName = sfNameInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: "Select All"; enabled: sfNameInput.text.length > 0; onTriggered: sfNameInput.selectAll() }
                }
            }
        }

        // Make into Smart Folder checkbox (20, 92)
        Item {
            x: 20; y: 92; width: 220; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4
                color: root.makeSmart ? root.chkOn : root.chkOff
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
                x: 22; y: 0.5
                text: "Make into Smart Folder"
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; onClicked: root.makeSmart = !root.makeSmart }
        }

        Text {
            x: 40; y: 110.5
            text: "Organize using tags and other filters."
            color: root.subInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        // Upper divider (20, 141.5, 678x1)
        Rectangle { x: 20; y: 141.5; width: 678; height: 1; color: root.divider }

        Text {
            x: 20; y: 163.5
            text: "Include notes matching"
            color: root.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        // all / any popup (169.5, 159, 69x24, r=6)
        Rectangle {
            x: 169.5; y: 159; width: 69; height: 24; radius: 6
            color: popMa.pressed ? root.btnPressed : root.btnBg
            Text {
                x: 12; anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: root.matchMode
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            Canvas {
                x: parent.width - 20; y: 4.5; width: 12; height: 15
                property color s: root.ink; onSChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                    c.strokeStyle = s; c.lineWidth = 1.45; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(2.8, 6.0); c.lineTo(6.0, 2.8); c.lineTo(9.2, 6.0);
                    c.moveTo(2.8, 9.4); c.lineTo(6.0, 12.6); c.lineTo(9.2, 9.4);
                    c.stroke();
                }
            }
            MouseArea { id: popMa; anchors.fill: parent; onClicked: root.matchMode = (root.matchMode === "all" ? "any" : "all") }
        }

        Text {
            x: 246.5; y: 163.5
            text: "of the following filters:"
            color: root.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        // Lower divider (20, 198.5, 678x1)
        Rectangle { x: 20; y: 198.5; width: 678; height: 1; color: root.divider }

        // Live Smart Folder filter rules (shown when makeSmart is enabled)
        Column {
            visible: root.makeSmart
            x: 20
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

                    Rectangle {
                        x: 0; y: 0; width: 168; height: 24; radius: 6
                        color: kMa.pressed ? root.btnPressed : root.btnBg
                        Text {
                            x: 10; width: parent.width - 24; anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: root.kindLabel(ruleRow.kind)
                            color: root.ink
                            font.family: Theme.uiFont; font.pixelSize: 12
                            renderType: Text.NativeRendering
                        }
                        MouseArea { id: kMa; anchors.fill: parent; onClicked: root.cycleKind(ruleRow.index) }
                    }

                    Rectangle {
                        x: 176; y: 0; width: 444; height: 24; radius: 6
                        color: root.fieldBg
                        border.width: 1
                        border.color: root.fieldRim
                        TextInput {
                            id: sfRuleInput
                            objectName: "notesSmartRuleInput_" + ruleRow.index
                            anchors.fill: parent
                            anchors.leftMargin: 7; anchors.rightMargin: 7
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
                            Keys.onReturnPressed: {
                                root.accepted(root.folderName, root.makeSmart, root.matchMode);
                                root.saved(root.editingId, root.folderName, root.makeSmart, root.matchMode, root.rules);
                            }
                            Keys.onEnterPressed: {
                                root.accepted(root.folderName, root.makeSmart, root.matchMode);
                                root.saved(root.editingId, root.folderName, root.makeSmart, root.matchMode, root.rules);
                            }
                            Keys.onEscapePressed: root.cancelled()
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
                                Platform.MenuItem { text: "Undo"; enabled: sfRuleInput.canUndo; onTriggered: { sfRuleInput.undo(); root.setRuleValue(ruleRow.index, sfRuleInput.text); } }
                                Platform.MenuItem { text: "Redo"; enabled: sfRuleInput.canRedo; onTriggered: { sfRuleInput.redo(); root.setRuleValue(ruleRow.index, sfRuleInput.text); } }
                                Platform.MenuSeparator {}
                                Platform.MenuItem { text: "Cut"; enabled: sfRuleInput.selectedText.length > 0; onTriggered: { sfRuleInput.cut(); root.setRuleValue(ruleRow.index, sfRuleInput.text); } }
                                Platform.MenuItem { text: "Copy"; enabled: sfRuleInput.selectedText.length > 0; onTriggered: sfRuleInput.copy() }
                                Platform.MenuItem { text: "Paste"; enabled: sfRuleInput.canPaste; onTriggered: { sfRuleInput.paste(); root.setRuleValue(ruleRow.index, sfRuleInput.text); } }
                                Platform.MenuSeparator {}
                                Platform.MenuItem { text: "Select All"; enabled: sfRuleInput.text.length > 0; onTriggered: sfRuleInput.selectAll() }
                            }
                            Text {
                                visible: parent.text === ""
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.kindPlaceholder(ruleRow.kind)
                                color: root.dark ? "#777777" : "#999999"
                                font: parent.font
                                renderType: Text.NativeRendering
                            }
                        }
                    }

                    Rectangle {
                        x: 626; y: 0; width: 24; height: 24; radius: 6
                        color: addMa.pressed ? root.btnPressed : root.btnBg
                        opacity: rulesModel.count < 3 ? 1.0 : 0.4
                        Text { anchors.centerIn: parent; text: "+"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 14; renderType: Text.NativeRendering }
                        MouseArea { id: addMa; anchors.fill: parent; enabled: rulesModel.count < 3; onClicked: root.addRule() }
                    }
                    Rectangle {
                        x: 654; y: 0; width: 24; height: 24; radius: 6
                        color: remMa.pressed ? root.btnPressed : root.btnBg
                        opacity: rulesModel.count > 1 ? 1.0 : 0.4
                        Text { anchors.centerIn: parent; text: "−"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 14; renderType: Text.NativeRendering }
                        MouseArea { id: remMa; anchors.fill: parent; enabled: rulesModel.count > 1; onClicked: root.removeRule(ruleRow.index) }
                    }
                }
            }
        }

        Rectangle {
            x: 530; y: 286; width: 80; height: 24; radius: 6
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: root.fieldRim
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }

        Rectangle {
            x: 618; y: 286; width: 80; height: 24; radius: 6
            color: okMa.pressed ? root.btnPressed : root.btnBg
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: root.fieldRim
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "OK"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea {
                id: okMa; anchors.fill: parent
                onClicked: {
                    root.accepted(root.folderName, root.makeSmart, root.matchMode);
                    root.saved(root.editingId, root.folderName, root.makeSmart, root.matchMode, root.rules);
                }
            }
        }
    }

    Keys.onEscapePressed: root.cancelled()
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: root.visible
        onActivated: root.cancelled()
    }

}
