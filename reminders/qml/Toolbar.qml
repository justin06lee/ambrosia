import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Reminders

// The bar, 52 tall and one with the window: the lights; at the sidebar's
// top right Add List and the button that shuts the sidebar; at the
// window's right Add Reminder and the search field. The window moves by
// what is left of it.
Item {
    id: toolbar

    required property var window
    readonly property bool front: window.looksActive

    height: Look.toolbar

    function focusSearch() {
        field.forceActiveFocus();
        field.selectAll();
    }

    Item {
        anchors.left: parent.left
        anchors.leftMargin: toolbar.window.paneX
        anchors.right: parent.right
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

    // A round button on its own.
    component Round: Capsule {
        id: round
        property alias glyph: button.glyph
        property alias glyphSize: button.glyphSize
        property alias usable: button.usable
        property string name
        signal clicked()
        y: Look.controlY
        width: Look.control
        Accessible.role: Accessible.Button
        Accessible.name: name
        ToolButton {
            id: button
            window: toolbar.window
            onClicked: round.clicked()
        }
    }

    Round {
        visible: toolbar.window.sidebarShown
        anchors.left: parent.left
        anchors.leftMargin: toolbar.window.sidebarWidth - Look.sideCellEnd - 2 * Look.sideCell + (Look.sideCell - Look.control) / 2
        glyph: "listPlus"
        glyphSize: 19
        name: "Add List"
        onClicked: toolbar.window.newList()
    }
    Round {
        anchors.left: parent.left
        anchors.leftMargin: toolbar.window.sidebarShown ? toolbar.window.sidebarWidth - Look.sideCellEnd - Look.sideCell + (Look.sideCell - Look.control) / 2
                                       : Look.lightsX + 3 * Look.lightPitch + 6
        glyph: "sidebar"
        glyphSize: 19
        name: toolbar.window.sidebarShown ? "Hide Sidebar" : "Show Sidebar"
        onClicked: toolbar.window.toggleSidebar()
    }

    Round {
        anchors.right: finder.left
        anchors.rightMargin: Look.addCell - Look.control - (Look.addCell - Look.control) / 2
        glyph: "plus"
        glyphSize: 18
        name: "Add Reminder"
        usable: toolbar.window.canAdd
        onClicked: toolbar.window.newReminder()
    }

    Capsule {
        id: finder
        anchors.right: parent.right
        anchors.rightMargin: Look.searchEnd
        y: Look.searchY
        width: Math.max(120, Math.min(Look.searchWidth, toolbar.width - toolbar.window.paneX - 150))
        height: Look.searchHeight
        Item {
            width: finder.width
            height: finder.height
            Glyph {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: 16
                color: toolbar.front ? Look.second : Look.glyphInactive
            }
            TextInput {
                id: field
                anchors.left: parent.left
                anchors.leftMargin: 35
                anchors.right: parent.right
                anchors.rightMargin: 30
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: TextInput.AlignVCenter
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
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                    text = "";
                    toolbar.window.query = "";
                    toolbar.window.takeKeys();
                }
                Keys.onPressed: (event) => {
                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                        text = "";
                        toolbar.window.query = "";
                        toolbar.window.takeKeys();
                        event.accepted = true;
                    }
                }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } toolbar.window.takeKeys(); }
                Keys.onDownPressed: toolbar.window.takeKeys()
                Label {
                    visible: field.text === ""
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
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
                visible: field.text !== ""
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
    Connections {
        target: toolbar.window
        function onQueryChanged() {
            if (toolbar.window.query === "" && field.text !== "")
                field.text = "";
        }
    }
}
