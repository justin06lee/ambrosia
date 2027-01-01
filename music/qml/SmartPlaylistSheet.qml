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
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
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
    property int _openPopups: 0
    readonly property var fieldOptions: ["Artist", "Album", "Genre", "Name", "Year", "Rating", "Plays"]
    readonly property var opOptions: ["contains", "does not contain", "is", "is not", "begins with", "ends with"]
    readonly property var mediaOptions: ["music", "movies", "TV shows", "podcasts", "audiobooks", "all media"]
    readonly property var modeOptions: ["all", "any"]
    readonly property var unitOptions: ["minutes", "hours", "MB", "GB", "items"]
    readonly property var sortOptions: ["random", "album", "artist", "genre", "name", "highest rating", "most recently played", "most often played", "most recently added"]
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

    function setRuleField(idx, val) {
        if (idx < 0 || idx >= rulesModel.count) return;
        rulesModel.setProperty(idx, "field", String(val || "Artist"));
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
            id: chkRoot
            property string label: ""
            property bool checked: true
            signal toggled()
            implicitWidth: 22 + chkLbl.implicitWidth
            width: Math.max(implicitWidth, 62)
            height: 16
            activeFocusOnTab: true
            Accessible.role: Accessible.CheckBox
            Accessible.name: label
            Accessible.checked: checked
            Keys.onSpacePressed: (event) => { toggled(); event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.submit(); event.accepted = true; }

            Rectangle {
                anchors.left: parent.left; y: 0; width: 16; height: 16; radius: 4.5
                color: chkRoot.checked ? sheet.chkChecked : sheet.chkUnchecked
                Rectangle {
                    visible: chkRoot.activeFocus
                    anchors.fill: parent; anchors.margins: -3; radius: 7
                    color: "transparent"; border.width: 2.5
                    border.color: sheet.dark ? "#286d9b" : "#97b7fb"
                }
                Canvas {
                    visible: chkRoot.checked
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
                id: chkLbl
                anchors.left: parent.left
                anchors.leftMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: chkRoot.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                onClicked: chkRoot.toggled()
            }
        }

        // Row 1: [✓] Match [music ▾] for [all ▾] of the following rules:
        Row {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20
            spacing: 6

            CheckItem {
                anchors.verticalCenter: parent.verticalCenter
                width: sheet.matchNib ? 62 : Math.max(62, implicitWidth)
                label: qsTr("Match")
                checked: sheet.matchEnabled
                onToggled: sheet.matchEnabled = !sheet.matchEnabled
            }
            PopupButton {
                objectName: "musicSmartMediaPopup"
                anchors.verticalCenter: parent.verticalCenter
                width: 117.5; height: 24; radius: 7
                dark: sheet.dark
                fillColor: sheet.btnFace
                pressedColor: sheet.btnPressed
                inkColor: sheet.bodyInk
                centerText: true
                accessibleLabel: qsTr("Media kind")
                items: [
                    { text: qsTr("music"), value: "music" },
                    { text: qsTr("movies"), value: "movies" },
                    { text: qsTr("TV shows"), value: "TV shows" },
                    { text: qsTr("podcasts"), value: "podcasts" },
                    { text: qsTr("audiobooks"), value: "audiobooks" },
                    { text: qsTr("all media"), value: "all media" },
                ]
                current: sheet.mediaKind
                onChosen: (v) => sheet.mediaKind = v
                onMenuOpenChanged: sheet._openPopups += menuOpen ? 1 : -1
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("for")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.ink
                renderType: Text.NativeRendering
            }
            PopupButton {
                objectName: "musicSmartMatchPopup"
                anchors.verticalCenter: parent.verticalCenter
                width: 69; height: 24; radius: 7
                dark: sheet.dark
                fillColor: sheet.btnFace
                pressedColor: sheet.btnPressed
                inkColor: sheet.bodyInk
                centerText: true
                accessibleLabel: qsTr("Match mode")
                items: [{ text: qsTr("all"), value: "all" }, { text: qsTr("any"), value: "any" }]
                current: sheet.matchMode
                onChosen: (v) => sheet.matchMode = v
                onMenuOpenChanged: sheet._openPopups += menuOpen ? 1 : -1
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("of the following rules:")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.ink
                renderType: Text.NativeRendering
            }
        }

        // Horizontal divider (x=38, y=56.5, w=664, h=1)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 38; y: 56.5; width: 664; height: 1
            color: sheet.dividerColor
        }

        // NSPredicateEditor backdrop (x=38, y=58, w=664, h=8 + rulesHeight)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 38; y: 58; width: 664; height: sheet.showRules ? sheet.rulesHeight : 8
            color: sheet.dark ? "#1f1f1f" : "#ffffff"
        }

        // Dynamic predicate rule rows (visible at runtime; collapsed for nib comparison)
        Column {
            visible: sheet.showRules
            anchors.left: parent.left; anchors.leftMargin: 38; y: 64; width: 664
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

                    PopupButton {
                        objectName: "musicSmartRuleField_" + ruleRow.index
                        width: 118; height: 22; small: true; radius: 5.5
                        anchors.verticalCenter: parent.verticalCenter
                        dark: sheet.dark
                        fillColor: sheet.btnFace
                        pressedColor: sheet.btnPressed
                        inkColor: sheet.bodyInk
                        accessibleLabel: qsTr("Rule field")
                        items: [
                            { text: qsTr("Artist"), value: "Artist" },
                            { text: qsTr("Album"), value: "Album" },
                            { text: qsTr("Genre"), value: "Genre" },
                            { text: qsTr("Name"), value: "Name" },
                            { text: qsTr("Year"), value: "Year" },
                            { text: qsTr("Rating"), value: "Rating" },
                            { text: qsTr("Plays"), value: "Plays" },
                        ]
                        current: ruleRow.field
                        onChosen: (v) => sheet.setRuleField(ruleRow.index, v)
                        onMenuOpenChanged: sheet._openPopups += menuOpen ? 1 : -1
                    }

                    PopupButton {
                        objectName: "musicSmartRuleOp_" + ruleRow.index
                        width: 122; height: 22; small: true; radius: 5.5
                        anchors.verticalCenter: parent.verticalCenter
                        dark: sheet.dark
                        fillColor: sheet.btnFace
                        pressedColor: sheet.btnPressed
                        inkColor: sheet.bodyInk
                        accessibleLabel: qsTr("Rule operator")
                        items: [
                            { text: qsTr("contains"), value: "contains" },
                            { text: qsTr("does not contain"), value: "does not contain" },
                            { text: qsTr("is"), value: "is" },
                            { text: qsTr("is not"), value: "is not" },
                            { text: qsTr("begins with"), value: "begins with" },
                            { text: qsTr("ends with"), value: "ends with" },
                        ]
                        current: ruleRow.op
                        onChosen: (v) => sheet.setRuleOp(ruleRow.index, v)
                        onMenuOpenChanged: sheet._openPopups += menuOpen ? 1 : -1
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
                            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                            Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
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
                                Platform.MenuItem { text: qsTr("Undo"); enabled: splValInput.canUndo; onTriggered: { splValInput.undo(); sheet.setRuleValue(ruleRow.index, splValInput.text); } }
                                Platform.MenuItem { text: qsTr("Redo"); enabled: splValInput.canRedo; onTriggered: { splValInput.redo(); sheet.setRuleValue(ruleRow.index, splValInput.text); } }
                                Platform.MenuSeparator {}
                                Platform.MenuItem { text: qsTr("Cut"); enabled: splValInput.selectedText.length > 0; onTriggered: { splValInput.cut(); sheet.setRuleValue(ruleRow.index, splValInput.text); } }
                                Platform.MenuItem { text: qsTr("Copy"); enabled: splValInput.selectedText.length > 0; onTriggered: splValInput.copy() }
                                Platform.MenuItem { text: qsTr("Paste"); enabled: splValInput.canPaste; onTriggered: { splValInput.paste(); sheet.setRuleValue(ruleRow.index, splValInput.text); } }
                                Platform.MenuSeparator {}
                                Platform.MenuItem { text: qsTr("Select All"); enabled: splValInput.text.length > 0; onTriggered: splValInput.selectAll() }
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
        Row {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 79 + sheet.rulesHeight
            spacing: 6

            CheckItem {
                anchors.verticalCenter: parent.verticalCenter
                width: sheet.matchNib ? 68 : Math.max(68, implicitWidth)
                label: qsTr("Limit to")
                checked: sheet.limitEnabled
                onToggled: sheet.limitEnabled = !sheet.limitEnabled
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 45; height: 26; radius: 7.5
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
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                    Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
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
                        Platform.MenuItem { text: qsTr("Undo"); enabled: limitInput.canUndo; onTriggered: limitInput.undo() }
                        Platform.MenuItem { text: qsTr("Redo"); enabled: limitInput.canRedo; onTriggered: limitInput.redo() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Cut"); enabled: limitInput.selectedText.length > 0; onTriggered: limitInput.cut() }
                        Platform.MenuItem { text: qsTr("Copy"); enabled: limitInput.selectedText.length > 0; onTriggered: limitInput.copy() }
                        Platform.MenuItem { text: qsTr("Paste"); enabled: limitInput.canPaste; onTriggered: limitInput.paste() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Select All"); enabled: limitInput.text.length > 0; onTriggered: limitInput.selectAll() }
                    }
                }
            }
            PopupButton {
                objectName: "musicSmartUnitPopup"
                anchors.verticalCenter: parent.verticalCenter
                width: 96; height: 24; radius: 7
                dark: sheet.dark
                fillColor: sheet.btnFace
                pressedColor: sheet.btnPressed
                inkColor: sheet.bodyInk
                accessibleLabel: qsTr("Limit unit")
                items: [
                    { text: qsTr("minutes"), value: "minutes" },
                    { text: qsTr("hours"), value: "hours" },
                    { text: qsTr("MB"), value: "MB" },
                    { text: qsTr("GB"), value: "GB" },
                    { text: qsTr("items"), value: "items" },
                ]
                current: sheet.limitUnit
                onChosen: (v) => sheet.limitUnit = v
                onMenuOpenChanged: sheet._openPopups += menuOpen ? 1 : -1
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("selected by")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.ink
                renderType: Text.NativeRendering
            }
            PopupButton {
                objectName: "musicSmartSortPopup"
                anchors.verticalCenter: parent.verticalCenter
                width: 174; height: 24; radius: 7
                dark: sheet.dark
                fillColor: sheet.btnFace
                pressedColor: sheet.btnPressed
                inkColor: sheet.bodyInk
                accessibleLabel: qsTr("Selected by")
                items: [
                    { text: qsTr("random"), value: "random" },
                    { text: qsTr("album"), value: "album" },
                    { text: qsTr("artist"), value: "artist" },
                    { text: qsTr("genre"), value: "genre" },
                    { text: qsTr("name"), value: "name" },
                    { text: qsTr("highest rating"), value: "highest rating" },
                    { text: qsTr("most recently played"), value: "most recently played" },
                    { text: qsTr("most often played"), value: "most often played" },
                    { text: qsTr("most recently added"), value: "most recently added" },
                ]
                current: sheet.sortBy
                onChosen: (v) => sheet.sortBy = v
                onMenuOpenChanged: sheet._openPopups += menuOpen ? 1 : -1
            }
        }

        // Checkboxes (y=112 & y=140)
        CheckItem {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 112 + sheet.rulesHeight
            label: qsTr("Match only checked items")
            checked: sheet.checkedOnly
            onToggled: sheet.checkedOnly = !sheet.checkedOnly
        }
        CheckItem {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 140 + sheet.rulesHeight
            label: qsTr("Live updating")
            checked: sheet.liveUpdating
            onToggled: sheet.liveUpdating = !sheet.liveUpdating
        }

        // Circular ? help button (x=20, y=180, 24×24, r=12)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 180 + sheet.rulesHeight; width: 24; height: 24; radius: 12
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
            anchors.left: parent.left; anchors.leftMargin: 20; y: 134 + sheet.rulesHeight; width: 260; height: 40; radius: 8
            color: Theme.dark ? "#2c2c2c" : "#f9f9f9"
            border.width: 1; border.color: Theme.dark ? "#4a4a4a" : "#d8d8d8"
            Text {
                anchors.fill: parent; anchors.margins: 8
                text: qsTr("Smart Playlists automatically include songs matching your chosen rules.")
                wrapMode: Text.WordWrap
                font.family: Theme.uiFont; font.pixelSize: 10; color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
        }

        // Cancel button (x=576, y=180, w=66, h=24, r=7)
        Rectangle {
            id: cancelBtn
            objectName: "musicSmartCancelBtn"
            anchors.left: parent.left; anchors.leftMargin: 576; y: 180 + sheet.rulesHeight; width: 66; height: 24; radius: 7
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
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK button (x=654, y=180, w=66, h=24, r=7)
        Rectangle {
            id: okBtn
            objectName: "musicSmartOkBtn"
            anchors.left: parent.left; anchors.leftMargin: 654; y: 180 + sheet.rulesHeight; width: 66; height: 24; radius: 7
            color: !sheet.activeControls ? sheet.btnFace
                : okMa.pressed ? "#0066d6" : "#017aff"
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
                font.family: Theme.uiFont; font.pixelSize: 13
                font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.activeControls ? "#ffffff" : sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    FocusTrap {
        target: card
        active: sheet.visible && !sheet.matchNib
        paused: sheet._openPopups > 0
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (sheet._openPopups === 0) sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib && sheet._openPopups === 0
        onActivated: sheet.dismiss()
    }

}
