import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import FontBook
import "fontbook.mjs" as Book

// The sidebar, 150 wide, flush and as tall as the window: the places
// fonts are listed from under their headings (fontbook.mjs sections). The
// chosen one stands on a rounded fill. A collection is renamed in place
// and has a menu of its own.
Item {
    id: sidebar

    required property var window
    readonly property var parts: Book.sections(
        Prefs.showLanguages ? Library.languages : [],
        window.collections,
        Prefs.showSmartCollections ? window.smartCollections : []
    )
    property bool sidebarFocused: false
    property var stableParts: []
    function syncStableParts() {
        if (window && window.renaming === "")
            stableParts = parts || [];
    }
    onPartsChanged: syncStableParts()
    Connections {
        target: sidebar.window
        function onRenamingChanged() { sidebar.syncStableParts(); }
    }
    Component.onCompleted: syncStableParts()

    width: Look.sidebarWidth

    // Flush full-height sidebar matching macOS 27.3 Golden Gate Font Book.
    Rectangle {
        anchors.fill: parent
        readonly property bool rtl: sidebar.LayoutMirroring.enabled
        topLeftRadius: rtl ? 0 : sidebar.window.corner
        bottomLeftRadius: rtl ? 0 : sidebar.window.corner
        topRightRadius: rtl ? sidebar.window.corner : 0
        bottomRightRadius: rtl ? sidebar.window.corner : 0
        color: Look.sidebarFill
    }
    Rectangle {
        anchors.right: parent.right
        width: 0.5
        height: parent.height
        color: Look.sidebarRule
    }
    // The window moves by the sidebar's top, as by its toolbar.
    Item {
        width: parent.width
        height: Look.sidebarTop
        DragHandler {
            target: null
            onActiveChanged: if (active) sidebar.window.startSystemMove()
        }
        TapHandler { onDoubleTapped: App.titleBarDoubleClick(sidebar.window) }
    }

    Flickable {
        y: Look.sidebarTop
        width: parent.width
        height: parent.height - y
        contentHeight: column.height + 12
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Accessible.role: Accessible.List
        Accessible.name: qsTr("Font collections")

        Column {
            id: column
            width: parent.width

            Repeater {
                model: sidebar.stableParts

                Column {
                    id: part
                    required property var modelData
                    width: column.width

                    Item {
                        width: parent.width
                        height: Look.sidebarRow
                        Label {
                            anchors.left: parent.left
                            anchors.leftMargin: 14.5
                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            horizontalAlignment: Text.AlignLeft
                            y: 22 - height / 2
                            text: qsTr(part.modelData.title)
                            font.pixelSize: 11
                            weight: 600
                            color: sidebar.window.looksActive ? Look.sidebarHeading : Look.sidebarHeadingInactive
                        }
                    }
                    Repeater {
                        model: part.modelData.items

                        Item {
                            id: row
                            required property var modelData
                            readonly property bool chosen: sidebar.window.section === modelData.key
                            readonly property bool accentPill: chosen && sidebar.window.looksActive && sidebar.sidebarFocused
                            readonly property bool accentIcon: modelData.badge === undefined && modelData.glyph !== "gear"
                            readonly property bool renaming: modelData.collection !== undefined && sidebar.window.renaming === modelData.collection
                            readonly property color ink: accentPill ? "#ffffff" : (sidebar.window.looksActive ? Look.sidebarText : Look.sidebarTextInactive)
                            width: column.width
                            height: Look.sidebarRow
                            Accessible.role: Accessible.ListItem
                            Accessible.name: modelData.title

                            Rectangle {
                                visible: row.chosen || colDrop.containsDrag
                                x: Look.sidebarInset
                                width: parent.width - Look.sidebarInset * 2
                                height: parent.height
                                radius: 10
                                color: row.chosen
                                    ? (row.accentPill ? Look.sidebarActive : (sidebar.window.looksActive ? Look.sidebarChosen : Look.sidebarChosenInactive))
                                    : (Look.dark ? "#1a007aff" : "#18007aff")
                                border.width: colDrop.containsDrag ? 2 : 0
                                border.color: Theme.accent.bg
                            }
                            DropArea {
                                id: colDrop
                                anchors.fill: parent
                                keys: ["fontbook/family"]
                                enabled: row.modelData.collection !== undefined
                                onDropped: (drop) => {
                                    sidebar.window.dropFamilyOnCollection(sidebar.window.dragFamily, row.modelData.collection);
                                    drop.accept();
                                }
                            }
                            Glyph {
                                anchors.left: parent.left
                                anchors.leftMargin: 29 - width / 2
                                anchors.verticalCenter: parent.verticalCenter
                                name: row.modelData.badge !== undefined ? "badge" : row.modelData.glyph
                                size: 19
                                color: row.accentPill ? "#ffffff"
                                    : !sidebar.window.looksActive ? Look.sidebarTextInactive
                                    : row.accentIcon ? Theme.accent.bg
                                    : (Look.dark ? "#9e9c9b" : "#6b6b6b")
                            }
                            Text {
                                visible: row.modelData.badge !== undefined
                                anchors.left: parent.left
                                anchors.leftMargin: 29 - width / 2
                                width: 19
                                anchors.verticalCenter: parent.verticalCenter
                                horizontalAlignment: Text.AlignHCenter
                                text: row.modelData.badge ?? ""
                                font.family: Theme.uiFont
                                font.pixelSize: 8
                                font.weight: 700
                                renderType: Text.NativeRendering
                                font.variableAxes: ({ "opsz": 8 })
                                color: row.accentPill ? "#ffffff" : (sidebar.window.looksActive ? (Look.dark ? "#9e9c9b" : "#6b6b6b") : Look.sidebarTextInactive)
                            }
                            Label {
                                visible: !row.renaming
                                anchors.left: parent.left
                                anchors.leftMargin: Look.sidebarTextX
                                anchors.right: parent.right
                                anchors.rightMargin: 14
                                horizontalAlignment: Text.AlignLeft
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.verticalCenterOffset: 0.5
                                elide: Text.ElideRight
                                text: (row.modelData.collection === undefined && row.modelData.smartId === undefined)
                                    ? qsTr(row.modelData.title)
                                    : row.modelData.title
                                weight: row.chosen ? 700 : 500
                                color: row.ink
                            }
                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onPressed: (mouse) => {
                                    sidebar.window.go(row.modelData.key);
                                    if (mouse.button === Qt.RightButton && row.modelData.collection !== undefined) {
                                        menu.collection = row.modelData.collection;
                                        menu.open();
                                    } else if (mouse.button === Qt.RightButton && row.modelData.smartId !== undefined) {
                                        smartMenu.smartId = row.modelData.smartId;
                                        smartMenu.smartName = row.modelData.title;
                                        smartMenu.open();
                                    }
                                }
                                onDoubleClicked: {
                                    if (row.modelData.collection !== undefined)
                                        sidebar.window.renaming = row.modelData.collection;
                                    else if (row.modelData.smartId !== undefined)
                                        sidebar.window.editSmartCollection(row.modelData.smartId);
                                }
                            }
                            // The collection's name, being typed.
                            Rectangle {
                                visible: row.renaming
                                x: Look.sidebarTextX - 5
                                width: parent.width - x - 14
                                height: 22
                                anchors.verticalCenter: parent.verticalCenter
                                radius: 5
                                color: Look.dark ? "#181818" : "#ffffff"
                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: -2.5
                                    radius: 7.5
                                    color: "transparent"
                                    border.width: 2.5
                                    border.color: Theme.accentName === "blue" ? (Look.dark ? "#2c6f9d" : "#97b7fb") : Qt.alpha(Theme.accent.bg, Look.dark ? 0.55 : 0.42)
                                }
                                TextInput {
                                    id: nameField
                                    x: 5
                                    width: parent.width - 10
                                    anchors.verticalCenter: parent.verticalCenter
                                    clip: true
                                    font.family: Theme.uiFont
                                    font.pixelSize: Theme.text.body.size
                                    color: Theme.color.label.primary
                                    selectionColor: Theme.textHighlight
                                    selectedTextColor: Theme.color.label.primary
                                    renderType: Text.NativeRendering
                                    selectByMouse: true
                                    onVisibleChanged: {
                                        if (visible) {
                                            text = row.modelData.collection;
                                            forceActiveFocus();
                                            selectAll();
                                        }
                                    }
                                    onAccepted: sidebar.window.finishRenaming(row.modelData.collection, text)
                                    onActiveFocusChanged: if (!activeFocus && row.renaming) sidebar.window.finishRenaming(row.modelData.collection, text)
                                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sidebar.window.finishRenaming(row.modelData.collection, row.modelData.collection); }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Platform.Menu {
        id: menu
        property string collection
        onAboutToShow: sidebar.window.menusOpen += 1
        onAboutToHide: sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
        readonly property bool hasFonts: collection !== "" && sidebar.window.familiesInSection("collection:" + collection).length > 0
        readonly property bool allDisabled: collection !== "" && sidebar.window.collectionAllDisabled(collection)

        Platform.MenuItem {
            enabled: menu.hasFonts
            text: (menu.allDisabled ? qsTr("Activate “%1”") : qsTr("Deactivate “%1”")).arg(String(menu.collection ?? "").replace(/&/g, "&&"))
            onTriggered: sidebar.window.setCollectionActive(menu.collection, menu.allDisabled)
        }
        Platform.MenuItem {
            enabled: menu.hasFonts
            text: qsTr("Validate “%1”…").arg(String(menu.collection ?? "").replace(/&/g, "&&"))
            onTriggered: sidebar.window.validateSection("collection:" + menu.collection)
        }
        Platform.MenuItem {
            enabled: menu.hasFonts
            text: qsTr("Export “%1”…").arg(String(menu.collection ?? "").replace(/&/g, "&&"))
            onTriggered: sidebar.window.exportSection("collection:" + menu.collection, menu.collection)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Rename “%1”").arg(String(menu.collection ?? "").replace(/&/g, "&&")); onTriggered: sidebar.window.renaming = menu.collection }
        Platform.MenuItem { text: qsTr("Delete “%1”").arg(String(menu.collection ?? "").replace(/&/g, "&&")); onTriggered: sidebar.window.deleteCollection(menu.collection) }
    }
    Platform.Menu {
        id: smartMenu
        property string smartId
        property string smartName
        onAboutToShow: sidebar.window.menusOpen += 1
        onAboutToHide: sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
        readonly property bool hasFonts: smartId !== "" && sidebar.window.familiesInSection("smart:" + smartId).length > 0

        Platform.MenuItem {
            enabled: smartMenu.hasFonts
            text: qsTr("Validate “%1”…").arg(String(smartMenu.smartName ?? "").replace(/&/g, "&&"))
            onTriggered: sidebar.window.validateSection("smart:" + smartMenu.smartId)
        }
        Platform.MenuItem {
            enabled: smartMenu.hasFonts
            text: qsTr("Export “%1”…").arg(String(smartMenu.smartName ?? "").replace(/&/g, "&&"))
            onTriggered: sidebar.window.exportSection("smart:" + smartMenu.smartId, smartMenu.smartName)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Edit “%1”…").arg(String(smartMenu.smartName ?? "").replace(/&/g, "&&")); onTriggered: sidebar.window.editSmartCollection(smartMenu.smartId) }
        Platform.MenuItem { text: qsTr("Delete “%1”").arg(String(smartMenu.smartName ?? "").replace(/&/g, "&&")); onTriggered: sidebar.window.deleteSmartCollection(smartMenu.smartId) }
    }
}
