import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// File ▸ New Smart Album… (⌥⌘N), pixel-matched to macOS 27.3 Photos'
// IPXSmartAlbumEditorView.nib (634×145 pt base sheet expanding with live
// predicate rows).
Item {
    id: sheet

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

    readonly property var fieldChoices: ["Photo", "Keyword", "Title", "Filename", "Date Captured", "Camera Model", "Aperture", "ISO"]
    readonly property var opChoices: ["is", "is not", "contains", "does not contain", "begins with", "ends with"]

    readonly property int extraHeight: showRules ? (rules.length * 32 + 8) : 0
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
        albumName = "Untitled Smart Album";
        nameInput.text = albumName;
        matchMode = "all";
        rules = [{ field: "Photo", op: "is", value: "favorite" }];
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
        albumName = album.name || "Untitled Smart Album";
        nameInput.text = albumName;
        matchMode = album.matchMode === "any" ? "any" : "all";
        const src = Array.isArray(album.rules) && album.rules.length > 0 ? album.rules : [{ field: "Photo", op: "is", value: "favorite" }];
        rules = src.map(r => ({ field: r.field || "Photo", op: r.op || "is", value: r.value || "" }));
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
        const next = rules.slice();
        next.splice(afterIndex + 1, 0, { field: "Keyword", op: "contains", value: "" });
        rules = next;
    }

    function removeRule(idx) {
        if (rules.length <= 1) return;
        const next = rules.slice();
        next.splice(idx, 1);
        rules = next;
    }

    function cycleField(idx) {
        const next = rules.slice();
        const cur = fieldChoices.indexOf(next[idx].field);
        next[idx] = Object.assign({}, next[idx], { field: fieldChoices[(cur + 1) % fieldChoices.length] });
        rules = next;
    }

    function cycleOp(idx) {
        const next = rules.slice();
        const cur = opChoices.indexOf(next[idx].op);
        next[idx] = Object.assign({}, next[idx], { op: opChoices[(cur + 1) % opChoices.length] });
        rules = next;
    }

    function setRuleValue(idx, val) {
        const next = rules.slice();
        next[idx] = Object.assign({}, next[idx], { value: val });
        rules = next;
    }

    function submit() {
        const nm = nameInput.text.trim() || "Untitled Smart Album";
        const r = rules.slice();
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
            x: 20; y: 16.5; height: 24
            verticalAlignment: Text.AlignVCenter
            text: "Smart Album Name:"
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            x: 148; y: 16; width: 349; height: 24; radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: nameInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: nameInput
                anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                verticalAlignment: Text.AlignVCenter
                text: sheet.albumName
                onTextEdited: sheet.albumName = text
                font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
                color: sheet.headingInk
                selectionColor: Theme.textHighlight; selectedTextColor: sheet.headingInk
                selectByMouse: true
                clip: true
                Keys.onEscapePressed: sheet.dismiss()
                Keys.onReturnPressed: sheet.submit()
                Keys.onEnterPressed: sheet.submit()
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
                    Platform.MenuItem { text: "Undo"; enabled: nameInput.canUndo; onTriggered: { nameInput.undo(); sheet.albumName = nameInput.text; } }
                    Platform.MenuItem { text: "Redo"; enabled: nameInput.canRedo; onTriggered: { nameInput.redo(); sheet.albumName = nameInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: "Cut"; enabled: nameInput.selectedText.length > 0; onTriggered: { nameInput.cut(); sheet.albumName = nameInput.text; } }
                    Platform.MenuItem { text: "Copy"; enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.copy() }
                    Platform.MenuItem { text: "Paste"; enabled: nameInput.canPaste; onTriggered: { nameInput.paste(); sheet.albumName = nameInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: "Select All"; enabled: nameInput.text.length > 0; onTriggered: nameInput.selectAll() }
                }
            }
        }

        // Row 2: Match condition label
        Text {
            x: 20; y: 48.5; width: 340
            text: (sheet.showRules && sheet.rules.length > 1)
                ? ("Match " + sheet.matchMode + " of the following conditions:")
                : "Match the following condition:"
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
            MouseArea {
                enabled: sheet.showRules && sheet.rules.length > 1
                anchors.fill: parent
                onClicked: sheet.matchMode = (sheet.matchMode === "all" ? "any" : "all")
            }
        }

        // Rule container box (x=23, y=73.5, w=588, h=10 empty / expands with rows)
        Rectangle {
            x: 23; y: 73.5; width: 588; height: 10 + sheet.extraHeight
            radius: 5
            color: sheet.boxFill

            Column {
                visible: sheet.showRules
                anchors.fill: parent
                anchors.margins: 8
                spacing: 8
                Repeater {
                    model: sheet.rules
                    delegate: Item {
                        required property int index
                        required property var modelData
                        width: parent.width; height: 24

                        // Field selector pill
                        Rectangle {
                            x: 0; y: 0; width: 132; height: 24; radius: 6.5
                            color: sheet.ctrlFill
                            Text {
                                x: 10; anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 26; elide: Text.ElideRight
                                text: modelData.field
                                font.family: Theme.uiFont; font.pixelSize: 12
                                color: sheet.labelInk; renderType: Text.NativeRendering
                            }
                            Text {
                                anchors.right: parent.right; anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                text: "↕"; font.pixelSize: 10; color: sheet.labelInk
                            }
                            MouseArea { anchors.fill: parent; onClicked: sheet.cycleField(index) }
                        }

                        // Operator selector pill
                        Rectangle {
                            x: 140; y: 0; width: 132; height: 24; radius: 6.5
                            color: sheet.ctrlFill
                            Text {
                                x: 10; anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 26; elide: Text.ElideRight
                                text: modelData.op
                                font.family: Theme.uiFont; font.pixelSize: 12
                                color: sheet.labelInk; renderType: Text.NativeRendering
                            }
                            Text {
                                anchors.right: parent.right; anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                text: "↕"; font.pixelSize: 10; color: sheet.labelInk
                            }
                            MouseArea { anchors.fill: parent; onClicked: sheet.cycleOp(index) }
                        }

                        // Value field
                        Rectangle {
                            x: 280; y: 0; width: 232; height: 24; radius: 6.5
                            color: sheet.fieldFill
                            border.width: 1; border.color: saValInput.activeFocus ? "#017aff" : sheet.fieldRim
                            TextInput {
                                id: saValInput
                                anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                                verticalAlignment: Text.AlignVCenter
                                text: modelData.value
                                onTextEdited: sheet.setRuleValue(index, text)
                                font.family: Theme.uiFont; font.pixelSize: 12
                                color: sheet.headingInk
                                selectionColor: Theme.textHighlight; selectedTextColor: sheet.headingInk
                                selectByMouse: true
                                clip: true
                                Keys.onEscapePressed: sheet.dismiss()
                                Keys.onReturnPressed: sheet.submit()
                                Keys.onEnterPressed: sheet.submit()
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
                                    Platform.MenuItem { text: "Undo"; enabled: saValInput.canUndo; onTriggered: { saValInput.undo(); sheet.setRuleValue(index, saValInput.text); } }
                                    Platform.MenuItem { text: "Redo"; enabled: saValInput.canRedo; onTriggered: { saValInput.redo(); sheet.setRuleValue(index, saValInput.text); } }
                                    Platform.MenuSeparator {}
                                    Platform.MenuItem { text: "Cut"; enabled: saValInput.selectedText.length > 0; onTriggered: { saValInput.cut(); sheet.setRuleValue(index, saValInput.text); } }
                                    Platform.MenuItem { text: "Copy"; enabled: saValInput.selectedText.length > 0; onTriggered: saValInput.copy() }
                                    Platform.MenuItem { text: "Paste"; enabled: saValInput.canPaste; onTriggered: { saValInput.paste(); sheet.setRuleValue(index, saValInput.text); } }
                                    Platform.MenuSeparator {}
                                    Platform.MenuItem { text: "Select All"; enabled: saValInput.text.length > 0; onTriggered: saValInput.selectAll() }
                                }
                            }
                        }

                        // Remove (-) and Add (+) buttons
                        Rectangle {
                            x: 520; y: 2; width: 22; height: 20; radius: 10
                            color: sheet.ctrlFill
                            opacity: sheet.rules.length > 1 ? 1.0 : 0.45
                            Text { anchors.centerIn: parent; text: "−"; font.pixelSize: 13; color: sheet.labelInk }
                            MouseArea { anchors.fill: parent; onClicked: sheet.removeRule(index) }
                        }
                        Rectangle {
                            x: 548; y: 2; width: 22; height: 20; radius: 10
                            color: sheet.ctrlFill
                            Text { anchors.centerIn: parent; text: "+"; font.pixelSize: 13; color: sheet.labelInk }
                            MouseArea { anchors.fill: parent; onClicked: sheet.addRule(index) }
                        }
                    }
                }
            }
        }

        // Bottom-left match count (at runtime)
        Text {
            visible: sheet.showRules
            x: 20; y: card.height - 40; width: 266
            text: sheet.rules.length === 1 ? "1 condition active" : (sheet.rules.length + " conditions active")
            font.family: Theme.uiFont; font.pixelSize: 12; font.weight: 400; font.variableAxes: ({ opsz: 12 })
            color: sheet.dark ? "#9a9a9a" : "#707070"
            renderType: Text.NativeRendering
        }

        // Bottom-right Cancel & OK
        Rectangle {
            x: 462; y: card.height - 44; width: 70; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "Cancel"
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        Rectangle {
            x: 544; y: card.height - 44; width: 70; height: 24; radius: 7
            color: okMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed)
                : sheet.primaryFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "OK"
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    Keys.onEscapePressed: sheet.dismiss()
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
