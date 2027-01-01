import QtQuick
import Ambrosia

// Photos Keyword Manager sheet (501x300 pt, measured offscreen from macOS 27.3
// Photos.app IPXKeywordsManager.nib).
Item {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    focus: true

    property bool dark: Theme.dark
    property var keywords: []
    property int selectedIndex: -1
    property string _selectedKey: ""
    onSelectedIndexChanged: {
        if (selectedIndex >= 0 && Array.isArray(keywords) && selectedIndex < keywords.length)
            _selectedKey = String(keywords[selectedIndex]?.name ?? "");
        else
            _selectedKey = "";
    }
    onKeywordsChanged: {
        if (_selectedKey === "" || !Array.isArray(keywords))
            return;
        const idx = keywords.findIndex(k => String(k?.name ?? "") === _selectedKey);
        if (idx >= 0 && idx !== selectedIndex)
            selectedIndex = idx;
    }
    // Inline prompt state when Add / Rename / Shortcut is active ("" in idle/nib mode)
    property string editingMode: ""
    property string editingText: ""
    // Confirmation prompt before removing a keyword from all photos
    property string pendingDeleteName: ""

    signal addRequested()
    signal removeRequested()
    signal renameRequested()
    signal shortcutRequested()
    signal editCommitted(string mode, string value)
    signal keywordToggled(string name)
    signal accepted()

    onEditingModeChanged: {
        if (editingMode !== "") {
            Qt.callLater(() => {
                kwInlineInput.forceActiveFocus();
                kwInlineInput.selectAll();
            });
        } else if (visible) {
            Qt.callLater(() => root.forceActiveFocus());
        }
    }
    onVisibleChanged: {
        if (!visible)
            pendingDeleteName = "";
        else if (editingMode === "")
            Qt.callLater(() => root.forceActiveFocus());
    }

    Keys.onPressed: (event) => {
        if (root.pendingDeleteName !== "") {
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                root.pendingDeleteName = "";
                root.removeRequested();
                event.accepted = true;
            }
            return;
        }
        if (root.editingMode !== "")
            return;
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            root.accepted();
            event.accepted = true;
            return;
        }
        if (!(event.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier)) && event.text && event.text.length === 1) {
            const ch = event.text.toUpperCase();
            if (/^[A-Z0-9]$/.test(ch)) {
                for (let i = 0; i < root.keywords.length; ++i) {
                    if (String(root.keywords[i].shortcut || "").toUpperCase() === ch) {
                        root.selectedIndex = i;
                        root.keywordToggled(String(root.keywords[i].name || ""));
                        event.accepted = true;
                        return;
                    }
                }
            }
        }
    }

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: root.visible
        onActivated: {
            if (root.pendingDeleteName !== "") {
                root.pendingDeleteName = "";
            } else if (root.editingMode !== "") {
                root.editingMode = "";
                root.editingText = "";
            } else {
                root.accepted();
            }
        }
    }

    implicitWidth: 501
    implicitHeight: 300

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e5e5e5" : "#262626"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color zebraAlt: dark ? "#2d2d2d" : "#f4f5f5"
    readonly property color tableRim: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color hdrSep: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color hdrSubSep: dark ? "#323232" : "#e8e8e8"
    readonly property color colTick: dark ? "#444444" : "#e5e5e5"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color segDiv: dark ? "#696767" : "#b4b4b4"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        // Keyword table (14, 20, 473x233)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 14; y: 20
            width: 473; height: 233
            color: root.tableBg
            border.width: 1
            border.color: root.tableRim
            clip: true

            // Zebra rows (19pt pitch starting at y=29 inside box)
            Item {
                anchors.left: parent.left; anchors.leftMargin: 1; y: 29
                width: 471; height: 203
                clip: true
                Repeater {
                    model: 12
                    delegate: Rectangle {
                        required property int index
                        anchors.left: parent.left; y: index * 19
                        width: 471; height: 19
                        color: (index % 2 === 1) ? root.zebraAlt : root.tableBg
                    }
                }

                ListView {
                    anchors.fill: parent
                    model: root.keywords
                    ScrollKeeper { scopeKey: "keywords"; keyRole: "name" }
                    delegate: Rectangle {
                        objectName: "kwRow_" + index
                        required property var modelData
                        required property int index
                        width: ListView.view.width; height: 19
                        color: index === root.selectedIndex ? (root.dark ? "#2c4a75" : "#0066ff") : "transparent"
                        Text {
                            anchors.left: parent.left; anchors.leftMargin: 10; width: 390; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter
                            text: modelData.name || ""
                            textFormat: Text.PlainText
                            color: index === root.selectedIndex ? "#ffffff" : root.ink
                            font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering
                        }
                        Text {
                            anchors.left: parent.left; anchors.leftMargin: 407; width: 58; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter
                            text: modelData.shortcut || ""
                            textFormat: Text.PlainText
                            color: index === root.selectedIndex ? "#ffffff" : root.ink
                            font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.selectedIndex = index
                            onDoubleClicked: {
                                root.selectedIndex = index;
                                root.keywordToggled(String(modelData.name || ""));
                            }
                        }
                    }
                }
            }

            // Header labels
            Text { anchors.left: parent.left; anchors.leftMargin: 11; y: 8.5; text: qsTr("Keyword"); color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
            Text { anchors.left: parent.left; anchors.leftMargin: 408; y: 8.5; text: qsTr("Shortcut"); color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }

            // Column divider tick (x=416 in root => x=402 inside box)
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 402; y: 7; width: 1; height: 16; color: root.colTick }

            // Header bottom hairline
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 1; y: 28; width: 471; height: 1; color: root.hdrSep }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 1; y: 29; width: 471; height: 0.5; color: root.hdrSubSep }
        }

        // + | - segmented control (14, 265, 64x24, r=7) — keep + left of - physically
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 14; y: 265; width: 64; height: 24; radius: 7
            color: root.btnBg
            Item {
                anchors.fill: parent
                LayoutMirroring.enabled: false
                LayoutMirroring.childrenInherit: true
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 11; y: 11.5; width: 10; height: 1.25; radius: 0.5; color: root.ink }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 15.375; y: 7; width: 1.25; height: 10; radius: 0.5; color: root.ink }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 32; y: 5; width: 1; height: 14; color: root.segDiv }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 43; y: 11.5; width: 10; height: 1.25; radius: 0.5; color: root.ink }
                MouseArea { objectName: "kwAddBtn"; anchors.left: parent.left; y: 0; width: 32; height: 24; onClicked: root.addRequested() }
                MouseArea {
                    objectName: "kwRemoveBtn"
                    anchors.left: parent.left; anchors.leftMargin: 32; y: 0; width: 32; height: 24
                    onClicked: {
                        if (root.selectedIndex >= 0 && root.selectedIndex < root.keywords.length)
                            root.pendingDeleteName = String(root.keywords[root.selectedIndex].name || "");
                    }
                }
            }
        }

        Rectangle {
            objectName: "kwRenameBtn"
            anchors.left: parent.left; anchors.leftMargin: 84; y: 265; width: 73; height: 24; radius: 7
            color: renMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.horizontalCenterOffset: -1; anchors.verticalCenterOffset: 0.5; text: qsTr("Rename"); color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: renMa; anchors.fill: parent; onClicked: root.renameRequested() }
        }

        Rectangle {
            objectName: "kwShortcutBtn"
            anchors.left: parent.left; anchors.leftMargin: 163; y: 265; width: 76.5; height: 24; radius: 7
            color: scMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Shortcut"); color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: scMa; anchors.fill: parent; onClicked: root.shortcutRequested() }
        }

        // Inline entry pill when Add / Rename / Shortcut is triggered (hidden in idle/nib mode)
        Rectangle {
            visible: root.editingMode !== ""
            anchors.left: parent.left; anchors.leftMargin: 246; y: 265; width: 168; height: 24; radius: 6
            color: root.tableBg
            border.width: 1
            border.color: root.dark ? "#5a8dee" : "#007aff"
            TextInput {
                id: kwInlineInput
                objectName: "kwInlineInput"
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 12
                clip: true
                text: root.editingText
                onTextEdited: root.editingText = text
                function commitInline() {
                    const m = root.editingMode;
                    const v = text.trim();
                    root.editingMode = "";
                    root.editingText = "";
                    root.forceActiveFocus();
                    if (v !== "" || m === "shortcut")
                        root.editCommitted(m, v);
                }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } commitInline(); event.accepted = true; }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } commitInline(); event.accepted = true; }
            }
        }

        Rectangle {
            objectName: "kwOkBtn"
            anchors.left: parent.left; anchors.leftMargin: 421; y: 265; width: 66; height: 24; radius: 7
            color: okMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("OK"); color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea {
                id: okMa
                anchors.fill: parent
                onClicked: {
                    if (root.editingMode !== "") {
                        const m = root.editingMode;
                        const v = kwInlineInput.text.trim();
                        root.editingMode = "";
                        root.editingText = "";
                        if (v !== "" || m === "shortcut")
                            root.editCommitted(m, v);
                    } else {
                        root.accepted();
                    }
                }
            }
        }

        // Confirmation overlay before deleting a keyword from all photos (hidden unless pendingDeleteName != "")
        Rectangle {
            id: confirmDeleteOverlay
            objectName: "kwDeleteConfirmOverlay"
            visible: root.pendingDeleteName !== ""
            anchors.fill: parent
            radius: 12
            color: Qt.rgba(0, 0, 0, root.dark ? 0.55 : 0.25)
            z: 20
            MouseArea { anchors.fill: parent }
            Rectangle {
                anchors.centerIn: parent
                width: 340; height: 132; radius: 11
                color: root.dark ? "#2c2b2b" : "#f7f7f7"
                border.width: 1
                border.color: root.dark ? "#474646" : "#d0d0d0"
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 18; y: 16; width: 304
                    text: qsTr("Are you sure you want to delete the keyword “%1”?").arg(root.pendingDeleteName)
                    color: root.ink
                    font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold
                    wrapMode: Text.WordWrap
                    textFormat: Text.PlainText
                    renderType: Text.NativeRendering
                }
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 18; y: 56; width: 304
                    text: qsTr("This keyword will be removed from all photos in your library.")
                    color: root.dark ? "#b0b0b0" : "#555555"
                    font.family: Theme.uiFont; font.pixelSize: 11
                    wrapMode: Text.WordWrap
                    textFormat: Text.PlainText
                    renderType: Text.NativeRendering
                }
                Rectangle {
                    anchors.left: parent.left; anchors.leftMargin: 174; y: 94; width: 70; height: 24; radius: 6
                    color: delCancelMa.pressed ? root.btnPressed : root.btnBg
                    Text { anchors.centerIn: parent; text: qsTr("Cancel"); color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
                    MouseArea { id: delCancelMa; objectName: "kwDeleteCancelBtn"; anchors.fill: parent; onClicked: root.pendingDeleteName = "" }
                }
                Rectangle {
                    anchors.left: parent.left; anchors.leftMargin: 252; y: 94; width: 70; height: 24; radius: 6
                    color: delOkMa.pressed ? "#b82a24" : "#d93830"
                    Text { anchors.centerIn: parent; text: qsTr("Delete"); color: "#ffffff"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; renderType: Text.NativeRendering }
                    MouseArea {
                        id: delOkMa
                        objectName: "kwDeleteConfirmBtn"
                        anchors.fill: parent
                        onClicked: {
                            root.pendingDeleteName = "";
                            root.removeRequested();
                        }
                    }
                }
            }
        }
    }
    FocusTrap {
        active: root.visible
        target: root
    }
}
