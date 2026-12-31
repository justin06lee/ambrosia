import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Music

// Window ▸ Equalizer Presets… (⌥⌘E), pixel-matched to macOS 27.3 Music's
// EQPresets.nib (358×290 pt sheet: 215.5×250 bordered preset table +
// Rename…, Delete, and Done buttons).
Item {
    id: sheet

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool activeControls: true
    property bool showItems: true
    property alias cardItem: card
    implicitWidth: 354
    implicitHeight: 284
    property var presets: [
        "Acoustic", "Bass Booster", "Bass Reducer", "Classical",
        "Dance", "Deep", "Electronic", "Flat", "Hip Hop", "Jazz",
        "Latin", "Loudness", "Lounge", "Piano", "Pop", "R&B",
        "Rock", "Small Speakers", "Spoken Word", "Treble Booster",
        "Treble Reducer", "Vocal Booster"
    ]
    ListModel { id: presetsModel }
    function syncPresets() {
        const src = Array.isArray(presets) ? presets : [];
        const common = Math.min(presetsModel.count, src.length);
        for (let i = 0; i < common; ++i) {
            const val = String(src[i] ?? "");
            if (presetsModel.get(i).label !== val)
                presetsModel.setProperty(i, "label", val);
        }
        while (presetsModel.count > src.length)
            presetsModel.remove(presetsModel.count - 1);
        for (let i = common; i < src.length; ++i)
            presetsModel.append({ label: String(src[i] ?? "") });
        if (_selectedName !== "" && editingIndex < 0) {
            const hit = src.indexOf(_selectedName);
            if (hit >= 0 && hit !== selectedIndex)
                selectedIndex = hit;
        }
    }
    onPresetsChanged: syncPresets()
    Component.onCompleted: syncPresets()
    property int selectedIndex: -1
    property int editingIndex: -1
    property string _selectedName: ""
    onSelectedIndexChanged: {
        if (selectedIndex >= 0 && Array.isArray(presets) && selectedIndex < presets.length)
            _selectedName = String(presets[selectedIndex] ?? "");
        else
            _selectedName = "";
    }

    readonly property bool hasSelection: selectedIndex >= 0 && selectedIndex < presets.length
    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color btnFace: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color btnDisabled: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color ink: dark ? "#e5e5e5" : "#262626"
    readonly property color disabledInk: dark ? "#6d6d6d" : "#c3c3c3"

    function open() {
        editingIndex = -1;
        selectedIndex = Math.max(0, presets.indexOf(Prefs.eqPreset));
        visible = true;
    }

    function dismiss() {
        editingIndex = -1;
        visible = false;
    }

    function beginRename() {
        if (!hasSelection) return;
        editingIndex = selectedIndex;
    }

    function commitRename(idx, nextName) {
        const trimmed = nextName.trim();
        if (idx >= 0 && idx < presets.length && trimmed !== "") {
            const copy = presets.slice();
            const wasActive = copy[idx] === Prefs.eqPreset;
            copy[idx] = trimmed;
            presets = copy;
            if (wasActive) Prefs.eqPreset = trimmed;
        }
        editingIndex = -1;
    }

    function deleteSelected() {
        if (!hasSelection) return;
        const copy = presets.slice();
        copy.splice(selectedIndex, 1);
        presets = copy;
        if (selectedIndex >= copy.length)
            selectedIndex = copy.length - 1;
        if (selectedIndex >= 0)
            Prefs.eqPreset = copy[selectedIndex];
        editingIndex = -1;
    }

    anchors.fill: parent
    visible: false
    z: 45

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: {
            if (sheet.editingIndex >= 0) sheet.editingIndex = -1;
            else sheet.dismiss();
        }
    }
    Shortcut {
        sequences: ["Return", "Enter"]
        enabled: sheet.visible && !sheet.matchNib && sheet.editingIndex < 0
        onActivated: sheet.dismiss()
    }

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        visible: !sheet.matchNib
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 354
        height: 284
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#3f3d3d" : "#e5e5e5")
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

        // Bordered preset list box (x=20, y=14, w=215, h=250, 1 pt border)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 14; width: 215; height: 250
            color: sheet.tableFill
            border.width: 1
            border.color: sheet.boxBorder
            clip: true

            ListView {
                id: presetList
                visible: sheet.showItems
                anchors.fill: parent
                anchors.margins: 1
                clip: true
                model: presetsModel
                delegate: Rectangle {
                    id: row
                    required property int index
                    required property string label
                    readonly property string modelData: label
                    readonly property bool sel: index === sheet.selectedIndex
                    width: presetList.width
                    height: 22
                    color: sel ? "#017aff" : "transparent"

                    Text {
                        visible: sheet.editingIndex !== row.index
                        anchors { left: parent.left; right: parent.right; leftMargin: 8; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: row.modelData
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.weight: Font.Normal
                        font.variableAxes: ({ opsz: 13 })
                        color: row.sel ? "#ffffff" : sheet.ink
                        renderType: Text.NativeRendering
                    }

                    TextInput {
                        id: eqRenameInput
                        visible: sheet.editingIndex === row.index
                        anchors { left: parent.left; right: parent.right; leftMargin: 8; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        horizontalAlignment: TextInput.AlignLeft
                        text: row.modelData
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.weight: Font.Normal
                        font.variableAxes: ({ opsz: 13 })
                        renderType: Text.NativeRendering
                        color: row.sel ? "#ffffff" : sheet.ink
                        selectionColor: Theme.textHighlight
                        selectedTextColor: row.sel ? "#ffffff" : sheet.ink
                        selectByMouse: true
                        onVisibleChanged: {
                            if (visible) {
                                text = row.modelData;
                                forceActiveFocus();
                                selectAll();
                            }
                        }
                        Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.commitRename(row.index, text); }
                        Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.commitRename(row.index, text); }
                        Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.editingIndex = -1; }
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onPressed: (mouse) => { mouse.accepted = true; eqRenameMenu.open(); }
                        }
                        Platform.Menu {
                            id: eqRenameMenu
                            onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                            onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                            Platform.MenuItem { text: qsTr("Undo"); enabled: eqRenameInput.canUndo; onTriggered: eqRenameInput.undo() }
                            Platform.MenuItem { text: qsTr("Redo"); enabled: eqRenameInput.canRedo; onTriggered: eqRenameInput.redo() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: qsTr("Cut"); enabled: eqRenameInput.selectedText.length > 0; onTriggered: eqRenameInput.cut() }
                            Platform.MenuItem { text: qsTr("Copy"); enabled: eqRenameInput.selectedText.length > 0; onTriggered: eqRenameInput.copy() }
                            Platform.MenuItem { text: qsTr("Paste"); enabled: eqRenameInput.canPaste; onTriggered: eqRenameInput.paste() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: qsTr("Select All"); enabled: eqRenameInput.text.length > 0; onTriggered: eqRenameInput.selectAll() }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        visible: sheet.editingIndex !== row.index
                        onClicked: {
                            sheet.editingIndex = -1;
                            sheet.selectedIndex = row.index;
                            Prefs.eqPreset = row.modelData;
                        }
                        onDoubleClicked: {
                            sheet.selectedIndex = row.index;
                            sheet.beginRename();
                        }
                    }
                }
            }
        }

        // Rename… button (x=254, y=14, w=83.5, h=24, r=7)
        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 16.5
            y: 14; width: 83.5; height: 24; radius: 7
            color: (sheet.matchNib || !sheet.activeControls) ? sheet.btnFace
                : !sheet.hasSelection ? sheet.btnDisabled
                : renMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Rename...")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: (sheet.matchNib || !sheet.activeControls) ? sheet.ink
                    : sheet.hasSelection ? sheet.ink : sheet.disabledInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: renMa
                anchors.fill: parent
                enabled: sheet.hasSelection
                onClicked: sheet.beginRename()
            }
        }

        // Delete button (x=254, y=50, w=83.5, h=24, r=7)
        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 16.5
            y: 50; width: 83.5; height: 24; radius: 7
            color: (sheet.matchNib || !sheet.activeControls) ? sheet.btnFace
                : !sheet.hasSelection ? sheet.btnDisabled
                : delMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Delete")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: (sheet.matchNib || !sheet.activeControls) ? sheet.ink
                    : sheet.hasSelection ? sheet.ink : sheet.disabledInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: delMa
                anchors.fill: parent
                enabled: sheet.hasSelection
                onClicked: sheet.deleteSelected()
            }
        }

        // Done button (x=254, y=240, w=83.5, h=24, r=7)
        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 16.5
            y: 240; width: 83.5; height: 24; radius: 7
            color: (sheet.matchNib || !sheet.activeControls) ? sheet.btnFace
                : doneMa.pressed ? "#0066d6" : (sheet.dark ? "#0d7eff" : "#0078fb")
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Done")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: (!sheet.matchNib && sheet.activeControls) ? Font.Medium : Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: (!sheet.matchNib && sheet.activeControls) ? "#ffffff" : sheet.ink
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: doneMa
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }
    }
    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
