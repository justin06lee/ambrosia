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
    strip: dark ? "#2d2d2c" : "#ffffff"
    ground: dark ? "#242323" : "#ffffff"
    hairline: dark ? "#383636" : "#e8e8e8"
    Binding { target: Theme; property: "dark"; value: App.dark; restoreMode: Binding.RestoreNone }
    title: "Files Settings"
    current: Prefs.tab
    onCurrentChanged: Prefs.tab = current
    tabs: [
        { title: "General", glyph: "gear", page: general },
        { title: "Tags", glyph: { width: 1.45, stroke: "M22.1 4.8a1.9 1.9 0 0 0-1.9-1.9h-6.7a2.0 2.0 0 0 0-1.42.59l-9.2 9.2a2.0 2.0 0 0 0 0 2.82l6.6 6.6a2.0 2.0 0 0 0 2.82 0l9.2-9.2a2.0 2.0 0 0 0 .59-1.42z", fill: "M18.7 7.8a1.5 1.5 0 1 0-3.0 0a1.5 1.5 0 1 0 3.0 0z" }, page: tags },
        { title: "Sidebar", glyph: "sidebar", page: sidebar },
        { title: "Advanced", glyph: "gears", page: advanced },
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

            Line { x: 30; mid: 24.5; text: "Show these items on the desktop:" }
            PrefCheck {
                x: 48; y: 40.5; box: 16; gap: 5; labelOffset: 0
                dark: settings.dark; front: settings.looksActive
                text: "Hard disks"
                checked: Prefs.desktopHardDisks
                onToggled: Prefs.desktopHardDisks = !checked
            }
            PrefCheck {
                x: 48; y: 63; box: 16; gap: 5; labelOffset: 0
                dark: settings.dark; front: settings.looksActive
                text: "External disks"
                checked: Prefs.desktopExternalDisks
                onToggled: Prefs.desktopExternalDisks = !checked
            }
            PrefCheck {
                x: 48; y: 85.5; box: 16; gap: 5; labelOffset: 0
                dark: settings.dark; front: settings.looksActive
                text: "CDs, DVDs, and iPods"
                checked: Prefs.desktopOptical
                onToggled: Prefs.desktopOptical = !checked
            }
            PrefCheck {
                x: 48; y: 108; box: 16; gap: 5; labelOffset: 0
                dark: settings.dark; front: settings.looksActive
                text: "Connected servers"
                checked: Prefs.desktopServers
                onToggled: Prefs.desktopServers = !checked
            }

            Line { x: 30; mid: 155.5; text: "New Files windows show:" }
            Pop {
                id: newWinPop
                x: 48
                y: 171
                width: 284
                textInset: 36
                items: [
                    { text: "Recents", value: "recents" },
                    {},
                    { text: Places.computer, value: "computer" },
                    { text: Places.place("home").toString().replace(/\/$/, "").split("/").pop(), value: "home" },
                    { text: "Desktop", value: "desktop" },
                    { text: "Documents", value: "documents" },
                    { text: "Downloads", value: "downloads" },
                ]
                current: Prefs.newWindow
                onChosen: (value) => Prefs.newWindow = value

                // Small pale clock disc with dark hands for Recents (matches macOS 27.3
                // 13×13 pt popup clock disc in both Light and Dark).
                Rectangle {
                    visible: Prefs.newWindow === "recents"
                    x: 13.5; y: 5.5; width: 13; height: 13; radius: 6.5
                    color: "#e6e6e6"
                    border.width: 0.75
                    border.color: settings.dark ? "#b8b8b8" : "#aeaeae"
                    Rectangle {
                        x: 5.9; y: 2.5; width: 1.2; height: 4.4; radius: 0.6
                        color: "#525252"
                    }
                    Rectangle {
                        x: 6.1; y: 5.9; width: 3.6; height: 1.2; radius: 0.6
                        color: "#525252"
                    }
                }
                Glyph {
                    visible: Prefs.newWindow !== "recents"
                    x: 13
                    y: 4.5
                    size: 15
                    name: Prefs.newWindow === "computer" ? "drive" : Prefs.newWindow
                    color: settings.colors.label.secondary
                }
            }

            PrefCheck {
                x: 30; y: 224.5; box: 16; gap: 5; labelOffset: 0
                dark: settings.dark; front: settings.looksActive
                text: "Sync Desktop & Documents folders"
                checked: Prefs.syncDesktopDocuments
                onToggled: Prefs.syncDesktopDocuments = !checked
            }
            Text {
                x: 53.5
                y: 253.5
                width: 280
                wrapMode: Text.WordWrap
                lineHeightMode: Text.FixedHeight
                lineHeight: 13
                text: "Store your Desktop & Documents folders in iCloud Drive and access them from your other devices."
                color: settings.colors.label.secondary
                font.family: Theme.uiFont
                font.pixelSize: 10
                font.weight: 400
                font.letterSpacing: Theme.trackingFor(10)
                font.variableAxes: Theme.axesFor(10, settings.dark)
                renderType: Text.NativeRendering
            }

            PrefCheck {
                x: 30; y: 301; box: 16; gap: 5; labelOffset: 0
                dark: settings.dark; front: settings.looksActive
                text: "Open folders in tabs instead of new windows"
                checked: Prefs.openFoldersInTabs
                onToggled: Prefs.openFoldersInTabs = !checked
            }

            PrefCheck {
                x: 30; y: 336.5; box: 16; gap: 5; labelOffset: 0
                dark: settings.dark; front: settings.looksActive
                text: "Suggest file names"
                checked: Prefs.suggestFileNames
                onToggled: Prefs.suggestFileNames = !checked
            }
            Text {
                x: 51
                y: 353.5
                width: 292
                wrapMode: Text.WordWrap
                lineHeightMode: Text.FixedHeight
                lineHeight: 13
                text: "Suggested names when renaming, saving, and editing files are based on file content and the names of other files in the folder."
                color: settings.colors.label.secondary
                font.family: Theme.uiFont
                font.pixelSize: 10
                font.weight: 400
                font.letterSpacing: Theme.trackingFor(10)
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

            Line { x: 28; mid: 28.5; text: "Show these tags in the sidebar:" }

            Rectangle {
                id: box
                x: 20.5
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
                                x: 13.5
                                y: 4
                                width: 12
                                height: 12
                                radius: 6
                                color: page.fill(row.modelData.color)
                                border.width: 1
                                border.color: row.lit && row.modelData.color === "" ? Theme.accent.fg : page.rim(row.modelData.color)
                            }
                            Text {
                                x: 33.5
                                width: 262
                                anchors.verticalCenter: parent.verticalCenter
                                visible: page.editing !== row.name
                                text: row.name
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
                                    if (page.carried !== null) {
                                        page.dropped();
                                    } else if (mouse.x < 30) {
                                        page.coloringY = row.mapToItem(page, 0, 0).y;
                                        page.coloring = row.name;
                                    } else if (wasPicked) {
                                        page.editing = row.name;
                                    }
                                }
                                onCanceled: page.carried = null
                                onDoubleClicked: (mouse) => { if (mouse.x >= 30) page.editing = row.name }
                            }
                            PrefCheck {
                                x: 305.5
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
                                x: 30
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
                                        Keys.onReturnPressed: end(true)
                                        Keys.onEnterPressed: end(true)
                                        Keys.onEscapePressed: end(false)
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
                                            Platform.MenuItem { text: "Undo"; enabled: typed.canUndo; onTriggered: typed.undo() }
                                            Platform.MenuItem { text: "Redo"; enabled: typed.canRedo; onTriggered: typed.redo() }
                                            Platform.MenuSeparator {}
                                            Platform.MenuItem { text: "Cut"; enabled: typed.selectedText.length > 0; onTriggered: typed.cut() }
                                            Platform.MenuItem { text: "Copy"; enabled: typed.selectedText.length > 0; onTriggered: typed.copy() }
                                            Platform.MenuItem { text: "Paste"; enabled: typed.canPaste; onTriggered: typed.paste() }
                                            Platform.MenuSeparator {}
                                            Platform.MenuItem { text: "Select All"; enabled: typed.text.length > 0; onTriggered: typed.selectAll() }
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
                        x: 8
                        y: page.overList ? page.gapAt(page.carriedAt.y) * 20 - 1 : 0
                        width: flick.width - 16
                        height: 2
                        radius: 1
                        color: Theme.accent.bg
                    }
                }
            }

            // + and −.
            Rectangle {
                x: 20.5
                y: 298
                width: 47
                height: 24
                radius: 6
                color: page.dark ? "#3a3837" : "#efefef"

                Rectangle { x: 6; y: 11.4; width: 11; height: 1.3; radius: 0.65; color: settings.colors.label.primary }
                Rectangle { x: 10.85; y: 6.5; width: 1.3; height: 11; radius: 0.65; color: settings.colors.label.primary }
                Rectangle { x: 23.5; y: 5; width: 1; height: 14; color: page.dark ? "#72706f" : "#bdbdbd" }
                Rectangle {
                    x: 30; y: 11.4; width: 11; height: 1.3; radius: 0.65
                    color: settings.colors.label.primary
                    opacity: page.has(page.chosen) ? 1 : 0.3
                }
                MouseArea {
                    width: 23.5
                    height: parent.height
                    Accessible.role: Accessible.Button
                    Accessible.name: "Add"
                    onClicked: page.add()
                }
                MouseArea {
                    x: 24.5
                    width: 22.5
                    height: parent.height
                    enabled: page.has(page.chosen)
                    Accessible.role: Accessible.Button
                    Accessible.name: "Remove"
                    onClicked: Tags.askRemove(page.chosen)
                }
            }

            Line { x: 28; mid: 339.5; style: Theme.text.caption; text: "Drag your favorite tags to the area below to make them" }
            Line { x: 28; mid: 354; style: Theme.text.caption; text: "available for quick use in Files menus." }

            Rectangle {
                id: well
                x: 61.5
                y: 367.5
                width: 254
                height: 68.5
                radius: 6
                color: "transparent"
                border.width: 1
                border.color: page.overWell ? Theme.accent.bg : page.dark ? "#646360" : "#c5c5c5"

                Line { x: 22; mid: 14.5; text: "Tags…"; color: settings.colors.label.secondary }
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
                    text: "Favorite Tags"
                    style: Theme.text.caption
                    color: settings.colors.label.secondary
                }
            }

            Rectangle {
                x: 20.5
                y: 447.5
                width: 335
                height: 35
                radius: 8
                color: page.dark ? "#302d2b" : "#f8f8f8"

                Line { x: 8; mid: 17.5; text: "Tint folders based on tags" }
                Rectangle {
                    id: tint
                    x: 265.5
                    y: 5
                    width: 54
                    height: 24
                    radius: 12
                    color: !Prefs.tintFolders ? (page.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.14))
                         : settings.looksActive ? (page.dark ? "#127dfd" : "#0077f9") : page.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(0, 0, 0, 0.26)
                    activeFocusOnTab: true
                    Accessible.role: Accessible.CheckBox
                    Accessible.name: "Tint folders based on tags"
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
                x: 38
                // Under its row.
                y: Math.max(4, Math.min(page.height - height - 4, page.coloringY + 22))
                width: 8 * 17 + 7 * 7 + 20
                height: 31
                radius: 8
                color: page.dark ? "#343231" : "#f5f5f5"
                border.width: 1
                border.color: page.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.18)

                Row {
                    x: 10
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
                            Accessible.name: modelData === "" ? "No Color" : modelData.charAt(0).toUpperCase() + modelData.slice(1)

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
                { id: "recents", text: "Recents", glyph: "recents" },
                { id: "shared", text: "Shared", glyph: "people" },
                { header: "Favorites" },
                { id: "applications", text: "Applications", glyph: "applications" },
                { id: "desktop", text: "Desktop", glyph: "desktop" },
                { id: "documents", text: "Documents", glyph: "documents" },
                { id: "downloads", text: "Downloads", glyph: "downloads" },
                { id: "movies", text: "Movies", glyph: "movies" },
                { id: "music", text: "Music", glyph: "music" },
                { id: "pictures", text: "Pictures", glyph: "pictures" },
                { header: "Locations" },
                { id: "icloud", text: "iCloud Drive", glyph: "cloud" },
                { id: "cloudStorage", text: "Cloud Storage", glyph: "cloud" },
                { id: "home", text: Places.place("home").toString().replace(/\/$/, "").split("/").pop(), glyph: "home" },
                { id: "computer", text: Places.computer, glyph: "drive" },
                { id: "disks", text: "Hard disks", glyph: "drive" },
                { id: "external", text: "External disks", glyph: "external" },
                { id: "optical", text: "CDs, DVDs, and iOS Devices", glyph: "optical" },
                { id: "airdrop", text: "AirDrop", glyph: "airdrop" },
                { id: "bonjour", text: "Bonjour computers", glyph: "bonjour" },
                { id: "servers", text: "Connected servers", glyph: "server" },
                { id: "trash", text: "Trash", glyph: "trash" },
                { header: "Tags" },
                { id: "tags", text: "Recent Tags", glyph: "recentTags" },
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

            Line { x: 28; mid: 28.5; text: "Show these items in the sidebar:" }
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
                        x: 40.5
                        mid: 0
                        text: row.modelData.header ?? ""
                        style: Theme.text.caption
                        font.weight: Font.Bold
                        color: settings.colors.label.secondary
                    }
                    PrefCheck {
                        visible: row.modelData.id !== undefined
                        x: 41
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
                        x: 60
                        y: -8
                        size: 16
                        name: row.modelData.glyph ?? ""
                        color: settings.colors.label.primary
                    }
                    Line {
                        visible: row.modelData.id !== undefined
                        x: 81
                        mid: 0
                        text: row.modelData.text ?? ""
                        color: settings.colors.label.primary
                    }
                    // The whole row takes the click, as the Mac's does.
                    MouseArea {
                        enabled: row.modelData.id !== undefined
                        x: 41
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
            implicitHeight: 590

            PrefCheck {
                x: 28; y: 19.5; box: 16; gap: 6
                dark: settings.dark
                front: settings.looksActive
                text: "Show all filename extensions"
                checked: Prefs.showAllExtensions
                onToggled: Prefs.showAllExtensions = !checked
            }
            PrefCheck {
                x: 28; y: 45.5; box: 16; gap: 6
                dark: settings.dark
                front: settings.looksActive
                text: "Show warning before changing an extension"
                checked: Prefs.warnExtension
                onToggled: Prefs.warnExtension = !checked
            }
            PrefCheck {
                x: 28; y: 71.5; box: 16; gap: 6
                dark: settings.dark
                front: settings.looksActive
                text: "Show warning before removing from iCloud Drive"
                checked: Prefs.warnRemoveICloud
                onToggled: Prefs.warnRemoveICloud = !checked
            }
            PrefCheck {
                x: 28; y: 97.5; box: 16; gap: 6
                dark: settings.dark
                front: settings.looksActive
                text: "Show warning before emptying the Trash"
                checked: Prefs.warnEmptyTrash
                onToggled: Prefs.warnEmptyTrash = !checked
            }
            PrefCheck {
                x: 28; y: 123.5; box: 16; gap: 6
                dark: settings.dark
                front: settings.looksActive
                text: "Remove items from the Trash after 30 days"
                checked: Prefs.trashExpires
                onToggled: Prefs.trashExpires = !checked
            }
            Line { x: 28; mid: 158; text: "Keep folders on top:" }
            PrefCheck {
                x: 50; y: 175.5; box: 16; gap: 6
                dark: settings.dark
                front: settings.looksActive
                text: "In windows when sorting by name"
                checked: Prefs.foldersFirst
                onToggled: Prefs.foldersFirst = !checked
            }
            PrefCheck {
                x: 50; y: 201.5; box: 16; gap: 6
                dark: settings.dark
                front: settings.looksActive
                text: "On Desktop"
                checked: Prefs.foldersFirstDesktop
                onToggled: Prefs.foldersFirstDesktop = !checked
            }
            Line { x: 28; mid: 244; text: "When performing a search:" }
            Pop {
                x: 50
                y: 259.5
                width: 237.5
                items: [
                    { text: "Search This Computer", value: "computer" },
                    { text: "Search the Current Folder", value: "folder" },
                    { text: "Use the Previous Search Scope", value: "previous" },
                ]
                current: Prefs.searchScope
                onChosen: (value) => Prefs.searchScope = value
            }

            Rectangle {
                x: 28; y: 300; width: 320; height: 1
                color: settings.hairline
            }
            Line { x: 28; mid: 321; text: "Save expanded archives:" }
            Pop {
                x: 50
                y: 336
                width: 237.5
                items: [
                    { text: "Into Same Directory as Archive", value: "same" },
                    { text: "Into Downloads", value: "downloads" },
                    { text: "Into Desktop", value: "desktop" },
                ]
                current: Prefs.archiveExpandInto
                onChosen: (value) => Prefs.archiveExpandInto = value
            }
            Line { x: 28; mid: 377; text: "After expanding an archive:" }
            Pop {
                x: 50
                y: 392
                width: 237.5
                items: [
                    { text: "Leave Archive Alone", value: "leave" },
                    { text: "Move Archive to Trash", value: "trash" },
                    { text: "Delete Archive", value: "delete" },
                ]
                current: Prefs.archiveAfterExpand
                onChosen: (value) => Prefs.archiveAfterExpand = value
            }
            PrefCheck {
                x: 28; y: 428; box: 16
                dark: settings.dark
                front: settings.looksActive
                text: "Reveal expanded items in Files"
                checked: Prefs.archiveRevealExpanded
                onToggled: Prefs.archiveRevealExpanded = !checked
            }

            Rectangle {
                x: 28; y: 456; width: 320; height: 1
                color: settings.hairline
            }
            Line { x: 28; mid: 477; text: "Quick Actions:" }
            Grid {
                x: 42
                y: 492
                columns: 2
                columnSpacing: 16
                rowSpacing: 6
                Repeater {
                    model: [
                        { id: "rotateLeft", label: "Rotate Left" },
                        { id: "markup", label: "Markup" },
                        { id: "removeBackground", label: "Remove Background" },
                        { id: "createPdf", label: "Create PDF" },
                        { id: "convertImage", label: "Convert Image" },
                        { id: "compress", label: "Compress" },
                        { id: "duplicate", label: "Duplicate" },
                    ]
                    PrefCheck {
                        required property var modelData
                        width: 148
                        box: 16
                        dark: settings.dark
                        front: settings.looksActive
                        text: modelData.label
                        checked: !Prefs.quickActionsDisabled.includes(modelData.id)
                        onToggled: Prefs.setQuickActionEnabled(modelData.id, !checked)
                    }
                }
            }
        }
    }
}
