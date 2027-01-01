import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Qt.labs.platform as Platform
import Ambrosia
import Reminders
import "reminders.mjs" as Logic

// Reminders Add List / List Info / New Smart List sheet, pixel-matched to
// macOS 27.3 Golden Gate Reminders TTRMListDetailViewController (483×283 pt
// standard, expanding to 483×440 pt when List Type is Smart List).
Rectangle {
    id: sheet
    objectName: "remListSheet"
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property var window
    property bool dark: Theme.dark
    // The list it is about; empty: a new list to be made.
    property string about: ""
    property string tint: Logic.blue
    property bool smartMode: false
    property string editingSmartId: ""
    property string matchMode: "all"
    property string dateFilter: "any"
    property string priorityFilter: "any"
    property bool flaggedOnly: false
    // Icon choice for standard lists (real PopupButton menu on click).
    property string iconName: "list"
    property int _openPopups: 0
    readonly property var iconChoices: [
        { key: "list", label: qsTr("List") },
        { key: "flag", label: qsTr("Flag") },
        { key: "today", label: qsTr("Calendar") },
        { key: "scheduled", label: qsTr("Scheduled") },
        { key: "folder", label: qsTr("Folder") },
        { key: "clock", label: qsTr("Clock") },
    ]

    readonly property bool hasValidName: name.text.trim().length > 0
    readonly property bool canSwitchType: about === "" && editingSmartId === ""

    readonly property var dateChoices: [
        { key: "any", label: qsTr("Any Date") },
        { key: "today", label: qsTr("Today") },
        { key: "scheduled", label: qsTr("Scheduled") },
        { key: "overdue", label: qsTr("Overdue") },
        { key: "noDate", label: qsTr("No Date") },
    ]
    readonly property var priorityChoices: [
        { key: "any", label: qsTr("Any Priority") },
        { key: "high", label: qsTr("High") },
        { key: "medium", label: qsTr("Medium") },
        { key: "low", label: qsTr("Low") },
        { key: "none", label: qsTr("None") },
    ]
    readonly property var listTypeChoices: [
        { key: "standard", label: qsTr("Standard") },
        { key: "smart", label: qsTr("Smart List") },
    ]
    function labelOf(list, key) {
        const hit = list.find(e => e.key === key);
        return hit ? hit.label : list[0].label;
    }

    function make() {
        about = "";
        editingSmartId = "";
        smartMode = false;
        tint = Logic.blue;
        iconName = "list";
        matchMode = "all";
        dateFilter = "any";
        priorityFilter = "any";
        flaggedOnly = false;
        name.text = qsTr("New List");
        tagsField.text = "";
        textField.text = "";
        open();
    }
    function makeSmart() {
        make();
        smartMode = true;
        name.text = qsTr("New Smart List");
        open();
    }
    function makeSmartFromTags(tagList) {
        const clean = Logic.cleanTags(Array.isArray(tagList) ? tagList : [tagList]);
        make();
        smartMode = true;
        name.text = clean.length > 0 ? clean.map(t => t.charAt(0).toUpperCase() + t.slice(1)).join(" & ") : qsTr("New Smart List");
        tagsField.text = clean.map(t => "#" + t).join(" ");
        open();
    }
    function edit(id) {
        const list = window.listOf(id);
        if (list === null)
            return;
        about = id;
        editingSmartId = "";
        smartMode = false;
        tint = list.color;
        iconName = "list";
        name.text = list.name;
        tagsField.text = "";
        textField.text = "";
        open();
    }
    function editSmart(def) {
        if (!def) return;
        about = "";
        editingSmartId = def.id;
        smartMode = true;
        tint = def.color || Logic.blue;
        matchMode = def.matchMode === "any" ? "any" : "all";
        dateFilter = def.dateFilter || "any";
        priorityFilter = def.priority || "any";
        flaggedOnly = Boolean(def.flaggedOnly);
        name.text = def.name || qsTr("Smart List");
        tagsField.text = (def.tags ?? []).map(t => "#" + t).join(" ");
        textField.text = def.text || "";
        open();
    }
    function open() {
        smartFilterPane.menuOpen = false;
        visible = true;
        name.forceActiveFocus();
        name.selectAll();
    }
    function finish(keep) {
        if (!visible)
            return;
        const wanted = name.text.trim();
        if (keep && wanted === "") {
            // Refuse blank-name submission: keep sheet open and focus Name.
            name.forceActiveFocus();
            return;
        }
        visible = false;
        if (keep && wanted !== "") {
            if (smartMode) {
                const spec = {
                    name: wanted,
                    color: tint,
                    matchMode: matchMode,
                    tags: Logic.readTags(tagsField.text),
                    dateFilter: dateFilter,
                    priority: priorityFilter,
                    flaggedOnly: flaggedOnly,
                    text: textField.text.trim(),
                };
                if (editingSmartId !== "")
                    window.updateCustomSmartList(editingSmartId, spec);
                else
                    window.addCustomSmartList(spec);
            } else if (about === "") {
                window.addList(wanted, tint);
            } else {
                window.updateList(about, wanted, tint);
            }
        }
        if (window && window.takeKeys)
            window.takeKeys();
    }

    readonly property color cardGround: dark ? "#262424" : "#f5f5f5"
    readonly property color sepColor: dark ? "#403e3e" : "#dadada"
    readonly property color popFill: dark ? "#3a3838" : "#e3e3e3"
    readonly property color popPress: dark ? "#4a4848" : "#d4d4d4"
    readonly property color inkPrimary: dark ? "#ececec" : "#1c1c1e"
    readonly property color inkSub: dark ? "#d4d3d3" : "#262626"

    visible: false
    radius: window ? window.corner : 14
    color: Look.dim
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: (wheel) => wheel.accepted = true }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 483
        height: sheet.smartMode ? 440 : 283
        radius: 14
        color: sheet.cardGround
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#444242" : "#d4d4d4")
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.5 : 0.26
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 44
        }
        Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
            if (sheet._openPopups > 0 || smartFilterPane.menuOpen)
                return;
            sheet.finish(false);
        }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.finish(true); }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.finish(true); }

        // Headline ("New List" / "Edit Smart List" / "“X” Info") at (20, 20)
        Label {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            y: 20
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            text: sheet.editingSmartId !== "" ? qsTr("Edit Smart List")
                : sheet.smartMode ? qsTr("New Smart List")
                : sheet.about === "" ? qsTr("New List") : qsTr("“%1” Info").arg(sheet.window?.listOf(sheet.about)?.name ?? "")
            textFormat: Text.PlainText
            font.pixelSize: 13
            font.weight: 700
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            color: sheet.inkPrimary
        }

        // Name row: "Name:" (20, 60) + input (71.5, 56, 391.5×24)
        Label {
            id: nameLabel
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 60
            text: qsTr("Name:")
            textFormat: Text.PlainText
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            color: sheet.inkPrimary
        }
        Rectangle {
            id: nameBox
            anchors.left: parent.left
            anchors.leftMargin: Math.max(71.5, nameLabel.implicitWidth + 28)
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 56
            height: 24
            radius: 6
            color: sheet.dark ? "#1d1c1c" : "#ffffff"
            border.width: 1
            border.color: name.activeFocus ? "transparent"
                : ((Theme.increaseContrast || Theme.showBorders)
                    ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
                    : (sheet.dark ? "#424040" : "#c8c8c8"))
            Rectangle {
                visible: name.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: nameBox.radius + 3
                color: "transparent"
                border.width: 3
                border.color: Look.focusRing
            }
            TextInput {
                id: name
                objectName: "remListNameInput"
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: TextInput.AlignLeft
                clip: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, sheet.dark)
                color: sheet.inkPrimary
                selectionColor: Look.selection
                selectedTextColor: sheet.inkPrimary
                selectByMouse: true
                renderType: Text.NativeRendering
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Name")
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.finish(true); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.finish(true); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            mouse.accepted = true;
                            name.forceActiveFocus();
                            remNameCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: remNameCtxMenu
                    onAboutToShow: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen++
                    onAboutToHide: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen = Math.max(0, sheet.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: name.canUndo; onTriggered: name.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: name.canRedo; onTriggered: name.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: name.selectedText.length > 0; onTriggered: name.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: name.selectedText.length > 0; onTriggered: name.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: name.canPaste; onTriggered: name.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: name.text.length > 0; onTriggered: name.selectAll() }
                }
            }
        }

        // Color & Icon row (y=96..136)
        Label {
            id: colorLabel
            anchors.left: parent.left
            anchors.leftMargin: 23
            y: 96
            text: qsTr("Color:")
            textFormat: Text.PlainText
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            color: sheet.inkPrimary
        }
        Grid {
            anchors.left: parent.left
            anchors.leftMargin: Math.max(71.5, colorLabel.implicitWidth + 31)
            y: 96
            width: 168
            height: 40
            columns: 6
            columnSpacing: 10
            rowSpacing: 4
            Repeater {
                model: Logic.colors
                Item {
                    id: dot
                    required property var modelData
                    readonly property bool chosen: modelData.value === sheet.tint
                    width: 18
                    height: 18
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData.name
                    Accessible.checked: chosen
                    Rectangle {
                        anchors.fill: parent
                        radius: 9
                        color: "transparent"
                        border.width: 2
                        border.color: Look.shown(dot.modelData.value)
                        visible: dot.chosen
                    }
                    Rectangle {
                        anchors.centerIn: parent
                        width: dot.chosen ? 11 : 16
                        height: width
                        radius: width / 2
                        color: Look.shown(dot.modelData.value)
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: sheet.tint = dot.modelData.value
                    }
                }
            }
        }

        // Vertical divider between Color and Icon (x=280, y=96, h=40)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 280
            y: 96
            width: 1
            height: 40
            color: sheet.sepColor
        }

        Label {
            id: iconLabel
            anchors.left: parent.left
            anchors.leftMargin: 320.5
            y: 96
            text: qsTr("Icon:")
            textFormat: Text.PlainText
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            color: sheet.inkPrimary
        }

        // Live 40×40 circular icon preview badge matching macOS Reminders (opens real PopupButton menu)
        Rectangle {
            id: iconBadge
            objectName: "remListIconBadge"
            anchors.left: parent.left
            anchors.leftMargin: Math.max(362, 320.5 + iconLabel.implicitWidth + 10)
            y: 96
            width: 40
            height: 40
            radius: 20
            color: Look.shown(sheet.tint)
            activeFocusOnTab: !sheet.smartMode
            Accessible.role: Accessible.ComboBox
            Accessible.name: qsTr("Icon: %1").arg(sheet.labelOf(sheet.iconChoices, sheet.iconName))
            Keys.onSpacePressed: (event) => { if (!sheet.smartMode) { iconPopup.open(); event.accepted = true; } }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (!sheet.smartMode) { iconPopup.open(); event.accepted = true; } }
            Keys.onDownPressed: (event) => { if (!sheet.smartMode) { iconPopup.open(); event.accepted = true; } }

            PopupButton {
                id: iconPopup
                objectName: "remListIconPopup"
                anchors.fill: parent
                opacity: 0
                activeFocusOnTab: false
                enabled: !sheet.smartMode
                dark: sheet.dark
                accessibleLabel: qsTr("Icon")
                items: sheet.iconChoices
                current: sheet.iconName
                onChosen: (v) => sheet.iconName = String(v || "list")
                onMenuOpenChanged: {
                    sheet._openPopups += menuOpen ? 1 : -1;
                    if (!menuOpen && iconBadge.visible && !sheet.smartMode)
                        iconBadge.forceActiveFocus();
                }
            }
            Glyph {
                anchors.centerIn: parent
                name: sheet.smartMode ? "smart" : sheet.iconName
                size: 20
                color: "#ffffff"
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: sheet.smartMode ? Qt.ArrowCursor : Qt.PointingHandCursor
                onClicked: {
                    if (!sheet.smartMode)
                        iconPopup.open();
                }
            }
        }

        // Horizontal divider 1 (x=20, y=152, w=443)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 152
            width: 443
            height: 1
            color: sheet.sepColor
        }

        // List Type row (y=161)
        Label {
            id: listTypeLabel
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 165
            text: qsTr("List Type:")
            textFormat: Text.PlainText
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            color: sheet.inkPrimary
        }

        PopupButton {
            id: typePopup
            objectName: "remListTypePopup"
            anchors.left: parent.left
            anchors.leftMargin: Math.max(87, 20 + listTypeLabel.implicitWidth + 9)
            y: 161
            width: 110
            height: 24
            radius: 6
            enabled: sheet.canSwitchType
            opacity: sheet.canSwitchType ? 1 : 0.5
            dark: sheet.dark
            fillColor: sheet.popFill
            pressedColor: sheet.popPress
            inkColor: sheet.inkPrimary
            accessibleLabel: qsTr("List Type")
            items: sheet.listTypeChoices
            current: sheet.smartMode ? "smart" : "standard"
            onChosen: (v) => sheet.smartMode = (v === "smart")
            onMenuOpenChanged: sheet._openPopups += menuOpen ? 1 : -1
        }

        // Standard mode subtitle ("Organize using tags and other filters.")
        Label {
            visible: !sheet.smartMode
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 189
            width: 443
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Organize using tags and other filters.")
            textFormat: Text.PlainText
            font.pixelSize: 11
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(11, text)
            font.variableAxes: Theme.axesFor(11, sheet.dark)
            color: sheet.inkSub
        }

        // Smart List filter rules section (visible when List Type is Smart List)
        Column {
            visible: sheet.smartMode
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 198
            width: 443
            spacing: 10

            SmartListFilterPane {
                id: smartFilterPane
                objectName: "smartListFilterPane"
                embedded: true
                dark: sheet.dark
                width: parent.width
                height: 36
                z: 10
                matchIndex: sheet.matchMode === "any" ? 1 : 0
                onMatchModeChanged: (mode) => sheet.matchMode = mode
            }
            Row {
                width: parent.width; spacing: 8
                Label { width: 62; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; text: qsTr("Tags:") }
                Rectangle {
                    width: parent.width - 70; height: 24; radius: 6
                    color: Look.field; border.width: 1; border.color: tagsField.activeFocus ? Theme.accent.bg : Look.fieldRim
                    TextInput {
                        id: tagsField
                        objectName: "remListTagsInput"
                        anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                        horizontalAlignment: TextInput.AlignLeft
                        verticalAlignment: TextInput.AlignVCenter; clip: true
                        font.family: Theme.uiFont; font.pixelSize: 13; color: Look.text
                        selectionColor: Look.selection; selectedTextColor: Look.text; selectByMouse: true
                        renderType: Text.NativeRendering
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onPressed: (mouse) => {
                                if (mouse.button === Qt.RightButton) {
                                    mouse.accepted = true;
                                    tagsField.forceActiveFocus();
                                    tagsCtxMenu.open();
                                }
                            }
                        }
                        Platform.Menu {
                            id: tagsCtxMenu
                            onAboutToShow: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen++
                            onAboutToHide: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen = Math.max(0, sheet.window.menusOpen - 1)
                            Platform.MenuItem { text: qsTr("Undo"); enabled: tagsField.canUndo; onTriggered: tagsField.undo() }
                            Platform.MenuItem { text: qsTr("Redo"); enabled: tagsField.canRedo; onTriggered: tagsField.redo() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: qsTr("Cut"); enabled: tagsField.selectedText.length > 0; onTriggered: tagsField.cut() }
                            Platform.MenuItem { text: qsTr("Copy"); enabled: tagsField.selectedText.length > 0; onTriggered: tagsField.copy() }
                            Platform.MenuItem { text: qsTr("Paste"); enabled: tagsField.canPaste; onTriggered: tagsField.paste() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: qsTr("Select All"); enabled: tagsField.text.length > 0; onTriggered: tagsField.selectAll() }
                        }
                    }
                    Label { visible: tagsField.text === ""; anchors.left: parent.left; anchors.right: parent.right; anchors.leftMargin: 7; anchors.rightMargin: 7; horizontalAlignment: Text.AlignLeft; anchors.verticalCenter: parent.verticalCenter; text: "#work #urgent"; color: Look.second; opacity: 0.6 }
                }
            }
            Row {
                width: parent.width; spacing: 8
                Label { width: 62; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; text: qsTr("Date:") }
                PopupButton {
                    objectName: "remListDatePopup"
                    width: 132; height: 24; radius: 6
                    dark: sheet.dark
                    fillColor: sheet.popFill
                    pressedColor: sheet.popPress
                    inkColor: sheet.inkPrimary
                    accessibleLabel: qsTr("Date filter")
                    items: sheet.dateChoices
                    current: sheet.dateFilter
                    onChosen: (v) => sheet.dateFilter = String(v || "any")
                    onMenuOpenChanged: sheet._openPopups += menuOpen ? 1 : -1
                }
                Label { anchors.verticalCenter: parent.verticalCenter; text: qsTr("Priority:") }
                PopupButton {
                    objectName: "remListPriorityPopup"
                    width: 116; height: 24; radius: 6
                    dark: sheet.dark
                    fillColor: sheet.popFill
                    pressedColor: sheet.popPress
                    inkColor: sheet.inkPrimary
                    accessibleLabel: qsTr("Priority filter")
                    items: sheet.priorityChoices
                    current: sheet.priorityFilter
                    onChosen: (v) => sheet.priorityFilter = String(v || "any")
                    onMenuOpenChanged: sheet._openPopups += menuOpen ? 1 : -1
                }
            }
            Row {
                width: parent.width; spacing: 8
                Label { width: 62; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; text: qsTr("Keyword:") }
                Rectangle {
                    width: parent.width - 156; height: 24; radius: 6
                    color: Look.field; border.width: 1; border.color: textField.activeFocus ? Theme.accent.bg : Look.fieldRim
                    TextInput {
                        id: textField
                        anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                        horizontalAlignment: TextInput.AlignLeft
                        verticalAlignment: TextInput.AlignVCenter; clip: true
                        font.family: Theme.uiFont; font.pixelSize: 13; color: Look.text
                        selectionColor: Look.selection; selectedTextColor: Look.text; selectByMouse: true
                        renderType: Text.NativeRendering
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onPressed: (mouse) => {
                                if (mouse.button === Qt.RightButton) {
                                    mouse.accepted = true;
                                    textField.forceActiveFocus();
                                    kwCtxMenu.open();
                                }
                            }
                        }
                        Platform.Menu {
                            id: kwCtxMenu
                            onAboutToShow: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen++
                            onAboutToHide: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen = Math.max(0, sheet.window.menusOpen - 1)
                            Platform.MenuItem { text: qsTr("Undo"); enabled: textField.canUndo; onTriggered: textField.undo() }
                            Platform.MenuItem { text: qsTr("Redo"); enabled: textField.canRedo; onTriggered: textField.redo() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: qsTr("Cut"); enabled: textField.selectedText.length > 0; onTriggered: textField.cut() }
                            Platform.MenuItem { text: qsTr("Copy"); enabled: textField.selectedText.length > 0; onTriggered: textField.copy() }
                            Platform.MenuItem { text: qsTr("Paste"); enabled: textField.canPaste; onTriggered: textField.paste() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: qsTr("Select All"); enabled: textField.text.length > 0; onTriggered: textField.selectAll() }
                        }
                    }
                    Label { visible: textField.text === ""; anchors.left: parent.left; anchors.right: parent.right; anchors.leftMargin: 7; anchors.rightMargin: 7; horizontalAlignment: Text.AlignLeft; anchors.verticalCenter: parent.verticalCenter; text: qsTr("Optional text"); color: Look.second; opacity: 0.6 }
                }
                Item {
                    anchors.verticalCenter: parent.verticalCenter
                    width: flaggedRow.implicitWidth
                    height: 24
                    activeFocusOnTab: true
                    Accessible.role: Accessible.CheckBox
                    Accessible.name: qsTr("Flagged")
                    Accessible.checked: sheet.flaggedOnly
                    Keys.onSpacePressed: (event) => { sheet.flaggedOnly = !sheet.flaggedOnly; event.accepted = true; }
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.finish(true); event.accepted = true; }
                    Row {
                        id: flaggedRow
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 5
                        Rectangle {
                            width: 15; height: 15; radius: 3.5; anchors.verticalCenter: parent.verticalCenter
                            color: sheet.flaggedOnly ? "#ff9500" : Look.field
                            border.width: sheet.flaggedOnly ? 0 : 1; border.color: Look.fieldRim
                            Glyph { visible: sheet.flaggedOnly; anchors.centerIn: parent; name: "check"; size: 10; color: "#ffffff" }
                        }
                        Label { anchors.verticalCenter: parent.verticalCenter; text: qsTr("Flagged") }
                    }
                    MouseArea { objectName: "remListFlaggedCheck"; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sheet.flaggedOnly = !sheet.flaggedOnly }
                }
            }
        }

        // Horizontal divider 2 (x=20, y=height-57, w=443)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: parent.height - 57
            width: 443
            height: 1
            color: sheet.sepColor
        }

        // Bottom buttons: Cancel (319, h-40, 66×24) & OK (397, h-40, 66×24)
        PushButton {
            objectName: "remListCancelBtn"
            anchors.left: parent.left
            anchors.leftMargin: 319
            y: parent.height - 40
            width: 66
            height: 24
            text: qsTr("Cancel")
            onAlert: true
            onClicked: sheet.finish(false)
        }
        PushButton {
            objectName: "remListOkBtn"
            anchors.left: parent.left
            anchors.leftMargin: 397
            y: parent.height - 40
            width: 66
            height: 24
            text: qsTr("OK")
            primary: true
            enabled: sheet.hasValidName
            onClicked: sheet.finish(true)
        }
    }

    FocusTrap {
        target: sheet
        active: sheet.visible
        paused: sheet._openPopups > 0 || smartFilterPane.menuOpen
        initialFocus: name
        selectInitialText: true
    }

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && sheet._openPopups === 0 && !smartFilterPane.menuOpen
        onActivated: sheet.finish(false)
    }
}
