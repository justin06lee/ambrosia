import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import FontBook
import "fontbook.mjs" as Book

// The toolbar, 52 tall, as Font Book's: the lights and the sidebar's
// button over the sidebar; the place's name with how many typefaces it
// holds; from the right the search, the size slider with the info button,
// and the views. On a typeface's page: a button back, its name, its
// styles' pop-up, and the page's two views.
Item {
    id: toolbar

    required property var window
    property alias search: field
    readonly property bool page: window.opened !== ""
    // Where the part over the views begins.
    readonly property real start: window.sidebarShown ? Look.sidebarWidth : 0
    readonly property real backMargin: Math.max(start + 8, Look.sidebarButtonX + Look.control + 8)
    readonly property real titleX: back.visible ? backMargin + Look.control + 12 : Math.max(start + Look.titleAfterSidebar, Look.sidebarButtonX + Look.control + 12)
    readonly property bool roomy: width - titleX - tools.fixed - Look.searchWidth - Look.edge >= 120

    height: Look.toolbar

    TrafficLights {
        anchors.left: parent.left
        anchors.leftMargin: Look.lightsX
        y: Look.lightsY
        window: toolbar.window
    }
    // Floating circular Liquid Glass sidebar toggle capsule (matching macOS 26 Font Book).
    Capsule {
        anchors.left: parent.left
        anchors.leftMargin: Look.sidebarButtonX
        y: (Look.toolbar - Look.control) / 2
        width: Look.control
        faceColor: Look.dark ? Look.capsule : "#f8f8f8"
        ToolButton {
            window: toolbar.window
            glyph: "sidebar"
            glyphSize: 20.5
            onClicked: toolbar.window.sidebarShown = !toolbar.window.sidebarShown
        }
    }
    Capsule {
        id: back
        visible: toolbar.page
        anchors.left: parent.left
        anchors.leftMargin: toolbar.backMargin
        y: (Look.toolbar - Look.control) / 2
        width: Look.control
        ToolButton {
            window: toolbar.window
            glyph: "chevronLeft"
            glyphSize: 18
            onClicked: toolbar.window.back()
        }
    }

    Rectangle {
        visible: toolbar.window.view === "list" && !toolbar.page
        anchors.left: parent.left
        anchors.leftMargin: toolbar.start
        anchors.right: parent.right
        y: Look.toolbar - 0.5
        height: 0.5
        color: Look.hairline
    }

    Label {
        id: title
        anchors.left: parent.left
        anchors.leftMargin: toolbar.titleX
        anchors.right: tools.left
        anchors.rightMargin: 12
        horizontalAlignment: Text.AlignLeft
        y: Theme.hasArabicScript(text) ? 9 : 11.5
        visible: width >= 60
        elide: Text.ElideRight
        text: toolbar.page ? toolbar.window.opened : qsTr(Book.sectionTitle(toolbar.window.section, Library.languages, toolbar.window.smartCollections))
        style: Theme.text.headline
        weight: 700
        color: toolbar.window.looksActive ? Look.title : Look.titleInactive
    }
    Label {
        visible: title.visible
        anchors.left: title.left
        anchors.right: title.right
        horizontalAlignment: Text.AlignLeft
        y: Theme.hasArabicScript(title.text) ? 31 : 27.5
        elide: Text.ElideRight
        text: toolbar.page
            ? (toolbar.window?.formatStyles ? toolbar.window.formatStyles(toolbar.window.openedFamily?.styles.length ?? 0) : Book.stylesText(toolbar.window.openedFamily?.styles.length ?? 0))
            : (toolbar.window?.formatTypefaces ? toolbar.window.formatTypefaces(toolbar.window.listedFamilies.length) : Book.typefacesText(toolbar.window.listedFamilies.length))
        font.pixelSize: 11
        weight: 500
        color: toolbar.window.looksActive ? Look.subtitle : Look.titleInactive
    }

    Row {
        id: tools
        // What stands before the search field, gaps and all.
        readonly property real fixed: Look.sizeWidth + views.width + 2 * Look.gap + (filterButton.visible ? Look.control + Look.gap : 0) + (styles.visible ? styles.width + Look.gap : 0)
        anchors.right: parent.right
        anchors.rightMargin: Look.edge
        y: (Look.toolbar - Look.control) / 2
        spacing: Look.gap

        // Filter circular button (macOS 26 Font Book, left of view switcher).
        Capsule {
            id: filterButton
            visible: !toolbar.page && toolbar.width >= 680
            width: Look.control
            Item { id: filterUnder; y: Look.control + 4; width: 1; height: 1 }
            ToolButton {
                window: toolbar.window
                glyph: "filter"
                glyphSize: 21.5
                onClicked: filterMenu.open(filterUnder)
            }
        }

        // The page's styles: the one shown, and a menu of them all.
        Capsule {
            id: styles
            visible: toolbar.page
            width: Look.stylesWidth
            Item {
                id: stylesBtn
                width: Look.stylesWidth
                height: Look.control
                activeFocusOnTab: toolbar.page
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Font Style")
                Keys.onSpacePressed: (event) => { stylesMenu.open(stylesUnder); event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } stylesMenu.open(stylesUnder); event.accepted = true; }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } stylesMenu.open(stylesUnder); event.accepted = true; }
                Keys.onDownPressed: (event) => { stylesMenu.open(stylesUnder); event.accepted = true; }
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 6
                    height: 28
                    radius: 14
                    color: Look.pressed
                    visible: stylesArea.pressed
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 6
                    height: 28
                    radius: 14
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.accent.bg
                    visible: stylesBtn.activeFocus
                }
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.right: parent.right
                    anchors.rightMargin: 24
                    horizontalAlignment: Text.AlignLeft
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: toolbar.window.openedFamily?.styles[toolbar.window.openedStyle]?.name ?? ""
                    font.weight: 500
                    color: toolbar.window.looksActive ? Look.glyph : Look.glyphInactive
                }
                Glyph {
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevronUpDown"
                    size: 13
                    color: toolbar.window.looksActive ? Look.glyph : Look.glyphInactive
                }
                // The menu drops under the capsule: over it, a style far
                // down the list would leave the menu scrolled (it can't
                // reach above the window on Wayland).
                Item { id: stylesUnder; y: Look.control + 4; width: 1; height: 1 }
                MouseArea {
                    id: stylesArea
                    anchors.fill: parent
                    onClicked: stylesMenu.open(stylesUnder)
                }
            }
        }
        Segments {
            id: views
            window: toolbar.window
            items: toolbar.page ? [{ key: "specimen", glyph: "viewSpecimen" }, { key: "samples", glyph: "viewSamples" }]
                                : [{ key: "grid", glyph: "viewGrid" }, { key: "samples", glyph: "viewSamples" }, { key: "list", glyph: "viewList" }]
            current: toolbar.page ? toolbar.window.pageMode : toolbar.window.view
            onChosen: (key) => {
                if (toolbar.page)
                    toolbar.window.pageMode = key;
                else
                    toolbar.window.view = key;
                toolbar.window.takeKeys();
            }
        }
        Capsule {
            width: Look.sizeWidth
            SizeSlider {
                window: toolbar.window
                value: toolbar.window.size
                onMoved: (value) => toolbar.window.setSize(value)
            }
            Item {
                id: infoBtn
                width: Look.sizeWidth - 117
                height: Look.control
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: toolbar.window.infoShown ? qsTr("Hide Font Info") : qsTr("Show Font Info")
                Accessible.checked: toolbar.window.infoShown
                Keys.onSpacePressed: (event) => { toolbar.window.infoShown = !toolbar.window.infoShown; event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } toolbar.window.infoShown = !toolbar.window.infoShown; event.accepted = true; }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } toolbar.window.infoShown = !toolbar.window.infoShown; event.accepted = true; }
                Rectangle {
                    anchors.centerIn: parent
                    width: 28
                    height: 28
                    radius: 14
                    color: toolbar.window.infoShown
                        ? (toolbar.window.looksActive ? Theme.accent.bg : Look.segmentChosen)
                        : Look.pressed
                    visible: toolbar.window.infoShown || infoArea.pressed
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 28
                    height: 28
                    radius: 14
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.accent.bg
                    visible: infoBtn.activeFocus
                }
                Glyph {
                    anchors.centerIn: parent
                    name: "info"
                    size: 21.5
                    color: toolbar.window.infoShown && toolbar.window.looksActive
                        ? Theme.accent.fg
                        : (toolbar.window.looksActive ? Look.glyph : Look.glyphInactive)
                }
                MouseArea {
                    id: infoArea
                    anchors.fill: parent
                    onClicked: toolbar.window.infoShown = !toolbar.window.infoShown
                }
            }
        }
        SearchField {
            id: field
            window: toolbar.window
            // A typeface's page has only the round button, as a Mac's.
            collapsed: (toolbar.page || !toolbar.roomy) && !editing && text === ""
            width: collapsed ? Look.control : Math.min(Look.searchWidth, Math.max(88, toolbar.width - toolbar.titleX - tools.fixed - Look.edge - 12))
            onDismissed: toolbar.window.takeKeys()
            onNext: toolbar.window.takeKeys()
        }
    }

    Platform.Menu {
        id: filterMenu
        onAboutToShow: if (toolbar.window && toolbar.window.menusOpen !== undefined) toolbar.window.menusOpen++
        onAboutToHide: if (toolbar.window && toolbar.window.menusOpen !== undefined) toolbar.window.menusOpen = Math.max(0, toolbar.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("All Fonts"); onTriggered: toolbar.window.section = "all" }
        Platform.MenuItem { text: qsTr("My Fonts"); onTriggered: toolbar.window.section = "user" }
        Platform.MenuItem { text: qsTr("Fixed Width"); onTriggered: toolbar.window.section = "fixed" }
    }
    Platform.Menu {
        id: stylesMenu
        onAboutToShow: if (toolbar.window && toolbar.window.menusOpen !== undefined) toolbar.window.menusOpen++
        onAboutToHide: if (toolbar.window && toolbar.window.menusOpen !== undefined) toolbar.window.menusOpen = Math.max(0, toolbar.window.menusOpen - 1)
        Instantiator {
            model: toolbar.window.openedFamily?.styles ?? []
            delegate: Platform.MenuItem {
                required property var modelData
                required property int index
                text: String(modelData.name ?? "").replace(/&/g, "&&")
                checkable: true
                checked: index === toolbar.window.openedStyle
                onTriggered: toolbar.window.openedStyle = index
            }
            onObjectAdded: (index, object) => stylesMenu.insertItem(index, object)
            onObjectRemoved: (index, object) => stylesMenu.removeItem(object)
        }
    }
}
