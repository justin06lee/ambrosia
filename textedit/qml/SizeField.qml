import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import TextEditor

// The format bar's font size: a field to type a size into (Return sets
// it) and a button beside it that drops the usual sizes.
Rectangle {
    id: field

    property real size: 12
    property real menuHeight: 420
    readonly property bool editing: input.activeFocus
    signal chosen(real size)
    // Typing is over: the keys go back to the text.
    signal done()

    // (No size, no figure: a document that can't be changed shows none.)
    function show(value) {
        if (!(value > 0))
            return "";
        return Math.abs(value - Math.round(value)) < 0.005 ? String(Math.round(value)) : String(Math.round(value * 10) / 10);
    }

    height: Look.control + 2
    radius: Look.controlRadius
    color: Look.field
    border.width: input.activeFocus ? 0 : 1
    border.color: (Theme.increaseContrast || Theme.showBorders)
        ? (Look.dark ? Qt.rgba(1, 1, 1, 0.34) : Qt.rgba(0, 0, 0, 0.30))
        : Look.fieldRim
    onSizeChanged: if (!input.activeFocus) input.text = show(size)

    Rectangle {
        visible: input.activeFocus
        anchors.fill: parent
        anchors.margins: -2.5
        radius: field.radius + 2.5
        color: "transparent"
        border.width: 2.5
        border.color: Theme.accentName === "blue" ? (Look.dark ? "#2c6f9d" : "#97b7fb") : Qt.alpha(Theme.accent.bg, Look.dark ? 0.55 : 0.42)
    }

    MouseArea {
        anchors.left: parent.left
        anchors.right: drop.left
        height: parent.height
        cursorShape: Qt.IBeamCursor
        onPressed: input.forceActiveFocus()
    }
    TextInput {
        id: input
        anchors.left: parent.left
        anchors.leftMargin: 6.5
        anchors.right: drop.left
        anchors.rightMargin: 2
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 0.5
        horizontalAlignment: TextInput.AlignLeft
        text: field.show(field.size)
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Look.dark ? 500 : 400
        font.variableAxes: ({ "opsz": 11 })
        color: Look.controlText
        selectionColor: Theme.textHighlight
        selectedTextColor: Look.controlText
        renderType: Text.NativeRendering
        selectByMouse: true
        clip: true
        Accessible.role: Accessible.EditableText
        Accessible.name: qsTr("Font Size")
        validator: DoubleValidator { bottom: 1; top: 999; decimals: 1; notation: DoubleValidator.StandardNotation }
        onActiveFocusChanged: activeFocus ? selectAll() : text = field.show(field.size)
        onAccepted: {
            const value = Number(text.replace(",", "."));
            if (value >= 1)
                field.chosen(value);
            field.done();
        }
        Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } field.done(); }
        Keys.onUpPressed: (event) => {
            const step = (event.modifiers & Qt.ShiftModifier) ? 5 : 1;
            const cur = Number(text.replace(",", ".")) || field.size || 12;
            const next = Math.min(999, Math.round((cur + step) * 10) / 10);
            text = field.show(next);
            field.chosen(next);
            event.accepted = true;
        }
        Keys.onDownPressed: (event) => {
            const step = (event.modifiers & Qt.ShiftModifier) ? 5 : 1;
            const cur = Number(text.replace(",", ".")) || field.size || 12;
            const next = Math.max(1, Math.round((cur - step) * 10) / 10);
            text = field.show(next);
            field.chosen(next);
            event.accepted = true;
        }
        Keys.onPressed: (event) => {
            if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                field.done();
                event.accepted = true;
            }
        }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.RightButton
            onPressed: (mouse) => { mouse.accepted = true; sizeEditMenu.open(); }
        }
        Platform.Menu {
            id: sizeEditMenu
            onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
            onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
            Platform.MenuItem { text: qsTr("Undo"); enabled: input.canUndo; onTriggered: input.undo() }
            Platform.MenuItem { text: qsTr("Redo"); enabled: input.canRedo; onTriggered: input.redo() }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Cut"); enabled: input.selectedText.length > 0; onTriggered: input.cut() }
            Platform.MenuItem { text: qsTr("Copy"); enabled: input.selectedText.length > 0; onTriggered: input.copy() }
            Platform.MenuItem { text: qsTr("Paste"); enabled: input.canPaste; onTriggered: input.paste() }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Select All"); enabled: input.text.length > 0; onTriggered: input.selectAll() }
        }
    }
    Rectangle {
        id: drop
        anchors.right: parent.right
        anchors.rightMargin: 4
        y: 4
        width: 19
        height: parent.height - 8.5
        radius: 4
        color: area.pressed || menu.visible ? Look.controlPressed : Look.fieldButton
        Glyph {
            anchors.centerIn: parent
            name: "chevronDown"
            size: 11.5
            color: Look.glyph
        }
        MouseArea {
            id: area
            anchors.fill: parent
            onPressed: menu.visible ? menu.close() : menu.openUnder(field)
        }
    }
    PopupMenu {
        id: menu
        items: [9, 10, 11, 12, 13, 14, 18, 24, 36, 48, 64, 72, 96, 144, 288].map(size => ({ text: String(size), value: size }))
        current: field.size
        minimumWidth: 80
        maximumHeight: field.menuHeight
        onChosen: (value) => field.chosen(value)
    }
}
