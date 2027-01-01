import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Files

// Files' Settings (Finder Settings on a Mac), from the Files menu or ⌘,:
// the kit's Settings window with four tabs, laid out as macOS 27's Finder
// Settings is. Only what Files really does is here: no desktop items, no
// tabs in windows. Each control sets Prefs (the Tags tab: Tags), which
// every window reads live.
PreferencesWindow {
    id: settings

    dark: App.dark
    forceActive: App.active
    hairline: dark ? "#383636" : "#e8e8e8"
    Binding { target: Theme; property: "dark"; value: App.dark; restoreMode: Binding.RestoreNone }
    title: qsTr("Files Settings")
    current: Prefs.tab
    onCurrentChanged: Prefs.tab = current
    tabs: [
        { title: qsTr("General"), glyph: "gear", page: general },
        { title: qsTr("Tags"), glyph: { width: 1.45, stroke: "M22.1 4.8a1.9 1.9 0 0 0-1.9-1.9h-6.7a2.0 2.0 0 0 0-1.42.59l-9.2 9.2a2.0 2.0 0 0 0 0 2.82l6.6 6.6a2.0 2.0 0 0 0 2.82 0l9.2-9.2a2.0 2.0 0 0 0 .59-1.42z", fill: "M18.7 7.8a1.5 1.5 0 1 0-3.0 0a1.5 1.5 0 1 0 3.0 0z" }, page: tags },
        { title: qsTr("Sidebar"), glyph: "sidebar", page: sidebar },
        { title: qsTr("Advanced"), glyph: "gears", page: advanced },
    ]

    // A line of text centered on a y, as the Mac's rows are measured.
    component Line: Label {
        property real mid
        y: mid - height / 2
        color: settings.colors.label.primary
    }
    component Pop: PrefPopup {
        dark: settings.dark
        color: settings.dark ? "#3b3937" : "#efefef"
    }

    Component {
        id: general

        Item {
            implicitHeight: 408.5

            Line { anchors.left: parent.left; anchors.leftMargin: 30; mid: 24.5; text: qsTr("Show these items on the desktop:") }
            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 48; y: 40.5; box: 16; gap: 5; labelOffset: 0
                dark: settings.dark; front: settings.looksActive
                text: qsTr("Hard disks")
                checked: Prefs.desktopHardDisks
                onToggled: Prefs.desktopHardDisks = !checked
            }
            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 48; y: 63; box: 16; gap: 5; labelOffset: 0
                dark: settings.dark; front: settings.looksActive
                text: qsTr("External disks")
                checked: Prefs.desktopExternalDisks
                onToggled: Prefs.desktopExternalDisks = !checked
            }
            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 48; y: 85.5; box: 16; gap: 5; labelOffset: 0
                dark: settings.dark; front: settings.looksActive
                text: qsTr("CDs, DVDs, and iPods")
                checked: Prefs.desktopOptical
                onToggled: Prefs.desktopOptical = !checked
            }
            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 48; y: 108; box: 16; gap: 5; labelOffset: 0
                dark: settings.dark; front: settings.looksActive
                text: qsTr("Connected servers")
                checked: Prefs.desktopServers
                onToggled: Prefs.desktopServers = !checked
            }

            Line { anchors.left: parent.left; anchors.leftMargin: 30; mid: 155.5; text: qsTr("New Files windows show:") }
            Pop {
                id: newWinPop
                anchors.left: parent.left
                anchors.leftMargin: 48
                y: 171
                width: 284
                textInset: 36
                items: [
                    { text: qsTr("Recents"), value: "recents" },
                    {},
                    { text: Places.computer, value: "computer" },
                    { text: Places.place("home").toString().replace(/\/$/, "").split("/").pop(), value: "home" },
                    { text: qsTr("Desktop"), value: "desktop" },
                    { text: qsTr("Documents"), value: "documents" },
                    { text: qsTr("Downloads"), value: "downloads" },
                ]
                current: Prefs.newWindow
                onChosen: (value) => Prefs.newWindow = value

                // Small pale clock disc with dark hands for Recents (matches macOS 27.3
                // 13×13 pt popup clock disc in both Light and Dark).
                Rectangle {
                    visible: Prefs.newWindow === "recents"
                    anchors.left: parent.left; anchors.leftMargin: 13.5; y: 5.5; width: 13; height: 13; radius: 6.5
                    color: "#e6e6e6"
                    border.width: 0.75
                    border.color: settings.dark ? "#b8b8b8" : "#aeaeae"
                    Item {
                        anchors.fill: parent
                        LayoutMirroring.enabled: false
                        LayoutMirroring.childrenInherit: true
                        Rectangle {
                            anchors.left: parent.left; anchors.leftMargin: 5.9; y: 2.5; width: 1.2; height: 4.4; radius: 0.6
                            color: "#525252"
                        }
                        Rectangle {
                            anchors.left: parent.left; anchors.leftMargin: 3.3; y: 5.9; width: 3.8; height: 1.2; radius: 0.6
                            color: "#525252"
                        }
                    }
                }
                Glyph {
                    visible: Prefs.newWindow !== "recents"
                    anchors.left: parent.left
                    anchors.leftMargin: 13
                    y: 4.5
                    size: 15
                    name: Prefs.newWindow === "computer" ? "drive" : Prefs.newWindow
                    color: settings.colors.label.secondary
                }
            }

            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 30; y: 224.5; box: 16; gap: 5; labelOffset: 0
                dark: settings.dark; front: settings.looksActive
                text: qsTr("Sync Desktop & Documents folders")
                enabled: false
                checked: false
            }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 53.5
                y: 253.5
                width: 280
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                lineHeightMode: Text.FixedHeight
                lineHeight: 13
                text: qsTr("Not available. Ambrosia does not sync Desktop & Documents folders to iCloud Drive.")
                color: settings.colors.label.secondary
                opacity: 0.65
                font.family: Theme.uiFont
                font.pixelSize: 10
                font.weight: 400
                font.letterSpacing: Theme.trackingFor(10, text)
                font.variableAxes: Theme.axesFor(10, settings.dark)
                renderType: Text.NativeRendering
            }

            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 30; y: 301; box: 16; gap: 5; labelOffset: 0
                dark: settings.dark; front: settings.looksActive
                text: qsTr("Open folders in tabs instead of new windows")
                checked: Prefs.openFoldersInTabs
                onToggled: Prefs.openFoldersInTabs = !checked
            }

            PrefCheck {
                objectName: "filesSuggestNamesCheck"
                anchors.left: parent.left; anchors.leftMargin: 30; y: 336.5; box: 16; gap: 5; labelOffset: 0
                dark: settings.dark; front: settings.looksActive
                text: qsTr("Suggest file names")
                checked: false
                enabled: false // Unavailable: automatic content-based filename suggestion is not implemented
            }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 51
                y: 353.5
                width: 292
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                lineHeightMode: Text.FixedHeight
                lineHeight: 13
                opacity: 0.55
                text: qsTr("Not available. Suggested names when renaming, saving, and editing files require content-based naming.")
                color: settings.colors.label.secondary
                font.family: Theme.uiFont
                font.pixelSize: 10
                font.weight: 400
                font.letterSpacing: Theme.trackingFor(10, text)
                font.variableAxes: Theme.axesFor(10, settings.dark)
                renderType: Text.NativeRendering
            }
        }
    }

    // Tags, measured from macOS 27's (2026-11-27, Dark): the tags in a
    // box of rows 20 tall (a dot, the name, a checkbox for the sidebar),
    // + and − under it, the well of favorite tags (the dots a shortcut
    // menu offers), and the switch for folders in their tag's color.
    // A row is chosen by a click; its name is typed over after a second
    // click or a double one, its dot opens the colors, and it is dragged
    // to another place in the list or into the well. A dot dragged out
    // of the well is a favorite no more.
    Component {
        id: tags

        Item {
            id: page

            implicitHeight: 502.5
            focus: true

            readonly property bool dark: settings.dark
            readonly property var all: Tags.all
            readonly property var favorites: Tags.favorites
            // By name: the row chosen, the one being renamed, the one
            // whose colors are open.
            property string chosen: ""
            property string editing: ""
            property string coloring: ""
            property real coloringY: 0
            // The tag being dragged ({ name, color, from, index }) and
            // where the pointer has it, in the page.
            property var carried: null
            property point carriedAt

            function fill(color) { return Finder.tagFill[color] ?? "transparent" }
            function rim(color) { return Finder.tagRim[color] ?? settings.colors.label.secondary }
            function has(name) { return all.some(tag => tag.name === name) }
            // Between which rows a dragged tag would land (0 … count).
            function gapAt(y) {
                return Math.max(0, Math.min(all.length, Math.round((y - box.y + flick.contentY) / 20)));
            }
            readonly property bool overWell: carried !== null && carriedAt.x >= well.x && carriedAt.x <= well.x + well.width
                && carriedAt.y >= well.y - 6 && carriedAt.y <= well.y + well.height + 6
            readonly property bool overList: carried !== null && !overWell && carriedAt.x >= box.x && carriedAt.x <= box.x + box.width
                && carriedAt.y >= box.y - 10 && carriedAt.y <= box.y + box.height + 10
            function dropped() {
                const tag = carried;
                if (!tag) return;
                const names = favorites.map(each => each.name).filter(name => name !== tag.name);
                if (overWell) {
                    // Among the dots, by where it was let go; seven fit.
                    const first = well.x + well.width / 2 - names.length * 16;
                    const at = Math.max(0, Math.min(names.length, Math.round((carriedAt.x - first) / 32)));
                    names.splice(at, 0, tag.name);
                    Tags.setFavorites(names.slice(0, 7));
                } else if (tag.from === "well") {
                    Tags.setFavorites(names);
                } else if (overList) {
                    const gap = gapAt(carriedAt.y);
                    Tags.move(tag.index, gap > tag.index ? gap - 1 : gap);
                }
                carried = null;
            }
            function rename(name, text) {
                const to = text.trim().replace(/,/g, " ");
                editing = "";
                if (to !== "" && to !== name && Tags.rename(name, to))
                    chosen = to;
                page.forceActiveFocus();
            }
            function add() {
                const name = Tags.create();
                chosen = name;
                editing = name;
                Qt.callLater(() => flick.contentY = Math.max(0, flick.contentHeight - flick.height));
            }

            Keys.onPressed: (event) => {
                if (chosen === "" || editing !== "") return;
                if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    editing = chosen;
                    event.accepted = true;
                } else if (event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete) {
                    Tags.askRemove(chosen);
                    event.accepted = true;
                } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Down) {
                    const at = all.findIndex(tag => tag.name === chosen) + (event.key === Qt.Key_Up ? -1 : 1);
                    if (at >= 0 && at < all.length) chosen = all[at].name;
                    event.accepted = true;
                }
            }

            Line { anchors.left: parent.left; anchors.leftMargin: 28; mid: 28.5; text: qsTr("Show these tags in the sidebar:") }

            Rectangle {
                id: box
                anchors.left: parent.left
                anchors.leftMargin: 20.5
                y: 38.5
                width: 336
                height: 249.5
                color: "transparent"
                border.width: 1
                border.color: page.dark ? "#3a3a3a" : "#e8e8e8"

                Flickable {
                    id: flick
                    anchors.fill: parent
                    anchors.margins: 1
                    clip: true
                    contentHeight: Math.max(height, page.all.length * 20)
                    boundsBehavior: Flickable.StopAtBounds

                    // A click under the last row lets go of the row chosen.
                    MouseArea {
                        width: flick.width
                        height: flick.contentHeight
                        onPressed: {
                            if (page.editing === "") page.chosen = "";
                            page.forceActiveFocus();
                        }
                    }
                    // The stripes go on under the last tag, as the Mac's do.
                    Repeater {
                        model: Math.ceil(flick.contentHeight / 20)

                        Rectangle {
                            required property int index
                            y: index * 20
                            width: flick.width
                            height: 20
                            visible: index % 2 === 1
                            color: page.dark ? "#33312f" : "#f4f5f5"
                        }
                    }
                    Repeater {
                        model: page.all

                        Rectangle {
                            id: row

                            required property var modelData
                            required property int index
                            readonly property string name: modelData.name
                            readonly property bool picked: page.chosen === name
                            readonly property bool lit: picked && settings.looksActive && page.editing !== name

                            y: index * 20
                            width: flick.width
                            height: 20
                            color: !picked ? "transparent" : settings.looksActive ? Theme.accent.bg
                                 : page.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.12)

                            Rectangle {
                                anchors.left: parent.left
                                anchors.leftMargin: 13.5
                                y: 4
                                width: 12
                                height: 12
                                radius: 6
                                color: page.fill(row.modelData.color)
                                border.width: 1
                                border.color: row.lit && row.modelData.color === "" ? Theme.accent.fg : page.rim(row.modelData.color)
                            }
                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 33.5
                                width: 262
                                anchors.verticalCenter: parent.verticalCenter
                                horizontalAlignment: Text.AlignLeft
                                visible: page.editing !== row.name
                                text: row.modelData.label ?? Tags.displayName(row.name)
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                color: row.lit ? Theme.accent.fg : settings.colors.label.primary
                                font.family: Theme.uiFont
                                font.pixelSize: 13
                                font.weight: 400
                                font.variableAxes: ({ "opsz": 13 })
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                id: grip
                                anchors.left: parent.left
                                width: 300
                                height: parent.height
                                preventStealing: true
                                property real fromX
                                property real fromY
                                // Chosen before this press: a second click types over the name.
                                property bool wasPicked: false
                                onPressed: (mouse) => {
                                    fromX = mouse.x;
                                    fromY = mouse.y;
                                    wasPicked = row.picked;
                                    page.chosen = row.name;
                                    page.coloring = "";
                                    page.forceActiveFocus();
                                }
                                onPositionChanged: (mouse) => {
                                    if (!pressed) return;
                                    if (page.carried === null && Math.abs(mouse.x - fromX) + Math.abs(mouse.y - fromY) > 5)
                                        page.carried = { name: row.name, color: row.modelData.color, from: "list", index: row.index };
                                    if (page.carried !== null)
                                        page.carriedAt = grip.mapToItem(page, mouse.x, mouse.y);
                                }
                                onReleased: (mouse) => {
                                    const onDot = Theme.isRtl ? mouse.x > width - 30 : mouse.x < 30;
                                    if (page.carried !== null) {
                                        page.dropped();
                                    } else if (onDot) {
                                        page.coloringY = row.mapToItem(page, 0, 0).y;
                                        page.coloring = row.name;
                                    } else if (wasPicked) {
                                        page.editing = row.name;
                                    }
                                }
                                onCanceled: page.carried = null
                                onDoubleClicked: (mouse) => {
                                    const onDot = Theme.isRtl ? mouse.x > width - 30 : mouse.x < 30;
                                    if (!onDot) page.editing = row.name;
                                }
                            }
                            PrefCheck {
                                anchors.right: parent.right
                                anchors.rightMargin: 14.5
                                y: 3
                                box: 14
                                dark: settings.dark
                                front: settings.looksActive
                                checked: !row.modelData.hidden
                                Accessible.name: row.name
                                onToggled: Tags.setShown(row.name, row.modelData.hidden)
                            }
                            Loader {
                                active: page.editing === row.name
                                anchors.left: parent.left
                                anchors.leftMargin: 30
                                y: -1
                                sourceComponent: Rectangle {
                                    width: 268
                                    height: 22
                                    radius: 5
                                    color: page.dark ? "#181818" : "#ffffff"
                                    Rectangle {
                                        anchors.fill: parent
                                        anchors.margins: -2.5
                                        radius: 7.5
                                        color: "transparent"
                                        border.width: 2.5
                                        border.color: Finder.focusRing
                                    }

                                    TextInput {
                                        id: typed
                                        anchors.fill: parent
                                        anchors.leftMargin: 4
                                        anchors.rightMargin: 4
                                        verticalAlignment: TextInput.AlignVCenter
                                        clip: true
                                        text: row.name
                                        color: settings.colors.label.primary
                                        font.family: Theme.uiFont
                                        font.pixelSize: 13
                                        font.weight: 400
                                        font.variableAxes: ({ "opsz": 13 })
                                        renderType: Text.NativeRendering
                                        selectionColor: Theme.textHighlight
                                        selectedTextColor: settings.colors.label.primary
                                        selectByMouse: true
                                        property bool done: false
                                        function end(take) {
                                            if (done) return;
                                            done = true;
                                            if (take) page.rename(row.name, text);
                                            else { page.editing = ""; page.forceActiveFocus(); }
                                        }
                                        Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } end(true); }
                                        Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } end(true); }
                                        Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } end(false); }
                                        Keys.onPressed: (event) => {
                                            if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                                                end(false);
                                                event.accepted = true;
                                            }
                                        }
                                        onActiveFocusChanged: if (!activeFocus && !tagEditMenu.visible) end(true)
                                        MouseArea {
                                            anchors.fill: parent
                                            acceptedButtons: Qt.RightButton
                                            onPressed: (mouse) => { mouse.accepted = true; tagEditMenu.open(); }
                                        }
                                        Platform.Menu {
                                            id: tagEditMenu
                                            onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                                            onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                                            Platform.MenuItem { text: qsTr("Undo"); enabled: typed.canUndo; onTriggered: typed.undo() }
                                            Platform.MenuItem { text: qsTr("Redo"); enabled: typed.canRedo; onTriggered: typed.redo() }
                                            Platform.MenuSeparator {}
                                            Platform.MenuItem { text: qsTr("Cut"); enabled: typed.selectedText.length > 0; onTriggered: typed.cut() }
                                            Platform.MenuItem { text: qsTr("Copy"); enabled: typed.selectedText.length > 0; onTriggered: typed.copy() }
                                            Platform.MenuItem { text: qsTr("Paste"); enabled: typed.canPaste; onTriggered: typed.paste() }
                                            Platform.MenuSeparator {}
                                            Platform.MenuItem { text: qsTr("Select All"); enabled: typed.text.length > 0; onTriggered: typed.selectAll() }
                                        }
                                        Component.onCompleted: {
                                            forceActiveFocus();
                                            selectAll();
                                        }
                                    }
                                }
                            }
                        }
                    }
                    // Where a row being dragged would land.
                    Rectangle {
                        visible: page.overList && page.carried.from === "list"
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        y: page.overList ? page.gapAt(page.carriedAt.y) * 20 - 1 : 0
                        height: 2
                        radius: 1
                        color: Theme.accent.bg
                    }
                }
            }

            // + and −.
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 20.5
                y: 298
                width: 47
                height: 24
                radius: 6
                color: page.dark ? "#3a3837" : "#efefef"

                Item {
                    anchors.fill: parent
                    LayoutMirroring.enabled: false
                    LayoutMirroring.childrenInherit: true
                    Rectangle { anchors.left: parent.left; anchors.leftMargin: 6; y: 11.4; width: 11; height: 1.3; radius: 0.65; color: settings.colors.label.primary }
                    Rectangle { anchors.left: parent.left; anchors.leftMargin: 10.85; y: 6.5; width: 1.3; height: 11; radius: 0.65; color: settings.colors.label.primary }
                    Rectangle { anchors.left: parent.left; anchors.leftMargin: 23.5; y: 5; width: 1; height: 14; color: page.dark ? "#72706f" : "#bdbdbd" }
                    Rectangle {
                        anchors.left: parent.left; anchors.leftMargin: 30; y: 11.4; width: 11; height: 1.3; radius: 0.65
                        color: settings.colors.label.primary
                        opacity: page.has(page.chosen) ? 1 : 0.3
                    }
                    MouseArea {
                        anchors.left: parent.left
                        width: 23.5
                        height: parent.height
                        Accessible.role: Accessible.Button
                        Accessible.name: qsTr("Add")
                        onClicked: page.add()
                    }
                    MouseArea {
                        anchors.left: parent.left
                        anchors.leftMargin: 24.5
                        width: 22.5
                        height: parent.height
                        enabled: page.has(page.chosen)
                        Accessible.role: Accessible.Button
                        Accessible.name: qsTr("Remove")
                        onClicked: Tags.askRemove(page.chosen)
                    }
                }
            }

            Line { anchors.left: parent.left; anchors.leftMargin: 28; mid: 339.5; style: Theme.text.caption; text: qsTr("Drag your favorite tags to the area below to make them") }
            Line { anchors.left: parent.left; anchors.leftMargin: 28; mid: 354; style: Theme.text.caption; text: qsTr("available for quick use in Files menus.") }

            Rectangle {
                id: well
                anchors.horizontalCenter: parent.horizontalCenter
                y: 367.5
                width: 254
                height: 68.5
                radius: 6
                color: "transparent"
                border.width: 1
                border.color: page.overWell ? Theme.accent.bg : page.dark ? "#646360" : "#c5c5c5"

                Line { anchors.left: parent.left; anchors.leftMargin: 22; mid: 14.5; text: qsTr("Tags…"); color: settings.colors.label.secondary }
                Repeater {
                    model: page.favorites

                    Rectangle {
                        id: favorite

                        required property var modelData
                        required property int index
                        // Dimmed while it is the one being dragged.
                        opacity: page.carried !== null && page.carried.from === "well" && page.carried.name === modelData.name ? 0.25 : 1
                        x: well.width / 2 - (page.favorites.length - 1) * 16 + index * 32 - 7
                        y: 27.5
                        width: 14
                        height: 14
                        radius: 7
                        color: page.fill(modelData.color)
                        border.width: 1
                        border.color: page.rim(modelData.color)
                        Accessible.name: modelData.name

                        MouseArea {
                            id: hold
                            anchors.fill: parent
                            anchors.margins: -5
                            property real fromX
                            property real fromY
                            onPressed: (mouse) => { fromX = mouse.x; fromY = mouse.y }
                            onPositionChanged: (mouse) => {
                                if (!pressed) return;
                                if (page.carried === null && Math.abs(mouse.x - fromX) + Math.abs(mouse.y - fromY) > 4)
                                    page.carried = { name: favorite.modelData.name, color: favorite.modelData.color, from: "well", index: favorite.index };
                                if (page.carried !== null)
                                    page.carriedAt = hold.mapToItem(page, mouse.x, mouse.y);
                            }
                            onReleased: page.dropped()
                            onCanceled: page.carried = null
                        }
                    }
                }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 55 - height / 2
                    text: qsTr("Favorite Tags")
                    style: Theme.text.caption
                    color: settings.colors.label.secondary
                }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 20.5
                y: 447.5
                width: 335
                height: 35
                radius: 8
                color: page.dark ? "#302d2b" : "#f8f8f8"

                Line { anchors.left: parent.left; anchors.leftMargin: 8; mid: 17.5; text: qsTr("Tint folders based on tags") }
                Rectangle {
                    id: tint
                    anchors.right: parent.right
                    anchors.rightMargin: 15.5
                    y: 5
                    width: 54
                    height: 24
                    radius: 12
                    color: !Prefs.tintFolders ? (page.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.14))
                         : settings.looksActive ? (page.dark ? "#127dfd" : "#0077f9") : page.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(0, 0, 0, 0.26)
                    activeFocusOnTab: true
                    Accessible.role: Accessible.CheckBox
                    Accessible.name: qsTr("Tint folders based on tags")
                    Accessible.checkable: true
                    Accessible.checked: Prefs.tintFolders
                    Keys.onSpacePressed: Prefs.tintFolders = !Prefs.tintFolders
                    Behavior on color { ColorAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.fast } }

                    Rectangle {
                        x: Prefs.tintFolders ? 20 : 2
                        y: 2
                        width: 32
                        height: 20
                        radius: 10
                        color: "#ffffff"
                        Behavior on x { NumberAnimation { duration: Theme.reduceMotion ? 0 : Theme.spring.snappy.duration; easing.type: Easing.OutCubic } }
                    }
                    MouseArea { anchors.fill: parent; onClicked: Prefs.tintFolders = !Prefs.tintFolders }
                }
            }

            // A tag's colors, beside its dot: none, then Finder's seven.
            MouseArea {
                anchors.fill: parent
                visible: page.coloring !== ""
                onPressed: page.coloring = ""
            }
            Rectangle {
                visible: page.coloring !== ""
                anchors.left: parent.left
                anchors.leftMargin: 38
                // Under its row.
                y: Math.max(4, Math.min(page.height - height - 4, page.coloringY + 22))
                width: 8 * 17 + 7 * 7 + 20
                height: 31
                radius: 8
                color: page.dark ? "#343231" : "#f5f5f5"
                border.width: 1
                border.color: page.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.18)

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    y: 7
                    spacing: 7

                    Repeater {
                        model: ["", "red", "orange", "yellow", "green", "blue", "purple", "gray"]

                        Rectangle {
                            required property string modelData
                            readonly property bool current: page.coloring !== "" && Tags.colorOf(page.coloring) === modelData
                            width: 17
                            height: 17
                            radius: 8.5
                            color: page.fill(modelData)
                            border.width: 1
                            border.color: page.rim(modelData)
                            Accessible.name: modelData === "" ? qsTr("No Color") : qsTr(modelData.charAt(0).toUpperCase() + modelData.slice(1))

                            Glyph {
                                visible: parent.current
                                anchors.centerIn: parent
                                name: "check"
                                size: 11
                                color: parent.modelData === "" ? settings.colors.label.primary : "white"
                            }
                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -3
                                onClicked: {
                                    Tags.setColor(page.coloring, parent.modelData);
                                    page.coloring = "";
                                }
                            }
                        }
                    }
                }
            }

            // What is being dragged, under the pointer.
            Row {
                visible: page.carried !== null
                x: page.carriedAt.x - 7
                y: page.carriedAt.y - 7
                z: 10
                spacing: 7
                opacity: 0.9

                Rectangle {
                    width: 14
                    height: 14
                    radius: 7
                    color: page.fill(page.carried?.color ?? "")
                    border.width: 1
                    border.color: page.rim(page.carried?.color ?? "")
                }
                Text {
                    visible: page.carried?.from === "list" && !page.overWell
                    anchors.verticalCenter: parent.verticalCenter
                    text: page.carried?.name ?? ""
                    textFormat: Text.PlainText
                    color: settings.colors.label.primary
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 400
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                }
            }
        }
    }

    Component {
        id: sidebar

        Item {
            id: list

            // The sidebar's own order (Places::sections), a title before
            // each section. `id` is what Prefs keeps.
            readonly property var rows: [
                { id: "recents", text: qsTr("Recents"), glyph: "recents" },
                { id: "shared", text: qsTr("Shared"), glyph: "people" },
                { header: qsTr("Favorites") },
                { id: "applications", text: qsTr("Applications"), glyph: "applications" },
                { id: "desktop", text: qsTr("Desktop"), glyph: "desktop" },
                { id: "documents", text: qsTr("Documents"), glyph: "documents" },
                { id: "downloads", text: qsTr("Downloads"), glyph: "downloads" },
                { id: "movies", text: qsTr("Movies"), glyph: "movies" },
                { id: "music", text: qsTr("Music"), glyph: "music" },
                { id: "pictures", text: qsTr("Pictures"), glyph: "pictures" },
                { header: qsTr("Locations") },
                { id: "icloud", text: qsTr("iCloud Drive"), glyph: "cloud" },
                { id: "cloudStorage", text: qsTr("Cloud Storage"), glyph: "cloud" },
                { id: "home", text: Places.place("home").toString().replace(/\/$/, "").split("/").pop(), glyph: "home" },
                { id: "computer", text: Places.computer, glyph: "drive" },
                { id: "disks", text: qsTr("Hard disks"), glyph: "drive" },
                { id: "external", text: qsTr("External disks"), glyph: "external" },
                { id: "optical", text: qsTr("CDs, DVDs, and iOS Devices"), glyph: "optical" },
                { id: "airdrop", text: qsTr("AirDrop"), glyph: "airdrop" },
                { id: "bonjour", text: qsTr("Bonjour computers"), glyph: "bonjour" },
                { id: "servers", text: qsTr("Connected servers"), glyph: "server" },
                { id: "trash", text: qsTr("Trash"), glyph: "trash" },
                { header: qsTr("Tags") },
                { id: "tags", text: qsTr("Recent Tags"), glyph: "recentTags" },
            ]
            // Each row's middle: rows 28 apart, a title 32.5 under the row
            // before it and 22.5 over the one after.
            readonly property var mids: {
                const out = [];
                let y = 58.5 - 28;
                for (let i = 0; i < rows.length; ++i) {
                    y += rows[i].header ? 32.5 : i > 0 && rows[i - 1].header ? 22.5 : 28;
                    out.push(y);
                }
                return out;
            }
            // Prefs says its list changed, not which item: read again.
            property int revision: 0
            Connections {
                target: Prefs
                function onSidebarChanged() { list.revision += 1 }
            }

            implicitHeight: mids[mids.length - 1] + 40

            Line { anchors.left: parent.left; anchors.leftMargin: 28; mid: 28.5; text: qsTr("Show these items in the sidebar:") }
            Repeater {
                model: list.rows

                Item {
                    id: row

                    required property var modelData
                    required property int index
                    readonly property bool shows: (list.revision, modelData.id ? Prefs.sidebarShows(modelData.id) : false)

                    y: list.mids[index]
                    width: list.width

                    Line {
                        visible: row.modelData.header !== undefined
                        anchors.left: parent.left
                        anchors.leftMargin: 40.5
                        mid: 0
                        text: row.modelData.header ?? ""
                        style: Theme.text.caption
                        font.weight: Font.Bold
                        color: settings.colors.label.secondary
                    }
                    PrefCheck {
                        visible: row.modelData.id !== undefined
                        anchors.left: parent.left
                        anchors.leftMargin: 41
                        y: -7
                        box: 14
                        dark: settings.dark
                        front: settings.looksActive
                        checked: row.shows
                        Accessible.name: row.modelData.text ?? ""
                        onToggled: Prefs.setSidebarShows(row.modelData.id, !row.shows)
                    }
                    Glyph {
                        visible: row.modelData.id !== undefined
                        anchors.left: parent.left
                        anchors.leftMargin: 60
                        y: -8
                        size: 16
                        name: row.modelData.glyph ?? ""
                        color: settings.colors.label.primary
                    }
                    Line {
                        visible: row.modelData.id !== undefined
                        anchors.left: parent.left
                        anchors.leftMargin: 81
                        mid: 0
                        text: row.modelData.text ?? ""
                        color: settings.colors.label.primary
                    }
                    // The whole row takes the click, as the Mac's does.
                    MouseArea {
                        enabled: row.modelData.id !== undefined
                        anchors.left: parent.left
                        anchors.leftMargin: 41
                        y: -12
                        width: 250
                        height: 24
                        onClicked: Prefs.setSidebarShows(row.modelData.id, !row.shows)
                    }
                }
            }
        }
    }

    Component {
        id: advanced

        Item {
            implicitHeight: 304

            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 28; y: 19.5; box: 16; gap: 6
                dark: settings.dark
                front: settings.looksActive
                text: qsTr("Show all filename extensions")
                checked: Prefs.showAllExtensions
                onToggled: Prefs.showAllExtensions = !checked
            }
            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 28; y: 45.5; box: 16; gap: 6
                dark: settings.dark
                front: settings.looksActive
                text: qsTr("Show warning before changing an extension")
                checked: Prefs.warnExtension
                onToggled: Prefs.warnExtension = !checked
            }
            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 28; y: 71.5; box: 16; gap: 6
                dark: settings.dark
                front: settings.looksActive
                text: qsTr("Show warning before removing from iCloud Drive")
                checked: Prefs.warnRemoveICloud
                onToggled: Prefs.warnRemoveICloud = !checked
            }
            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 28; y: 97.5; box: 16; gap: 6
                dark: settings.dark
                front: settings.looksActive
                text: qsTr("Show warning before emptying the Trash")
                checked: Prefs.warnEmptyTrash
                onToggled: Prefs.warnEmptyTrash = !checked
            }
            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 28; y: 123.5; box: 16; gap: 6
                dark: settings.dark
                front: settings.looksActive
                text: qsTr("Remove items from the Trash after 30 days")
                checked: Prefs.trashExpires
                onToggled: Prefs.trashExpires = !checked
            }
            Line { anchors.left: parent.left; anchors.leftMargin: 28; mid: 158; text: qsTr("Keep folders on top:") }
            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 50; y: 175.5; box: 16; gap: 6
                dark: settings.dark
                front: settings.looksActive
                text: qsTr("In windows when sorting by name")
                checked: Prefs.foldersFirst
                onToggled: Prefs.foldersFirst = !checked
            }
            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 50; y: 201.5; box: 16; gap: 6
                dark: settings.dark
                front: settings.looksActive
                text: qsTr("On Desktop")
                checked: Prefs.foldersFirstDesktop
                onToggled: Prefs.foldersFirstDesktop = !checked
            }
            Line { anchors.left: parent.left; anchors.leftMargin: 28; mid: 244; text: qsTr("When performing a search:") }
            Pop {
                anchors.left: parent.left
                anchors.leftMargin: 50
                y: 259.5
                width: 237.5
                items: [
                    { text: qsTr("Search This Computer"), value: "computer" },
                    { text: qsTr("Search the Current Folder"), value: "folder" },
                    { text: qsTr("Use the Previous Search Scope"), value: "previous" },
                ]
                current: Prefs.searchScope
                onChosen: (value) => Prefs.searchScope = value
            }
        }
    }
}
