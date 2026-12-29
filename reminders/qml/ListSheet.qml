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
    // Optional icon preview choice (cycles between list/star/flag/bookmark/gear).
    property string iconName: "list"
    readonly property var iconChoices: ["list", "flag", "today", "scheduled", "folder", "clock"]

    readonly property bool hasValidName: name.text.trim().length > 0
    readonly property bool canSwitchType: about === "" && editingSmartId === ""

    readonly property var dateChoices: [
        { key: "any", label: "Any Date" },
        { key: "today", label: "Today" },
        { key: "scheduled", label: "Scheduled" },
        { key: "overdue", label: "Overdue" },
        { key: "noDate", label: "No Date" },
    ]
    readonly property var priorityChoices: [
        { key: "any", label: "Any Priority" },
        { key: "high", label: "High" },
        { key: "medium", label: "Medium" },
        { key: "low", label: "Low" },
        { key: "none", label: "None" },
    ]
    function labelOf(list, key) {
        const hit = list.find(e => e.key === key);
        return hit ? hit.label : list[0].label;
    }
    function cycleChoice(list, current) {
        const i = list.findIndex(e => e.key === current);
        return list[(i + 1) % list.length].key;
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
        name.text = "New List";
        tagsField.text = "";
        textField.text = "";
        open();
    }
    function makeSmart() {
        make();
        smartMode = true;
        name.text = "New Smart List";
        open();
    }
    function makeSmartFromTags(tagList) {
        const clean = Logic.cleanTags(Array.isArray(tagList) ? tagList : [tagList]);
        make();
        smartMode = true;
        name.text = clean.length > 0 ? clean.map(t => t.charAt(0).toUpperCase() + t.slice(1)).join(" & ") : "New Smart List";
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
        name.text = def.name || "Smart List";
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
        Keys.onEscapePressed: {
            if (smartFilterPane.menuOpen)
                smartFilterPane.menuOpen = false;
            else
                sheet.finish(false);
        }
        Keys.onReturnPressed: sheet.finish(true)
        Keys.onEnterPressed: sheet.finish(true)

        // Headline ("New List" / "Edit Smart List" / "“X” Info") at (20, 20)
        Label {
            x: 20
            y: 20
            width: parent.width - 40
            elide: Text.ElideRight
            text: sheet.editingSmartId !== "" ? "Edit Smart List"
                : sheet.smartMode ? "New Smart List"
                : sheet.about === "" ? "New List" : "“" + (sheet.window?.listOf(sheet.about)?.name ?? "") + "” Info"
            textFormat: Text.PlainText
            font.pixelSize: 13
            font.weight: 700
            font.letterSpacing: Theme.trackingFor(13)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            color: sheet.inkPrimary
        }

        // Name row: "Name:" (20, 60) + input (71.5, 56, 391.5×24)
        Label {
            x: 20
            y: 60
            text: "Name:"
            textFormat: Text.PlainText
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            color: sheet.inkPrimary
        }
        Rectangle {
            id: nameBox
            x: 71.5
            y: 56
            width: 391.5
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
                x: 7
                width: parent.width - 14
                anchors.verticalCenter: parent.verticalCenter
                clip: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13)
                font.variableAxes: Theme.axesFor(13, sheet.dark)
                color: sheet.inkPrimary
                selectionColor: Look.selection
                selectedTextColor: sheet.inkPrimary
                selectByMouse: true
                renderType: Text.NativeRendering
                Accessible.role: Accessible.EditableText
                Accessible.name: "Name"
                Keys.onReturnPressed: sheet.finish(true)
                Keys.onEnterPressed: sheet.finish(true)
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
                    Platform.MenuItem { text: "Undo"; enabled: name.canUndo; onTriggered: name.undo() }
                    Platform.MenuItem { text: "Redo"; enabled: name.canRedo; onTriggered: name.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: "Cut"; enabled: name.selectedText.length > 0; onTriggered: name.cut() }
                    Platform.MenuItem { text: "Copy"; enabled: name.selectedText.length > 0; onTriggered: name.copy() }
                    Platform.MenuItem { text: "Paste"; enabled: name.canPaste; onTriggered: name.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: "Select All"; enabled: name.text.length > 0; onTriggered: name.selectAll() }
                }
            }
        }

        // Color & Icon row (y=96..136)
        Label {
            x: 23
            y: 96
            text: "Color:"
            textFormat: Text.PlainText
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            color: sheet.inkPrimary
        }
        Grid {
            x: 71.5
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
            x: 280
            y: 96
            width: 1
            height: 40
            color: sheet.sepColor
        }

        Label {
            x: 320.5
            y: 96
            text: "Icon:"
            textFormat: Text.PlainText
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            color: sheet.inkPrimary
        }

        // Live 40×40 circular icon preview badge matching macOS Reminders
        Rectangle {
            x: 362
            y: 96
            width: 40
            height: 40
            radius: 20
            color: Look.shown(sheet.tint)
            Glyph {
                anchors.centerIn: parent
                name: sheet.smartMode ? "smart" : sheet.iconName
                size: 20
                color: "#ffffff"
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (!sheet.smartMode) {
                        const i = sheet.iconChoices.indexOf(sheet.iconName);
                        sheet.iconName = sheet.iconChoices[(i + 1) % sheet.iconChoices.length];
                    }
                }
            }
        }

        // Horizontal divider 1 (x=20, y=152, w=443)
        Rectangle {
            x: 20
            y: 152
            width: 443
            height: 1
            color: sheet.sepColor
        }

        // List Type row (y=161)
        Label {
            x: 20
            y: 165
            text: "List Type:"
            textFormat: Text.PlainText
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            color: sheet.inkPrimary
        }

        Rectangle {
            id: typePopup
            objectName: "remListTypePopup"
            x: 87
            y: 161
            width: 110
            height: 24
            radius: 6
            color: typeTap.pressed ? sheet.popPress : sheet.popFill
            opacity: sheet.canSwitchType ? 1 : 0.5
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.dark ? "#8e8d8b" : "#5c5b5a"
            activeFocusOnTab: sheet.canSwitchType
            Accessible.role: Accessible.ComboBox
            Accessible.name: "List Type: " + (sheet.smartMode ? "Smart List" : "Standard")
            Keys.onSpacePressed: if (sheet.canSwitchType) listTypeMenu.open(typeAnchor)
            Keys.onReturnPressed: if (sheet.canSwitchType) listTypeMenu.open(typeAnchor)

            Item { id: typeAnchor; x: 0; y: parent.height + 2; width: 1; height: 1 }

            Label {
                x: 12
                width: parent.width - 30
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                text: sheet.smartMode ? "Smart List" : "Standard"
                textFormat: Text.PlainText
                font.pixelSize: 13
                font.weight: 400
                font.letterSpacing: Theme.trackingFor(13)
                font.variableAxes: Theme.axesFor(13, sheet.dark)
                color: sheet.inkPrimary
            }
            Shape {
                x: parent.width - 19
                anchors.verticalCenter: parent.verticalCenter
                width: 11
                height: 12
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: sheet.inkPrimary
                    strokeWidth: 1.45
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M2.8 4.4L5.5 1.8l2.7 2.6M2.8 7.6L5.5 10.2l2.7-2.6" }
                }
            }
            MouseArea {
                id: typeTap
                anchors.fill: parent
                enabled: sheet.canSwitchType
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: listTypeMenu.open(typeAnchor)
            }
            Platform.Menu {
                id: listTypeMenu
                onAboutToShow: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen++
                onAboutToHide: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen = Math.max(0, sheet.window.menusOpen - 1)
                Platform.MenuItem {
                    text: "Standard"
                    checkable: true
                    checked: !sheet.smartMode
                    onTriggered: sheet.smartMode = false
                }
                Platform.MenuItem {
                    text: "Smart List"
                    checkable: true
                    checked: sheet.smartMode
                    onTriggered: sheet.smartMode = true
                }
            }
        }

        // Standard mode subtitle ("Organize using tags and other filters.")
        Label {
            visible: !sheet.smartMode
            x: 20
            y: 189
            width: 443
            text: "Organize using tags and other filters."
            textFormat: Text.PlainText
            font.pixelSize: 11
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(11)
            font.variableAxes: Theme.axesFor(11, sheet.dark)
            color: sheet.inkSub
        }

        // Smart List filter rules section (visible when List Type is Smart List)
        Column {
            visible: sheet.smartMode
            x: 20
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
                Label { width: 62; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; text: "Tags:" }
                Rectangle {
                    width: parent.width - 70; height: 24; radius: 6
                    color: Look.field; border.width: 1; border.color: tagsField.activeFocus ? Theme.accent.bg : Look.fieldRim
                    TextInput {
                        id: tagsField
                        objectName: "remListTagsInput"
                        anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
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
                            Platform.MenuItem { text: "Undo"; enabled: tagsField.canUndo; onTriggered: tagsField.undo() }
                            Platform.MenuItem { text: "Redo"; enabled: tagsField.canRedo; onTriggered: tagsField.redo() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: "Cut"; enabled: tagsField.selectedText.length > 0; onTriggered: tagsField.cut() }
                            Platform.MenuItem { text: "Copy"; enabled: tagsField.selectedText.length > 0; onTriggered: tagsField.copy() }
                            Platform.MenuItem { text: "Paste"; enabled: tagsField.canPaste; onTriggered: tagsField.paste() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: "Select All"; enabled: tagsField.text.length > 0; onTriggered: tagsField.selectAll() }
                        }
                    }
                    Label { visible: tagsField.text === ""; x: 7; anchors.verticalCenter: parent.verticalCenter; text: "#work #urgent"; color: Look.second; opacity: 0.6 }
                }
            }
            Row {
                width: parent.width; spacing: 8
                Label { width: 62; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; text: "Date:" }
                Rectangle {
                    width: 132; height: 24; radius: 6
                    color: Look.pill; border.width: 0.5; border.color: Look.fieldRim
                    Label { anchors.centerIn: parent; text: sheet.labelOf(sheet.dateChoices, sheet.dateFilter) }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sheet.dateFilter = sheet.cycleChoice(sheet.dateChoices, sheet.dateFilter) }
                }
                Label { anchors.verticalCenter: parent.verticalCenter; text: "Priority:" }
                Rectangle {
                    width: 108; height: 24; radius: 6
                    color: Look.pill; border.width: 0.5; border.color: Look.fieldRim
                    Label { anchors.centerIn: parent; text: sheet.labelOf(sheet.priorityChoices, sheet.priorityFilter) }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sheet.priorityFilter = sheet.cycleChoice(sheet.priorityChoices, sheet.priorityFilter) }
                }
            }
            Row {
                width: parent.width; spacing: 8
                Label { width: 62; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; text: "Keyword:" }
                Rectangle {
                    width: parent.width - 156; height: 24; radius: 6
                    color: Look.field; border.width: 1; border.color: textField.activeFocus ? Theme.accent.bg : Look.fieldRim
                    TextInput {
                        id: textField
                        anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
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
                            Platform.MenuItem { text: "Undo"; enabled: textField.canUndo; onTriggered: textField.undo() }
                            Platform.MenuItem { text: "Redo"; enabled: textField.canRedo; onTriggered: textField.redo() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: "Cut"; enabled: textField.selectedText.length > 0; onTriggered: textField.cut() }
                            Platform.MenuItem { text: "Copy"; enabled: textField.selectedText.length > 0; onTriggered: textField.copy() }
                            Platform.MenuItem { text: "Paste"; enabled: textField.canPaste; onTriggered: textField.paste() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: "Select All"; enabled: textField.text.length > 0; onTriggered: textField.selectAll() }
                        }
                    }
                    Label { visible: textField.text === ""; x: 7; anchors.verticalCenter: parent.verticalCenter; text: "Optional text"; color: Look.second; opacity: 0.6 }
                }
                Item {
                    anchors.verticalCenter: parent.verticalCenter
                    width: flaggedRow.implicitWidth
                    height: 24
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
                        Label { anchors.verticalCenter: parent.verticalCenter; text: "Flagged" }
                    }
                    MouseArea { objectName: "remListFlaggedCheck"; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sheet.flaggedOnly = !sheet.flaggedOnly }
                }
            }
        }

        // Horizontal divider 2 (x=20, y=height-57, w=443)
        Rectangle {
            x: 20
            y: parent.height - 57
            width: 443
            height: 1
            color: sheet.sepColor
        }

        // Bottom buttons: Cancel (319, h-40, 66×24) & OK (397, h-40, 66×24)
        PushButton {
            objectName: "remListCancelBtn"
            x: 319
            y: parent.height - 40
            width: 66
            height: 24
            text: "Cancel"
            onAlert: true
            onClicked: sheet.finish(false)
        }
        PushButton {
            objectName: "remListOkBtn"
            x: 397
            y: parent.height - 40
            width: 66
            height: 24
            text: "OK"
            primary: true
            enabled: sheet.hasValidName
            onClicked: sheet.finish(true)
        }
    }

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: {
            if (smartFilterPane.menuOpen)
                smartFilterPane.menuOpen = false;
            else
                sheet.finish(false);
        }
    }
}
