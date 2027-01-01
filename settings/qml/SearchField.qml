import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Settings

// The sidebar's search field: a capsule with the magnifier and "Search";
// what's typed filters the panes, Return opens the first, Escape clears it.
Rectangle {
    id: field

    property alias text: input.text
    signal accepted()
    signal stepped(int delta)
    signal cancelled()
    function focusField() {
        input.forceActiveFocus();
        input.selectAll();
    }

    width: Look.searchWidth
    height: Look.searchHeight
    radius: height / 2
    color: Look.search
    border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
    border.color: input.activeFocus ? "transparent" : ((Theme.increaseContrast || Theme.showBorders) ? (Theme.dark ? "#b0aba7" : "#444444") : (Theme.dark ? "#958f8b" : "#dedddc"))

    // The focus ring.
    Rectangle {
        anchors.fill: parent
        anchors.margins: -3
        radius: height / 2
        color: "transparent"
        border.width: 3
        border.color: Look.focusRing
        visible: input.activeFocus
    }
    Glyph {
        anchors.left: parent.left
        anchors.leftMargin: Look.searchGlyphX - Look.searchX
        anchors.verticalCenter: parent.verticalCenter
        name: "search"
        size: 15
        color: Theme.color.label.secondary
    }
    TextInput {
        id: input
        anchors.left: parent.left
        anchors.leftMargin: Look.searchTextX - Look.searchX
        anchors.right: clear.visible ? clear.left : parent.right
        anchors.rightMargin: clear.visible ? 5 : 10
        horizontalAlignment: TextInput.AlignLeft
        anchors.verticalCenter: parent.verticalCenter
        font.family: Theme.uiFont
        font.pixelSize: Theme.text.body.size
        font.letterSpacing: Theme.trackingFor(13, text)
        color: Theme.color.label.primary
        selectionColor: Theme.textHighlight
        selectedTextColor: Theme.color.label.primary
        renderType: Text.NativeRendering
        clip: true
        selectByMouse: true
        Accessible.role: Accessible.EditableText
        Accessible.name: qsTr("Search Settings")
        Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
            if (text !== "") text = "";
            else { focus = false; field.cancelled(); }
        }
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Down) {
                field.stepped(1);
                event.accepted = true;
            } else if (event.key === Qt.Key_Up) {
                field.stepped(-1);
                event.accepted = true;
            } else if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                if (text !== "") text = "";
                else { focus = false; field.cancelled(); }
                event.accepted = true;
            }
        }
        onAccepted: field.accepted()
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.RightButton
            onPressed: (mouse) => { mouse.accepted = true; searchMenu.open(); }
        }
        Platform.Menu {
            id: searchMenu
            onAboutToShow: { const w = field.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen++; }
            onAboutToHide: { const w = field.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen = Math.max(0, w.menusOpen - 1); }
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
        visible: input.text === "" && !input.inputMethodComposing
        text: qsTr("Search")
        color: Theme.color.label.secondary
    }
    // Clears what's typed.
    Rectangle {
        id: clear
        visible: input.text !== ""
        anchors.right: parent.right
        anchors.rightMargin: 7
        anchors.verticalCenter: parent.verticalCenter
        width: 14
        height: 14
        radius: 7
        color: Theme.color.label.tertiary
        Accessible.role: Accessible.Button
        Accessible.name: qsTr("Clear search")
        Glyph {
            anchors.centerIn: parent
            name: "cross"
            size: 10
            color: Look.search
        }
        MouseArea { anchors.fill: parent; onClicked: input.text = "" }
    }
}
