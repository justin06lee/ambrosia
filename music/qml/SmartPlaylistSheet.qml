import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// File ▸ New Smart Playlist… (⌥⌘N), pixel-matched to macOS 27.3 Music's
// SmartPlaylistEditor.nib (740×224 pt sheet: Match [media] for [all|any] of the
// following rules, divider + live rule rows, Limit to [N] [unit] selected by
// [order], Match only checked items, Live updating, ? help, Cancel / OK).
Item {
    id: sheet
    objectName: "musicSmartPlaylistSheet"

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool showRules: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 740
    implicitHeight: 224 + rulesHeight
    property bool matchEnabled: true
    property string mediaKind: "music"
    property string matchMode: "all"
    property bool limitEnabled: true
    property string limitUnit: "items"
    property string sortBy: "random"
    property bool checkedOnly: true
    property bool liveUpdating: true
    property string openMenu: ""
    property bool helpOpen: false
    property var rules: [{ field: "Artist", op: "contains", value: "" }]
    property bool _syncingSnapshot: false
    property string editingId: ""
    property string editingName: ""
    signal created(string name, var spec)
    signal updated(string id, string name, var spec)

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
        const src = Array.isArray(list) && list.length > 0 ? list : [{ field: "Artist", op: "contains", value: "" }];
        for (let i = 0; i < src.length; ++i) {
            const r = src[i] || {};
            rulesModel.append({
                field: String(r.field || "Artist"),
                op: String(r.op || "contains"),
                value: String(r.value || ""),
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

    readonly property int rulesHeight: showRules ? (Math.max(1, rulesModel.count) * 28 + 8) : 0
    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color dividerColor: Theme.increaseContrast
        ? (dark ? "#787676" : "#8e8e8e")
        : (dark ? "#3f3d3d" : "#e5e5e5")
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#3f3e3e" : "#e0e0e0")
    readonly property color chkUnchecked: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkChecked: activeControls
        ? "#017aff"
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color chkTick: activeControls
        ? "#ffffff"
        : (dark ? "#e5e5e5" : "#262626")
    readonly property color btnFace: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"

    function open() {
        editingId = "";
        editingName = "";
        matchEnabled = true;
        mediaKind = "music";
        matchMode = "all";
        limitEnabled = true;
        limitInput.text = "25";
        limitUnit = "items";
        sortBy = "random";
        checkedOnly = true;
        liveUpdating = true;
        openMenu = "";
        helpOpen = false;
        loadRules([{ field: "Artist", op: "contains", value: "" }]);
        visible = true;
    }

    function openEdit(spl) {
        if (!spl) return;
        const spec = spl.spec || {};
        editingId = String(spl.id || "");
        editingName = String(spl.name || "Smart Playlist");
        matchEnabled = spec.matchEnabled !== false;
        mediaKind = String(spec.mediaKind || "music");
        matchMode = spec.matchMode === "any" ? "any" : "all";
        limitEnabled = Boolean(spec.limitEnabled);
        limitInput.text = String(spec.limitCount || 25);
        limitUnit = String(spec.limitUnit || "items");
        sortBy = String(spec.sortBy || "random");
        checkedOnly = Boolean(spec.checkedOnly);
        liveUpdating = spec.liveUpdating !== false;
        openMenu = "";
        helpOpen = false;
        const src = Array.isArray(spec.rules) && spec.rules.length > 0 ? spec.rules : [{ field: "Artist", op: "contains", value: "" }];
        loadRules(src);
        visible = true;
    }

    function dismiss() {
        openMenu = "";
        helpOpen = false;
        editingId = "";
        editingName = "";
        visible = false;
    }

    function submit() {
        openMenu = "";
        helpOpen = false;
        visible = false;
        const id = editingId;
        const prevName = editingName;
        editingId = "";
        editingName = "";
        const copyRules = [];
        for (let i = 0; i < rulesModel.count; ++i) {
            const r = rulesModel.get(i);
            copyRules.push({ field: String(r.field || "Artist"), op: String(r.op || "contains"), value: String(r.value || "") });
        }
        const firstVal = copyRules.length > 0 ? copyRules[0].value.trim() : "";
        const plName = id !== "" ? (prevName || firstVal || "Smart Playlist") : (firstVal !== "" ? firstVal : "Smart Playlist");
        const spec = {
            matchEnabled: matchEnabled,
            mediaKind: mediaKind,
            matchMode: matchMode,
            rules: copyRules,
            limitEnabled: limitEnabled,
            limitCount: parseInt(limitInput.text, 10) || 25,
            limitUnit: limitUnit,
            sortBy: sortBy,
            checkedOnly: checkedOnly,
            liveUpdating: liveUpdating
        };
        if (id !== "")
            updated(id, plName, spec);
        else
            created(plName, spec);
    }

    function setRuleValue(idx, val) {
        if (idx < 0 || idx >= rulesModel.count) return;
        rulesModel.setProperty(idx, "value", String(val ?? ""));
        syncRulesSnapshot();
    }

    function addRule(afterIdx) {
        const at = Math.max(0, Math.min(rulesModel.count, afterIdx + 1));
        rulesModel.insert(at, { field: "Genre", op: "contains", value: "" });
        syncRulesSnapshot();
    }

    function removeRule(idx) {
        if (rulesModel.count <= 1 || idx < 0 || idx >= rulesModel.count) return;
        rulesModel.remove(idx);
        syncRulesSnapshot();
    }

    function cycleRuleField(idx) {
        if (idx < 0 || idx >= rulesModel.count) return;
        const fields = ["Artist", "Album", "Genre", "Name", "Year", "Rating", "Plays"];
        const cur = fields.indexOf(rulesModel.get(idx).field);
        rulesModel.setProperty(idx, "field", fields[(cur + 1) % fields.length]);
        syncRulesSnapshot();
    }

    function cycleRuleOp(idx) {
        if (idx < 0 || idx >= rulesModel.count) return;
        const ops = ["contains", "does not contain", "is", "is not", "begins with", "ends with"];
        const cur = ops.indexOf(rulesModel.get(idx).op);
        rulesModel.setProperty(idx, "op", ops[(cur + 1) % ops.length]);
        syncRulesSnapshot();
    }

    anchors.fill: parent
    visible: false
    z: 45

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
        width: 740
        height: 224 + sheet.rulesHeight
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
            onPressed: {
                sheet.openMenu = "";
                sheet.helpOpen = false;
            }
        }

        component CheckItem: Item {
            property string label: ""
            property bool checked: true
            signal toggled()
            width: 220; height: 16

            Rectangle {
                x: 0; y: 0; width: 16; height: 16; radius: 4.5
                color: parent.checked ? sheet.chkChecked : sheet.chkUnchecked
                Canvas {
                    visible: parent.parent.checked
                    anchors.fill: parent
                    property color tickColor: sheet.chkTick
                    onTickColorChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = tickColor;
                        ctx.lineWidth = 1.85;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(4.0, 8.2);
                        ctx.lineTo(6.8, 11.4);
                        ctx.lineTo(12.2, 4.6);
                        ctx.stroke();
                    }
                }
            }

            Text {
                x: 22
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: parent.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                onClicked: parent.toggled()
            }
        }

        component PopBtn: Rectangle {
            id: pb
            property string value: ""
            property string menuKey: ""
            property bool centerText: false
            height: 24; radius: 7
            color: pbMa.pressed ? sheet.btnPressed : sheet.btnFace

            Text {
                x: pb.centerText ? 0 : 11.5
                width: pb.centerText ? (pb.width - 20) : (pb.width - 28)
                horizontalAlignment: pb.centerText ? Text.AlignHCenter : Text.AlignLeft
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                elide: Text.ElideRight
                text: pb.value
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }

            Canvas {
                x: parent.width - 20; y: 4.5
                width: 12; height: 15
                property color inkColor: sheet.bodyInk
                onInkColorChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = inkColor;
                    ctx.lineWidth = 1.45;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.8, 6.0);
                    ctx.lineTo(6.0, 2.8);
                    ctx.lineTo(9.2, 6.0);
                    ctx.moveTo(2.8, 9.4);
                    ctx.lineTo(6.0, 12.6);
                    ctx.lineTo(9.2, 9.4);
                    ctx.stroke();
                }
            }

            MouseArea {
                id: pbMa
                anchors.fill: parent
                onClicked: {
                    sheet.helpOpen = false;
                    sheet.openMenu = (sheet.openMenu === pb.menuKey) ? "" : pb.menuKey;
                }
            }
        }

        // Row 1: [✓] Match [music ▾] for [all ▾] of the following rules:
        CheckItem {
            x: 20; y: 24; width: 62
            label: "Match"
            checked: sheet.matchEnabled
            onToggled: sheet.matchEnabled = !sheet.matchEnabled
        }
        PopBtn {
            x: 84; y: 20; width: 117.5
            value: sheet.mediaKind
            menuKey: "media"
            centerText: true
        }
        Text {
            x: 205.5; y: 24.5
            text: "for"
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }
        PopBtn {
            x: 226.5; y: 20; width: 69
            value: sheet.matchMode
            menuKey: "mode"
            centerText: true
        }
        Text {
            x: 299.5; y: 24.5
            text: "of the following rules:"
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Horizontal divider (x=38, y=56.5, w=664, h=1)
        Rectangle {
            x: 38; y: 56.5; width: 664; height: 1
            color: sheet.dividerColor
        }

        // NSPredicateEditor backdrop (x=38, y=58, w=664, h=8 + rulesHeight)
        Rectangle {
            x: 38; y: 58; width: 664; height: sheet.showRules ? sheet.rulesHeight : 8
            color: sheet.dark ? "#1f1f1f" : "#ffffff"
        }

        // Dynamic predicate rule rows (visible at runtime; collapsed for nib comparison)
        Column {
            visible: sheet.showRules
            x: 38; y: 64; width: 664
            spacing: 4
            Repeater {
                model: rulesModel
                delegate: Row {
                    id: ruleRow
                    required property int index
                    required property string field
                    required property string op
                    required property string value
                    height: 24
                    spacing: 6

                    Rectangle {
                        width: 118; height: 22; radius: 5.5
                        anchors.verticalCenter: parent.verticalCenter
                        color: sheet.btnFace
                        Text {
                            x: 9; anchors.verticalCenter: parent.verticalCenter
                            text: ruleRow.field
                            font.family: Theme.uiFont; font.pixelSize: 12
                            color: sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        MouseArea { anchors.fill: parent; onClicked: sheet.cycleRuleField(ruleRow.index) }
                    }

                    Rectangle {
                        width: 122; height: 22; radius: 5.5
                        anchors.verticalCenter: parent.verticalCenter
                        color: sheet.btnFace
                        Text {
                            x: 9; anchors.verticalCenter: parent.verticalCenter
                            text: ruleRow.op
                            font.family: Theme.uiFont; font.pixelSize: 12
                            color: sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        MouseArea { anchors.fill: parent; onClicked: sheet.cycleRuleOp(ruleRow.index) }
                    }

                    Rectangle {
                        width: 354; height: 22; radius: 5.5
                        anchors.verticalCenter: parent.verticalCenter
                        color: sheet.fieldFill
                        border.width: 1
                        border.color: splValInput.activeFocus ? "#017aff" : sheet.fieldRim
                        TextInput {
                            id: splValInput
                            objectName: "musicSmartRuleInput_" + ruleRow.index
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
                            Keys.onReturnPressed: sheet.submit()
                            Keys.onEnterPressed: sheet.submit()
                            Keys.onEscapePressed: sheet.dismiss()
                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.RightButton
                                onPressed: (mouse) => {
                                    if (mouse.button === Qt.RightButton) {
                                        splValInput.forceActiveFocus();
                                        splValCtxMenu.open();
                                    }
                                }
                            }
                            Platform.Menu {
                                id: splValCtxMenu
                                onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                                onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                                Platform.MenuItem { text: "Undo"; enabled: splValInput.canUndo; onTriggered: { splValInput.undo(); sheet.setRuleValue(ruleRow.index, splValInput.text); } }
                                Platform.MenuItem { text: "Redo"; enabled: splValInput.canRedo; onTriggered: { splValInput.redo(); sheet.setRuleValue(ruleRow.index, splValInput.text); } }
                                Platform.MenuSeparator {}
                                Platform.MenuItem { text: "Cut"; enabled: splValInput.selectedText.length > 0; onTriggered: { splValInput.cut(); sheet.setRuleValue(ruleRow.index, splValInput.text); } }
                                Platform.MenuItem { text: "Copy"; enabled: splValInput.selectedText.length > 0; onTriggered: splValInput.copy() }
                                Platform.MenuItem { text: "Paste"; enabled: splValInput.canPaste; onTriggered: { splValInput.paste(); sheet.setRuleValue(ruleRow.index, splValInput.text); } }
                                Platform.MenuSeparator {}
                                Platform.MenuItem { text: "Select All"; enabled: splValInput.text.length > 0; onTriggered: splValInput.selectAll() }
                            }
                        }
                    }

                    Rectangle {
                        width: 22; height: 22; radius: 11
                        anchors.verticalCenter: parent.verticalCenter
                        color: sheet.btnFace
                        opacity: rulesModel.count > 1 ? 1.0 : 0.45
                        Text {
                            anchors.centerIn: parent; text: "−"
                            font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        MouseArea { anchors.fill: parent; enabled: rulesModel.count > 1; onClicked: sheet.removeRule(ruleRow.index) }
                    }

                    Rectangle {
                        width: 22; height: 22; radius: 11
                        anchors.verticalCenter: parent.verticalCenter
                        color: sheet.btnFace
                        Text {
                            anchors.centerIn: parent; text: "+"
                            font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        MouseArea { anchors.fill: parent; onClicked: sheet.addRule(ruleRow.index) }
                    }
                }
            }
        }

        // Limit row (y=80 + rulesHeight)
        CheckItem {
            x: 20; y: 84 + sheet.rulesHeight; width: 68
            label: "Limit to"
            checked: sheet.limitEnabled
            onToggled: sheet.limitEnabled = !sheet.limitEnabled
        }
        Rectangle {
            x: 90.5; y: 79 + sheet.rulesHeight; width: 45; height: 26; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: limitInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: limitInput
                anchors.fill: parent
                anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.ink
                selectionColor: Theme.textHighlight; selectedTextColor: sheet.ink
                selectByMouse: true
                clip: true
                Keys.onReturnPressed: sheet.submit()
                Keys.onEnterPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
                Keys.onUpPressed: {
                    const n = parseInt(text, 10) || 0;
                    text = String(Math.min(9999, n + 1));
                }
                Keys.onDownPressed: {
                    const n = parseInt(text, 10) || 1;
                    text = String(Math.max(1, n - 1));
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            limitInput.forceActiveFocus();
                            limitCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: limitCtxMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: "Undo"; enabled: limitInput.canUndo; onTriggered: limitInput.undo() }
                    Platform.MenuItem { text: "Redo"; enabled: limitInput.canRedo; onTriggered: limitInput.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: "Cut"; enabled: limitInput.selectedText.length > 0; onTriggered: limitInput.cut() }
                    Platform.MenuItem { text: "Copy"; enabled: limitInput.selectedText.length > 0; onTriggered: limitInput.copy() }
                    Platform.MenuItem { text: "Paste"; enabled: limitInput.canPaste; onTriggered: limitInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: "Select All"; enabled: limitInput.text.length > 0; onTriggered: limitInput.selectAll() }
                }
            }
        }
        PopBtn {
            x: 138.5; y: 80 + sheet.rulesHeight; width: 96
            value: sheet.limitUnit
            menuKey: "unit"
        }
        Text {
            x: 239; y: 84.5 + sheet.rulesHeight
            text: "selected by"
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }
        PopBtn {
            x: 312.5; y: 80 + sheet.rulesHeight; width: 174
            value: sheet.sortBy
            menuKey: "sort"
        }

        // Checkboxes (y=112 & y=140)
        CheckItem {
            x: 20; y: 112 + sheet.rulesHeight
            label: "Match only checked items"
            checked: sheet.checkedOnly
            onToggled: sheet.checkedOnly = !sheet.checkedOnly
        }
        CheckItem {
            x: 20; y: 140 + sheet.rulesHeight
            label: "Live updating"
            checked: sheet.liveUpdating
            onToggled: sheet.liveUpdating = !sheet.liveUpdating
        }

        // Circular ? help button (x=20, y=180, 24×24, r=12)
        Rectangle {
            x: 20; y: 180 + sheet.rulesHeight; width: 24; height: 24; radius: 12
            color: helpMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "?"
                font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium
                font.variableAxes: ({ opsz: 15 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: helpMa
                anchors.fill: parent
                onClicked: {
                    sheet.openMenu = "";
                    sheet.helpOpen = !sheet.helpOpen;
                }
            }
        }

        Rectangle {
            visible: sheet.helpOpen
            z: 30
            x: 20; y: 134 + sheet.rulesHeight; width: 260; height: 40; radius: 8
            color: Theme.dark ? "#2c2c2c" : "#f9f9f9"
            border.width: 1; border.color: Theme.dark ? "#4a4a4a" : "#d8d8d8"
            Text {
                anchors.fill: parent; anchors.margins: 8
                text: "Smart Playlists automatically include songs matching your chosen rules."
                wrapMode: Text.WordWrap
                font.family: Theme.uiFont; font.pixelSize: 10; color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
        }

        // Cancel button (x=576, y=180, w=66, h=24, r=7)
        Rectangle {
            x: 576; y: 180 + sheet.rulesHeight; width: 66; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "Cancel"
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK button (x=654, y=180, w=66, h=24, r=7)
        Rectangle {
            x: 654; y: 180 + sheet.rulesHeight; width: 66; height: 24; radius: 7
            color: !sheet.activeControls ? sheet.btnFace
                : okMa.pressed ? "#0066d6" : "#017aff"
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "OK"
                font.family: Theme.uiFont; font.pixelSize: 13
                font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.activeControls ? "#ffffff" : sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: sheet.submit() }
        }

        // Shared pop-up dropdown menu
        Rectangle {
            readonly property var menuConfig: {
                if (sheet.openMenu === "media") return { x: 84, y: 46, w: 126, cur: sheet.mediaKind, items: ["music", "movies", "TV shows", "podcasts", "audiobooks", "all media"], pick: (v) => sheet.mediaKind = v };
                if (sheet.openMenu === "mode") return { x: 226.5, y: 46, w: 72, cur: sheet.matchMode, items: ["all", "any"], pick: (v) => sheet.matchMode = v };
                if (sheet.openMenu === "unit") return { x: 138.5, y: 106 + sheet.rulesHeight, w: 102, cur: sheet.limitUnit, items: ["minutes", "hours", "MB", "GB", "items"], pick: (v) => sheet.limitUnit = v };
                if (sheet.openMenu === "sort") return { x: 312.5, y: 106 + sheet.rulesHeight, w: 184, cur: sheet.sortBy, items: ["random", "album", "artist", "genre", "name", "highest rating", "most recently played", "most often played", "most recently added"], pick: (v) => sheet.sortBy = v };
                return null;
            }
            visible: menuConfig !== null
            z: 35
            x: menuConfig ? menuConfig.x : 0
            y: menuConfig ? menuConfig.y : 0
            width: menuConfig ? menuConfig.w : 100
            height: popCol.implicitHeight + 8
            radius: 7
            color: Theme.dark ? "#2b2b2b" : "#f8f8f8"
            border.width: 1
            border.color: Theme.dark ? "#464646" : "#d8d8d8"

            Column {
                id: popCol
                x: 4; y: 4; width: parent.width - 8
                Repeater {
                    model: parent.parent.menuConfig ? parent.parent.menuConfig.items : []
                    delegate: Rectangle {
                        required property string modelData
                        width: parent.width; height: 22; radius: 4
                        color: itemMa.containsMouse ? "#017aff" : "transparent"
                        Text {
                            x: 16; anchors.verticalCenter: parent.verticalCenter
                            text: modelData
                            font.family: Theme.uiFont; font.pixelSize: 12
                            color: itemMa.containsMouse ? "#ffffff" : sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        Text {
                            visible: parent.parent.parent.menuConfig && modelData === parent.parent.parent.menuConfig.cur
                            x: 4; anchors.verticalCenter: parent.verticalCenter
                            text: "✓"
                            font.family: Theme.uiFont; font.pixelSize: 11
                            color: itemMa.containsMouse ? "#ffffff" : sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            id: itemMa
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                if (parent.parent.parent.menuConfig)
                                    parent.parent.parent.menuConfig.pick(modelData);
                                sheet.openMenu = "";
                            }
                        }
                    }
                }
            }
        }
    }

    Keys.onEscapePressed: sheet.dismiss()
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
