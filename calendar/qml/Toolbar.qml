import QtQuick
import Ambrosia
import Calendar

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
        TapHandler { onDoubleTapped: toolbar.window.toggleZoom() }
    }

    TrafficLights {
        x: Look.lightsX
        y: Look.lightsY
        window: toolbar.window
    }

    // Joined [Calendar List | Inbox] Liquid Glass capsule (macOS 26 Calendar):
    // slides to the sidebar's right edge while open; Inbox opens the invitations popover.
    property bool inboxOpen: false

    Capsule {
        id: listButton
        readonly property real halfWidth: width / 2
        x: Look.listButtonX + (Look.sidebarWidth - Look.listButtonEnd - Look.listCapsule - Look.listButtonX) * toolbar.out
        y: Look.circleY
        width: Look.listCapsule
        height: Look.circle
        Item {
            width: listButton.width
            height: listButton.height
            // Lit pill behind Calendar List when sidebar is open.
            Rectangle {
                x: 2
                y: 2
                width: listButton.halfWidth - 3
                height: listButton.height - 4
                radius: height / 2
                color: Look.pill
                opacity: toolbar.out
            }
            // Subtle vertical divider between Calendar List and Inbox.
            Rectangle {
                x: Math.round(listButton.halfWidth)
                y: (listButton.height - 14) / 2
                width: 0.5
                height: 14
                color: Look.divider
                opacity: 1 - Math.max(toolbar.out, toolbar.inboxOpen ? 1 : 0) * 0.5
            }
            // Lit pill behind Inbox when invitations popover is open.
            Rectangle {
                x: listButton.halfWidth + 1
                y: 2
                width: listButton.halfWidth - 3
                height: listButton.height - 4
                radius: height / 2
                color: Look.pill
                opacity: toolbar.inboxOpen ? 1 : 0
            }
            ToolButton {
                x: 1
                y: 1
                window: toolbar.window
                glyph: "calendars"
                glyphSize: 19
                Accessible.role: Accessible.Button
                Accessible.name: toolbar.window.sidebarShown ? "Hide Calendar List" : "Show Calendar List"
                onClicked: toolbar.window.toggleSidebar()
            }
            ToolButton {
                x: listButton.halfWidth + 1
                y: 1
                window: toolbar.window
                glyph: "inbox"
                glyphSize: 19
                Accessible.role: Accessible.Button
                Accessible.name: "Invitations"
                onClicked: toolbar.inboxOpen = !toolbar.inboxOpen
            }
        }
    }
    Rectangle {
        visible: toolbar.inboxOpen
        z: 30
        x: Math.max(12, listButton.x + listButton.width / 2 - width / 2)
        y: Look.toolbar + 4
        width: 240
        height: 88
        radius: 14
        color: Look.dark ? "#2c2b2a" : "#ffffff"
        border.width: 0.5
        border.color: Look.dark ? "#545352" : "#d4d4d4"
        Label {
            anchors.centerIn: parent
            text: "No Invitations"
            font.pixelSize: 13
            color: Look.second
        }
    }
    Capsule {
        id: add
        x: listButton.x + Look.listCapsule + 8.5 + (Look.listButtonEnd + Look.addGap - 8.5) * toolbar.out
        y: Look.controlY
        width: Look.control
        Accessible.role: Accessible.Button
        Accessible.name: "Add Event"
        ToolButton {
            window: toolbar.window
            glyph: "plus"
            glyphSize: 20
            onClicked: toolbar.window.newEvent()
        }
    }

    // The views.
    Capsule {
        id: switcher
        readonly property var views: [{ key: "day", name: "Day" }, { key: "week", name: "Week" }, { key: "month", name: "Month" }, { key: "year", name: "Year" }]
        readonly property int at: Math.max(0, views.findIndex(each => each.key === toolbar.window.view))
        x: Math.max(add.x + Look.control + 12, Math.round((toolbar.width - width) / 2 * 2) / 2)
        y: Look.circleY
        width: Look.switcher
        height: Look.circle
        Accessible.role: Accessible.PageTabList
        Accessible.name: "View"
        Item {
            width: switcher.width
            height: switcher.height
            // Subtle 14 pt vertical dividers between unselected segments (as macOS 26 Calendar).
            Repeater {
                model: 3
                Rectangle {
                    required property int index
                    visible: switcher.at !== index && switcher.at !== index + 1
                    x: (index + 1) * Look.segment
                    y: (switcher.height - 14) / 2
                    width: 0.5
                    height: 14
                    color: Look.divider
                }
            }
            Rectangle {
                x: 4 + switcher.at * Look.segment
                y: 5
                width: Look.segment - 8
                height: parent.height - 10
                radius: height / 2
                color: Look.pill
                Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            }
            Repeater {
                model: switcher.views
                Item {
                    id: part
                    required property var modelData
                    required property int index
                    readonly property bool chosen: switcher.at === index
                    x: index * Look.segment
                    width: Look.segment
                    height: switcher.height
                    Accessible.role: Accessible.PageTab
                    Accessible.name: modelData.name
                    Accessible.selected: chosen
                    Label {
                        anchors.centerIn: parent
                        text: part.modelData.name
                        font.weight: part.chosen ? 500 : 400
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
        x: toolbar.width - Look.searchEnd - width
        y: Look.circleY
        width: wide ? Math.min(Look.searchWidth, toolbar.width - (switcher.x + switcher.width) - 20) : Look.circle
        height: Look.circle
        Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        Item {
            width: finder.width
            height: finder.height
            clip: true
            Glyph {
                x: 11
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: 16
                color: toolbar.front ? (finder.wide ? Look.second : Look.glyph) : Look.glyphInactive
            }
            MouseArea {
                anchors.fill: parent
                enabled: !finder.wide
                Accessible.role: Accessible.Button
                Accessible.name: "Search"
                onClicked: toolbar.focusSearch()
            }
            TextInput {
                id: field
                visible: finder.wide
                x: 35
                width: parent.width - x - 30
                anchors.verticalCenter: parent.verticalCenter
                clip: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: Look.text
                selectionColor: Look.selection
                selectedTextColor: Look.text
                selectByMouse: true
                renderType: Text.NativeRendering
                Accessible.role: Accessible.EditableText
                Accessible.name: "Search"
                onTextEdited: toolbar.window.query = text
                Keys.onEscapePressed: toolbar.closeSearch()
                Keys.onReturnPressed: {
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
                    text: "Search"
                    color: toolbar.front ? Look.second : Look.glyphInactive
                }
            }
            Glyph {
                x: parent.width - 27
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
