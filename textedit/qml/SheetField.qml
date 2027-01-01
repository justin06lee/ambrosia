import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import TextEditor

// A small field on a sheet (Sheet.qml), as AppKit's: 22 tall, its words
// at 11, a ring round it while it has the keys. `number`: it holds a
// number, shown with one decimal and kept between `from` and `to`; a
// stepper beside it (SheetStepper.qml) changes `value` by `step`.
Rectangle {
    id: field

    property bool dark: Theme.dark
    property alias text: input.text
    property bool number: false
    property real value: 0
    property real from: 0
    property real to: 1000
    property int decimals: 1
    property int align: TextInput.AlignLeft
    property bool forceFocus: false
    property Item next: null
    readonly property alias input: input

    // What is typed, taken as the value (a number field's).
    function commit() {
        if (!number)
            return;
        const typed = parseFloat(input.text.replace(",", "."));
        if (!isNaN(typed))
            value = Math.max(from, Math.min(to, typed));
        input.text = value.toFixed(decimals);
    }
    function nudge(by) {
        commit();
        value = Math.max(from, Math.min(to, Math.round((value + by) * 100) / 100));
    }
    function take() {
        input.forceActiveFocus();
        input.selectAll();
    }
    onValueChanged: if (number) input.text = value.toFixed(decimals)
    Component.onCompleted: if (number) input.text = value.toFixed(decimals)

    width: 36.5
    height: 24
    radius: 6
    color: dark ? "#191919" : "#ffffff"
    border.width: 1
    border.color: (input.activeFocus || forceFocus)
        ? "transparent"
        : Theme.increaseContrast
            ? (dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (dark ? "#383636" : "#e5e5e5")

    // The ring a Mac draws round the field that has the keys.
    Rectangle {
        anchors.fill: parent
        anchors.margins: -3
        radius: parent.radius + 3
        visible: input.activeFocus || field.forceFocus
        color: "transparent"
        border.width: 3
        border.color: Theme.accentName === "blue" ? (field.dark ? "#286d9c" : "#97b7fb") : Qt.alpha(Theme.accent.bg, field.dark ? 0.55 : 0.42)
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.IBeamCursor
        onPressed: field.take()
    }
    TextInput {
        id: input
        x: 5
        width: parent.width - (field.align === TextInput.AlignRight ? 12 : 10)
        height: parent.height
        verticalAlignment: TextInput.AlignVCenter
        horizontalAlignment: field.align
        clip: true
        font.family: Theme.uiFont
        font.pixelSize: Theme.text.caption.size
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(Math.round(Theme.text.caption.size, text))
        font.variableAxes: ({ "opsz": Math.round(Theme.text.caption.size) })
        color: Theme.color.label.primary
        opacity: field.enabled ? 1 : 0.45
        selectionColor: Theme.accentName === "blue" ? (field.dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
        selectedTextColor: field.dark ? "#ffffff" : "#000000"
        renderType: Text.NativeRendering
        selectByMouse: true
        activeFocusOnTab: true
        Accessible.role: Accessible.EditableText
        Accessible.name: field.objectName || qsTr("Field")
        onActiveFocusChanged: if (!activeFocus) field.commit()
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.RightButton
            onPressed: (mouse) => { mouse.accepted = true; sheetFieldMenu.open(); }
        }
        Platform.Menu {
            id: sheetFieldMenu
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
        Keys.onTabPressed: {
            field.commit();
            if (field.next)
                field.next.take();
        }
        Keys.onUpPressed: (event) => field.number ? field.nudge(1) : event.accepted = false
        Keys.onDownPressed: (event) => field.number ? field.nudge(-1) : event.accepted = false
    }
}
