import QtQuick
import Qt.labs.platform as Platform
import Ambrosia

// Finder's toolbar: back and forward, the folder's name, then on the right
// the view switcher, Group, Share/Tags/More and Search, each a glass capsule.
// While searching, the search button is a field and the rest close up as
// Finder's do: the views behind one button, Tags and More behind ».
Item {
    id: toolbar

    required property var finder // the FinderWindow
    readonly property bool isPanel: finder.isPanel === true
    readonly property bool compact: finder.searchOpen
    function focusSearch() {
        if (isPanel) {
            panelSearchInput.forceActiveFocus();
            return;
        }
        if (search.item && search.item.focusField)
            search.item.focusField();
    }

    height: isPanel ? 64 : Finder.control + Finder.toolbarTop

    TapHandler {
        enabled: !toolbar.isPanel
        onDoubleTapped: App.titleBarDoubleClick(toolbar.finder)
    }

    // macOS 26 Open & Save panel compact toolbar: <|> nav, View pop-up, Group pop-up,
    // Location ancestry pop-up with blue folder icon, and always-visible Search field.
    Item {
        id: panelBar
        visible: toolbar.isPanel
        anchors.fill: parent

        readonly property color btnFill: Theme.dark ? "#393837" : "#efefef"
        readonly property color btnHover: Theme.dark ? "#454443" : "#e4e4e4"
        readonly property color btnRule: Theme.dark ? "#535250" : "#d4d4d4"
        readonly property color btnInk: Theme.dark ? "#e4e3e3" : "#282828"

        Rectangle {
            y: parent.height - 1
            width: parent.width
            height: 1
            color: Theme.dark ? "#464443" : "#e8e8e8"
        }

        // < | > nav pill (46×24, r=6)
        readonly property real leftClusterW: 20 + pNav.width + 8 + pView.width + 8 + pGroup.width
        Rectangle {
            id: pNav
            anchors { left: parent.left; leftMargin: 20 }
            y: 20
            width: 46
            height: 24
            radius: 6
            color: panelBar.btnFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.24)

            Item {
                id: pBackBtn
                anchors.left: parent.left
                width: 23; height: 24
                opacity: toolbar.finder.canGoBack ? 1 : 0.35
                activeFocusOnTab: toolbar.finder.canGoBack
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Back")
                Keys.onSpacePressed: (event) => { if (toolbar.finder.canGoBack) { toolbar.finder.back(); event.accepted = true; } }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (toolbar.finder.canGoBack) { toolbar.finder.back(); event.accepted = true; } }
                Rectangle {
                    visible: pBackBtn.activeFocus
                    anchors.fill: parent; radius: 6; color: "transparent"; border.width: 2; border.color: Theme.accent.bg
                }
                Glyph {
                    anchors.centerIn: parent; name: "back"; size: 15; color: panelBar.btnInk
                }
                MouseArea { anchors.fill: parent; enabled: toolbar.finder.canGoBack; onClicked: toolbar.finder.back() }
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 5; width: 0.5; height: 14
                color: panelBar.btnRule
            }
            Item {
                id: pFwdBtn
                anchors.right: parent.right
                width: 23; height: 24
                opacity: toolbar.finder.canGoForward ? 1 : 0.35
                activeFocusOnTab: toolbar.finder.canGoForward
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Forward")
                Keys.onSpacePressed: (event) => { if (toolbar.finder.canGoForward) { toolbar.finder.forward(); event.accepted = true; } }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (toolbar.finder.canGoForward) { toolbar.finder.forward(); event.accepted = true; } }
                Rectangle {
                    visible: pFwdBtn.activeFocus
                    anchors.fill: parent; radius: 6; color: "transparent"; border.width: 2; border.color: Theme.accent.bg
                }
                Glyph {
                    anchors.centerIn: parent; name: "forward"; size: 15; color: panelBar.btnInk
                }
                MouseArea { anchors.fill: parent; enabled: toolbar.finder.canGoForward; onClicked: toolbar.finder.forward() }
            }
        }

        // View pop-up (65.5×24, r=6)
        Rectangle {
            id: pView
            anchors { left: pNav.right; leftMargin: 8 }
            y: 20
            width: 65.5
            height: 24
            radius: 6
            color: pViewMouse.containsMouse ? panelBar.btnHover : panelBar.btnFill
            border.width: pView.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
            border.color: pView.activeFocus ? Theme.accent.bg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.24))
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("View")
            Keys.onSpacePressed: (event) => { pViewMenu.openOver(pView); event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } pViewMenu.openOver(pView); event.accepted = true; }
            Keys.onDownPressed: (event) => { pViewMenu.openOver(pView); event.accepted = true; }

            Glyph {
                anchors { left: parent.left; leftMargin: 15; verticalCenter: parent.verticalCenter }
                name: toolbar.views.find(v => v.value === toolbar.finder.view)?.glyph ?? "viewList"
                size: 16
                color: panelBar.btnInk
            }
            Glyph {
                anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                name: "chevronDown"
                size: 11
                color: panelBar.btnInk
            }
            MouseArea {
                id: pViewMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: pViewMenu.openOver(pView)
            }
            PopupMenu {
                id: pViewMenu
                items: toolbar.views
                current: toolbar.finder.view
                onChosen: (value) => toolbar.finder.view = value
            }
        }

        // Group / Sort pop-up (64.5×24, r=6)
        Rectangle {
            id: pGroup
            anchors { left: pView.right; leftMargin: 8 }
            y: 20
            width: 64.5
            height: 24
            radius: 6
            color: pGroupMouse.containsMouse ? panelBar.btnHover : panelBar.btnFill
            border.width: pGroup.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
            border.color: pGroup.activeFocus ? Theme.accent.bg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.24))
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Sort")
            Keys.onSpacePressed: (event) => { pSortMenu.openOver(pGroup); event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } pSortMenu.openOver(pGroup); event.accepted = true; }
            Keys.onDownPressed: (event) => { pSortMenu.openOver(pGroup); event.accepted = true; }

            Glyph {
                anchors { left: parent.left; leftMargin: 15; verticalCenter: parent.verticalCenter }
                name: "group"
                size: 16
                weight: 1.35
                color: panelBar.btnInk
            }
            Glyph {
                anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                name: "chevronDown"
                size: 11
                color: panelBar.btnInk
            }
            MouseArea {
                id: pGroupMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: pSortMenu.openOver(pGroup)
            }
            PopupMenu {
                id: pSortMenu
                items: [
                    { value: "name", text: qsTr("Name") },
                    { value: "date", text: qsTr("Date Modified") },
                    { value: "size", text: qsTr("Size") },
                    { value: "kind", text: qsTr("Kind") },
                ]
                current: toolbar.finder.sortKey ?? "name"
                onChosen: (value) => { if (toolbar.finder.sortBy) toolbar.finder.sortBy(value); }
            }
        }

        // Location pop-up button ([ 📁 <folder> ↕ ], height 24, r=6) + Save collapse button (^)
        // Anchored cleanly between pGroup and pSearch so LTR and RTL mirror symmetrically.
        readonly property bool showCollapse: toolbar.finder.panelKind === "save"
        Item {
            id: pLocSlot
            anchors { left: pGroup.right; right: pSearch.left; top: parent.top; bottom: parent.bottom }

            Row {
                anchors.centerIn: parent
                spacing: 8

                Rectangle {
                    id: pLoc
                    width: Math.max(120, Math.min(panelBar.showCollapse ? 198 : 230, pLocSlot.width - (panelBar.showCollapse ? 32 : 0) - 24))
                    height: 24
                    radius: 6
                    color: pLocMouse.containsMouse ? panelBar.btnHover : panelBar.btnFill
                    border.width: pLoc.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
                    border.color: pLoc.activeFocus ? Theme.accent.bg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.24))
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: toolbar.finder.placeName
                    function openLocationPopup() {
                        const raw = toolbar.finder.url.toString();
                        if (!raw.startsWith("file://")) return;
                        let dec = raw.slice(7);
                        try { dec = decodeURIComponent(dec); } catch (e) {}
                        const encodeUrl = (p) => "file://" + p.split("/").map(encodeURIComponent).join("/");
                        const path = dec.replace(/\/+$/, "") || "/";
                        const parts = path === "/" ? [] : path.split("/").filter(s => s.length > 0);
                        const list = [];
                        for (let i = parts.length; i >= 1; i--) {
                            const sub = "/" + parts.slice(0, i).join("/");
                            list.push({ value: encodeUrl(sub), text: parts[i - 1] });
                        }
                        list.push({ value: "file:///", text: "/" });
                        pLocMenu.items = list;
                        pLocMenu.current = path === "/" ? "file:///" : encodeUrl(path);
                        pLocMenu.openOver(pLoc);
                    }
                    Keys.onSpacePressed: (event) => { openLocationPopup(); event.accepted = true; }
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } openLocationPopup(); event.accepted = true; }
                    Keys.onDownPressed: (event) => { openLocationPopup(); event.accepted = true; }

                    // Two-tone macOS cyan folder icon with top paper highlight (14×12 pt, 13.5 inset matching macOS 27.3)
                    Item {
                        anchors { left: parent.left; leftMargin: 13.5; verticalCenter: parent.verticalCenter }
                        width: 14
                        height: 12
                        Rectangle {
                            x: 0; y: 0; width: 5.5; height: 4; radius: 1.5
                            color: "#69c6f0"
                        }
                        Rectangle {
                            x: 1; y: 1.5; width: 12; height: 2.5; radius: 0.75
                            color: "#ffffff"
                        }
                        Rectangle {
                            x: 0; y: 2.5; width: 14; height: 9.5; radius: 2
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "#78d1f7" }
                                GradientStop { position: 1.0; color: "#4fb4e6" }
                            }
                        }
                    }
                    Label {
                        anchors { left: parent.left; leftMargin: 31.5; right: parent.right; rightMargin: 24; verticalCenter: parent.verticalCenter; verticalCenterOffset: 0.5 }
                        horizontalAlignment: Text.AlignLeft
                        font.weight: 400
                        text: toolbar.finder.placeName
                        elide: Text.ElideRight
                        color: panelBar.btnInk
                    }
                    Glyph {
                        anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        name: "chevronUpDown"
                        size: 14
                        color: panelBar.btnInk
                    }
                    MouseArea {
                        id: pLocMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: pLoc.openLocationPopup()
                    }
                    PopupMenu {
                        id: pLocMenu
                        onChosen: (value) => toolbar.finder.go(Qt.url(value))
                    }
                }

                // Expanded Save panel collapse button (^), 24×24 pt beside location popup (macOS 27.3)
                Rectangle {
                    id: pCollapse
                    visible: panelBar.showCollapse
                    width: 24
                    height: 24
                    radius: 6
                    color: pCollapseMouse.containsMouse ? panelBar.btnHover : panelBar.btnFill
                    border.width: pCollapse.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
                    border.color: pCollapse.activeFocus ? Theme.accent.bg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.24))
                    activeFocusOnTab: panelBar.showCollapse
                    Accessible.role: Accessible.Button
                    Accessible.name: toolbar.finder.panelCollapsed ? qsTr("Show browser") : qsTr("Hide browser")
                    Keys.onSpacePressed: (event) => { if (toolbar.finder.togglePanelCollapsed) toolbar.finder.togglePanelCollapsed(); event.accepted = true; }
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (toolbar.finder.togglePanelCollapsed) toolbar.finder.togglePanelCollapsed(); event.accepted = true; }
                    Glyph {
                        anchors.centerIn: parent
                        name: toolbar.finder.panelCollapsed ? "chevronDown" : "sortUp"
                        size: 13
                        color: panelBar.btnInk
                    }
                    MouseArea {
                        id: pCollapseMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: { if (toolbar.finder.togglePanelCollapsed) toolbar.finder.togglePanelCollapsed(); }
                    }
                }
            }
        }

        // Always-visible compact Search field (w=194, h=26.5, r=6.5, rightMargin=19 matching macOS 27.3)
        Rectangle {
            id: pSearch
            anchors { right: parent.right; rightMargin: 19 }
            y: 18.5
            width: Math.max(120, Math.min(194, parent.width - (panelBar.leftClusterW + 148)))
            height: 26.5
            radius: 6.5
            color: Theme.dark ? "#191818" : "#ffffff"
            border.width: 1
            border.color: panelSearchInput.activeFocus ? "transparent"
                : ((Theme.increaseContrast || Theme.showBorders)
                    ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.34) : Qt.rgba(0, 0, 0, 0.30))
                    : (Theme.dark ? "#32312f" : "#eeeeee"))

            Rectangle {
                visible: panelSearchInput.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: parent.radius + 3
                color: "transparent"
                border.width: 3
                border.color: Theme.accentName === "blue" ? (Theme.dark ? "#296c99" : "#97b7fb") : Finder.focusRing
            }

            Glyph {
                anchors { left: parent.left; leftMargin: 8.5; verticalCenter: parent.verticalCenter }
                name: "search"
                size: 15
                color: Theme.dark ? "#929190" : "#8b8b8b"
            }
            TextInput {
                id: panelSearchInput
                anchors { left: parent.left; leftMargin: 26; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                horizontalAlignment: TextInput.AlignLeft
                clip: true
                font.family: Theme.uiFont
                font.pixelSize: Theme.text.body.size
                color: Theme.color.label.primary
                selectionColor: Theme.textHighlight
                selectedTextColor: Theme.color.label.primary
                selectByMouse: true
                renderType: Text.NativeRendering
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Search")
                onTextEdited: {
                    if (text !== "" && !toolbar.finder.searchOpen)
                        toolbar.finder.openSearch();
                    if (toolbar.finder.searchQuery !== undefined)
                        toolbar.finder.searchQuery = text;
                }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                    text = "";
                    if (toolbar.finder.searchQuery !== undefined) toolbar.finder.searchQuery = "";
                    if (toolbar.finder.closeSearch) toolbar.finder.closeSearch();
                }
                Keys.onPressed: (event) => {
                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                        text = "";
                        if (toolbar.finder.searchQuery !== undefined) toolbar.finder.searchQuery = "";
                        if (toolbar.finder.closeSearch) toolbar.finder.closeSearch();
                        event.accepted = true;
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; panelSearchMenu.open(); }
                }
                Platform.Menu {
                    id: panelSearchMenu
                    onAboutToShow: if (toolbar.finder && toolbar.finder.menusOpen !== undefined) toolbar.finder.menusOpen++
                    onAboutToHide: if (toolbar.finder && toolbar.finder.menusOpen !== undefined) toolbar.finder.menusOpen = Math.max(0, toolbar.finder.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Cut"); enabled: panelSearchInput.selectedText.length > 0; onTriggered: { panelSearchInput.cut(); if (toolbar.finder.searchQuery !== undefined) toolbar.finder.searchQuery = panelSearchInput.text; } }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: panelSearchInput.selectedText.length > 0; onTriggered: panelSearchInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: panelSearchInput.canPaste; onTriggered: { panelSearchInput.paste(); if (panelSearchInput.text !== "" && !toolbar.finder.searchOpen) toolbar.finder.openSearch(); if (toolbar.finder.searchQuery !== undefined) toolbar.finder.searchQuery = panelSearchInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: panelSearchInput.text.length > 0; onTriggered: panelSearchInput.selectAll() }
                    Platform.MenuItem { text: qsTr("Clear"); enabled: panelSearchInput.text.length > 0; onTriggered: { panelSearchInput.text = ""; if (toolbar.finder.searchQuery !== undefined) toolbar.finder.searchQuery = ""; } }
                }
                Label {
                    visible: panelSearchInput.text === ""
                    anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                    font.weight: 500
                    text: qsTr("Search")
                    color: Theme.dark ? "#949392" : "#808080"
                }
            }
        }

    }

    Capsule {
        id: nav
        visible: !toolbar.isPanel
        anchors.left: parent.left
        y: Finder.toolbarTop
        width: Finder.navWidth
        ToolButton {
            width: 36.25
            glyph: "back"
            label: qsTr("Back")
            glyphSize: 19
            pillWidth: 30
            enabled_: toolbar.finder.canGoBack
            onClicked: toolbar.finder.back()
        }
        Rectangle {
            width: 1
            height: 20
            anchors.verticalCenter: parent.verticalCenter
            color: Finder.separator
        }
        ToolButton {
            width: 36.25
            glyph: "forward"
            label: qsTr("Forward")
            glyphSize: 19
            pillWidth: 30
            enabled_: toolbar.finder.canGoForward
            onClicked: toolbar.finder.forward()
        }
    }

    // macOS Accessibility ▸ Display ▸ "Show window title icons" (always shown),
    // or hover-revealed over the title bar label (macOS 27 Finder behavior; 0 px at rest when unhovered).
    property bool titleHoverRevealed: false
    Timer {
        id: titleHoverTimer
        interval: Theme.reduceMotion ? 0 : 250
        onTriggered: toolbar.titleHoverRevealed = true
    }
    HoverHandler {
        id: titleProxyHover
        target: windowTitleLabel
        onHoveredChanged: {
            if (hovered) titleHoverTimer.restart();
            else { titleHoverTimer.stop(); if (!proxyIconHover.hovered) toolbar.titleHoverRevealed = false; }
        }
    }
    Glyph {
        id: windowTitleIcon
        visible: !toolbar.isPanel && (App.showWindowTitleIcons || toolbar.titleHoverRevealed)
        anchors.left: nav.right
        anchors.leftMargin: Finder.titleGap
        y: Finder.toolbarTop + (Finder.control - height) / 2
        name: "folder"
        size: 16
        color: Theme.accent.bg
        HoverHandler {
            id: proxyIconHover
            onHoveredChanged: if (!hovered && !titleProxyHover.hovered) toolbar.titleHoverRevealed = false
        }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: windowTitleLabel.openPathPopup()
        }
    }

    Label {
        id: windowTitleLabel
        visible: !toolbar.isPanel
        anchors.left: windowTitleIcon.visible ? windowTitleIcon.right : nav.right
        anchors.leftMargin: windowTitleIcon.visible ? 6 : Finder.titleGap
        anchors.right: toolbar.compact ? viewButton.left : viewSwitcher.left
        anchors.rightMargin: 8
        horizontalAlignment: Text.AlignLeft
        y: Finder.toolbarTop
        height: Finder.control
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        text: toolbar.finder.placeName
        style: Theme.text.title3
        font.weight: 600
        font.letterSpacing: Theme.trackingFor(15, text)
        color: toolbar.finder.looksActive ? Finder.toolbarTitleInk : Theme.color.label.tertiary

        function openPathPopup() {
            const raw = toolbar.finder.url.toString();
            if (!raw.startsWith("file://"))
                return;
            let dec = raw.slice(7);
            try { dec = decodeURIComponent(dec); } catch (e) {}
            const encodeUrl = (p) => "file://" + p.split("/").map(encodeURIComponent).join("/");
            const path = dec.replace(/\/+$/, "") || "/";
            const parts = path === "/" ? [] : path.split("/").filter(s => s.length > 0);
            const list = [];
            for (let i = parts.length; i >= 1; i--) {
                const sub = "/" + parts.slice(0, i).join("/");
                list.push({ value: encodeUrl(sub), text: parts[i - 1] });
            }
            list.push({ value: "file:///", text: "/" });
            titlePathMenu.items = list;
            titlePathMenu.current = path === "/" ? "file:///" : encodeUrl(path);
            titlePathMenu.openOver(windowTitleLabel);
        }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onPressed: (mouse) => {
                const cmd = (mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
                if (mouse.button === Qt.RightButton || cmd) {
                    windowTitleLabel.openPathPopup();
                    mouse.accepted = true;
                } else {
                    mouse.accepted = false;
                }
            }
        }
        PopupMenu {
            id: titlePathMenu
            onChosen: (value) => toolbar.finder.go(Qt.url(value))
        }
    }

    Capsule {
        id: viewSwitcher
        visible: !toolbar.isPanel && !toolbar.compact
        anchors.right: group.left
        anchors.rightMargin: Finder.capsuleGap
        y: Finder.toolbarTop
        padding: 2.5
        readonly property var items: [
            ["icon", "viewIcons", qsTr("as Icons")],
            ["list", "viewList", qsTr("as List")],
            ["column", "viewColumns", qsTr("as Columns")],
            ["gallery", "viewGallery", qsTr("as Gallery")]
        ]
        readonly property int selectedIndex: items.findIndex(v => v[0] === toolbar.finder.view)
        Repeater {
            model: viewSwitcher.items
            ToolButton {
                required property var modelData
                required property int index
                width: Finder.viewSegment
                glyph: modelData[1]
                label: modelData[2]
                selected: toolbar.finder.view === modelData[0]
                onClicked: toolbar.finder.view = modelData[0]

                // macOS 26 segmented view divider: shown between unselected neighbors only.
                Rectangle {
                    visible: parent.index > 0 && parent.index !== viewSwitcher.selectedIndex && (parent.index - 1) !== viewSwitcher.selectedIndex
                    anchors.left: parent.left
                    anchors.leftMargin: -0.5
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: 20
                    color: Finder.separator
                }
            }
        }
    }

    // The views, as one button while the toolbar is compact.
    readonly property var views: [
        { value: "icon", text: qsTr("as Icons"), glyph: "viewIcons" },
        { value: "list", text: qsTr("as List"), glyph: "viewList" },
        { value: "column", text: qsTr("as Columns"), glyph: "viewColumns" },
        { value: "gallery", text: qsTr("as Gallery"), glyph: "viewGallery" },
    ]
    Capsule {
        id: viewButton
        visible: !toolbar.isPanel && toolbar.compact
        anchors.right: group.left
        anchors.rightMargin: 17
        y: Finder.toolbarTop
        width: Finder.groupWidth
        ToolButton {
            width: 30
            glyph: toolbar.views.find(v => v.value === toolbar.finder.view)?.glyph ?? "viewList"
            label: qsTr("View")
            onClicked: viewMenu.openOver(viewButton)
        }
        Glyph {
            anchors.verticalCenter: parent.verticalCenter
            name: "chevronUpDown"
            size: 12
            color: Theme.color.label.primary
        }
        PopupMenu {
            id: viewMenu
            items: toolbar.views
            current: toolbar.finder.view
            onChosen: (value) => toolbar.finder.view = value
        }
    }

    Capsule {
        id: group
        visible: !toolbar.isPanel
        anchors.right: share.left
        anchors.rightMargin: toolbar.compact ? 15 : Finder.capsuleGap
        y: Finder.toolbarTop
        width: Finder.groupWidth
        ToolButton {
            width: 31
            glyph: "group"
            label: qsTr("Group")
            glyphSize: 21
            enabled_: !toolbar.finder.searching
            onClicked: groupMenu.openOver(group)
        }
        Glyph {
            anchors.verticalCenter: parent.verticalCenter
            name: "chevronDown"
            size: 12
            color: Theme.color.label.primary
        }
        PopupMenu {
            id: groupMenu
            items: [
                { value: "none", text: qsTr("None") },
                { value: "name", text: qsTr("Name") },
                { value: "kind", text: qsTr("Kind") },
                { value: "date", text: qsTr("Date Modified") },
                { value: "size", text: qsTr("Size") },
            ]
            current: toolbar.finder.model.groupBy
            onChosen: (value) => toolbar.finder.setGroupBy(value)
        }
    }

    Capsule {
        id: share
        visible: !toolbar.isPanel
        anchors.right: toolbar.compact ? overflow.left : search.left
        anchors.rightMargin: toolbar.compact ? 33 : Finder.searchGap
        y: Finder.toolbarTop
        padding: toolbar.compact ? 0 : 2
        ToolButton {
            id: shareButton
            glyph: "share"
            label: qsTr("Share")
            enabled_: toolbar.finder.hasSelection && toolbar.finder.local
            onClicked: {
                const at = shareButton.mapToItem(null, 0, shareButton.height + 6);
                toolbar.finder.shareMenu(at.x, at.y);
            }
        }
        ToolButton {
            id: tagButton
            visible: !toolbar.compact
            glyph: "tag"
            label: qsTr("Tags")
            enabled_: toolbar.finder.hasSelection && toolbar.finder.localItems
            onClicked: {
                const at = tagButton.mapToItem(null, 0, tagButton.height + 6);
                toolbar.finder.openTagEditor(at.x, at.y);
            }
        }
        ToolButton {
            id: moreButton
            visible: !toolbar.compact
            glyph: "more"
            label: qsTr("Actions")
            onClicked: {
                const at = moreButton.mapToItem(null, 0, moreButton.height + 6);
                toolbar.finder.contextMenu(toolbar.finder.hasSelection ? toolbar.finder.shownRow : -1, at.x, at.y);
            }
        }
    }

    // What doesn't fit beside the search field.
    Capsule {
        id: overflow
        visible: !toolbar.isPanel && toolbar.compact
        anchors.right: search.left
        anchors.rightMargin: 8
        y: Finder.toolbarTop
        width: Finder.control
        ToolButton {
            glyph: "overflow"
            label: qsTr("More")
            glyphSize: 18
            onClicked: overflowMenu.openOver(overflow)
        }
        PopupMenu {
            id: overflowMenu
            items: [
                { text: qsTr("Tags…"), value: "tags", enabled: toolbar.finder.hasSelection && toolbar.finder.localItems },
                { text: qsTr("Actions…"), value: "more", enabled: true },
            ]
            onChosen: (value) => {
                const at = overflow.mapToItem(null, 0, overflow.height + 6);
                if (value === "tags")
                    toolbar.finder.openTagEditor(at.x, at.y);
                else
                    toolbar.finder.contextMenu(toolbar.finder.hasSelection ? toolbar.finder.shownRow : -1, at.x, at.y);
            }
        }
    }

    Loader {
        id: search
        visible: !toolbar.isPanel
        active: !toolbar.isPanel
        anchors.right: parent.right
        anchors.rightMargin: Finder.toolbarTop
        y: Finder.toolbarTop
        width: toolbar.compact ? Finder.searchField : Finder.control
        height: Finder.control
        sourceComponent: toolbar.compact ? searchField : searchButton
    }
    Component {
        id: searchButton
        Capsule {
            ToolButton {
                glyph: "search"
                label: qsTr("Search")
                glyphSize: 21
                onClicked: toolbar.finder.openSearch()
            }
        }
    }
    Component {
        id: searchField
        SearchField {
            finder: toolbar.finder
            Component.onCompleted: focusField()
        }
    }
}
