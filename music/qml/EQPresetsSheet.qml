import QtQuick
import QtQuick.Effects
import Ambrosia
import Music

// Window ▸ Equalizer Presets… (⌥⌘E), pixel-matched to macOS 26 Music's
// EQPresets.nib (354×284 pt sheet: 215×250 bordered preset table +
// Rename…, Delete, and Done buttons).
Item {
    id: sheet

    property bool activeControls: true
    property bool showItems: true
    property alias cardItem: card
    property var presets: [
        "Acoustic", "Bass Booster", "Bass Reducer", "Classical",
        "Dance", "Deep", "Electronic", "Flat", "Hip Hop", "Jazz",
        "Latin", "Loudness", "Lounge", "Piano", "Pop", "R&B",
        "Rock", "Small Speakers", "Spoken Word", "Treble Booster",
        "Treble Reducer", "Vocal Booster"
    ]
    property int selectedIndex: -1
    property int editingIndex: -1

    readonly property bool hasSelection: selectedIndex >= 0 && selectedIndex < presets.length
    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color btnFace: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color btnPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color btnDisabled: Theme.dark ? "#2b2b2b" : "#f7f7f7"
    readonly property color ink: Theme.dark ? "#e5e5e5" : "#262626"
    readonly property color disabledInk: Theme.dark ? "#666666" : "#b8b8b8"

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

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#40000000" : "#26000000"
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
        width: 354
        height: 284
        radius: 16
        color: sheet.ground
        border.width: 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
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
            x: 20; y: 14; width: 215; height: 250
            color: sheet.ground
            border.width: 1
            border.color: sheet.boxBorder
            clip: true

            ListView {
                id: presetList
                visible: sheet.showItems
                anchors.fill: parent
                anchors.margins: 1
                clip: true
                model: sheet.presets
                delegate: Rectangle {
                    id: row
                    required property int index
                    required property string modelData
                    readonly property bool sel: index === sheet.selectedIndex
                    width: presetList.width
                    height: 22
                    color: sel ? "#017aff" : "transparent"

                    Text {
                        visible: sheet.editingIndex !== row.index
                        x: 8
                        width: parent.width - 16
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: row.modelData
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        color: row.sel ? "#ffffff" : sheet.ink
                        renderType: Text.NativeRendering
                    }

                    TextInput {
                        visible: sheet.editingIndex === row.index
                        x: 8
                        width: parent.width - 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        color: row.sel ? "#ffffff" : sheet.ink
                        selectionColor: "#4da3ff"
                        selectedTextColor: "#ffffff"
                        onVisibleChanged: {
                            if (visible) {
                                text = row.modelData;
                                forceActiveFocus();
                                selectAll();
                            }
                        }
                        Keys.onReturnPressed: sheet.commitRename(row.index, text)
                        Keys.onEnterPressed: sheet.commitRename(row.index, text)
                        Keys.onEscapePressed: sheet.editingIndex = -1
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

        // Rename… button (x=254, y=14, w=83.5, h=24, r=6.5)
        Rectangle {
            x: 254; y: 14; width: 83.5; height: 24; radius: 6.5
            color: !sheet.activeControls ? sheet.btnFace
                : !sheet.hasSelection ? sheet.btnDisabled
                : renMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                text: "Rename..."
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                color: !sheet.activeControls ? sheet.ink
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

        // Delete button (x=254, y=50, w=83.5, h=24, r=6.5)
        Rectangle {
            x: 254; y: 50; width: 83.5; height: 24; radius: 6.5
            color: !sheet.activeControls ? sheet.btnFace
                : !sheet.hasSelection ? sheet.btnDisabled
                : delMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                text: "Delete"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                color: !sheet.activeControls ? sheet.ink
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

        // Done button (x=254, y=240, w=83.5, h=24, r=6.5)
        Rectangle {
            x: 254; y: 240; width: 83.5; height: 24; radius: 6.5
            color: !sheet.activeControls ? sheet.btnFace
                : doneMa.pressed ? "#0066d6" : "#017aff"
            Text {
                anchors.centerIn: parent
                text: "Done"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: sheet.activeControls ? 500 : 400
                color: sheet.activeControls ? "#ffffff" : sheet.ink
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: doneMa
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }
    }
}
