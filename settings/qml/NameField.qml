import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Settings

// A value typed in place, right-aligned (About's Name): a click edits it,
// Return or leaving the field keeps what's typed, Escape puts it back.
TextInput {
    id: field

    property string value
    // Shown, gray, while it's empty (DHCP client ID).
    property string placeholder
    // Drawn as a field while editing (About's Name); a form's fields (Wi-Fi's
    // Other…) show only the caret.
    property bool ring: true
    signal committed(string text)

    text: value
    onValueChanged: if (!activeFocus) text = value
    horizontalAlignment: TextInput.AlignRight
    font.family: Theme.uiFont
    font.pixelSize: Theme.text.body.size
    font.letterSpacing: Theme.trackingFor(13, text)
    color: Theme.color.label.primary
    selectionColor: Theme.textHighlight
    selectedTextColor: Theme.color.label.primary
    renderType: Text.NativeRendering
    selectByMouse: true
    clip: true
    Accessible.role: Accessible.EditableText
    Accessible.passwordEdit: field.echoMode === TextInput.Password || field.echoMode === TextInput.PasswordEchoOnEdit

    onEditingFinished: {
        if (text !== value)
            committed(text);
        focus = false;
    }
    function revert() {
        text = value;
        focus = false;
    }
    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } revert(); }
    Keys.onPressed: (event) => {
        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
            revert();
            event.accepted = true;
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        onPressed: (mouse) => { mouse.accepted = true; fieldMenu.open(); }
    }
    Platform.Menu {
        id: fieldMenu
        onAboutToShow: { const w = field.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen++; }
        onAboutToHide: { const w = field.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen = Math.max(0, w.menusOpen - 1); }
        Platform.MenuItem { text: qsTr("Cut"); enabled: !field.readOnly && field.echoMode === TextInput.Normal && field.selectedText.length > 0; onTriggered: field.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: field.echoMode === TextInput.Normal && field.selectedText.length > 0; onTriggered: field.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: !field.readOnly && field.canPaste; onTriggered: field.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: field.text.length > 0; onTriggered: field.selectAll() }
    }

    Label {
        anchors.right: parent.right
        visible: field.text === "" && !field.activeFocus
        text: field.placeholder
        color: Theme.color.label.tertiary
    }
    // The field it becomes while editing.
    Rectangle {
        z: -1
        visible: field.activeFocus && field.ring
        x: field.width - Math.min(field.width, field.contentWidth) - 5
        y: -3
        width: Math.min(field.width, field.contentWidth) + 10
        height: field.height + 6
        radius: 6
        color: Theme.dark ? "#181818" : "#ffffff"
        Rectangle {
            anchors.fill: parent
            anchors.margins: -3
            radius: parent.radius + 3
            color: "transparent"
            border.width: 3
            border.color: Look.focusRing
        }
    }
}
