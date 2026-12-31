import QtQuick
import QtQuick.Controls.Basic as Controls
import Qt.labs.platform as Platform
import Ambrosia
import DiskUtility

// The sidebar, 256 wide, flush and as tall as the window: the volumes, or
// every disk with its volumes under it, beneath Internal, External and Disk
// Images (disks.mjs sidebar()). The chosen one stands on a rounded fill;
// one that isn't mounted is written dim; what can be ejected has the mark
// for it at its right.
Item {
    id: sidebar

    required property var window
    readonly property var parts: window.sections

    width: sidebar.window && sidebar.window.sidebarWidth !== undefined ? sidebar.window.sidebarWidth : Look.sidebarWidth

    // Where the row of this key is: how far down the list and how far in;
    // null when it isn't listed.
    function place(key) {
        let y = 0;
        for (const section of parts) {
            y += Look.sidebarRow;
            for (const entry of section.rows) {
                if (entry.key === key)
                    return { y: y, level: entry.level, name: entry.name };
                y += Look.sidebarRow;
            }
        }
        return null;
    }

    // Flush full-height sidebar matching macOS 26 Disk Utility.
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
        color: Look.hairline
    }
    // Drag inner edge to resize sidebar (macOS 27.3 NSSplitView divider).
    Item {
        anchors.right: parent.right
        anchors.rightMargin: -3
        width: 6
        height: parent.height
        z: 5
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.SplitHCursor
            property real startX: 0
            property real startW: Look.sidebarWidth
            onPressed: (mouse) => {
                startX = mapToItem(sidebar.parent, mouse.x, 0).x;
                startW = sidebar.width;
            }
            onPositionChanged: (mouse) => {
                if (!pressed || !sidebar.window || sidebar.window.sidebarWidth === undefined)
                    return;
                const curX = mapToItem(sidebar.parent, mouse.x, 0).x;
                const delta = sidebar.LayoutMirroring.enabled ? (startX - curX) : (curX - startX);
                const maxW = Math.min(Look.sidebarMaxWidth, Math.max(Look.sidebarMinWidth, (sidebar.parent ? sidebar.parent.width : Look.width) - 520));
                sidebar.window.sidebarWidth = Math.round(Math.max(Look.sidebarMinWidth, Math.min(maxW, startW + delta)));
            }
        }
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
        id: flick
        y: Look.sidebarTop
        width: parent.width
        height: parent.height - y
        contentHeight: column.height + 12
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: ScrollThumb {}

        // The name being changed, over its row: one field for the list,
        // which is built again whenever the disks are read.
        Loader {
            id: editor
            readonly property var at: sidebar.window.renaming === "" ? null : sidebar.place(sidebar.window.renaming)
            active: at !== null
            z: 1
            anchors.left: parent.left
            anchors.leftMargin: Look.sidebarTextX + (at?.level ?? 0) * Look.sidebarIndent - 5
            anchors.right: parent.right
            anchors.rightMargin: Look.sidebarInset + 4
            y: (at?.y ?? 0) + (Look.sidebarRow - 22) / 2
            height: 22
            // No longer listed (ejected while its name was typed).
            onAtChanged: if (at === null && sidebar.window.renaming !== "") sidebar.window.rename(sidebar.window.renaming, "")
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
                    x: 5
                    width: parent.width - 10
                    anchors.verticalCenter: parent.verticalCenter
                    clip: true
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: Look.sidebarText
                    selectionColor: Theme.textHighlight
                    selectedTextColor: Look.sidebarText
                    selectByMouse: true
                    renderType: Text.NativeRendering
                    Accessible.role: Accessible.EditableText
                    Accessible.name: "Volume name"
                    property bool done: false
                    property string key
                    function finish(keep) {
                        if (done)
                            return;
                        done = true;
                        sidebar.window.rename(key, keep ? text : "");
                    }
                    Component.onCompleted: {
                        // (The loader's own bindings may not have caught up.)
                        key = sidebar.window.renaming;
                        text = editor.at?.name ?? "";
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

        Column {
            id: column
            width: parent.width

            Repeater {
                model: sidebar.parts

                Column {
                    id: part
                    required property var modelData
                    width: column.width

                    Item {
                        width: parent.width
                        height: Look.sidebarRow
                        Label {
                            anchors.left: parent.left
                            anchors.leftMargin: 16
                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            horizontalAlignment: Text.AlignLeft
                            y: 22.5 - height / 2
                            text: qsTr(part.modelData.title)
                            font.pixelSize: 11
                            font.weight: 600
                            color: sidebar.window.looksActive ? Look.sidebarHeading : Look.sidebarHeadingInactive
                        }
                    }
                    Repeater {
                        model: part.modelData.rows

                        Item {
                            id: row
                            required property var modelData
                            readonly property bool chosen: sidebar.window.chosen === modelData.key
                            readonly property bool renaming: sidebar.window.renaming !== "" && sidebar.window.renaming === modelData.key
                            readonly property real indent: modelData.level * Look.sidebarIndent
                            readonly property bool activeChosen: row.chosen && sidebar.window.looksActive
                            readonly property color ink: activeChosen ? "#ffffff"
                                : modelData.dim
                                ? (sidebar.window.looksActive ? Look.sidebarDim : Look.sidebarDimInactive)
                                : (sidebar.window.looksActive ? Look.sidebarText : Look.sidebarTextInactive)
                            width: column.width
                            height: Look.sidebarRow

                            Rectangle {
                                visible: row.chosen
                                x: Look.sidebarInset
                                width: parent.width - Look.sidebarInset * 2
                                height: parent.height
                                radius: 10
                                color: sidebar.window.looksActive ? Look.sidebarChosen : Look.sidebarChosenInactive
                            }
                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                // A click on the name of what is chosen
                                // already changes the name, a moment
                                // later: two clicks don't.
                                property bool onName: false
                                onPressed: (mouse) => {
                                    onName = row.chosen && mouse.button === Qt.LeftButton && mouse.x >= name.x && mouse.x <= name.x + Math.min(name.width, name.implicitWidth);
                                    slow.stop();
                                    sidebar.window.choose(row.modelData.key);
                                    if (mouse.button === Qt.RightButton)
                                        menu.open();
                                }
                                onClicked: if (onName && sidebar.window.may.rename) slow.restart()
                                onDoubleClicked: slow.stop()
                                Timer {
                                    id: slow
                                    interval: 600
                                    onTriggered: if (row.chosen) sidebar.window.startRename()
                                }
                            }
                            // Shut or open, for a disk with volumes under it.
                            Item {
                                visible: row.modelData.children
                                anchors.left: parent.left
                                anchors.leftMargin: Look.sidebarChevronX + row.indent - 9
                                width: 18
                                height: parent.height
                                Glyph {
                                    anchors.centerIn: parent
                                    name: row.modelData.shut ? "chevronRight" : "chevronDown"
                                    size: 11
                                    color: row.activeChosen ? "#ffffff" : sidebar.window.looksActive ? Look.sidebarChevron : Look.sidebarGlyphInactive
                                    transform: Scale { origin.x: 5.5; xScale: row.modelData.shut && sidebar.LayoutMirroring.enabled ? -1 : 1 }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: sidebar.window.toggleShut(row.modelData.key)
                                }
                            }
                            Glyph {
                                anchors.left: parent.left
                                anchors.leftMargin: Look.sidebarGlyphX + row.indent - size / 2
                                anchors.verticalCenter: parent.verticalCenter
                                name: row.modelData.glyph
                                size: row.modelData.glyph === "volumeGroup" ? 19.5 : row.modelData.level > 0 ? 16.5 : 21.5
                                color: row.activeChosen ? "#ffffff" : row.modelData.dim ? Qt.alpha(Look.sidebarGlyph, 0.35) : sidebar.window.looksActive ? Look.sidebarGlyph : Look.sidebarGlyphInactive
                            }
                            Label {
                                id: name
                                visible: !row.renaming
                                anchors.left: parent.left
                                anchors.leftMargin: Look.sidebarTextX + row.indent
                                anchors.right: parent.right
                                anchors.rightMargin: row.modelData.eject ? 41.5 : 22
                                horizontalAlignment: Text.AlignLeft
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                text: row.modelData.name
                                font.weight: row.chosen ? 600 : 400
                                color: row.ink
                            }
                            Item {
                                visible: row.modelData.eject && !row.renaming
                                anchors.right: parent.right
                                anchors.rightMargin: Look.sidebarEjectX - 11
                                width: 22
                                height: parent.height
                                Glyph {
                                    anchors.centerIn: parent
                                    name: "eject"
                                    size: 14.5
                                    color: ejectArea.pressed ? Look.sidebarText : sidebar.window.looksActive ? Look.sidebarEject : Look.sidebarHeadingInactive
                                }
                                MouseArea {
                                    id: ejectArea
                                    anchors.fill: parent
                                    onClicked: sidebar.window.eject(row.modelData.key)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // What is chosen, by a right click: the toolbar's deeds.

    Platform.Menu {
        id: menu
        onAboutToShow: sidebar.window.menusOpen += 1
        onAboutToHide: sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Get Info"); enabled: sidebar.window.may.info; onTriggered: sidebar.window.showInfo() }
        Platform.MenuItem { text: qsTr("Save Disk Info…"); enabled: sidebar.window.item !== null; onTriggered: sidebar.window.saveDiskInfo() }
        Platform.MenuItem { text: qsTr("Rename"); enabled: sidebar.window.may.rename; onTriggered: sidebar.window.startRename() }
        Platform.MenuItem { text: qsTr("Show in Files"); enabled: sidebar.window.item?.mounted ?? false; onTriggered: sidebar.window.reveal() }
        Platform.MenuItem {
            text: qsTr("Copy Device Path")
            enabled: !!(sidebar.window.item && sidebar.window.item.block && sidebar.window.item.block.device)
            onTriggered: App.copyText(sidebar.window.item.block.device)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr(sidebar.window.may.mountLabel); enabled: sidebar.window.may.mount; onTriggered: sidebar.window.toggleMount() }
        Platform.MenuItem { text: qsTr("Eject"); enabled: sidebar.window.may.eject; onTriggered: sidebar.window.eject(sidebar.window.chosen) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Run First Aid…"); enabled: sidebar.window.may.firstAid; onTriggered: sidebar.window.askFirstAid() }
        Platform.MenuItem { text: qsTr("Erase…"); enabled: sidebar.window.may.erase; onTriggered: sidebar.window.askErase() }
        Platform.MenuItem { text: qsTr("Partition…"); enabled: sidebar.window.may.erase; onTriggered: sidebar.window.askPartition() }
        Platform.MenuItem { text: qsTr("Restore…"); enabled: sidebar.window.may.erase; onTriggered: sidebar.window.askRestore() }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: sidebar.window.item ? ("Image from “" + String(sidebar.window.item.name ?? "").replace(/&/g, "&&") + "”…") : qsTr("Image from Device…")
            enabled: !!(sidebar.window.item && sidebar.window.item.block && sidebar.window.item.block.path)
            onTriggered: sidebar.window.askImageFromDevice()
        }
    }
}
