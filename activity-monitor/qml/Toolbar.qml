import QtQuick
import Ambrosia
import ActivityMonitor
import "monitor.mjs" as Monitor

// The toolbar, 52 tall, as Activity Monitor's: the lights, the app's name
// with the view's under it, and from the right the search (a round button
// where there is no room), the five tabs, the views' pop-down, and Quit
// with Inspect in one capsule (gray until a process is chosen).
Item {
    id: toolbar

    required property var window
    property alias search: field
    readonly property bool roomy: width - Look.titleX - tools.fixed - Look.searchWidth - Look.edge >= 110

    height: Look.toolbar

    TrafficLights {
        anchors.left: parent.left
        anchors.leftMargin: Look.lightsX
        y: Look.lightsY
        window: toolbar.window
    }

    Label {
        id: title
        anchors.left: parent.left
        anchors.leftMargin: Look.titleX
        anchors.right: tools.left
        anchors.rightMargin: 12
        horizontalAlignment: Text.AlignLeft
        y: 9.5
        visible: width >= 60
        elide: Text.ElideRight
        text: qsTr("Activity Monitor")
        style: Theme.text.headline
        font.weight: 700
        color: toolbar.window.looksActive ? Look.title : Look.titleInactive
    }
    Label {
        visible: title.visible
        anchors.left: title.left
        anchors.right: title.right
        horizontalAlignment: Text.AlignLeft
        y: 25.5
        elide: Text.ElideRight
        text: qsTr(Monitor.categoryTitle(toolbar.window.category))
        font.pixelSize: 11
        font.weight: 500
        font.variableAxes: Theme.axesFor(11, undefined, 500)
        color: toolbar.window.looksActive ? Look.subtitle : Look.titleInactive
    }

    Row {
        id: tools
        // What stands before the search field, gaps and all.
        readonly property real fixed: Look.actionsWidth + Look.viewsWidth + tabs.width + 3 * Look.gap
        anchors.right: parent.right
        anchors.rightMargin: Look.edge
        y: (Look.toolbar - Look.control) / 2
        spacing: Look.gap

        Capsule {
            width: Look.actionsWidth
            Item { width: 2; height: Look.control }
            ToolButton {
                window: toolbar.window
                width: 35.5
                glyph: "stop"
                glyphSize: 20.5
                usable: toolbar.window.canQuit
                onClicked: toolbar.window.quitSelected()
            }
            ToolButton {
                window: toolbar.window
                width: 35.5
                glyph: "info"
                glyphSize: 20.5
                usable: toolbar.window.selected >= 0
                onClicked: toolbar.window.inspectSelected()
            }
        }
        Capsule {
            id: views
            width: Look.viewsWidth
            Item {
                id: viewsBtn
                width: Look.viewsWidth
                height: Look.control
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("View Options")
                Keys.onSpacePressed: (event) => { viewsMenu.openUnder(views); event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } viewsMenu.openUnder(views); event.accepted = true; }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } viewsMenu.openUnder(views); event.accepted = true; }
                Keys.onDownPressed: (event) => { viewsMenu.openUnder(views); event.accepted = true; }
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 6
                    height: 28
                    radius: height / 2
                    color: Look.pressed
                    visible: viewsArea.pressed || viewsMenu.visible
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 6
                    height: 28
                    radius: height / 2
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.accent.bg
                    visible: viewsBtn.activeFocus
                }
                Glyph {
                    anchors.left: parent.left
                    anchors.leftMargin: 7.5
                    anchors.verticalCenter: parent.verticalCenter
                    name: "more"
                    size: 20.5
                    color: toolbar.window.looksActive ? Look.glyph : Look.glyphInactive
                }
                Glyph {
                    anchors.right: parent.right
                    anchors.rightMargin: 7
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevronDown"
                    size: 10
                    color: toolbar.window.looksActive ? Look.glyph : Look.glyphInactive
                }
                MouseArea {
                    id: viewsArea
                    anchors.fill: parent
                    onPressed: viewsMenu.openUnder(views)
                }
            }
        }
        Tabs {
            id: tabs
            window: toolbar.window
        }
        SearchField {
            id: field
            window: toolbar.window
            collapsed: !toolbar.roomy && !editing && text === ""
            width: collapsed ? Look.control : Math.min(Look.searchWidth, Math.max(120, toolbar.width - Look.titleX - tools.fixed - Look.edge))
            onDismissed: toolbar.window.takeKeys()
            onNext: toolbar.window.takeKeys()
        }
    }
    PopupMenu {
        id: viewsMenu
        items: Monitor.categories.map(category => ({ text: qsTr(category.title), value: category.key }))
        current: toolbar.window.category
        onChosen: (value) => toolbar.window.view(value)
        onClosed: toolbar.window.takeKeys()
    }
}
