import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Calendar
import "calendar.mjs" as Logic

// The bar, 52 tall and one with the window: the lights; the calendar
// list's button and Add Event (both move with the list's edge, as a
// Mac's); in the middle the four views, the chosen on a pill that slides;
// at the right Search, a circle that opens into a field. The window moves
// by what is left of it.
Item {
    id: toolbar

    required property var window
    readonly property bool front: window.looksActive
    readonly property real out: window.sidebarOut
    // Search is a field while it is being typed in or holds words.
    property bool searchOpen: false

    height: Look.toolbar

    function focusSearch() {
        searchOpen = true;
        field.forceActiveFocus();
        field.selectAll();
    }
    function closeSearch() {
        field.text = "";
        window.query = "";
        searchOpen = false;
        window.takeKeys();
    }

    Item {
        width: parent.width
        height: Look.toolbar
        DragHandler {
            target: null
            onActiveChanged: if (active) toolbar.window.startSystemMove()
        }
        TapHandler { onDoubleTapped: App.titleBarDoubleClick(toolbar.window) }
    }

    TrafficLights {
        anchors.left: parent.left
        anchors.leftMargin: Look.lightsX
        y: Look.lightsY
        window: toolbar.window
    }

    // Joined [Calendar List | Inbox] Liquid Glass capsule (macOS 26 Calendar):
    // slides to the sidebar's right edge while open; Inbox opens the invitations popover.
    property bool inboxOpen: false

    Capsule {
        id: listButton
        readonly property real halfWidth: width / 2
        readonly property real logicalX: Look.listButtonX + (Look.sidebarWidth - Look.listButtonEnd - Look.listCapsule - Look.listButtonX) * toolbar.out
        anchors.left: parent.left
        anchors.leftMargin: logicalX
        y: Look.circleY
        width: Look.listCapsule
        height: Look.circle
        Item {
            width: listButton.width
            height: listButton.height
            // Lit pill behind Calendar List when sidebar is open.
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 2
                y: 2
                width: listButton.halfWidth - 3
                height: listButton.height - 4
                radius: height / 2
                color: Look.pill
                opacity: toolbar.out
            }
            // Crisp 20 pt vertical divider between Calendar List and Inbox.
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: (listButton.height - 20) / 2
                width: 1
                height: 20
                color: Look.capsuleDivider
                opacity: 1 - Math.max(toolbar.out, toolbar.inboxOpen ? 1 : 0) * 0.5
            }
            // Lit pill behind Inbox when invitations popover is open.
            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 2
                y: 2
                width: listButton.halfWidth - 3
                height: listButton.height - 4
                radius: height / 2
                color: Look.pill
                opacity: toolbar.inboxOpen ? 1 : 0
            }
            ToolButton {
                anchors.left: parent.left
                anchors.leftMargin: 2
                y: 0
                width: listButton.halfWidth - 2
                window: toolbar.window
                glyph: "calendars"
                glyphSize: 20
                Accessible.role: Accessible.Button
                Accessible.name: toolbar.window.sidebarShown ? qsTr("Hide Calendar List") : qsTr("Show Calendar List")
                onClicked: toolbar.window.toggleSidebar()
            }
            ToolButton {
                anchors.right: parent.right
                anchors.rightMargin: 2
                y: 0
                width: listButton.halfWidth - 2
                window: toolbar.window
                glyph: "inbox"
                glyphSize: 21
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Invitations")
                onClicked: toolbar.inboxOpen = !toolbar.inboxOpen
                // Red pending-invitation count badge (0 px when inbox is empty).
                Rectangle {
                    visible: toolbar.window.invitations.length > 0
                    anchors.right: parent.right
                    anchors.rightMargin: 4
                    anchors.top: parent.top
                    anchors.topMargin: 3
                    width: Math.max(14, badgeTxt.implicitWidth + 6)
                    height: 14
                    radius: 7
                    color: "#FF3B30"
                    Label {
                        id: badgeTxt
                        anchors.centerIn: parent
                        text: toolbar.window.invitations.length > 9 ? "9+" : String(toolbar.window.invitations.length)
                        font.pixelSize: 9
                        font.weight: 700
                        color: "#ffffff"
                    }
                }
            }
        }
    }
    Platform.FileDialog {
        id: inviteImporter
        title: qsTr("Import Invitation")
        fileMode: Platform.FileDialog.OpenFiles
        nameFilters: ["Calendar Invitations (*.ics)", "All files (*)"]
        onAccepted: toolbar.window.takeIn(files.map(file => App.readFile(file)).filter(file => file.text !== undefined))
    }
    Rectangle {
        visible: toolbar.inboxOpen
        z: 30
        x: Math.max(12, Math.min(toolbar.width - width - 12, listButton.x + listButton.width / 2 - width / 2))
        y: Look.toolbar + 4
        width: toolbar.window.invitations.length > 0 ? 316 : 240
        height: toolbar.window.invitations.length > 0 ? Math.min(372, 42 + Math.min(4, toolbar.window.invitations.length) * 86) : 102
        radius: 14
        color: Look.dark ? "#2c2b2a" : "#ffffff"
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (Look.dark ? Qt.rgba(1, 1, 1, 0.34) : Qt.rgba(0, 0, 0, 0.30))
            : (Look.dark ? "#545352" : "#d4d4d4")
        Column {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 8
            Item {
                width: parent.width
                height: 20
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: toolbar.window.invitations.length > 0
                        ? (qsTr("Invitations") + " (" + toolbar.window.invitations.length + ")")
                        : qsTr("Invitations")
                    font.pixelSize: 12
                    font.weight: 600
                    color: Look.text
                }
                Label {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Import .ics…")
                    font.pixelSize: 11
                    color: Theme.accent.bg
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            toolbar.inboxOpen = false;
                            inviteImporter.open();
                        }
                    }
                }
            }
            Label {
                visible: toolbar.window.invitations.length === 0
                width: parent.width
                height: 46
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: qsTr("No Invitations")
                font.pixelSize: 13
                color: Look.second
            }
            Flickable {
                visible: toolbar.window.invitations.length > 0
                width: parent.width
                height: parent.height - 28
                contentHeight: inviteList.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                Column {
                    id: inviteList
                    width: parent.width
                    spacing: 8
                    Repeater {
                        model: toolbar.window.invitations
                        Rectangle {
                            id: inviteCard
                            required property var modelData
                            width: inviteList.width
                            height: 78
                            radius: 9
                            color: Look.dark ? Qt.rgba(1, 1, 1, 0.06) : Qt.rgba(0, 0, 0, 0.04)
                            Rectangle {
                                anchors.left: parent.left
                                anchors.leftMargin: 8
                                y: 10; width: 3; height: 34; radius: 1.5
                                color: modelData.color
                            }
                            Column {
                                anchors.left: parent.left
                                anchors.leftMargin: 18
                                anchors.right: parent.right
                                anchors.rightMargin: 8
                                y: 8; spacing: 1
                                Label {
                                    width: parent.width
                                    horizontalAlignment: Text.AlignLeft
                                    elide: Text.ElideRight
                                    text: modelData.title || qsTr("New Event")
                                    font.pixelSize: 12
                                    font.weight: 600
                                    color: Look.text
                                }
                                Label {
                                    width: parent.width
                                    horizontalAlignment: Text.AlignLeft
                                    elide: Text.ElideRight
                                    text: (modelData.organizer ? qsTr("From %1 · ").arg(modelData.organizer) : "") + (modelData.start && modelData.start.date ? modelData.start.date : "") + (modelData.allDay || !modelData.start || !modelData.start.time ? "" : " " + Logic.localeTime(modelData.start.time, App.hour24))
                                    font.pixelSize: 11
                                    color: Look.second
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        toolbar.inboxOpen = false;
                                        toolbar.window.jumpToInvitation(modelData.start.date, modelData.key);
                                    }
                                }
                            }
                            Row {
                                anchors.left: parent.left
                                anchors.leftMargin: 18
                                y: 48
                                spacing: 6
                                Repeater {
                                    model: [
                                        { label: qsTr("Decline"), status: "DECLINED" },
                                        { label: qsTr("Maybe"), status: "TENTATIVE" },
                                        { label: qsTr("Accept"), status: "ACCEPTED" }
                                    ]
                                    Rectangle {
                                        id: respBtn
                                        required property var modelData
                                        readonly property bool primary: modelData.status === "ACCEPTED"
                                        width: 84
                                        height: 22
                                        radius: 6
                                        color: primary ? Theme.accent.bg : (Look.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08))
                                        border.width: (Theme.increaseContrast || Theme.showBorders) && !primary ? 1 : 0
                                        border.color: Look.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.24)
                                        Accessible.role: Accessible.Button
                                        Accessible.name: respBtn.modelData.label
                                        Label {
                                            anchors.centerIn: parent
                                            text: respBtn.modelData.label
                                            font.pixelSize: 11
                                            font.weight: respBtn.primary ? 600 : 500
                                            color: respBtn.primary ? "#ffffff" : Look.text
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: toolbar.window.respondInvitation(inviteCard.modelData.calendarId, inviteCard.modelData.uid, respBtn.modelData.status)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    Capsule {
        id: add
        readonly property real logicalX: listButton.logicalX + Look.listCapsule + 8 + (Look.listButtonEnd + Look.addGap - 8) * toolbar.out
        anchors.left: parent.left
        anchors.leftMargin: logicalX
        y: Look.controlY
        width: Look.control
        Accessible.role: Accessible.Button
        Accessible.name: qsTr("Add Event")
        ToolButton {
            window: toolbar.window
            glyph: "plus"
            glyphSize: 20
            onClicked: toolbar.window.openQuickEvent(parent.x + parent.width / 2, Look.toolbar - 2)
        }
    }

    // The views.
    Capsule {
        id: switcher
        readonly property var views: [{ key: "day", name: qsTr("Day") }, { key: "week", name: qsTr("Week") }, { key: "month", name: qsTr("Month") }, { key: "year", name: qsTr("Year") }]
        readonly property int at: Math.max(0, views.findIndex(each => each.key === toolbar.window.view))
        readonly property real logicalX: Math.max(add.logicalX + Look.control + 12, Math.round((toolbar.width - width) / 2 * 2) / 2)
        anchors.left: parent.left
        anchors.leftMargin: logicalX
        y: Look.circleY
        width: Look.switcher
        height: Look.circle
        Accessible.role: Accessible.PageTabList
        Accessible.name: qsTr("View")
        Item {
            width: switcher.width
            height: switcher.height
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 3 + switcher.at * Look.segment
                y: 3
                width: Look.segment - 6
                height: parent.height - 6
                radius: height / 2
                color: Look.pill
                Behavior on anchors.leftMargin { NumberAnimation { duration: Theme.reduceMotion ? 0 : 200; easing.type: Easing.OutCubic } }
            }
            Repeater {
                model: switcher.views
                Item {
                    id: part
                    required property var modelData
                    required property int index
                    readonly property bool chosen: switcher.at === index
                    anchors.left: parent.left
                    anchors.leftMargin: index * Look.segment
                    width: Look.segment
                    height: switcher.height
                    activeFocusOnTab: true
                    Accessible.role: Accessible.PageTab
                    Accessible.name: modelData.name
                    Accessible.selected: chosen
                    Keys.onSpacePressed: (event) => { toolbar.window.show(part.modelData.key); event.accepted = true; }
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } toolbar.window.show(part.modelData.key); event.accepted = true; }
                    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } toolbar.window.show(part.modelData.key); event.accepted = true; }
                    Keys.onLeftPressed: (event) => {
                        const prev = (switcher.at - 1 + switcher.views.length) % switcher.views.length;
                        toolbar.window.show(switcher.views[prev].key);
                        event.accepted = true;
                    }
                    Keys.onRightPressed: (event) => {
                        const next = (switcher.at + 1) % switcher.views.length;
                        toolbar.window.show(switcher.views[next].key);
                        event.accepted = true;
                    }
                    Rectangle {
                        visible: part.activeFocus
                        x: 2; y: 3; width: part.width - 4; height: part.height - 6
                        radius: height / 2
                        color: "transparent"
                        border.width: 2
                        border.color: Theme.accent.bg
                    }
                    Label {
                        anchors.centerIn: parent
                        text: part.modelData.name
                        weight: 500
                        color: toolbar.front ? (part.chosen ? Look.glyph : Look.segmentInk) : (part.chosen ? Look.segmentChosenInactive : Look.segmentInkInactive)
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            toolbar.window.show(part.modelData.key);
                            toolbar.window.takeKeys();
                        }
                    }
                }
            }
        }
    }

    // Search: a circle; a field while it is used.
    Capsule {
        id: finder
        readonly property bool wide: toolbar.searchOpen
        anchors.right: parent.right
        anchors.rightMargin: Look.searchEnd
        y: Look.circleY
        width: wide ? Math.max(Look.circle, Math.min(Look.searchWidth, toolbar.width - (switcher.logicalX + switcher.width) - 20)) : Look.circle
        height: Look.circle
        Behavior on width { NumberAnimation { duration: Theme.reduceMotion ? 0 : 200; easing.type: Easing.OutCubic } }
        Item {
            width: finder.width
            height: finder.height
            clip: true
            Glyph {
                anchors.left: parent.left
                anchors.leftMargin: finder.wide ? 11 : (finder.width - width) / 2
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: finder.wide ? 16 : 20
                color: toolbar.front ? (finder.wide ? Look.second : Look.glyph) : Look.glyphInactive
            }
            MouseArea {
                anchors.fill: parent
                enabled: !finder.wide
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Search")
                onClicked: toolbar.focusSearch()
            }
            TextInput {
                id: field
                visible: finder.wide
                anchors.left: parent.left
                anchors.leftMargin: 35
                width: Math.max(0, parent.width - 65)
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: TextInput.AlignLeft
                clip: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: Look.text
                selectionColor: Look.selection
                selectedTextColor: Look.text
                selectByMouse: true
                renderType: Text.NativeRendering
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Search")
                onTextEdited: toolbar.window.query = text
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } toolbar.closeSearch(); }
                Keys.onPressed: (event) => {
                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                        toolbar.closeSearch();
                        event.accepted = true;
                    }
                }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                    if (toolbar.window.results.length > 0)
                        toolbar.window.reveal(toolbar.window.results[0]);
                }
                // Left with nothing in it, it is a circle again.
                onActiveFocusChanged: {
                    if (!activeFocus && text === "" && toolbar.window.active)
                        toolbar.searchOpen = false;
                }
                Label {
                    visible: field.text === ""
                    anchors.left: parent.left
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Search")
                    color: toolbar.front ? Look.second : Look.glyphInactive
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; searchCtxMenu.open(); }
                }
                Platform.Menu {
                    id: searchCtxMenu
                    onAboutToShow: toolbar.window.menusOpen++
                    onAboutToHide: toolbar.window.menusOpen = Math.max(0, toolbar.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Cut"); enabled: field.selectedText.length > 0; onTriggered: { field.cut(); toolbar.window.query = field.text; } }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: field.selectedText.length > 0; onTriggered: field.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: field.canPaste; onTriggered: { field.paste(); toolbar.window.query = field.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: field.text.length > 0; onTriggered: field.selectAll() }
                    Platform.MenuItem { text: qsTr("Clear"); enabled: field.text.length > 0; onTriggered: { field.text = ""; toolbar.window.query = ""; } }
                }
            }
            Glyph {
                anchors.right: parent.right
                anchors.rightMargin: 11
                anchors.verticalCenter: parent.verticalCenter
                visible: finder.wide && field.text !== ""
                name: "clear"
                size: 16
                color: Look.second
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    onClicked: {
                        field.text = "";
                        toolbar.window.query = "";
                        field.forceActiveFocus();
                    }
                }
            }
        }
    }
}
