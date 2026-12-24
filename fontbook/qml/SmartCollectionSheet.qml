import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import FontBook
import "fontbook.mjs" as Book

// File ▸ New Smart Collection… (⌥⌘N) / Edit Smart Collection… sheet.
Item {
    id: sheet

    required property var window
    property bool dark: Look.dark
    property string editingId: ""
    property string collectionName: "Untitled Smart Collection"
    property string matchMode: "all"
    property var rules: [{ field: "family", op: "contains", value: "" }]

    signal saved(string id, string name, string match, var rules)

    function openNew() {
        editingId = "";
        collectionName = "Untitled Smart Collection";
        matchMode = "all";
        rules = [{ field: "family", op: "contains", value: "" }];
        visible = true;
        nameInput.forceActiveFocus();
        nameInput.selectAll();
    }
    function openEdit(sc) {
        if (!sc)
            return;
        editingId = sc.id || "";
        collectionName = sc.name || "Untitled Smart Collection";
        matchMode = sc.match === "any" ? "any" : "all";
        rules = (sc.rules && sc.rules.length > 0)
            ? sc.rules.map(r => ({ field: r.field || "family", op: r.op || "contains", value: r.value || "" }))
            : [{ field: "family", op: "contains", value: "" }];
        visible = true;
        nameInput.forceActiveFocus();
        nameInput.selectAll();
    }
    function dismiss() {
        visible = false;
        if (window && window.takeKeys)
            window.takeKeys();
    }
    function updateRule(idx, patch) {
        const next = rules.slice();
        next[idx] = Object.assign({}, next[idx], patch);
        rules = next;
    }
    function addRuleAfter(idx) {
        const next = rules.slice();
        next.splice(idx + 1, 0, { field: "family", op: "contains", value: "" });
        rules = next;
    }
    function removeRuleAt(idx) {
        if (rules.length <= 1)
            return;
        const next = rules.slice();
        next.splice(idx, 1);
        rules = next;
    }
    function submit() {
        const clean = collectionName.trim() || "Untitled Smart Collection";
        const payload = rules.map(r => ({ field: r.field, op: r.op, value: String(r.value ?? "").trim() }));
        const id = editingId;
        const mode = matchMode;
        visible = false;
        if (window && window.takeKeys)
            window.takeKeys();
        saved(id, clean, mode, payload);
    }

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
        width: 520
        height: body.implicitHeight + 36
        radius: 14
        color: sheet.dark ? "#282726" : "#f6f6f6"
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (sheet.dark ? "#92908e" : "#6e6e6e")
            : (sheet.dark ? "#464544" : "#d4d4d4")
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

        Column {
            id: body
            x: 20
            y: 18
            width: parent.width - 40
            spacing: 12

            Label {
                text: sheet.editingId === "" ? "New Smart Collection" : "Edit Smart Collection"
                font.pixelSize: 13
                font.weight: 700
                color: sheet.dark ? "#fbfbfb" : "#050505"
            }

            Row {
                width: parent.width
                spacing: 8
                Label {
                    width: 112
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignRight
                    text: "Collection Name:"
                    font.pixelSize: 12
                    color: sheet.dark ? "#e5e5e5" : "#262626"
                }
                Rectangle {
                    width: parent.width - 120
                    height: 24
                    radius: 5
                    color: sheet.dark ? "#171717" : "#ffffff"
                    border.width: 1
                    border.color: nameInput.activeFocus
                        ? Theme.accent.bg
                        : ((Theme.increaseContrast || Theme.showBorders)
                            ? (sheet.dark ? "#8e8c8a" : "#707070")
                            : (sheet.dark ? "#3f3e3e" : "#dcdcdc"))
                    TextInput {
                        id: nameInput
                        anchors.fill: parent
                        anchors.leftMargin: 7
                        anchors.rightMargin: 7
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        text: sheet.collectionName
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: sheet.dark ? "#fbfbfb" : "#111111"
                        selectionColor: Theme.textHighlight
                        selectedTextColor: sheet.dark ? "#ffffff" : "#111111"
                        selectByMouse: true
                        renderType: Text.NativeRendering
                        onTextEdited: sheet.collectionName = text
                        Keys.onReturnPressed: sheet.submit()
                        Keys.onEnterPressed: sheet.submit()
                        Keys.onEscapePressed: sheet.dismiss()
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
                            Platform.MenuItem { text: "Undo"; enabled: nameInput.canUndo; onTriggered: { nameInput.undo(); sheet.collectionName = nameInput.text; } }
                            Platform.MenuItem { text: "Redo"; enabled: nameInput.canRedo; onTriggered: { nameInput.redo(); sheet.collectionName = nameInput.text; } }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: "Cut"; enabled: nameInput.selectedText.length > 0; onTriggered: { nameInput.cut(); sheet.collectionName = nameInput.text; } }
                            Platform.MenuItem { text: "Copy"; enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.copy() }
                            Platform.MenuItem { text: "Paste"; enabled: nameInput.canPaste; onTriggered: { nameInput.paste(); sheet.collectionName = nameInput.text; } }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: "Select All"; enabled: nameInput.text.length > 0; onTriggered: nameInput.selectAll() }
                        }
                    }
                }
            }

            Row {
                spacing: 6
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Match"
                    font.pixelSize: 12
                    color: sheet.dark ? "#e5e5e5" : "#262626"
                }
                PrefPopup {
                    width: 72
                    small: true
                    dark: sheet.dark
                    items: [{ text: "all", value: "all" }, { text: "any", value: "any" }]
                    current: sheet.matchMode
                    onChosen: (v) => sheet.matchMode = v
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "of the following conditions:"
                    font.pixelSize: 12
                    color: sheet.dark ? "#e5e5e5" : "#262626"
                }
            }

            Column {
                width: parent.width
                spacing: 6
                Repeater {
                    model: sheet.rules
                    delegate: Row {
                        id: ruleRow
                        required property int index
                        required property var modelData
                        width: parent.width
                        spacing: 6

                        PrefPopup {
                            width: 118
                            small: true
                            dark: sheet.dark
                            items: Book.smartFields
                            current: ruleRow.modelData.field
                            onChosen: (v) => sheet.updateRule(ruleRow.index, { field: v })
                        }
                        PrefPopup {
                            width: 124
                            small: true
                            dark: sheet.dark
                            items: Book.smartOps
                            current: ruleRow.modelData.op
                            onChosen: (v) => sheet.updateRule(ruleRow.index, { op: v })
                        }
                        Rectangle {
                            width: parent.width - 118 - 124 - 52 - 24
                            height: 22
                            radius: 5
                            color: sheet.dark ? "#171717" : "#ffffff"
                            border.width: 1
                            border.color: valInput.activeFocus
                                ? Theme.accent.bg
                                : ((Theme.increaseContrast || Theme.showBorders)
                                    ? (sheet.dark ? "#8e8c8a" : "#707070")
                                    : (sheet.dark ? "#3f3e3e" : "#dcdcdc"))
                            TextInput {
                                id: valInput
                                anchors.fill: parent
                                anchors.leftMargin: 6
                                anchors.rightMargin: 6
                                verticalAlignment: TextInput.AlignVCenter
                                clip: true
                                text: ruleRow.modelData.value
                                font.family: Theme.uiFont
                                font.pixelSize: 12
                                color: sheet.dark ? "#fbfbfb" : "#111111"
                                selectionColor: Theme.textHighlight
                                selectedTextColor: sheet.dark ? "#ffffff" : "#111111"
                                selectByMouse: true
                                renderType: Text.NativeRendering
                                onTextEdited: sheet.updateRule(ruleRow.index, { value: text })
                                Keys.onReturnPressed: sheet.submit()
                                Keys.onEnterPressed: sheet.submit()
                                Keys.onEscapePressed: sheet.dismiss()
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
                                    Platform.MenuItem { text: "Undo"; enabled: valInput.canUndo; onTriggered: { valInput.undo(); sheet.updateRule(ruleRow.index, { value: valInput.text }); } }
                                    Platform.MenuItem { text: "Redo"; enabled: valInput.canRedo; onTriggered: { valInput.redo(); sheet.updateRule(ruleRow.index, { value: valInput.text }); } }
                                    Platform.MenuSeparator {}
                                    Platform.MenuItem { text: "Cut"; enabled: valInput.selectedText.length > 0; onTriggered: { valInput.cut(); sheet.updateRule(ruleRow.index, { value: valInput.text }); } }
                                    Platform.MenuItem { text: "Copy"; enabled: valInput.selectedText.length > 0; onTriggered: valInput.copy() }
                                    Platform.MenuItem { text: "Paste"; enabled: valInput.canPaste; onTriggered: { valInput.paste(); sheet.updateRule(ruleRow.index, { value: valInput.text }); } }
                                    Platform.MenuSeparator {}
                                    Platform.MenuItem { text: "Select All"; enabled: valInput.text.length > 0; onTriggered: valInput.selectAll() }
                                }
                            }
                        }
                        PushButton {
                            width: 22; height: 22
                            text: "−"
                            enabled: sheet.rules.length > 1
                            onClicked: sheet.removeRuleAt(ruleRow.index)
                        }
                        PushButton {
                            width: 22; height: 22
                            text: "+"
                            onClicked: sheet.addRuleAfter(ruleRow.index)
                        }
                    }
                }
            }

            Item {
                width: parent.width
                height: 26
                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    PushButton { width: 72; height: 24; text: "Cancel"; onClicked: sheet.dismiss() }
                    PushButton { width: 64; height: 24; text: "OK"; primary: true; onClicked: sheet.submit() }
                }
            }
        }
    }

    Keys.onEscapePressed: sheet.dismiss()
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: sheet.dismiss()
    }

}
