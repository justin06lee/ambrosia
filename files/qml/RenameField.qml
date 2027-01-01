import QtQuick
import Qt.labs.platform as Platform
import Ambrosia

// The field an item's name is edited in, over its name. It opens with the
// name selected up to its extension, as Finder's does; Return, Tab or a
// click elsewhere renames, and Esc puts the name back.
Rectangle {
    id: field

    required property var finder
    required property string name
    required property bool isDir
    property QtObject style: Theme.text.body
    property int alignment: TextInput.AlignLeft

    implicitWidth: Math.max(input.contentWidth + 10, 40)
    implicitHeight: input.contentHeight + 4
    radius: 5
    color: Theme.dark ? "#181818" : "#ffffff"

    Rectangle {
        anchors.fill: parent
        anchors.margins: -2.5
        radius: 7.5
        color: "transparent"
        border.width: 2.5
        border.color: Finder.focusRing
    }

    property bool done: false
    function commit() {
        if (done)
            return;
        if (input.inputMethodComposing)
            Qt.inputMethod.commit();
        done = true;
        finder.endRename(input.displayText !== "" ? input.displayText : input.text);
    }
    function cancel() {
        if (done)
            return;
        if (input.inputMethodComposing)
            Qt.inputMethod.reset();
        done = true;
        finder.endRename(undefined);
    }

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 5
        anchors.rightMargin: 5
        verticalAlignment: TextInput.AlignVCenter
        horizontalAlignment: field.alignment
        clip: true
        Accessible.role: Accessible.EditableText
        Accessible.name: qsTr("Rename")
        text: field.name
        font.family: Theme.uiFont
        font.pixelSize: field.style.size
        font.weight: field.style.weight
        font.letterSpacing: Theme.trackingFor(field.style?.size ?? 13, displayText)
        color: Theme.color.label.primary
        selectionColor: Theme.textHighlight
        selectedTextColor: Theme.color.label.primary
        selectByMouse: true
        renderType: Text.NativeRendering

        Keys.onReturnPressed: (event) => { if (inputMethodComposing && preeditText !== "") { event.accepted = false; return; } field.commit(); }
        Keys.onEnterPressed: (event) => { if (inputMethodComposing && preeditText !== "") { event.accepted = false; return; } field.commit(); }
        onAccepted: if (!inputMethodComposing || preeditText === "") field.commit()
        Keys.onTabPressed: field.commit()
        Keys.onEscapePressed: (event) => { if (inputMethodComposing && preeditText !== "") { event.accepted = false; return; } field.cancel(); }
        Keys.onPressed: (event) => {
            if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                field.cancel();
                event.accepted = true;
            }
        }
        onActiveFocusChanged: if (!activeFocus && !renameCtxMenu.visible) field.commit()

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.RightButton
            onPressed: (mouse) => { mouse.accepted = true; renameCtxMenu.open(); }
        }
        Platform.Menu {
            id: renameCtxMenu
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

        Component.onCompleted: {
            forceActiveFocus();
            const dot = field.isDir ? -1 : text.lastIndexOf(".");
            select(0, dot > 0 ? dot : text.length);
        }
    }

    Component.onCompleted: finder.editor = field
    Component.onDestruction: if (finder.editor === field) finder.editor = null
}
