import QtQuick
import QtQuick.Controls.Basic as Controls
import Qt.labs.platform as Platform
import Ambrosia
import Reminders
import "reminders.mjs" as Logic

// The sidebar, flush and as tall as the window: the smart lists as tiles
// two across (which of them is the View menu's), each with its glyph, how
// many reminders it holds and its name, in its color; under "My Lists" the
// lists, each a disc in its color, its name and its count. The chosen one
// is lit. Two clicks on a list change its name in place; a right click
// offers its info, that and deleting it. Under the lists, while any
// reminder has a tag, "Tags": a button for each (and one for them all)
// that shows what has it. Reminders dragged over a list go into it.
Item {
    id: sidebar

    required property var window
    readonly property bool front: window.looksActive
    property var stableSidebarRows: []
    function syncStableSidebarRows() {
        if (window && window.renaming === "" && window.renamingGroup === "")
            stableSidebarRows = window.sidebarRows || [];
    }
    Connections {
        target: sidebar.window
        function onSidebarRowsChanged() { sidebar.syncStableSidebarRows(); }
        function onRenamingChanged() { sidebar.syncStableSidebarRows(); }
        function onRenamingGroupChanged() { sidebar.syncStableSidebarRows(); }
    }
    Component.onCompleted: syncStableSidebarRows()

    // The list at a place in the window (where rows are dragged); none: "".
    function listAt(x, y) {
        const down = y - flick.y + flick.contentY - column.y - Look.heading;
        const index = Math.floor(down / Look.listRow);
        const rows = window.sidebarRows;
        if (x < 0 || x > width || y < flick.y || down < 0 || index >= rows.length)
            return "";
        return rows[index].kind === "list" ? rows[index].id : "";
    }
    // A smart tile accepting drops ("today", "flagged", "completed") at (x, y); none: "".
    function smartAt(x, y) {
        if (x < Look.tileInset || x > width - Look.tileInset || y < flick.y)
            return "";
        const localY = y - flick.y + flick.contentY - tiles.y;
        if (localY < 0 || localY >= tiles.height)
            return "";
        const rawCol = (x - Look.tileInset) < (tiles.wide + Look.tileGap / 2) ? 0 : 1;
        const col = sidebar.LayoutMirroring.enabled ? (1 - rawCol) : rawCol;
        const row = Math.floor(localY / (Look.tileHeight + Look.tileGap));
        const idx = row * 2 + col;
        if (idx < 0 || idx >= window.smartShown.length)
            return "";
        const key = window.smartShown[idx].key;
        return (key === "today" || key === "flagged" || key === "completed") ? key : "";
    }

    Rectangle {
        anchors.fill: parent
        topLeftRadius: sidebar.LayoutMirroring.enabled ? 0 : sidebar.window.corner
        bottomLeftRadius: sidebar.LayoutMirroring.enabled ? 0 : sidebar.window.corner
        topRightRadius: sidebar.LayoutMirroring.enabled ? sidebar.window.corner : 0
        bottomRightRadius: sidebar.LayoutMirroring.enabled ? sidebar.window.corner : 0
        color: Look.sidebarFill
    }
    // The window moves by the sidebar's top, as by its bar.
    Item {
        width: parent.width
        height: Look.toolbar
        DragHandler {
            target: null
            onActiveChanged: if (active) sidebar.window.startSystemMove()
        }
        TapHandler { onDoubleTapped: App.titleBarDoubleClick(sidebar.window) }
    }

    Flickable {
        id: flick
        y: Look.toolbar
        width: parent.width
        height: parent.height - y
        contentHeight: column.y + column.height + 12
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: ScrollThumb {}

        MouseArea {
            width: flick.width
            height: Math.max(flick.height, flick.contentHeight)
            acceptedButtons: Qt.RightButton
            onClicked: {
                listMenu.about = "";
                listMenu.open();
            }
        }

        Item {
            id: tiles
            readonly property real wide: (width - Look.tileGap) / 2
            readonly property int count: sidebar.window.smartShown.length
            x: Look.tileInset
            y: Look.tileTop
            width: flick.width - 2 * Look.tileInset
            height: count === 0 ? 0 : Math.ceil(count / 2) * (Look.tileHeight + Look.tileGap) - Look.tileGap

            Repeater {
                model: sidebar.window.smartShown
                Rectangle {
                    id: tile
                    required property var modelData
                    required property int index
                    readonly property bool chosen: !sidebar.window.searching && sidebar.window.view === modelData.key
                    readonly property color accent: Look.tileAccent(modelData.key, modelData.color)
                    readonly property color glyphInk: chosen ? accent : "#ffffff"

                    readonly property int colIndex: sidebar.LayoutMirroring.enabled ? (1 - (index % 2)) : (index % 2)
                    x: colIndex * (tiles.wide + Look.tileGap)
                    y: Math.floor(index / 2) * (Look.tileHeight + Look.tileGap)
                    width: tiles.wide
                    height: Look.tileHeight
                    radius: Look.tileRadius
                    color: Look.tile(modelData.key, modelData.color, chosen)
                    border.width: sidebar.window.dropSmart === modelData.key ? 2 : (chosen ? 0 : 0.5)
                    border.color: sidebar.window.dropSmart === modelData.key ? Theme.accent.bg : Look.tileRim
                    opacity: sidebar.front ? 1 : 0.85
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.name

                    // macOS 26 26x26 circular icon disc: colored when idle, pure white when selected
                    Rectangle {
                        id: disc
                        anchors.left: parent.left
                        anchors.leftMargin: Look.tilePad
                        y: 8
                        width: Look.tileDisc
                        height: Look.tileDisc
                        radius: Look.tileDisc / 2
                        color: tile.chosen ? "#ffffff" : tile.accent

                        Glyph {
                            id: mark
                            anchors.centerIn: parent
                            name: tile.modelData.glyph
                            size: tile.modelData.key === "today" ? 16 : 15
                            weight: 1.65
                            color: tile.glyphInk
                        }
                        // Today's calendar leaf holds the day's number centered cleanly inside the lower leaf.
                        Label {
                            visible: tile.modelData.key === "today"
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: mark.y + 6.4
                            width: mark.size
                            height: 6.4
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: new Date(sidebar.window.now).getDate()
                            font.pixelSize: 6
                            font.weight: 800
                            color: tile.glyphInk
                        }
                    }
                    Label {
                        visible: tile.modelData.key !== "completed"
                        anchors.right: parent.right
                        anchors.rightMargin: Look.tilePad
                        y: 8
                        text: sidebar.window.tally[tile.modelData.key] ?? 0
                        font.pixelSize: 20
                        font.weight: 700
                        color: tile.chosen ? "#ffffff" : Look.tileInk
                    }
                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: Look.tilePad
                        anchors.right: parent.right
                        anchors.rightMargin: Look.tilePad
                        y: parent.height - 9 - baselineOffset
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: qsTr(tile.modelData.name)
                        font.pixelSize: 13
                        font.weight: 600
                        color: tile.chosen ? "#ffffff" : Look.tileName
                    }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: (mouse) => {
                            sidebar.window.show(tile.modelData.key);
                            sidebar.window.takeKeys();
                            if (mouse.button === Qt.RightButton) {
                                smartTileMenu.aboutKey = tile.modelData.key;
                                smartTileMenu.aboutName = tile.modelData.name;
                                smartTileMenu.open();
                            }
                        }
                    }
                }
            }
        }

        Column {
            id: column
            y: tiles.y + tiles.height + (tiles.count > 0 ? Look.headingGap : 4)
            width: flick.width

            Item {
                width: parent.width
                height: Look.heading
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: Look.headingX
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("My Lists")
                    style: Theme.text.footnote
                    font.weight: 600
                    color: Look.sidebarHeadingInk
                    opacity: sidebar.front ? 1 : 0.7
                }
            }

            Repeater {
                model: sidebar.stableSidebarRows

                Item {
                    id: row
                    required property var modelData
                    readonly property bool isGroup: modelData.kind === "group"
                    readonly property string key: (isGroup ? "group:" : "list:") + modelData.id
                    readonly property bool chosen: !sidebar.window.searching && sidebar.window.view === key
                    readonly property bool renaming: isGroup
                        ? (sidebar.window.renamingGroup !== "" && sidebar.window.renamingGroup === modelData.id)
                        : (sidebar.window.renaming !== "" && sidebar.window.renaming === modelData.id)
                    readonly property real indent: !isGroup && modelData.indented ? 18 : 0

                    width: column.width
                    height: Look.listRow
                    Accessible.role: Accessible.ListItem
                    Accessible.name: modelData.name

                    Rectangle {
                        visible: row.chosen
                        x: Look.sidebarInset
                        y: 1
                        width: parent.width - 2 * Look.sidebarInset
                        height: parent.height - 2
                        radius: 10
                        color: sidebar.front ? Look.sidebarChosen : Look.sidebarChosenInactive
                    }
                    // Reminders carried over a list.
                    Rectangle {
                        visible: !row.isGroup && sidebar.window.dropList === row.modelData.id
                        x: Look.sidebarInset
                        y: 1
                        width: parent.width - 2 * Look.sidebarInset
                        height: parent.height - 2
                        radius: 10
                        color: Qt.alpha(Theme.accent.bg, 0.16)
                        border.width: 1.5
                        border.color: Theme.accent.bg
                    }
                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: Look.listDiscX + row.indent
                        anchors.verticalCenter: parent.verticalCenter
                        width: Look.listDisc
                        height: Look.listDisc
                        radius: row.isGroup ? 7 : Look.listDisc / 2
                        color: row.isGroup ? Look.pill : Look.shown(row.modelData.color)
                        opacity: sidebar.front ? 1 : 0.75
                        Glyph {
                            anchors.centerIn: parent
                            name: row.isGroup ? "folder" : "list"
                            size: row.isGroup ? 14 : 15
                            color: row.isGroup ? Look.second : "white"
                        }
                    }
                    Label {
                        visible: !row.renaming
                        anchors.left: parent.left
                        anchors.leftMargin: Look.listTextX + row.indent
                        anchors.right: row.isGroup ? chevronBtn.left : count.left
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: row.modelData.name
                        font.weight: row.isGroup ? 600 : 400
                        color: sidebar.front ? Look.text : Look.textInactive
                    }
                    Item {
                        id: chevronBtn
                        visible: row.isGroup && !row.renaming
                        anchors.right: count.left
                        anchors.rightMargin: 2
                        width: 16
                        height: parent.height
                        Glyph {
                            anchors.centerIn: parent
                            name: row.modelData.collapsed ? "chevronRight" : "chevronDown"
                            size: 11
                            color: Look.second
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: sidebar.window.toggleGroup(row.modelData.id)
                        }
                    }
                    Label {
                        id: count
                        visible: !row.renaming
                        anchors.right: parent.right
                        anchors.rightMargin: Look.listCountEnd
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.isGroup ? (row.modelData.count ?? 0) : (sidebar.window.tally.lists[row.modelData.id] ?? 0)
                        color: Look.second
                        opacity: sidebar.front ? 1 : 0.7
                    }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: (mouse) => {
                            if (row.isGroup && mouse.button === Qt.LeftButton && mouse.x >= chevronBtn.x && mouse.x <= chevronBtn.x + chevronBtn.width) {
                                sidebar.window.toggleGroup(row.modelData.id);
                                return;
                            }
                            sidebar.window.show(row.key);
                            sidebar.window.takeKeys();
                            if (mouse.button === Qt.RightButton) {
                                if (row.isGroup) {
                                    groupMenu.about = row.modelData.id;
                                    groupMenu.open();
                                } else {
                                    listMenu.about = row.modelData.id;
                                    listMenu.aboutGroup = row.modelData.group ?? "";
                                    listMenu.open();
                                }
                            }
                        }
                        onDoubleClicked: {
                            if (row.isGroup)
                                sidebar.window.renamingGroup = row.modelData.id;
                            else
                                sidebar.window.renaming = row.modelData.id;
                        }
                    }
                    // The name, being changed.
                    Loader {
                        active: row.renaming
                        anchors.left: parent.left
                        anchors.leftMargin: Look.listTextX + row.indent - 5
                        anchors.right: parent.right
                        anchors.rightMargin: Look.sidebarInset + 4
                        height: 22
                        anchors.verticalCenter: parent.verticalCenter
                        sourceComponent: Rectangle {
                            radius: 5
                            color: Look.field
                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: -2.5
                                radius: 7.5
                                color: "transparent"
                                border.width: 2.5
                                border.color: Look.focusRing
                            }
                            TextInput {
                                id: input
                                anchors.left: parent.left
                                anchors.leftMargin: 5
                                anchors.right: parent.right
                                anchors.rightMargin: 5
                                anchors.verticalCenter: parent.verticalCenter
                                clip: true
                                text: row.modelData.name
                                font.family: Theme.uiFont
                                font.pixelSize: 13
                                color: Look.text
                                selectionColor: Look.selection
                                selectedTextColor: Look.text
                                selectByMouse: true
                                renderType: Text.NativeRendering
                                Accessible.role: Accessible.EditableText
                                Accessible.name: row.isGroup ? qsTr("Group name") : qsTr("List name")
                                property bool done: false
                                function finish(keep) {
                                    if (done)
                                        return;
                                    done = true;
                                    if (row.isGroup)
                                        sidebar.window.renameGroup(row.modelData.id, keep ? text : "");
                                    else
                                        sidebar.window.renameList(row.modelData.id, keep ? text : "");
                                    sidebar.window.takeKeys();
                                }
                                Component.onCompleted: {
                                    forceActiveFocus();
                                    selectAll();
                                }
                                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } finish(true); }
                                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } finish(true); }
                                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } finish(false); }
                                // (Not as it goes away: nothing else is there by then.)
                                onActiveFocusChanged: if (!activeFocus && !done && sidebar.window.active) finish(true)
                            }
                        }
                    }
                }
            }

            // Custom Smart Lists (0 px when empty)
            Repeater {
                model: sidebar.window.customSmartLists
                Item {
                    id: smartRow
                    required property var modelData
                    readonly property string key: "smart:" + modelData.id
                    readonly property bool chosen: !sidebar.window.searching && sidebar.window.view === key
                    width: column.width
                    height: Look.listRow
                    Accessible.role: Accessible.ListItem
                    Accessible.name: modelData.name

                    Rectangle {
                        visible: smartRow.chosen
                        anchors.left: parent.left
                        anchors.leftMargin: Look.sidebarInset
                        anchors.right: parent.right
                        anchors.rightMargin: Look.sidebarInset
                        y: 1
                        height: parent.height - 2
                        radius: 10
                        color: sidebar.front ? Look.sidebarChosen : Look.sidebarChosenInactive
                    }
                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: Look.listDiscX
                        anchors.verticalCenter: parent.verticalCenter
                        width: Look.listDisc
                        height: Look.listDisc
                        radius: Look.listDisc / 2
                        color: Look.shown(smartRow.modelData.color)
                        opacity: sidebar.front ? 1 : 0.75
                        Glyph {
                            anchors.centerIn: parent
                            name: "smart"
                            size: 14
                            color: "white"
                        }
                    }
                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: Look.listTextX
                        anchors.right: smartCnt.left
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: smartRow.modelData.name
                        color: sidebar.front ? Look.text : Look.textInactive
                    }
                    Label {
                        id: smartCnt
                        anchors.right: parent.right
                        anchors.rightMargin: Look.listCountEnd
                        anchors.verticalCenter: parent.verticalCenter
                        text: sidebar.window.customSmartCount(smartRow.modelData)
                        color: Look.second
                        opacity: sidebar.front ? 1 : 0.7
                    }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: (mouse) => {
                            sidebar.window.show(smartRow.key);
                            sidebar.window.takeKeys();
                            if (mouse.button === Qt.RightButton) {
                                customSmartMenu.about = smartRow.modelData.id;
                                customSmartMenu.open();
                            }
                        }
                        onDoubleClicked: sidebar.window.editSmartList(smartRow.modelData.id)
                    }
                }
            }

            // The tags: a button each, as many to a line as fit.
            Item {
                visible: sidebar.window.tags.length > 0
                width: parent.width
                height: Look.headingGap + Look.heading
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: Look.headingX
                    y: Look.headingGap + (Look.heading - height) / 2
                    text: qsTr("Tags")
                    style: Theme.text.footnote
                    font.weight: 600
                    color: Look.sidebarHeadingInk
                    opacity: sidebar.front ? 1 : 0.7
                }
            }
            Item {
                visible: sidebar.window.tags.length > 0
                width: parent.width
                height: pills.height + 6
                Flow {
                    id: pills
                    anchors.left: parent.left
                    anchors.leftMargin: Look.tileInset
                    anchors.right: parent.right
                    anchors.rightMargin: Look.tileInset
                    y: 3
                    spacing: 6
                    Repeater {
                        model: sidebar.window.tags.length === 0 ? []
                             : [{ view: "tags", text: qsTr("All Tags"), tag: "" }].concat(sidebar.window.tags.map(name => ({ view: "tag:" + name, text: "#" + name, tag: name })))
                        Rectangle {
                            id: pill
                            required property var modelData
                            readonly property bool chosen: !sidebar.window.searching && (
                                modelData.tag === ""
                                    ? sidebar.window.view === "tags"
                                    : sidebar.window.selectedTags.some(t => t.toLowerCase() === modelData.tag.toLowerCase())
                            )
                            readonly property bool renamingTag: modelData.tag !== "" && sidebar.window.renamingTag.toLowerCase() === modelData.tag.toLowerCase()
                            width: renamingTag ? Math.min(pills.width, Math.max(92, name.implicitWidth + 32)) : Math.min(pills.width, name.implicitWidth + 20)
                            height: 26
                            radius: 7
                            color: !chosen ? Look.pill : sidebar.front ? Theme.accent.bg : Look.sidebarChosen
                            opacity: sidebar.front ? 1 : 0.8
                            Accessible.role: Accessible.Button
                            Accessible.name: modelData.text
                            Label {
                                id: name
                                visible: !pill.renamingTag
                                anchors.left: parent.left
                                anchors.leftMargin: 10
                                anchors.right: parent.right
                                anchors.rightMargin: 10
                                height: parent.height
                                horizontalAlignment: Text.AlignLeft
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                                text: pill.modelData.text
                                font.pixelSize: 12
                                font.weight: 500
                                color: pill.chosen && sidebar.front ? "white" : Look.pillInk
                            }
                            MouseArea {
                                visible: !pill.renamingTag
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onClicked: (mouse) => {
                                    const additive = (mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.ShiftModifier)) !== 0;
                                    if (mouse.button === Qt.RightButton && pill.modelData.tag !== "") {
                                        sidebar.window.show(pill.modelData.view);
                                        sidebar.window.takeKeys();
                                        tagMenu.about = pill.modelData.tag;
                                        tagMenu.open();
                                        return;
                                    }
                                    sidebar.window.toggleTagFilter(pill.modelData.tag, additive);
                                    sidebar.window.takeKeys();
                                }
                                onDoubleClicked: {
                                    if (pill.modelData.tag !== "")
                                        sidebar.window.renamingTag = pill.modelData.tag;
                                }
                            }
                            Loader {
                                active: pill.renamingTag
                                anchors.fill: parent
                                anchors.margins: 2
                                sourceComponent: Rectangle {
                                    radius: 5
                                    color: Look.field
                                    border.width: 1.5
                                    border.color: Look.focusRing
                                    TextInput {
                                        anchors.left: parent.left
                                        anchors.leftMargin: 6
                                        anchors.right: parent.right
                                        anchors.rightMargin: 6
                                        anchors.verticalCenter: parent.verticalCenter
                                        clip: true
                                        text: pill.modelData.tag
                                        font.family: Theme.uiFont
                                        font.pixelSize: 12
                                        color: Look.text
                                        selectionColor: Look.selection
                                        selectedTextColor: Look.text
                                        selectByMouse: true
                                        property bool done: false
                                        function finish(keep) {
                                            if (done) return;
                                            done = true;
                                            sidebar.window.renameTag(pill.modelData.tag, keep ? text : "");
                                            sidebar.window.takeKeys();
                                        }
                                        Component.onCompleted: { forceActiveFocus(); selectAll(); }
                                        Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } finish(true); }
                                        Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } finish(true); }
                                        Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } finish(false); }
                                        onActiveFocusChanged: if (!activeFocus && !done && sidebar.window.active) finish(true)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Platform.Menu {
        id: smartTileMenu
        property string aboutKey: ""
        property string aboutName: ""
        onAboutToShow: sidebar.window.menusOpen += 1
        onAboutToHide: sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
        Platform.MenuItem {
            visible: smartTileMenu.aboutKey !== ""
            text: qsTr("Hide “%1”").arg(String(smartTileMenu.aboutName ?? "").replace(/&/g, "&&"))
            onTriggered: sidebar.window.setSmart(smartTileMenu.aboutKey, false)
        }
        Platform.MenuItem {
            visible: sidebar.window.smartShown.length < Logic.smart.length
            text: qsTr("Show All Smart Lists")
            onTriggered: {
                for (const s of Logic.smart)
                    sidebar.window.setSmart(s.key, true);
            }
        }
    }
    Platform.Menu {
        id: tagMenu
        property string about: ""
        onAboutToShow: sidebar.window.menusOpen += 1
        onAboutToHide: sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Create Smart List…"); enabled: tagMenu.about !== ""; onTriggered: sidebar.window.newSmartListFromTags([tagMenu.about]) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Rename Tag…"); onTriggered: sidebar.window.renamingTag = tagMenu.about }
        Platform.MenuItem { text: qsTr("Delete Tag"); onTriggered: sidebar.window.deleteTag(tagMenu.about) }
    }
    Platform.Menu {
        id: groupMenu
        property string about: ""
        onAboutToShow: sidebar.window.menusOpen += 1
        onAboutToHide: sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Rename Group"); onTriggered: sidebar.window.renamingGroup = groupMenu.about }
        Platform.MenuItem { text: qsTr("Ungroup Lists"); onTriggered: sidebar.window.deleteGroup(groupMenu.about) }
    }
    Platform.Menu {
        id: listMenu
        onAboutToShow: sidebar.window.menusOpen += 1
        onAboutToHide: sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
        // The list it is about, or none (a click on nothing).
        property string about: ""
        property string aboutGroup: ""
        Platform.MenuItem { visible: listMenu.about !== ""; text: qsTr("Show List Info"); onTriggered: sidebar.window.listInfo(listMenu.about) }
        Platform.MenuItem { visible: listMenu.about !== ""; text: qsTr("Rename"); onTriggered: sidebar.window.renaming = listMenu.about }
        Platform.Menu {
            title: qsTr("List Type")
            visible: listMenu.about !== ""
            Platform.MenuItem {
                text: qsTr("Standard")
                checkable: true
                checked: sidebar.window.currentList !== null && sidebar.window.currentList.listType !== "groceries"
                onTriggered: sidebar.window.setListType("standard")
            }
            Platform.MenuItem {
                text: qsTr("Groceries (Auto-Categorize)")
                checkable: true
                checked: sidebar.window.currentList !== null && sidebar.window.currentList.listType === "groceries"
                onTriggered: sidebar.window.setListType("groceries")
            }
        }
        Platform.MenuItem { visible: listMenu.about !== ""; text: qsTr("Save as Template…"); onTriggered: sidebar.window.saveAsTemplate() }
        Platform.MenuItem { visible: listMenu.about !== ""; text: qsTr("Print…"); onTriggered: sidebar.window.printCurrent() }
        Platform.Menu {
            id: moveGroupMenu
            visible: listMenu.about !== ""
            title: qsTr("Move to Group")
            Instantiator {
                model: sidebar.window.groups
                delegate: Platform.MenuItem {
                    required property var modelData
                    text: String(modelData.name ?? "").replace(/&/g, "&&")
                    checkable: true
                    checked: listMenu.aboutGroup === modelData.id
                    onTriggered: sidebar.window.moveListToGroup(listMenu.about, modelData.id)
                }
                onObjectAdded: (index, object) => moveGroupMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => moveGroupMenu.removeItem(object)
            }
            Platform.MenuSeparator { visible: sidebar.window.groups.length > 0 && listMenu.aboutGroup !== "" }
            Platform.MenuItem {
                visible: listMenu.aboutGroup !== ""
                text: qsTr("Remove from Group")
                onTriggered: sidebar.window.moveListToGroup(listMenu.about, "")
            }
            Platform.MenuSeparator { visible: sidebar.window.groups.length > 0 }
            Platform.MenuItem {
                text: qsTr("New Group")
                onTriggered: {
                    sidebar.window.newGroup();
                    if (sidebar.window.groups.length > 0)
                        sidebar.window.moveListToGroup(listMenu.about, sidebar.window.groups[sidebar.window.groups.length - 1].id);
                }
            }
        }
        Platform.MenuItem { visible: listMenu.about !== ""; text: qsTr("Delete"); enabled: sidebar.window.lists.length > 1; onTriggered: sidebar.window.deleteList(listMenu.about) }
        Platform.MenuSeparator { visible: listMenu.about !== "" }
        Platform.MenuItem { text: qsTr("Add List"); onTriggered: sidebar.window.newList() }
        Platform.MenuItem { text: qsTr("New Smart List…"); onTriggered: sidebar.window.newSmartList() }
        Platform.MenuItem { text: qsTr("New Group"); onTriggered: sidebar.window.newGroup() }
    }
    Platform.Menu {
        id: customSmartMenu
        property string about: ""
        onAboutToShow: sidebar.window.menusOpen += 1
        onAboutToHide: sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Edit Smart List…"); enabled: customSmartMenu.about !== ""; onTriggered: sidebar.window.editSmartList(customSmartMenu.about) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Delete Smart List"); enabled: customSmartMenu.about !== ""; onTriggered: sidebar.window.deleteCustomSmartList(customSmartMenu.about) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("New Smart List…"); onTriggered: sidebar.window.newSmartList() }
    }
}
