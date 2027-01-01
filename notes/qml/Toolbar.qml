import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Notes

// The bar, 52 tall, in the three parts Notes has it: over the sidebar the
// lights, New Folder and the button that shuts the sidebar; over the list
// the folder's name and count and the list's options; over the note New
// Note, the Format & Tools group (Format menu, Checklist, Table, Attach,
// plus disabled Markup and Writing Tools where no backend exists yet),
// Share + More, and the search button, which opens into a field.
Item {
    id: toolbar

    required property var window
    readonly property bool front: window.looksActive
    readonly property real listX: window.listX
    readonly property real noteX: window.noteX
    // Where the Format menu hangs from.
    readonly property real formatCenter: toolbar.LayoutMirroring.enabled ? (group.x + group.width - Look.groupCell / 2) : (group.x + Look.groupCell / 2)

    height: Look.toolbar

    function focusSearch() {
        window.searching = true;
        field.forceActiveFocus();
        field.selectAll();
    }

    TrafficLights {
        anchors.left: parent.left
        anchors.leftMargin: Look.lightsX
        y: Look.lightsY
        window: toolbar.window
    }

    // A round button on its own.
    component Round: Capsule {
        id: round
        front: toolbar.front
        property alias glyph: button.glyph
        property alias glyphSize: button.glyphSize
        property alias usable: button.usable
        property string name
        signal clicked()
        y: Look.controlY
        width: Look.control
        Accessible.role: Accessible.Button
        Accessible.name: name
        ToolButton {
            id: button
            window: toolbar.window
            onClicked: round.clicked()
        }
    }

    // macOS 26 Notes keeps Search as a compact 36×36 circular glass button at
    // rest and expands it into a pill on click or ⌥⌘F.
    readonly property bool searchExpanded: toolbar.window.searching
    readonly property real searchWidth: Math.min(200, Math.max(148, (toolbar.width - toolbar.noteX) * 0.36))

    Round {
        visible: toolbar.window.sidebarShown
        anchors.left: parent.left
        anchors.leftMargin: Look.sidebarWidth - Look.edge - 2 * Look.control - Look.gap
        glyph: "folderPlus"
        glyphSize: 23
        name: qsTr("New Folder")
        onClicked: toolbar.window.newFolder()
    }
    Round {
        id: shut
        anchors.left: parent.left
        anchors.leftMargin: toolbar.window.sidebarShown ? Look.sidebarWidth - Look.edge - Look.control : Look.lightsX + 3 * Look.lightPitch + 4
        glyph: "sidebar"
        glyphSize: 22.5
        name: toolbar.window.sidebarShown ? qsTr("Hide Folders") : qsTr("Show Folders")
        onClicked: toolbar.window.sidebarShown = !toolbar.window.sidebarShown
    }

    // The folder and how many notes it holds.
    Item {
        id: heading
        anchors.left: parent.left
        anchors.leftMargin: toolbar.window.sidebarShown ? toolbar.listX + Look.listTitleX : (Look.lightsX + 3 * Look.lightPitch + 4 + Look.control + 12)
        anchors.right: options.left
        anchors.rightMargin: 8
        height: Look.toolbar
        clip: true
        Label {
            y: Look.listTitleBase - baselineOffset
            width: parent.width
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            text: toolbar.window.searching && toolbar.window.query.trim() !== "" ? qsTr("Search") : qsTr(toolbar.window.folderTitle)
            font.pixelSize: 13
            font.weight: 700
            color: toolbar.front ? Look.title : Look.titleInactive
        }
        Label {
            y: Look.listCountBase - baselineOffset
            width: parent.width
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            text: toolbar.window.countTitle
            font.pixelSize: 11
            font.weight: 500
            color: toolbar.front ? Look.subtitle : Look.titleInactive
        }
    }
    Round {
        id: options
        anchors.left: parent.left
        anchors.leftMargin: toolbar.listX + toolbar.window.listWidth - Look.edge - Look.control
        glyph: "more"
        glyphSize: 19.5
        name: qsTr("View Options")
        Item { id: underOptions; y: Look.control + 4; width: 1; height: 1 }
        onClicked: optionsMenu.open(underOptions)
    }

    Round {
        id: compose
        anchors.left: parent.left
        anchors.leftMargin: toolbar.noteX + Look.composeX
        glyph: "compose"
        glyphSize: 21
        name: qsTr("New Note")
        onClicked: toolbar.window.newNote()
    }

    // 6-button macOS 27.3 Notes Format & Tools capsule (228 pt interior / 229 pt outer:
    // Aa, Checklist, Table, Attach, plus disabled Markup and Writing Tools).
    Capsule {
        id: group
        front: toolbar.front
        readonly property real leftLimit: toolbar.noteX + Look.composeX + Look.control + 12
        readonly property real rightLimit: Look.edge + (toolbar.searchExpanded ? finder.width : Look.control) + Look.gap + more.width + 10
        readonly property real span: toolbar.width - leftLimit - rightLimit
        anchors.left: parent.left
        anchors.leftMargin: leftLimit + Math.max(0, Math.round((span - width) / 2))
        y: Look.controlY
        visible: span >= width
        // Aa, as the Mac writes it.
        Item {
            id: formatBtn
            width: 40
            height: Look.control
            activeFocusOnTab: toolbar.window.editable
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Format")
            Keys.onSpacePressed: (event) => { if (toolbar.window.editable) { toolbar.window.formatShown = !toolbar.window.formatShown; event.accepted = true; } }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (toolbar.window.editable) { toolbar.window.formatShown = !toolbar.window.formatShown; event.accepted = true; } }
            Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (toolbar.window.editable) { toolbar.window.formatShown = !toolbar.window.formatShown; event.accepted = true; } }
            Rectangle {
                anchors.centerIn: parent
                width: parent.width - 6
                height: 28
                radius: 14
                color: Look.pressed
                visible: formatArea.pressed || toolbar.window.formatShown
            }
            Rectangle {
                anchors.centerIn: parent
                width: parent.width - 6
                height: 28
                radius: 14
                color: "transparent"
                border.width: 2
                border.color: Theme.accent.bg
                visible: formatBtn.activeFocus && toolbar.window.editable
            }
            Label {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: 0.5
                anchors.verticalCenterOffset: -0.75
                text: "Aa"
                font.pixelSize: 17
                font.weight: 400
                font.variableAxes: ({ "opsz": 17, "GRAD": 400 })
                color: !toolbar.window.editable ? Look.glyphOff : toolbar.front ? Look.glyph : Look.glyphInactive
            }
            MouseArea {
                id: formatArea
                anchors.fill: parent
                enabled: toolbar.window.editable
                onClicked: toolbar.window.formatShown = !toolbar.window.formatShown
            }
        }
        ToolButton {
            width: 38
            window: toolbar.window
            glyph: "checklist"
            glyphSize: 22.5
            usable: toolbar.window.editable
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Checklist")
            onClicked: toolbar.window.format("check")
        }
        ToolButton {
            width: 38
            window: toolbar.window
            glyph: "table"
            glyphSize: 22.5
            usable: toolbar.window.editable && !toolbar.window.inTable
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Table")
            onClicked: toolbar.window.table("insert")
        }
        ToolButton {
            width: 37
            window: toolbar.window
            glyph: "attach"
            glyphSize: 23.5
            usable: toolbar.window.editable
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Attach File")
            onClicked: toolbar.window.attach()
        }
        // Inline Markup / Sketch drawing canvas (A11).
        ToolButton {
            objectName: "notesMarkupBtn"
            width: 37
            window: toolbar.window
            glyph: "markup"
            glyphSize: 22.5
            usable: toolbar.window.editable
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Markup")
            onClicked: toolbar.window.toggleSketch()
        }
        // Unavailable: Apple Intelligence Writing Tools is not implemented.
        ToolButton {
            width: 38
            window: toolbar.window
            glyph: "writingTools"
            glyphSize: 22.5
            usable: false
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Writing Tools")
            Accessible.description: qsTr("Not available")
        }
    }

    // Shared Share + More (...) pill capsule (81 pt interior / 82 pt outer, matching macOS 27.3 Notes).
    Capsule {
        id: more
        front: toolbar.front
        visible: (!toolbar.window.searching || toolbar.width >= 820)
            && (toolbar.width - toolbar.noteX - Look.composeX - Look.control) >= (Look.edge + (toolbar.searchExpanded ? finder.width : Look.control) + Look.gap + width + 6)
        anchors.right: toolbar.searchExpanded ? finder.left : search.left
        anchors.rightMargin: Look.gap
        y: Look.controlY
        width: 81
        ToolButton {
            width: 41
            window: toolbar.window
            glyph: "share"
            glyphSize: 22.5
            usable: toolbar.window.open !== null
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Share")
            Item { id: underShare; y: Look.control + 4; width: 1; height: 1 }
            onClicked: shareMenu.open(underShare)
        }
        ToolButton {
            width: 40
            window: toolbar.window
            glyph: "more"
            glyphSize: 19.5
            usable: toolbar.window.open !== null
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("More")
            Item { id: underMore; y: Look.control + 4; width: 1; height: 1 }
            onClicked: moreMenu.open(underMore)
        }
    }
    Round {
        id: search
        visible: !toolbar.searchExpanded
        anchors.right: parent.right
        anchors.rightMargin: Look.edge
        glyph: "search"
        glyphSize: 20.5
        name: qsTr("Search")
        onClicked: toolbar.focusSearch()
    }

    // Floating Liquid Glass search pill (always visible on wide windows, as macOS 26 Notes).
    Capsule {
        id: finder
        front: toolbar.front
        visible: toolbar.searchExpanded
        anchors.right: parent.right
        anchors.rightMargin: Look.edge
        y: Look.controlY
        width: toolbar.window.searching ? Math.max(Look.control, Math.min(260, toolbar.width - Look.edge - toolbar.noteX - Look.composeX - Look.control - 8)) : toolbar.searchWidth
        Item {
            width: finder.width
            height: Look.control
            Glyph {
                anchors.left: parent.left
                anchors.leftMargin: 11
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: 15
                color: Look.subtitle
            }
            TextInput {
                id: field
                anchors.left: parent.left
                anchors.leftMargin: 31
                anchors.right: parent.right
                anchors.rightMargin: 28
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: TextInput.AlignLeft
                clip: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: Look.title
                selectionColor: Look.selection
                selectedTextColor: Look.title
                selectByMouse: true
                renderType: Text.NativeRendering
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Search")
                Timer {
                    id: searchDebounce
                    interval: 80
                    onTriggered: toolbar.window.query = field.text
                }
                onActiveFocusChanged: {
                    if (activeFocus)
                        toolbar.window.searching = true;
                    else if (text === "") {
                        searchDebounce.stop();
                        toolbar.window.endSearch();
                    }
                }
                onTextEdited: {
                    toolbar.window.searching = true;
                    if (text === "") {
                        searchDebounce.stop();
                        toolbar.window.query = "";
                    } else {
                        searchDebounce.restart();
                    }
                }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } searchDebounce.stop(); toolbar.window.endSearch(); }
                Keys.onPressed: (event) => {
                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                        searchDebounce.stop();
                        toolbar.window.endSearch();
                        event.accepted = true;
                    }
                }
                Keys.onDownPressed: {
                    if (searchDebounce.running) { searchDebounce.stop(); toolbar.window.query = field.text; }
                    toolbar.window.focusList();
                }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                    if (searchDebounce.running) { searchDebounce.stop(); toolbar.window.query = field.text; }
                    toolbar.window.focusList();
                }
                Label {
                    visible: field.text === ""
                    anchors.left: parent.left
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Search")
                    color: Look.subtitle
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; searchCtxMenu.open(); }
                }
                Platform.Menu {
                    id: searchCtxMenu
                    onAboutToShow: toolbar.window.menusOpen++
                    onAboutToHide: toolbar.window.menusOpen = Math.max(0, toolbar.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Cut"); enabled: field.selectedText.length > 0; onTriggered: { field.cut(); toolbar.window.query = field.text; } }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: field.selectedText.length > 0; onTriggered: field.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: field.canPaste; onTriggered: { field.paste(); toolbar.window.searching = true; toolbar.window.query = field.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: field.text.length > 0; onTriggered: field.selectAll() }
                    Platform.MenuItem { text: qsTr("Clear"); enabled: field.text.length > 0; onTriggered: { field.text = ""; toolbar.window.query = ""; } }
                }
            }
            Glyph {
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                visible: field.text !== ""
                name: "clear"
                size: 16
                color: Look.subtitle
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    onClicked: {
                        field.text = "";
                        toolbar.window.query = "";
                        field.forceActiveFocus();
                    }
                }
            }
        }
    }
    Connections {
        target: toolbar.window
        function onSearchingChanged() {
            if (!toolbar.window.searching)
                field.text = "";
        }
    }

    component Tick: Platform.MenuItem {
        checkable: true
    }
    Platform.Menu {
        id: optionsMenu
        onAboutToShow: toolbar.window.menusOpen += 1
        onAboutToHide: toolbar.window.menusOpen = Math.max(0, toolbar.window.menusOpen - 1)
        Tick { text: qsTr("Sort by Date Edited"); checked: Prefs.sortBy === "edited"; onTriggered: Prefs.sortBy = "edited" }
        Tick { text: qsTr("Sort by Date Created"); checked: Prefs.sortBy === "created"; onTriggered: Prefs.sortBy = "created" }
        Tick { text: qsTr("Sort by Title"); checked: Prefs.sortBy === "title"; onTriggered: Prefs.sortBy = "title" }
        Platform.MenuSeparator {}
        Tick { text: qsTr("Group Notes by Date"); checked: Prefs.grouped; enabled: Prefs.sortBy !== "title"; onTriggered: Prefs.grouped = !Prefs.grouped }
    }
    Platform.Menu {
        id: shareMenu
        onAboutToShow: toolbar.window.menusOpen += 1
        onAboutToHide: toolbar.window.menusOpen = Math.max(0, toolbar.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Export as PDF…"); onTriggered: toolbar.window.exportPdf() }
        Platform.MenuItem {
            text: toolbar.window.open?.pinned ? qsTr("Unpin Note") : qsTr("Pin Note")
            visible: !toolbar.window.inDeleted
            onTriggered: toolbar.window.togglePin(toolbar.window.chosen)
        }
    }
    Platform.Menu {
        id: moreMenu
        onAboutToShow: toolbar.window.menusOpen += 1
        onAboutToHide: toolbar.window.menusOpen = Math.max(0, toolbar.window.menusOpen - 1)
        Platform.MenuItem {
            visible: !toolbar.window.inDeleted
            text: toolbar.window.open?.pinned ? qsTr("Unpin Note") : qsTr("Pin Note")
            onTriggered: toolbar.window.togglePin(toolbar.window.chosen)
        }
        Platform.MenuItem {
            visible: !toolbar.window.inDeleted
            text: toolbar.window.isChosenLocked ? qsTr("Remove Lock…") : qsTr("Lock Note…")
            onTriggered: toolbar.window.isChosenLocked ? toolbar.window.removeLock(toolbar.window.chosen) : toolbar.window.lockNote(toolbar.window.chosen)
        }
        Platform.MenuItem {
            visible: toolbar.window.hasUnlockedLockedNotes
            text: qsTr("Close All Locked Notes")
            onTriggered: toolbar.window.closeAllLockedNotes()
        }
        Platform.MenuItem { visible: toolbar.window.inDeleted; text: qsTr("Recover"); onTriggered: toolbar.window.recover(toolbar.window.chosen) }
        Platform.MenuItem { text: qsTr("Export as PDF…"); onTriggered: toolbar.window.exportPdf() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: toolbar.window.inDeleted ? qsTr("Delete Permanently…") : qsTr("Delete"); onTriggered: toolbar.window.deleteNote(toolbar.window.chosen) }
    }
}
