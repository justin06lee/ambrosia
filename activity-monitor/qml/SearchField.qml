import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import ActivityMonitor

// The toolbar's search field (Preview's): a capsule with the magnifier and
// "Search". The table keeps the processes whose names hold what's typed, as
// it is typed; Escape clears it and gives the keys back to the table.
// Where the toolbar has no room it is a round button until it is used.
Capsule {
    id: field

    required property var window
    property alias text: input.text
    property string note: ""
    // No room for the field: a round button that opens it.
    property bool collapsed: false
    readonly property bool editing: input.activeFocus
    signal next(int direction)
    signal dismissed()

    function focusField() {
        input.forceActiveFocus();
        input.selectAll();
    }

    height: Look.control

    Item {
        width: field.width
        height: Look.control

    // The focus ring.
    Rectangle {
        anchors.fill: parent
        anchors.margins: -3
        radius: height / 2
        color: "transparent"
        border.width: 3
        border.color: Theme.accentName === "blue" ? (Look.dark ? "#296c99" : "#97b7fb") : Qt.alpha(Theme.accent.bg, Look.dark ? 0.55 : 0.42)
        visible: input.activeFocus
    }
    Glyph {
        anchors.left: field.collapsed ? undefined : parent.left
        anchors.leftMargin: 9.5
        anchors.horizontalCenter: field.collapsed ? parent.horizontalCenter : undefined
        anchors.verticalCenter: parent.verticalCenter
        name: "search"
        size: 16.5
        color: !field.enabled ? Look.glyphOff : field.window.looksActive ? Look.subtitle : Look.glyphInactive
    }
    TextInput {
        id: input
        visible: !field.collapsed
        anchors.left: parent.left
        anchors.leftMargin: 32.5
        anchors.right: count.visible ? count.left : (clear.visible ? clear.left : parent.right)
        anchors.rightMargin: count.visible ? 8 : (clear.visible ? 6 : 12)
        horizontalAlignment: TextInput.AlignLeft
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 0.5
        font.family: Theme.uiFont
        font.pixelSize: Theme.text.body.size
        font.letterSpacing: Theme.trackingFor(13, text)
        color: Theme.color.label.primary
        selectionColor: Theme.textHighlight
        selectedTextColor: Theme.color.label.primary
        renderType: Text.NativeRendering
        clip: true
        selectByMouse: true
        Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
            text = "";
            field.dismissed();
        }
        Keys.onPressed: (event) => {
            if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                text = "";
                field.dismissed();
                event.accepted = true;
            }
        }
        Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } field.next(event.modifiers & Qt.ShiftModifier ? -1 : 1); }
        Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } field.next(event.modifiers & Qt.ShiftModifier ? -1 : 1); }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.RightButton
            onPressed: (mouse) => { mouse.accepted = true; searchMenu.open(); }
        }
        Platform.Menu {
            id: searchMenu
            onAboutToShow: if (field.window) field.window.menusOpen++
            onAboutToHide: if (field.window) field.window.menusOpen = Math.max(0, field.window.menusOpen - 1)
            Platform.MenuItem { text: qsTr("Cut"); enabled: input.selectedText.length > 0; onTriggered: input.cut() }
            Platform.MenuItem { text: qsTr("Copy"); enabled: input.selectedText.length > 0; onTriggered: input.copy() }
            Platform.MenuItem { text: qsTr("Paste"); enabled: input.canPaste; onTriggered: input.paste() }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Select All"); enabled: input.text.length > 0; onTriggered: input.selectAll() }
            Platform.MenuItem { text: qsTr("Clear"); enabled: input.text.length > 0; onTriggered: input.text = "" }
        }
    }
    Label {
        anchors.left: input.left
        anchors.right: input.right
        horizontalAlignment: Text.AlignLeft
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 0.5
        visible: input.text === "" && !field.collapsed
        text: qsTr("Search")
        font.weight: 500
        font.variableAxes: Theme.axesFor(13, undefined, 500)
        color: field.window.looksActive ? (Look.dark ? "#b5b5b4" : Look.subtitle) : Look.glyphInactive
    }
    Label {
        id: count
        visible: field.note !== "" && input.text !== ""
        anchors.right: parent.right
        anchors.rightMargin: clear.visible ? 30 : 12
        anchors.verticalCenter: parent.verticalCenter
        text: field.note
        style: Theme.text.footnote
        color: Look.subtitle
    }
    MouseArea {
        anchors.fill: parent
        visible: field.collapsed
        onClicked: field.focusField()
    }
    // Clears what's typed.
    Rectangle {
        id: clear
        visible: input.text !== ""
        anchors.right: parent.right
        anchors.rightMargin: 11
        anchors.verticalCenter: parent.verticalCenter
        width: 14
        height: 14
        radius: 7
        color: Look.subtitle
        Glyph {
            anchors.centerIn: parent
            name: "cross"
            size: 10
            color: Look.capsule
        }
        MouseArea {
            anchors.fill: parent
            onClicked: {
                input.text = "";
                input.forceActiveFocus();
            }
        }
    }
    }
}
