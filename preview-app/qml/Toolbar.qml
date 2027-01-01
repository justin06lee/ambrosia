import QtQuick
import Ambrosia
import Preview

// The toolbar, 52 tall, matching macOS 26 Preview: traffic lights, sidebar
// pop-down capsule (pinned to the sidebar's right edge when shown), document
// title/subtitle, and right-aligned Liquid Glass tool capsules (Zoom,
// Highlight & Notes, Background/Rotate/AutoFill, Markup, Info+Share, and
// Search — collapsing overflow items behind >> on narrow windows).
Item {
    id: toolbar

    required property var window
    readonly property var view: window.view
    readonly property real side: window.sidebarShown ? Look.sidebarWidth : 0
    readonly property bool ready: view !== null && window.showsDocument
    property alias search: field
    property string activeHighlight: "yellow"

    readonly property real titleLeft: window.sidebarShown ? side + Look.titleAfterSidebar : Look.titleX
    readonly property bool searchWide: field.editing || field.text !== ""

    // Full un-overflowed tool strip width (including right margin).
    readonly property real actionWidth: toolbar.window.pdf ? Look.actionPdfWidth : Look.actionImgWidth
    readonly property real fullToolsWidth: Look.zoomWidth + Look.gap + Look.highlightWidth + Look.gap
        + actionWidth + Look.gap + Look.control + Look.gap + Look.infoShareWidth + Look.gap + Look.control + 8
    // Collapse Markup + Info/Share behind >> when the window is too narrow to
    // keep macOS 26's minimum title room (e.g. default 708 pt image window).
    readonly property bool overflowing: !searchWide && (width - titleLeft - fullToolsWidth) < 140

    height: Look.toolbar

    TrafficLights {
        anchors.left: parent.left
        anchors.leftMargin: Look.lightsX
        y: Look.lightsY
        window: toolbar.window
    }

    Capsule {
        id: sidebarButton
        anchors.left: parent.left
        anchors.leftMargin: toolbar.window.sidebarShown ? Look.sidebarWidth - 8 - width : Look.sidebarButtonX
        y: (Look.toolbar - Look.control) / 2
        width: Look.sidebarButtonWidth

        Item {
            id: sidebarBtn
            width: Look.sidebarButtonWidth
            height: Look.control
            activeFocusOnTab: toolbar.ready
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Sidebar")
            Keys.onSpacePressed: (event) => { if (toolbar.ready) { sidebarMenu.openUnder(sidebarButton); event.accepted = true; } }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (toolbar.ready) { sidebarMenu.openUnder(sidebarButton); event.accepted = true; } }
            Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (toolbar.ready) { sidebarMenu.openUnder(sidebarButton); event.accepted = true; } }
            Keys.onDownPressed: (event) => { if (toolbar.ready) { sidebarMenu.openUnder(sidebarButton); event.accepted = true; } }
            Rectangle {
                anchors.centerIn: parent
                width: parent.width - 6
                height: 28
                radius: height / 2
                color: Look.pressed
                visible: sidebarArea.pressed || sidebarMenu.visible
            }
            Rectangle {
                anchors.centerIn: parent
                width: parent.width - 6
                height: 28
                radius: height / 2
                color: "transparent"
                border.width: 2
                border.color: Theme.accent.bg
                visible: sidebarBtn.activeFocus && toolbar.ready
            }
            Glyph {
                anchors.left: parent.left
                anchors.leftMargin: 8.5
                anchors.verticalCenter: parent.verticalCenter
                name: "sidebar"
                size: 21
                color: !toolbar.ready ? Look.glyphOff : toolbar.window.looksActive ? Look.glyph : Look.glyphInactive
            }
            Glyph {
                anchors.left: parent.left
                anchors.leftMargin: 32.5
                anchors.verticalCenter: parent.verticalCenter
                name: "chevronDown"
                size: 11.5
                color: !toolbar.ready ? Look.glyphOff : toolbar.window.looksActive ? Look.glyph : Look.glyphInactive
            }
            MouseArea {
                id: sidebarArea
                anchors.fill: parent
                enabled: toolbar.ready
                onPressed: sidebarMenu.openUnder(sidebarButton)
            }
        }
    }
    PopupMenu {
        id: sidebarMenu
        items: [{ text: qsTr("Hide Sidebar"), value: "none" }, { text: qsTr("Thumbnails"), value: "thumbnails" }]
            .concat(toolbar.window.pdf ? [
                { text: qsTr("Table of Contents"), value: "outline", enabled: toolbar.window.doc.outline.length > 0 },
                { text: qsTr("Highlights and Notes"), value: "highlights" },
                { text: qsTr("Bookmarks"), value: "bookmarks" },
            ] : [])
            .concat([{ text: qsTr("Contact Sheet"), value: "contact" }])
        current: toolbar.window.sidebarMode
        onChosen: (value) => {
            if (value === "contact")
                toolbar.window.toggleContactSheet();
            else
                toolbar.window.sidebarMode = value;
        }
        onClosed: toolbar.window.takeKeys()
    }

    // macOS Accessibility ▸ Display ▸ "Show window title icons" (always shown),
    // or hover-revealed over the document title (macOS 27 Preview behavior; 0 px at rest when unhovered).
    property bool titleHoverRevealed: false
    Timer {
        id: titleHoverTimer
        interval: Theme.reduceMotion ? 0 : 250
        onTriggered: toolbar.titleHoverRevealed = true
    }
    HoverHandler {
        id: titleProxyHover
        target: title
        onHoveredChanged: {
            if (hovered) titleHoverTimer.restart();
            else { titleHoverTimer.stop(); if (!proxyIconHover.hovered) toolbar.titleHoverRevealed = false; }
        }
    }
    Item {
        id: titleProxyIcon
        visible: toolbar.window.showsDocument && ((typeof App !== "undefined" && App.showWindowTitleIcons) || toolbar.titleHoverRevealed)
        anchors.left: parent.left
        anchors.leftMargin: toolbar.titleLeft
        y: Math.round((Look.toolbar - height) / 2)
        width: 14
        height: 16
        opacity: toolbar.window.looksActive ? 1 : 0.5
        HoverHandler {
            id: proxyIconHover
            onHoveredChanged: if (!hovered && !titleProxyHover.hovered) toolbar.titleHoverRevealed = false
        }

        Rectangle {
            anchors.fill: parent
            radius: 2
            color: Look.dark ? "#e8e8e6" : "#ffffff"
            border.width: 0.75
            border.color: Look.dark ? "#9a9a98" : "#bdbdbd"
            Rectangle {
                anchors { top: parent.top; right: parent.right }
                width: 4; height: 4
                color: Look.dark ? "#bdbdbb" : "#e2e2e2"
            }
            Column {
                anchors.left: parent.left; anchors.leftMargin: 2.5; y: 5; spacing: 1.5
                Rectangle { width: 8; height: 1; color: "#9e9e9e" }
                Rectangle { width: 9; height: 1; color: "#9e9e9e" }
                Rectangle { width: 6; height: 1; color: "#9e9e9e" }
            }
        }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: (mouse) => {
                const cmd = (mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
                if (mouse.button === Qt.RightButton || cmd)
                    title.openPathPopup();
                else if (!toolbar.window.edited)
                    toolbar.window.openTitlePopover();
            }
        }
    }

    Label {
        id: title
        anchors.left: parent.left
        anchors.leftMargin: toolbar.titleLeft + (titleProxyIcon.visible ? 20 : 0)
        anchors.right: mainTools.left
        anchors.rightMargin: toolbar.overflowing ? 29 : 14
        y: subtitle.visible ? 13 : Math.round((Look.toolbar - height) / 2)
        horizontalAlignment: Text.AlignLeft
        elide: Text.ElideRight
        text: toolbar.window.name + (toolbar.window.edited ? qsTr(" — Edited") : "")
        font.pixelSize: 15
        font.weight: 600
        color: toolbar.window.looksActive ? Look.title : Look.titleInactive
        function openPathPopup() {
            const cur = toolbar.window.activeFile;
            if (!cur)
                return;
            const stripped = String(cur).replace(/^file:\/\//, "");
            let dec = stripped;
            try { dec = decodeURIComponent(stripped); } catch (e) {}
            const local = dec.replace(/\/+$/, "") || "/";
            const parts = local === "/" ? [] : local.split("/").filter(s => s.length > 0);
            const list = [];
            for (let i = parts.length; i >= 1; i--) {
                const sub = "/" + parts.slice(0, i).join("/");
                list.push({ value: sub, text: parts[i - 1] });
            }
            list.push({ value: "/", text: "/" });
            titlePathMenu.items = list;
            titlePathMenu.current = local;
            titlePathMenu.openUnder(title);
        }
        MouseArea {
            anchors.fill: parent
            enabled: toolbar.window.showsDocument
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: (mouse) => {
                const cmd = (mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
                if (mouse.button === Qt.RightButton || cmd) {
                    title.openPathPopup();
                } else if (!toolbar.window.edited) {
                    toolbar.window.openTitlePopover();
                }
            }
        }
        PopupMenu {
            id: titlePathMenu
            onChosen: (value) => App.reveal(Places.url(value))
            onClosed: toolbar.window.takeKeys()
        }
    }
    Label {
        id: subtitle
        visible: text !== ""
        anchors.left: title.left
        anchors.right: title.right
        y: 30
        horizontalAlignment: Text.AlignLeft
        elide: Text.ElideRight
        text: toolbar.window.subtitle
        style: Theme.text.footnote
        color: toolbar.window.looksActive ? Look.subtitle : Look.titleInactive
    }

    // Main tool capsules: right-aligned against Search on wide windows, or
    // positioned after the title reserve when overflowed into >>.
    Row {
        id: mainTools
        anchors.right: rightTools.left
        anchors.rightMargin: Look.gap
        y: (Look.toolbar - Look.control) / 2
        spacing: Look.gap

        // 1. Zoom Out | Actual Size (1) | Zoom In capsule (110 pt).
        Capsule {
            width: Look.zoomWidth
            Repeater {
                model: [
                    { glyph: "zoomOut", act: () => toolbar.view.zoomOut(), can: () => toolbar.view.zoom > toolbar.view.least + 1e-6 },
                    { glyph: "zoomActual", act: () => toolbar.view.actualSize(), can: () => Math.abs(toolbar.view.zoom - 1) > 0.01 },
                    { glyph: "zoomIn", act: () => toolbar.view.zoomIn(), can: () => toolbar.view.zoom < toolbar.view.most - 1e-6 },
                ]
                ToolButton {
                    required property var modelData
                    required property int index
                    window: toolbar.window
                    width: Look.zoomWidth / 3
                    glyph: modelData.glyph
                    glyphSize: 20.5
                    usable: toolbar.ready && modelData.can()
                    onClicked: modelData.act()

                    Rectangle {
                        visible: parent.index > 0
                        anchors.left: parent.left
                        anchors.leftMargin: -0.5
                        anchors.verticalCenter: parent.verticalCenter
                        width: 1
                        height: 20
                        color: Look.capsuleDivider
                    }
                }
            }
        }

        // 2. Highlight & Notes split capsule (75 pt; active on PDFs, dimmed on images).
        Capsule {
            id: highlightCapsule
            width: Look.highlightWidth
            ToolButton {
                window: toolbar.window
                width: 37.5
                glyph: "highlighter"
                glyphSize: 22
                usable: toolbar.ready && toolbar.window.pdf
                onClicked: {
                    if (toolbar.view && toolbar.view.selectedText && toolbar.view.selectedText.trim() !== "")
                        toolbar.view.highlightSelection(toolbar.activeHighlight);
                    else
                        highlightMenu.openUnder(highlightCapsule);
                }
            }
            Item {
                width: 37.5
                height: Look.control
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: -0.5
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: 20
                    color: Look.capsuleDivider
                }
                ToolButton {
                    window: toolbar.window
                    width: parent.width
                    glyph: "chevronDown"
                    glyphSize: 13.5
                    usable: toolbar.ready && toolbar.window.pdf
                    onClicked: highlightMenu.openUnder(highlightCapsule)
                }
            }
        }

        // 3. Action capsule: Remove Background + Rotate Left (+ Form Fill on PDFs).
        Capsule {
            width: toolbar.overflowing ? Look.actionImgWidth : toolbar.actionWidth
            ToolButton {
                window: toolbar.window
                width: 40
                glyph: "removeBg"
                glyphSize: 21
                usable: toolbar.ready && toolbar.window.editable
                onClicked: toolbar.view.removeBackground()
            }
            ToolButton {
                window: toolbar.window
                width: toolbar.window.pdf && !toolbar.overflowing ? 39.5 : 37.5
                glyph: "rotateLeft"
                glyphSize: 22
                usable: toolbar.ready
                onClicked: toolbar.view.rotate(-1)
            }
            ToolButton {
                visible: toolbar.window.pdf && !toolbar.overflowing
                window: toolbar.window
                width: 40
                glyph: "formFill"
                glyphSize: 22
                usable: false
            }
        }

        // 4. Markup circular button (36 pt; shown directly when not overflowing).
        Capsule {
            visible: !toolbar.overflowing
            width: Look.control
            ToolButton {
                window: toolbar.window
                glyph: "markup"
                glyphSize: 19.5
                usable: toolbar.ready && toolbar.window.canMarkup
                activeTint: toolbar.window.markupUp
                onClicked: toolbar.window.toggleMarkup()
                Rectangle {
                    z: -1
                    anchors.centerIn: parent
                    width: 30
                    height: 28
                    radius: 14
                    color: Theme.accent.bg
                    visible: toolbar.window.markupUp
                }
            }
        }

        // 5. Inspector (serif i) + Share shared capsule (74 pt; shown when not overflowing).
        Capsule {
            id: infoShareCapsule
            visible: !toolbar.overflowing
            width: Look.infoShareWidth
            ToolButton {
                window: toolbar.window
                width: 37
                glyph: "infoSerif"
                glyphSize: 20
                usable: toolbar.ready
                activeTint: toolbar.window.inspecting
                onClicked: toolbar.window.inspect()
                Rectangle {
                    z: -1
                    anchors.centerIn: parent
                    width: 30
                    height: 28
                    radius: 14
                    color: Theme.accent.bg
                    visible: toolbar.window.inspecting
                }
            }
            ToolButton {
                window: toolbar.window
                width: 37
                glyph: "share"
                glyphSize: 19.5
                usable: toolbar.ready
                onClicked: shareMenu.openUnder(infoShareCapsule)
            }
        }
    }

    // Right-pinned controls: >> Overflow (only when narrow) + Search circle/field.
    Row {
        id: rightTools
        anchors.right: parent.right
        anchors.rightMargin: 8
        y: (Look.toolbar - Look.control) / 2
        spacing: 8

        Capsule {
            id: overflowButton
            visible: toolbar.overflowing
            width: Look.control
            ToolButton {
                window: toolbar.window
                glyph: "overflow"
                glyphSize: 21.5
                usable: toolbar.ready
                onClicked: overflowMenu.openUnder(overflowButton)
            }
        }

        SearchField {
            id: field
            window: toolbar.window
            collapsed: !toolbar.searchWide
            enabled: toolbar.ready && toolbar.window.canFind
            width: collapsed ? Look.control : Math.min(Look.searchWidth, Math.max(160, toolbar.width - toolbar.titleLeft - 240))
            Behavior on width { NumberAnimation { duration: Theme.reduceMotion ? 0 : 160; easing.type: Easing.OutCubic } }
            note: toolbar.window.doc.matchCount > 0 ? (toolbar.view?.currentMatch ?? -1) + 1 + " of " + toolbar.window.doc.matchCount
                : toolbar.window.doc.searching || toolbar.window.doc.find === "" ? "" : "Not found"
            onNext: (direction) => toolbar.view.findNext(direction)
            onDismissed: toolbar.window.takeKeys()
        }
    }

    PopupMenu {
        id: highlightMenu
        items: [
            { text: qsTr("Yellow"), value: "yellow" },
            { text: qsTr("Green"), value: "green" },
            { text: qsTr("Blue"), value: "blue" },
            { text: qsTr("Pink"), value: "pink" },
            { text: qsTr("Purple"), value: "purple" },
            { text: qsTr("Underline"), value: "underline" },
            { text: qsTr("Strikethrough"), value: "strike" },
        ]
        current: toolbar.activeHighlight
        onChosen: (value) => {
            toolbar.activeHighlight = value;
            if (toolbar.view && toolbar.view.selectedText && toolbar.view.selectedText.trim() !== "")
                toolbar.view.highlightSelection(value);
        }
        onClosed: toolbar.window.takeKeys()
    }

    PopupMenu {
        id: shareMenu
        items: [
            { text: qsTr("Copy Path"), value: "copy" },
            { text: qsTr("Export…"), value: "export" },
            { text: qsTr("Print…"), value: "print" },
        ]
        onChosen: (value) => {
            if (value === "copy") {
                const cur = toolbar.window.files[toolbar.window.pdf ? 0 : toolbar.window.index] ?? "";
                App.copy(String(cur).replace(/^file:\/\//, ""));
            } else if (value === "export") {
                toolbar.window.exportAs(false);
            } else if (value === "print") {
                toolbar.window.printOut();
            }
        }
        onClosed: toolbar.window.takeKeys()
    }

    PopupMenu {
        id: overflowMenu
        items: [
            { text: toolbar.window.markupUp ? qsTr("Hide Markup Toolbar") : qsTr("Show Markup Toolbar"), value: "markup", enabled: toolbar.window.canMarkup },
            { text: qsTr("Show Inspector"), value: "inspect", enabled: toolbar.ready },
            { text: qsTr("Export…"), value: "export", enabled: toolbar.ready },
            { text: qsTr("Print…"), value: "print", enabled: toolbar.ready },
        ]
        onChosen: (value) => {
            if (value === "markup") toolbar.window.toggleMarkup();
            else if (value === "inspect") toolbar.window.inspect();
            else if (value === "export") toolbar.window.exportAs(false);
            else if (value === "print") toolbar.window.printOut();
        }
        onClosed: toolbar.window.takeKeys()
    }
}
