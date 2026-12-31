import QtQuick
import Ambrosia
import Files

// What both sidebars list: Finder's sections (the top items, Favorites,
// Locations, Tags). A click goes to a place; items dropped on a folder
// move or copy into it, and on the Trash go to the Trash. Another disk is
// mounted by its first click, and has an eject button while it is.
Flickable {
    id: list
    objectName: "finderSidebarList"

    required property var finder
    // How far the rows sit from the sidebar's left edge, beyond the
    // floating panel's (the flush sidebar starts at the window's edge).
    property real leading: 0
    property bool showScrollbar: true
    // The disk this window asked for, until it is mounted and shown.
    property string opening: ""
    readonly property string iconSizeMode: App.sidebarIconSize || "medium"
    readonly property int rowHeight: iconSizeMode === "small" ? 26 : (iconSizeMode === "large" ? 38 : Finder.sidebarRow)
    readonly property real glyphSize: iconSizeMode === "small" ? 17.5 : (iconSizeMode === "large" ? 25.5 : Finder.sidebarGlyph)
    readonly property int dotSize: iconSizeMode === "small" ? 10 : (iconSizeMode === "large" ? 14 : 12)
    readonly property int labelFontSize: iconSizeMode === "small" ? 11 : (iconSizeMode === "large" ? 15 : 13)
    // Keep left pill inset (10.25 pt) and icon-to-label gap (6.25 pt) balanced across
    // small/medium/large while leaving medium at Finder.sidebarIconX / sidebarLabelX.
    readonly property real iconX: iconSizeMode === "small" ? (Finder.sidebarIconX - 2) : (iconSizeMode === "large" ? (Finder.sidebarIconX + 2) : Finder.sidebarIconX)
    readonly property real labelX: iconSizeMode === "small" ? (Finder.sidebarLabelX - 4) : (iconSizeMode === "large" ? (Finder.sidebarLabelX + 4) : Finder.sidebarLabelX)
    readonly property int pillRadius: iconSizeMode === "small" ? 8 : (iconSizeMode === "large" ? 11 : 10)
    Connections {
        target: Places
        function onOpened(volume, url) {
            if (volume !== list.opening)
                return;
            list.opening = "";
            list.finder.go(url);
        }
    }

    contentHeight: sections.implicitHeight + 24
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    readonly property bool scrollbarReserve: Theme.scrollBars === "always" && contentHeight > height

    ScrollTrack {
        parent: list
        flickable: list
        surface: "sidebar"
        visible: list.showScrollbar && (alwaysVisible ? scrollable : true)
        topPad: 3
        bottomPad: 3
        rightPad: 3
    }

    Column {
        id: sections
        width: parent.width
        spacing: Finder.sidebarGap

        Repeater {
            model: Places.sections
            Column {
                id: section
                required property var modelData
                width: sections.width

                Label {
                    visible: section.modelData.title !== ""
                    anchors.left: parent.left
                    anchors.leftMargin: list.leading + 16
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    horizontalAlignment: Text.AlignLeft
                    height: Finder.sidebarHeader
                    verticalAlignment: Text.AlignVCenter
                    topPadding: list.finder.isPanel ? 1.5 : 2.5
                    text: section.modelData.title
                    style: Theme.text.caption
                    font.weight: 600
                    color: Theme.dark ? "#837d7b" : "#939291"
                }
                Repeater {
                    model: section.modelData.items
                    Item {
                        id: row
                        required property var modelData
                        readonly property string place: modelData.url !== undefined ? modelData.url.toString() : ""
                        readonly property bool current: place !== "" && list.finder.url.toString() === place
                        // A folder on this computer, or the Trash.
                        readonly property bool takesDrops: (place.startsWith("file:///") && place !== "file:///") || place.startsWith("trash:")
                        // Another disk, mounted: its eject button is the row's right end.
                        readonly property bool ejectable: modelData.ejectable === true
                        readonly property bool busy: modelData.busy === true
                        // Under a drag, but for the blink before it springs open.
                        readonly property bool dropLit: drop.containsDrag && !(list.finder.springDim && !row.current)
                        readonly property bool renaming: modelData.color !== undefined && list.finder.tagRenaming === modelData.name
                        readonly property bool hiddenInPanel: list.finder.isPanel
                            && (place.startsWith("trash:") || (list.finder.panelKind === "save" && (place.startsWith("recents:") || modelData.glyph === "recents")))
                        visible: !hiddenInPanel
                        width: section.width
                        height: hiddenInPanel ? 0 : list.rowHeight
                        opacity: busy && !ejectable ? 0.5 : 1 // being mounted

                        Rectangle {
                            anchors.fill: parent
                            anchors.leftMargin: list.leading + 8
                            anchors.rightMargin: list.scrollbarReserve ? 20 : 8
                            anchors.topMargin: 2
                            anchors.bottomMargin: 2
                            radius: list.pillRadius
                            color: row.dropLit ? Theme.accent.bg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08))
                            visible: row.current || row.dropLit
                        }
                        Glyph {
                            visible: row.modelData.glyph !== undefined
                            anchors.left: parent.left
                            anchors.leftMargin: list.leading + list.iconX - width / 2
                            anchors.verticalCenter: parent.verticalCenter
                            name: row.modelData.glyph ?? ""
                            size: list.glyphSize
                            readonly property bool accentIcon: section.modelData.title === "" || section.modelData.key === "favorites" || section.modelData.title === "Favorites"
                            color: drop.containsDrag ? Theme.accent.fg
                                : accentIcon ? Finder.sidebarAccent
                                : (Theme.dark ? "#bfbdc1" : "#86868c")
                        }
                        Rectangle {
                            // A tag's color dot.
                            visible: row.modelData.color !== undefined
                            anchors.left: parent.left
                            anchors.leftMargin: list.leading + list.iconX - width / 2
                            anchors.verticalCenter: parent.verticalCenter
                            width: list.dotSize
                            height: list.dotSize
                            radius: list.dotSize / 2
                            color: Finder.sidebarTagColor(row.modelData.color)
                        }
                        Label {
                            id: title
                            visible: !row.renaming
                            anchors.left: parent.left
                            anchors.leftMargin: list.leading + list.labelX - Finder.sidebarInset + 8
                            anchors.right: parent.right
                            anchors.rightMargin: row.ejectable ? eject.width + (list.scrollbarReserve ? 24 : 12) : (list.scrollbarReserve ? 34 : 10)
                            horizontalAlignment: Text.AlignLeft
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: 0.5
                            text: row.modelData.label ?? row.modelData.name
                            font.pixelSize: list.labelFontSize
                            font.weight: row.current ? Font.DemiBold : Font.Normal
                            elide: Text.ElideRight
                            color: drop.containsDrag ? Theme.accent.fg : (Theme.dark ? "#ffffff" : "#000000")
                        }
                        // A tag being renamed (its menu's Rename): a field
                        // over its name. Return or a click elsewhere takes
                        // the new name, Esc leaves the old.
                        Loader {
                            active: row.renaming
                            anchors.left: title.left
                            anchors.leftMargin: -5
                            anchors.right: title.right
                            anchors.verticalCenter: parent.verticalCenter
                            sourceComponent: Rectangle {
                                id: field
                                property bool done: false
                                function end(take) {
                                    if (done)
                                        return;
                                    done = true;
                                    const from = row.modelData.name, to = input.text;
                                    const shown = list.finder.tagShown && row.current;
                                    list.finder.tagRenaming = "";
                                    if (take && Tags.rename(from, to) && shown)
                                        list.finder.go(Places.sections.flatMap(section => section.items).find(item => item.color !== undefined && item.name === to.trim())?.url ?? Places.place("home"));
                                }
                                height: input.contentHeight + 4
                                radius: 5
                                color: Theme.dark ? "#181818" : "#ffffff"
                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: -2.5
                                    radius: 7.5
                                    color: "transparent"
                                    border.width: 2.5
                                    border.color: Finder.focusRing
                                }
                                TextInput {
                                    id: input
                                    anchors.fill: parent
                                    anchors.leftMargin: 5
                                    anchors.rightMargin: 5
                                    horizontalAlignment: TextInput.AlignLeft
                                    verticalAlignment: TextInput.AlignVCenter
                                    clip: true
                                    text: row.modelData.name
                                    font.family: Theme.uiFont
                                    font.pixelSize: Theme.text.body.size
                                    font.weight: Theme.text.body.weight
                                    font.letterSpacing: Theme.trackingFor(13, text)
                                    color: Theme.color.label.primary
                                    selectionColor: Theme.textHighlight
                                    selectedTextColor: Theme.color.label.primary
                                    selectByMouse: true
                                    renderType: Text.NativeRendering
                                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } field.end(true); }
                                    Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } field.end(true); }
                                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } field.end(false); }
                                    onActiveFocusChanged: if (!activeFocus) field.end(true)
                                    Component.onCompleted: {
                                        forceActiveFocus();
                                        selectAll();
                                    }
                                }
                            }
                        }
                        Item {
                            id: eject
                            visible: row.ejectable
                            anchors.right: parent.right
                            anchors.rightMargin: list.scrollbarReserve ? 25 : 12
                            anchors.verticalCenter: parent.verticalCenter
                            width: 20
                            height: 20
                            Rectangle {
                                anchors.fill: parent
                                radius: width / 2
                                color: Theme.color.fill.secondary
                                visible: overEject.hovered && !row.busy
                            }
                            Glyph {
                                anchors.centerIn: parent
                                name: "eject"
                                size: 13.5
                                color: drop.containsDrag ? Theme.accent.fg : (Theme.dark ? "#7c7a79" : "#9d9c9b")
                                opacity: row.busy ? 0.4 : 1 // being ejected
                            }
                            HoverHandler { id: overEject }
                        }
                        TapHandler {
                            id: press
                            onTapped: (point) => {
                                if (row.ejectable && point.position.x >= eject.x - 2 && point.position.x <= eject.x + eject.width + 2) {
                                    Places.eject(row.modelData.volume);
                                } else if (row.place !== "" && !list.finder.isPanel && (press.point.modifiers & (Qt.ControlModifier | Qt.MetaModifier))) {
                                    list.finder.openFolderBeside(row.modelData.url); // with Command held, new tab or window per Prefs.openFoldersInTabs
                                } else if (row.place !== "") {
                                    if (row.modelData.color !== undefined)
                                        list.finder.goSidebarTag(row.modelData.url);
                                    else
                                        list.finder.go(row.modelData.url);
                                } else if (row.modelData.volume !== undefined) {
                                    list.opening = row.modelData.volume;
                                    Places.open(row.modelData.volume);
                                }
                            }
                        }
                        // A tag's menu sets its color; a place's menu opens in new tab / removes custom favorites.
                        TapHandler {
                            enabled: row.modelData.color !== undefined
                            acceptedButtons: Qt.RightButton
                            onTapped: (point) => list.finder.tagMenu(row.modelData.name, point.scenePosition.x, point.scenePosition.y)
                        }
                        TapHandler {
                            enabled: row.modelData.color === undefined && row.place !== ""
                            acceptedButtons: Qt.RightButton
                            onTapped: (point) => list.finder.sidebarPlaceMenu(row.modelData, point.scenePosition.x, point.scenePosition.y)
                        }
                        DropArea {
                            id: drop
                            anchors.fill: parent
                            enabled: row.takesDrops
                            keys: ["text/uri-list"]
                            onEntered: (drag) => {
                                drag.accept(drag.supportedActions & Qt.MoveAction ? Qt.MoveAction : Qt.CopyAction);
                                // A folder springs open; the Trash doesn't.
                                list.finder.springOver(row.place.startsWith("trash:") ? "" : row.modelData.url);
                            }
                            onExited: list.finder.springLeft()
                            onDropped: (drop) => drop.accept(list.finder.dropOn(drop.urls, row.modelData.url, drop.supportedActions))
                        }
                    }
                }
                // Drop a folder below Favorites to pin it to the Sidebar.
                Item {
                    visible: section.modelData.title === "Favorites"
                    width: section.width
                    height: favDrop.containsDrag ? 16 : 0
                    Rectangle {
                        visible: favDrop.containsDrag
                        anchors.verticalCenter: parent.verticalCenter
                        x: list.leading + 14
                        width: parent.width - x - 14
                        height: 2
                        radius: 1
                        color: Theme.accent.bg
                    }
                    DropArea {
                        id: favDrop
                        anchors.fill: parent
                        anchors.topMargin: -6
                        anchors.bottomMargin: -6
                        keys: ["text/uri-list"]
                        onEntered: (drag) => {
                            const hasLocal = drag.urls && drag.urls.some(u => u.toString().startsWith("file://"));
                            if (hasLocal) drag.accept(Qt.LinkAction);
                        }
                        onDropped: (drop) => {
                            let added = 0;
                            for (const u of drop.urls ?? []) {
                                if (added >= 16) break;
                                if (u && u.toString().startsWith("file://")) {
                                    Prefs.addCustomFavorite(u);
                                    added++;
                                }
                            }
                            drop.accept(added > 0 ? Qt.LinkAction : Qt.IgnoreAction);
                        }
                    }
                }
            }
        }
    }
}
