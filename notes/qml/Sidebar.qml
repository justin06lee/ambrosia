import QtQuick
import QtQuick.Controls.Basic as Controls
import Qt.labs.platform as Platform
import Ambrosia
import Notes
import "notes.mjs" as Logic

// The sidebar, 228 wide, flush and as tall as the window: under "On My
// Computer" the folders (notes.mjs sidebar()), each with how many notes it
// holds. The chosen one stands on a rounded fill, its glyph in Notes'
// yellow. Two clicks on a folder of one's own, or Return, change its name
// in place; a right click offers that and deleting it.
Item {
    id: sidebar

    function localizeFolderName(entry) {
        if (!entry) return "";
        if (entry.key === Logic.everything) return qsTr("All On My Computer");
        if (entry.key === Logic.home) return qsTr("Notes");
        if (entry.key === Logic.deleted) return qsTr("Recently Deleted");
        if (entry.smart && entry.name === "Smart Folder") return qsTr("Smart Folder");
        return String(entry.name ?? "");
    }

    required property var window
    readonly property var folders: window.side
    readonly property bool front: window.looksActive
    property var stableFolders: []
    function syncStableFolders() {
        if (window && window.renaming === "")
            stableFolders = folders || [];
    }
    onFoldersChanged: syncStableFolders()
    Connections {
        target: sidebar.window
        function onRenamingChanged() { sidebar.syncStableFolders(); }
    }
    Component.onCompleted: syncStableFolders()

    width: Look.sidebarWidth

    // The folder at a place in the window that would take a note dragged
    // out of `from`: any but the one it is in and the one that is all of
    // them. Nothing when there is none there.
    function folderAt(px, py, from) {
        if (px < 0 || px >= width || py < flick.y)
            return "";
        const at = Math.floor((py - flick.y + flick.contentY - Look.sidebarHeading) / Look.sidebarRow);
        const entry = at >= 0 && at < folders.length ? folders[at] : null;
        return entry && !entry.smart && entry.key !== Logic.everything && entry.key !== from ? entry.key : "";
    }

    Rectangle {
        anchors.fill: parent
        topLeftRadius: sidebar.LayoutMirroring.enabled ? 0 : sidebar.window.corner
        bottomLeftRadius: sidebar.LayoutMirroring.enabled ? 0 : sidebar.window.corner
        topRightRadius: sidebar.LayoutMirroring.enabled ? sidebar.window.corner : 0
        bottomRightRadius: sidebar.LayoutMirroring.enabled ? sidebar.window.corner : 0
        color: Look.sidebarFill
    }
    Rectangle {
        anchors.right: parent.right
        width: 0.5
        height: parent.height
        color: Look.hairline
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
        contentHeight: column.height + 12
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: ScrollThumb {}

        // A click on nothing: the keys are the sidebar's.
        MouseArea {
            width: flick.width
            height: Math.max(flick.height, flick.contentHeight)
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (mouse) => {
                sidebar.window.focusSidebar();
                if (mouse.button === Qt.RightButton) {
                    folderMenu.about = "";
                    folderMenu.open();
                }
            }
        }

        Column {
            id: column
            width: flick.width

            Item {
                width: parent.width
                height: Look.sidebarHeading
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: Look.sidebarGlyphX + 1
                    y: 12 - baselineOffset
                    text: qsTr("On My Computer")
                    style: Theme.text.footnote
                    font.weight: 700
                    color: sidebar.front ? Look.sidebarHeadingInk : Look.sidebarHeadingInactive
                }
            }

            Repeater {
                model: sidebar.stableFolders

                Item {
                    id: row
                    required property var modelData
                    readonly property bool chosen: modelData.key === sidebar.window.folder
                    readonly property bool renaming: sidebar.window.renaming !== "" && sidebar.window.renaming === modelData.key

                    width: column.width
                    height: Look.sidebarRow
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
                    // A dragged note would land here.
                    Rectangle {
                        visible: sidebar.window.dropFolder !== "" && sidebar.window.dropFolder === row.modelData.key
                        x: Look.sidebarInset
                        y: 1
                        width: parent.width - 2 * Look.sidebarInset
                        height: parent.height - 2
                        radius: 10
                        color: row.chosen ? "transparent" : Look.sidebarChosen
                        border.width: 2
                        border.color: Look.tint
                    }
                    readonly property int indent: (modelData.depth ?? 0) * 14
                    readonly property real chevronShift: (row.modelData.hasChildren ?? false) ? 10 : 0
                    Glyph {
                        visible: row.modelData.hasChildren ?? false
                        anchors.left: parent.left
                        anchors.leftMargin: Look.sidebarInset + 2 + row.indent
                        anchors.verticalCenter: parent.verticalCenter
                        name: (row.modelData.collapsed ?? false) ? "chevronRight" : "chevronDown"
                        size: 10
                        weight: 2.0
                        color: sidebar.front ? Look.sidebarCount : Look.sidebarCountInactive
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -5
                            onClicked: sidebar.window.toggleFolderCollapsed(row.modelData.key)
                        }
                    }
                    Glyph {
                        anchors.left: parent.left
                        anchors.leftMargin: Look.sidebarGlyphX - 1.5 + row.indent + row.chevronShift
                        anchors.verticalCenter: parent.verticalCenter
                        name: row.modelData.glyph
                        size: 21
                        weight: 1.4
                        color: !sidebar.front ? Look.sidebarGlyphInactive : row.modelData.key === Logic.deleted ? Look.sidebarText : Look.tint
                    }
                    Label {
                        id: name
                        visible: !row.renaming
                        anchors.left: parent.left
                        anchors.leftMargin: Look.sidebarTextX + row.indent + row.chevronShift
                        anchors.right: count.left
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: sidebar.localizeFolderName(row.modelData)
                        font.weight: row.chosen ? 600 : 500
                        color: sidebar.front ? Look.sidebarText : Look.sidebarTextInactive
                    }
                    Label {
                        id: count
                        visible: !row.renaming
                        anchors.right: parent.right
                        anchors.rightMargin: Look.sidebarCountInset
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.count
                        color: sidebar.front ? Look.sidebarCount : Look.sidebarCountInactive
                    }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: (mouse) => {
                            sidebar.window.chooseFolder(row.modelData.key);
                            sidebar.window.focusSidebar();
                            if (mouse.button === Qt.RightButton) {
                                folderMenu.about = row.modelData.fixed ? "" : row.modelData.key;
                                folderMenu.aboutDeleted = row.modelData.key === ".deleted";
                                folderMenu.aboutDeletedCount = row.modelData.count ?? 0;
                                folderMenu.aboutSmart = !!row.modelData.smart;
                                folderMenu.aboutSmartId = row.modelData.id ?? "";
                                folderMenu.open();
                            }
                        }
                        onDoubleClicked: {
                            if (row.modelData.smart)
                                sidebar.window.editSmartFolder(row.modelData.id);
                            else if (!row.modelData.fixed)
                                sidebar.window.renaming = row.modelData.key;
                        }
                    }
                    // The name, being changed.
                    Loader {
                        active: row.renaming
                        anchors.left: parent.left
                        anchors.leftMargin: Look.sidebarTextX - 5 + row.indent + row.chevronShift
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
                                x: 5
                                width: parent.width - 10
                                anchors.verticalCenter: parent.verticalCenter
                                clip: true
                                text: row.modelData.name
                                font.family: Theme.uiFont
                                font.pixelSize: 13
                                color: Look.sidebarText
                                selectionColor: Look.selection
                                selectedTextColor: Look.sidebarText
                                selectByMouse: true
                                renderType: Text.NativeRendering
                                Accessible.role: Accessible.EditableText
                                Accessible.name: qsTr("Folder name")
                                property bool done: false
                                function finish(keep) {
                                    if (done)
                                        return;
                                    done = true;
                                    sidebar.window.renameFolder(row.modelData.key, keep ? text : row.modelData.key);
                                }
                                Component.onCompleted: {
                                    forceActiveFocus();
                                    selectAll();
                                }
                                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } finish(true); }
                                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } finish(true); }
                                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } finish(false); }
                                onActiveFocusChanged: if (!activeFocus) finish(true)
                            }
                        }
                    }
                }
            }

            // Tags browser section (shown whenever any non-deleted note contains #tags)
            Item {
                visible: (sidebar.window.allTags ?? []).length > 0
                width: parent.width
                height: Look.sidebarHeading + 10
                Label {
                    x: Look.sidebarGlyphX + 1
                    y: 22 - baselineOffset
                    text: qsTr("Tags")
                    style: Theme.text.footnote
                    font.weight: 700
                    color: sidebar.front ? Look.sidebarHeadingInk : Look.sidebarHeadingInactive
                }
            }
            Item {
                visible: (sidebar.window.allTags ?? []).length > 0
                width: parent.width
                height: tagFlow.height + 8
                Flow {
                    id: tagFlow
                    x: Look.sidebarInset + 4
                    y: 2
                    width: parent.width - 2 * (Look.sidebarInset + 4)
                    spacing: 6
                    Repeater {
                        model: (sidebar.window.allTags ?? []).length === 0
                            ? []
                            : [{ tag: "", label: qsTr("All Tags") }].concat(sidebar.window.allTags.map(t => ({ tag: t, label: "#" + t })))
                        Rectangle {
                            id: tagPill
                            required property var modelData
                            readonly property bool active: modelData.tag === ""
                                ? sidebar.window.allTagsMode
                                : (sidebar.window.selectedTags ?? []).some(t => t.toLowerCase() === modelData.tag.toLowerCase())
                            width: Math.min(tagFlow.width, tagPillLabel.implicitWidth + 16)
                            height: 24
                            radius: 7
                            color: active
                                ? (sidebar.front ? Look.tint : Look.sidebarChosenInactive)
                                : (Look.dark ? "#353433" : "#e9e9eb")
                            Label {
                                id: tagPillLabel
                                x: 8
                                width: parent.width - 16
                                height: parent.height
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                                text: tagPill.modelData.label
                                font.pixelSize: 12
                                font.weight: tagPill.active ? 600 : 500
                                color: tagPill.active && sidebar.front ? "#1c1c1e" : Look.sidebarText
                            }
                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                cursorShape: Qt.PointingHandCursor
                                onClicked: (mouse) => {
                                    if (mouse.button === Qt.RightButton && tagPill.modelData.tag !== "") {
                                        tagMenu.about = tagPill.modelData.tag;
                                        tagMenu.open();
                                        return;
                                    }
                                    sidebar.window.toggleTag(tagPill.modelData.tag);
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Platform.Menu {
        id: folderMenu
        onAboutToShow: sidebar.window.menusOpen += 1
        onAboutToHide: sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
        // The folder it is about, or none (a click on nothing, or on one
        // that can't be changed).
        property string about: ""
        property bool aboutDeleted: false
        property int aboutDeletedCount: 0
        property bool aboutSmart: false
        property string aboutSmartId: ""
        Platform.MenuItem { text: qsTr("New Folder"); onTriggered: sidebar.window.newFolder() }
        Platform.MenuItem {
            visible: folderMenu.about !== "" && !folderMenu.aboutSmart
            text: qsTr("New Subfolder…")
            onTriggered: sidebar.window.newSubfolder(folderMenu.about)
        }
        Platform.MenuItem { text: qsTr("New Smart Folder…"); onTriggered: sidebar.window.newSmartFolder() }
        Platform.MenuSeparator { visible: folderMenu.aboutDeleted }
        Platform.MenuItem {
            visible: folderMenu.aboutDeleted
            text: qsTr("Delete All…")
            enabled: folderMenu.aboutDeletedCount > 0
            onTriggered: sidebar.window.deleteAllInTrash()
        }
        Platform.MenuSeparator { visible: folderMenu.about !== "" }
        Platform.MenuItem {
            visible: folderMenu.aboutSmart
            text: qsTr("Edit Smart Folder…")
            onTriggered: sidebar.window.editSmartFolder(folderMenu.aboutSmartId)
        }
        Platform.MenuItem {
            visible: folderMenu.about !== "" && !folderMenu.aboutSmart
            text: qsTr("Rename Folder")
            onTriggered: sidebar.window.renaming = folderMenu.about
        }
        Platform.MenuItem {
            visible: folderMenu.about !== ""
            text: folderMenu.aboutSmart ? qsTr("Delete Smart Folder") : qsTr("Delete Folder")
            onTriggered: folderMenu.aboutSmart ? sidebar.window.deleteSmartFolder(folderMenu.aboutSmartId) : sidebar.window.deleteFolder(folderMenu.about)
        }
    }

    Platform.Menu {
        id: tagMenu
        property string about: ""
        onAboutToShow: sidebar.window.menusOpen += 1
        onAboutToHide: sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
        Platform.MenuItem {
            text: qsTr("Create Smart Folder…")
            enabled: tagMenu.about !== ""
            onTriggered: sidebar.window.newSmartFolderFromTags([tagMenu.about])
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Rename Tag…")
            onTriggered: sidebar.window.renameTag(tagMenu.about)
        }
        Platform.MenuItem {
            text: qsTr("Delete Tag")
            onTriggered: sidebar.window.deleteTag(tagMenu.about)
        }
    }
}
