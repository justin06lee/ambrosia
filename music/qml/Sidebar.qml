import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Music

// macOS 27.3 Golden Gate Music flush edge-to-edge sidebar:
// full-bleed left pane (w=215, #2f2b28/#f0efee), 0.5 pt vertical hairline divider,
// traffic lights (20, 19), active pill with Apple Music crimson (#f21a32) icon & label.
Item {
    id: sidebar

    required property Window window
    property string current: "home"
    property string selectedPlaylist: ""
    property var smartPlaylists: []
    property var smartTracksFn: null
    property string dragTargetPlaylistId: ""
    signal navigate(string section, string playlistId)
    signal newPlaylistRequested()
    signal exportPlaylistRequested(string playlistId)
    signal renamePlaylistRequested(string playlistId, string currentName)
    signal editSmartPlaylistRequested(string smartId)
    signal renameSmartPlaylistRequested(string smartId, string currentName)
    signal deleteSmartPlaylistRequested(string smartId)

    function playlistTargetAt(sx, sy) {
        if (!visible || sx < 0 || sx > width)
            return "";
        const topY = sideFlick.y;
        const botY = sideFlick.y + sideFlick.height;
        if (sy < topY || sy > botY)
            return "";
        const pt = sidebar.mapToItem(navCol, sx, sy);
        const kids = navCol.children;
        for (let i = 0; i < kids.length; ++i) {
            const child = kids[i];
            if (!child || !child.visible)
                continue;
            if (child.key !== "playlist" || typeof child.playlistId !== "string" || child.playlistId === "")
                continue;
            if (pt.y >= child.y && pt.y < child.y + child.height)
                return child.playlistId;
        }
        return "";
    }

    width: Look.sidebarWidth
    clip: true

    // Flush left-rounded backdrop matching the window's top-left & bottom-left corners
    Rectangle {
        x: sidebar.LayoutMirroring.enabled ? -Look.windowRadius : 0
        y: 0
        width: parent.width + Look.windowRadius
        height: parent.height
        radius: sidebar.window.visibility === Window.Maximized ? 0 : Look.windowRadius
        color: Look.sidebarFill
    }

    // Crisp macOS 27.3 0.5 pt vertical hairline separating sidebar from content pane
    Rectangle {
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
        width: 0.5
        color: Look.sidebarRim
        z: 10
    }

    Item {
        id: card
        anchors.fill: parent
        clip: true

        // Top drag zone + clean traffic lights at (20, 19) matching macOS 27.3 flush sidebars
        Item {
            id: topZone
            width: parent.width
            height: 52
            DragHandler { onActiveChanged: if (active) sidebar.window.startSystemMove() }
            TapHandler { onDoubleTapped: App.titleBarDoubleClick(sidebar.window) }
            TrafficLights {
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 19
                window: sidebar.window
            }
        }

        component NavRow: Rectangle {
            id: nav
            property string key: ""
            property string playlistId: ""
            property string iconName: ""
            property string label: ""
            readonly property bool selected: sidebar.current === key && (playlistId === "" || sidebar.selectedPlaylist === playlistId)
            readonly property bool dropHot: sidebar.dragTargetPlaylistId !== "" && key === "playlist" && playlistId === sidebar.dragTargetPlaylistId

            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 10
            height: 32
            radius: 10
            color: dropHot ? Qt.alpha(Look.accent, 0.16)
                 : selected ? Look.selectedRow
                 : (rowMouse.containsMouse ? Look.hoverRow : "transparent")
            border.width: dropHot ? 1.5 : 0
            border.color: Look.accent
            activeFocusOnTab: true
            Accessible.role: Accessible.ListItem
            Accessible.name: nav.label
            Keys.onPressed: (event) => {
                if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    sidebar.navigate(nav.key, nav.playlistId);
                    event.accepted = true;
                }
            }
            Rectangle {
                visible: nav.activeFocus && nav.focusReason === Qt.TabFocusReason
                anchors.fill: parent; anchors.margins: -2
                radius: 12; color: "transparent"; border.width: 2; border.color: Theme.accent.bg
            }

            Row {
                anchors { left: parent.left; leftMargin: 10; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                spacing: 9

                Glyph {
                    name: nav.iconName
                    width: 17
                    height: 17
                    color: Look.accent
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    text: nav.label
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: nav.selected ? Font.DemiBold : Font.Medium
                    color: Look.ink
                    elide: Text.ElideRight
                    width: parent.width - 28
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                }
            }

            MouseArea {
                id: rowMouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onPressed: mouse => {
                    if (mouse.button === Qt.RightButton && nav.playlistId !== "") {
                        sidebar.navigate(nav.key, nav.playlistId);
                        if (nav.key === "smart") {
                            smartPlaylistMenu.targetId = nav.playlistId;
                            smartPlaylistMenu.targetName = nav.label;
                            smartPlaylistMenu.open();
                        } else {
                            playlistMenu.targetId = nav.playlistId;
                            playlistMenu.targetName = nav.label;
                            playlistMenu.open();
                        }
                    }
                }
                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton)
                        sidebar.navigate(nav.key, nav.playlistId);
                }
                onDoubleClicked: mouse => {
                    if (mouse.button === Qt.LeftButton && nav.key === "smart" && nav.playlistId !== "")
                        sidebar.editSmartPlaylistRequested(nav.playlistId);
                }
            }
        }

        component SectionHead: Text {
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.right: parent.right
            anchors.rightMargin: 18
            topPadding: 14
            bottomPadding: 4
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: Look.tertiary
            renderType: Text.NativeRendering
        }

        Flickable {
            id: sideFlick
            anchors { top: topZone.bottom; left: parent.left; right: parent.right; bottom: userFooter.top }
            contentHeight: navCol.implicitHeight + 12
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Accessible.role: Accessible.List
            Accessible.name: qsTr("Music library")

            Column {
                id: navCol
                width: parent.width
                spacing: 1

                NavRow { key: "search"; iconName: "search"; label: qsTr("Search") }
                NavRow { key: "home"; iconName: "home"; label: qsTr("Home") }
                NavRow { visible: Prefs.showAppleMusic; key: "applemusic"; iconName: "songs"; label: "Apple Music" }
                NavRow { visible: Prefs.showAppleMusic; key: "radio"; iconName: "albums"; label: qsTr("Radio") }

                SectionHead { text: qsTr("Library") }
                NavRow { key: "recent"; iconName: "clock"; label: qsTr("Recently Added") }
                NavRow { key: "artists"; iconName: "artist"; label: qsTr("Artists") }
                NavRow { key: "albums"; iconName: "albums"; label: qsTr("Albums") }
                NavRow { key: "songs"; iconName: "songs"; label: qsTr("Songs") }

                SectionHead { text: qsTr("Playlists") }
                NavRow { key: "playlists"; iconName: "playlists"; label: qsTr("All Playlists") }

                Repeater {
                    model: sidebar.smartPlaylists
                    NavRow {
                        required property var modelData
                        key: "smart"
                        playlistId: modelData.id
                        iconName: "smart"
                        label: modelData.name || qsTr("Smart Playlist")
                    }
                }

                Repeater {
                    model: Library.playlists
                    NavRow {
                        required property var modelData
                        key: "playlist"
                        playlistId: modelData.id
                        iconName: "playlists"
                        label: modelData.name
                    }
                }

                // + New Playlist button
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    height: 30
                    radius: 10
                    color: addMouse.containsMouse ? Look.hoverRow : "transparent"
                    Row {
                        anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                        spacing: 9
                        Glyph { name: "plus"; width: 15; height: 15; color: Look.secondary; anchors.verticalCenter: parent.verticalCenter }
                        Text {
                            text: qsTr("New Playlist")
                            font.family: Theme.uiFont
                            font.pixelSize: 13
                            color: Look.secondary
                            renderType: Text.NativeRendering
                        }
                    }
                    MouseArea {
                        id: addMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: sidebar.newPlaylistRequested()
                    }
                }
            }
        }

        // User profile avatar pill at bottom-left, matching macOS 26.6.2 Music sidebar
        Item {
            id: userFooter
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 46

            Row {
                anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                spacing: 9

                Rectangle {
                    width: 26
                    height: 26
                    radius: 13
                    color: Look.dark ? "#556478" : "#89a3bd"
                    Text {
                        anchors.centerIn: parent
                        text: App.userInitials
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        color: "#ffffff"
                        renderType: Text.NativeRendering
                    }
                }
                Text {
                    width: Math.max(0, parent.width - 35)
                    elide: Text.ElideRight
                    text: App.userName
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    color: Look.ink
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                }
            }
        }
    }

    Platform.Menu {
        id: playlistMenu
        property string targetId: ""
        property string targetName: ""
        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
        Platform.MenuItem {
            text: qsTr("Play")
            enabled: playlistMenu.targetId !== ""
            onTriggered: {
                const list = Library.tracksForPlaylist(playlistMenu.targetId);
                if (list.length > 0) Library.playFromList(list, 0);
            }
        }
        Platform.MenuItem {
            text: qsTr("Shuffle")
            enabled: playlistMenu.targetId !== ""
            onTriggered: {
                const list = Library.tracksForPlaylist(playlistMenu.targetId);
                if (list.length > 0) {
                    Library.shuffle = true;
                    Library.playFromList(list, 0);
                }
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Play Next")
            enabled: playlistMenu.targetId !== ""
            onTriggered: {
                const list = Library.tracksForPlaylist(playlistMenu.targetId);
                for (let i = list.length - 1; i >= 0; --i)
                    if (list[i]?.path) Library.playNext(list[i].path);
            }
        }
        Platform.MenuItem {
            text: qsTr("Play Later")
            enabled: playlistMenu.targetId !== ""
            onTriggered: {
                const list = Library.tracksForPlaylist(playlistMenu.targetId);
                for (let i = 0; i < list.length; ++i)
                    if (list[i]?.path) Library.addToQueue(list[i].path);
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Rename Playlist…")
            enabled: playlistMenu.targetId !== ""
            onTriggered: sidebar.renamePlaylistRequested(playlistMenu.targetId, playlistMenu.targetName)
        }
        Platform.MenuItem {
            text: qsTr("Export Playlist…")
            enabled: playlistMenu.targetId !== ""
            onTriggered: sidebar.exportPlaylistRequested(playlistMenu.targetId)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Delete Playlist")
            enabled: playlistMenu.targetId !== ""
            onTriggered: {
                const id = playlistMenu.targetId;
                Library.deletePlaylist(id);
                if (sidebar.selectedPlaylist === id)
                    sidebar.navigate("playlists", "");
            }
        }
    }

    Platform.Menu {
        id: smartPlaylistMenu
        property string targetId: ""
        property string targetName: ""
        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
        function smartList() {
            const spl = (sidebar.smartPlaylists || []).find(s => s.id === targetId);
            return (spl && sidebar.smartTracksFn) ? sidebar.smartTracksFn(spl) : [];
        }
        Platform.MenuItem {
            text: qsTr("Play")
            enabled: smartPlaylistMenu.targetId !== ""
            onTriggered: {
                const list = smartPlaylistMenu.smartList();
                if (list.length > 0) Library.playFromList(list, 0);
            }
        }
        Platform.MenuItem {
            text: qsTr("Shuffle")
            enabled: smartPlaylistMenu.targetId !== ""
            onTriggered: {
                const list = smartPlaylistMenu.smartList();
                if (list.length > 0) {
                    Library.shuffle = true;
                    Library.playFromList(list, 0);
                }
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Play Next")
            enabled: smartPlaylistMenu.targetId !== ""
            onTriggered: {
                const list = smartPlaylistMenu.smartList();
                for (let i = list.length - 1; i >= 0; --i)
                    if (list[i]?.path) Library.playNext(list[i].path);
            }
        }
        Platform.MenuItem {
            text: qsTr("Play Later")
            enabled: smartPlaylistMenu.targetId !== ""
            onTriggered: {
                const list = smartPlaylistMenu.smartList();
                for (let i = 0; i < list.length; ++i)
                    if (list[i]?.path) Library.addToQueue(list[i].path);
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Edit Smart Playlist…")
            enabled: smartPlaylistMenu.targetId !== ""
            onTriggered: sidebar.editSmartPlaylistRequested(smartPlaylistMenu.targetId)
        }
        Platform.MenuItem {
            text: qsTr("Rename Smart Playlist…")
            enabled: smartPlaylistMenu.targetId !== ""
            onTriggered: sidebar.renameSmartPlaylistRequested(smartPlaylistMenu.targetId, smartPlaylistMenu.targetName)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Delete Smart Playlist")
            enabled: smartPlaylistMenu.targetId !== ""
            onTriggered: sidebar.deleteSmartPlaylistRequested(smartPlaylistMenu.targetId)
        }
    }
}
