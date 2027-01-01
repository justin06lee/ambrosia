import QtQuick
import QtQuick.Controls.Basic as Controls
import Qt.labs.platform as Platform
import Ambrosia
import Photos

// The sidebar, down the window's left side: the library and what is
// picked out of it (the favorites, what came lately, what was on the
// screen, the films, the hidden: each only while it holds something), the albums
// (two clicks change a name in place; pictures dragged from the grid and
// let go on one are put in it), and the folders the pictures lie in. A
// row's glyph is in the accent; the chosen row lies on a rounded fill.
Rectangle {
    id: sidebar

    required property var window
    readonly property bool front: window.looksActive
    property var stableRows: []
    function syncStableRows() {
        if (window && window.renaming === "")
            stableRows = rows || [];
    }
    onRowsChanged: syncStableRows()
    Connections {
        target: sidebar.window
        function onRenamingChanged() { sidebar.syncStableRows(); }
    }
    Component.onCompleted: syncStableRows()
    // The rows, top to bottom: { head } a section's name; else { source,
    // name, glyph, depth, album }.
    readonly property var rows: {
        Library.revision;
        const rows = [{ head: "Photos" }, { source: "library", name: "Library", glyph: "library" }];
        if (Library.countOf("favorites") > 0)
            rows.push({ source: "favorites", name: "Favorites", glyph: "heart" });
        if (Library.countOf("recents") > 0)
            rows.push({ source: "recents", name: "Recently Saved", glyph: "recents" });
        if (Library.countOf("screenshots") > 0)
            rows.push({ source: "screenshots", name: "Screenshots", glyph: "screenshots" });
        if (Library.countOf("videos") > 0)
            rows.push({ source: "videos", name: "Videos", glyph: "video" });
        if (Library.countOf("hidden") > 0)
            rows.push({ source: "hidden", name: "Hidden", glyph: "hidden" });
        if (Library.countOf("duplicates") > 0)
            rows.push({ source: "duplicates", name: "Duplicates", glyph: "duplicates" });
        const albums = Library.albums;
        const smarts = Library.smartAlbums;
        const aFolders = Library.albumFolders;
        if (albums.length > 0 || smarts.length > 0 || aFolders.length > 0)
            rows.push({ head: "Albums" });
        for (const smart of smarts)
            rows.push({ source: "smart:" + smart.id, name: smart.name, glyph: "smartAlbum", smart: smart.id });
        for (const af of aFolders) {
            rows.push({ source: "albumFolder:" + af.id, name: af.name, glyph: "folder", albumFolder: af.id });
            for (const album of albums) {
                if (album.folderId === af.id)
                    rows.push({ source: "album:" + album.id, name: album.name, glyph: "album", depth: 1, album: album.id, albumFolderId: af.id });
            }
        }
        for (const album of albums) {
            if (!album.folderId || !aFolders.some(f => f.id === album.folderId))
                rows.push({ source: "album:" + album.id, name: album.name, glyph: "album", album: album.id });
        }
        const folders = Library.folders;
        if (folders.length > 0)
            rows.push({ head: "Folders" });
        for (const folder of folders)
            rows.push({ source: "folder:" + folder.path, name: folder.name, glyph: "folder", depth: folder.depth, folder: folder.path });
        return rows;
    }

    color: Look.sidebarFill
    topLeftRadius: sidebar.LayoutMirroring.enabled ? 0 : window.corner
    bottomLeftRadius: sidebar.LayoutMirroring.enabled ? 0 : window.corner
    topRightRadius: sidebar.LayoutMirroring.enabled ? window.corner : 0
    bottomRightRadius: sidebar.LayoutMirroring.enabled ? window.corner : 0

    // Crisp macOS 27.3 0.5 pt vertical hairline separating sidebar from canvas
    Rectangle {
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
        width: 0.5
        color: Look.sidebarRim
        z: 10
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (mouse) => {
            sidebar.window.takeKeys();
            if (mouse.button === Qt.RightButton) {
                menu.about = null;
                menu.open();
            }
        }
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

        Column {
            id: column
            width: flick.width

            Repeater {
                model: sidebar.stableRows

                Item {
                    id: row
                    required property var modelData
                    readonly property bool head: modelData.head !== undefined
                    readonly property bool chosen: !head && sidebar.window.source === modelData.source && !sidebar.window.searching
                    readonly property bool renaming: !head && ((modelData.album !== undefined && sidebar.window.renaming === modelData.album)
                        || (modelData.albumFolder !== undefined && sidebar.window.renaming === "af:" + modelData.albumFolder))
                    readonly property real inset: (modelData.depth ?? 0) * Look.listIndent

                    width: column.width
                    height: head ? Look.listHead : Look.listRow
                    Accessible.role: head ? Accessible.StaticText : Accessible.ListItem
                    Accessible.name: head ? modelData.head : modelData.name

                    Label {
                        visible: row.head
                        anchors.left: parent.left
                        anchors.leftMargin: Look.listHeadX
                        y: parent.height - height - 5
                        text: qsTr(row.modelData.head ?? "")
                        style: Theme.text.footnote
                        font.weight: 600
                        color: Look.sidebarHead
                        opacity: sidebar.front ? 1 : 0.7
                    }

                    Rectangle {
                        visible: row.chosen
                        x: Look.listInset
                        y: 1
                        width: parent.width - 2 * Look.listInset
                        height: parent.height - 2
                        radius: 10
                        color: sidebar.front ? Look.sidebarChosen : Look.sidebarChosenInactive
                    }
                    // Pictures dragged over an album: a ring says it takes
                    // them.
                    Rectangle {
                        visible: drops.containsDrag
                        x: Look.listInset
                        y: 1
                        width: parent.width - 2 * Look.listInset
                        height: parent.height - 2
                        radius: 10
                        color: "transparent"
                        border.width: 2
                        border.color: Theme.accent.bg
                    }
                    DropArea {
                        id: drops
                        anchors.fill: parent
                        enabled: sidebar.window.dragging && !row.head
                            && ((row.modelData.album !== undefined && row.modelData.source !== sidebar.window.source)
                                || row.modelData.folder !== undefined)
                        onEntered: (drag) => drag.accept(Qt.CopyAction)
                        onDropped: (drop) => {
                            if (row.modelData.album !== undefined)
                                sidebar.window.dropOnAlbum(row.modelData.album);
                            else if (row.modelData.folder !== undefined)
                                sidebar.window.dropOnFolder(row.modelData.folder);
                            drop.accept(Qt.CopyAction);
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: !row.head
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: (mouse) => {
                            if (sidebar.window.source !== row.modelData.source || sidebar.window.searching || sidebar.window.viewing)
                                sidebar.window.go(row.modelData.source);
                            else
                                sidebar.window.takeKeys();
                            if (mouse.button === Qt.RightButton) {
                                menu.about = row.modelData;
                                menu.open();
                            }
                        }
                        onDoubleClicked: {
                            if (row.modelData.album !== undefined)
                                sidebar.window.renaming = row.modelData.album;
                            else if (row.modelData.albumFolder !== undefined)
                                sidebar.window.renaming = "af:" + row.modelData.albumFolder;
                            else if (row.modelData.smart !== undefined)
                                sidebar.window.editSmartAlbum(row.modelData.smart);
                        }
                    }
                    Glyph {
                        visible: !row.head
                        anchors.left: parent.left
                        anchors.leftMargin: Look.listGlyphX + row.inset
                        anchors.verticalCenter: parent.verticalCenter
                        name: row.modelData.glyph ?? ""
                        size: Look.listGlyph
                        color: sidebar.front ? Theme.accent.bg : Look.glyphInactive
                    }
                    Label {
                        visible: !row.head && !row.renaming
                        anchors.left: parent.left
                        anchors.leftMargin: Look.listTextX + row.inset
                        anchors.right: parent.right
                        anchors.rightMargin: Look.listInset + 6
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: (row.modelData.album === undefined && row.modelData.folder === undefined && row.modelData.smart === undefined && row.modelData.albumFolder === undefined)
                            ? qsTr(row.modelData.name ?? "")
                            : (row.modelData.name ?? "")
                        font.weight: row.chosen ? Font.DemiBold : Font.Medium
                        color: sidebar.front ? Look.text : Look.textInactive
                    }
                    // The name, being changed.
                    Loader {
                        active: row.renaming
                        anchors.left: parent.left
                        anchors.leftMargin: Look.listTextX - 5
                        anchors.right: parent.right
                        anchors.rightMargin: Look.listInset + 4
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
                                border.color: Theme.accentName === "blue" ? (Look.dark ? "#2c6f9d" : "#97b7fb") : Qt.alpha(Theme.accent.bg, Look.dark ? 0.55 : 0.42)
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
                                color: Look.text
                                selectionColor: Look.selection
                                selectedTextColor: Look.text
                                selectByMouse: true
                                renderType: Text.NativeRendering
                                Accessible.role: Accessible.EditableText
                                Accessible.name: qsTr("Album name")
                                property bool done: false
                                function finish(keep) {
                                    if (done)
                                        return;
                                    done = true;
                                    if (row.modelData) {
                                        if (row.modelData.albumFolder !== undefined)
                                            sidebar.window.renameAlbumFolder(row.modelData.albumFolder, keep ? text : "");
                                        else if (row.modelData.album !== undefined)
                                            sidebar.window.renameAlbum(row.modelData.album, keep ? text : "");
                                    }
                                    sidebar.window.takeKeys();
                                }
                                Component.onCompleted: {
                                    forceActiveFocus();
                                    selectAll();
                                }
                                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } finish(true); }
                                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } finish(true); }
                                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } finish(false); }
                                // (Not when the whole window lost the keys.)
                                onActiveFocusChanged: if (!activeFocus && sidebar.window.active) finish(true)
                            }
                        }
                    }
                }
            }
        }
    }

    Platform.Menu {
        id: menu
        onAboutToShow: sidebar.window.menusOpen += 1
        onAboutToHide: sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
        // The row it is about (null: the sidebar itself).
        property var about: null
        readonly property bool album: about !== null && about.album !== undefined
        readonly property bool albumFolder: about !== null && about.albumFolder !== undefined
        readonly property bool smart: about !== null && about.smart !== undefined
        readonly property bool folder: about !== null && about.folder !== undefined
        readonly property bool isDuplicates: about !== null && about.source === "duplicates"
        readonly property bool playableSource: about !== null && (album || smart || ["library", "favorites", "recents", "screenshots", "videos"].includes(about.source ?? ""))
        Platform.MenuItem {
            visible: menu.playableSource
            text: qsTr("Play Slideshow")
            onTriggered: {
                if (menu.about?.source)
                    sidebar.window.go(menu.about.source);
                Qt.callLater(sidebar.window.playSlideshow);
            }
        }
        Platform.MenuItem {
            visible: menu.playableSource
            text: qsTr("Export Slideshow…")
            onTriggered: {
                if (menu.about?.source)
                    sidebar.window.go(menu.about.source);
                Qt.callLater(sidebar.window.exportSlideshow);
            }
        }
        Platform.MenuItem {
            visible: menu.isDuplicates
            text: qsTr("Merge All Duplicates…")
            enabled: Library.countOf("duplicates") > 0
            onTriggered: sidebar.window.mergeAllDuplicatesConfirmed()
        }
        Platform.MenuItem { visible: menu.album; text: qsTr("Rename Album"); onTriggered: if (menu.album && menu.about) sidebar.window.renaming = menu.about.album }
        Platform.MenuItem { visible: menu.album; text: qsTr("Duplicate Album"); onTriggered: if (menu.album && menu.about) sidebar.window.duplicateAlbum(menu.about.album) }
        Platform.Menu {
            id: moveFolderMenu
            visible: menu.album && Library.albumFolders.length > 0
            title: qsTr("Move to Folder")
            Platform.MenuItem {
                text: qsTr("None (Top Level)")
                enabled: menu.album && !!(menu.about.albumFolderId)
                onTriggered: if (menu.album && menu.about) Library.moveAlbumToFolder(menu.about.album, "")
            }
            Platform.MenuSeparator {}
            Instantiator {
                model: Library.albumFolders
                delegate: Platform.MenuItem {
                    required property var modelData
                    text: String(modelData.name ?? "").replace(/&/g, "&&")
                    onTriggered: if (menu.album && menu.about) Library.moveAlbumToFolder(menu.about.album, modelData.id)
                }
                onObjectAdded: (idx, obj) => moveFolderMenu.insertItem(idx + 2, obj)
                onObjectRemoved: (idx, obj) => moveFolderMenu.removeItem(obj)
            }
        }
        Platform.MenuItem { visible: menu.album; text: qsTr("Delete Album"); onTriggered: if (menu.album && menu.about) sidebar.window.deleteAlbum(menu.about.album) }
        Platform.MenuItem { visible: menu.albumFolder; text: qsTr("Rename Folder"); onTriggered: if (menu.albumFolder && menu.about) sidebar.window.renaming = "af:" + menu.about.albumFolder }
        Platform.MenuItem { visible: menu.albumFolder; text: qsTr("Delete Folder"); onTriggered: if (menu.albumFolder && menu.about) sidebar.window.deleteAlbumFolder(menu.about.albumFolder) }
        Platform.MenuItem { visible: menu.smart; text: qsTr("Edit Smart Album…"); onTriggered: if (menu.smart && menu.about) sidebar.window.editSmartAlbum(menu.about.smart) }
        Platform.MenuItem { visible: menu.smart; text: qsTr("Delete Smart Album"); onTriggered: if (menu.smart && menu.about) sidebar.window.deleteSmartAlbum(menu.about.smart) }
        Platform.MenuItem { visible: menu.folder; text: qsTr("Show in Files"); onTriggered: if (menu.folder && menu.about) App.reveal(menu.about.folder) }
        Platform.MenuSeparator { visible: menu.album || menu.albumFolder || menu.smart || menu.folder }
        Platform.MenuItem { text: qsTr("New Album"); onTriggered: sidebar.window.newAlbum() }
        Platform.MenuItem { text: qsTr("New Smart Album…"); onTriggered: sidebar.window.newSmartAlbum() }
        Platform.MenuItem { text: qsTr("New Folder"); onTriggered: sidebar.window.newAlbumFolder() }
    }
}
