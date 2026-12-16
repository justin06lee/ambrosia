import QtQuick
import QtQuick.Window
import Ambrosia
import TextEditor

// Edit ▸ Find ▸ Select Line… (⌘L), laid out as TextEdit's own panel in
// macOS 27 by its nib's frames: 253 by 62 under its title, a field 140.5
// by 24 at 20, 20 and the Select button 62.5 by 24 at 170.5, 18. A line
// is a paragraph, as a Mac's TextEdit counts them: "12" selects the
// twelfth, "3-5" the third to the fifth, "+2" and "-2" the one two after
// or before where the cursor is. Select (or Return) selects, shows the
// place and gives the keys back to the document; the panel stays. What
// names no line selects nothing (a Mac beeps). The colors are the
// Document Properties panel's. One to a document's window, in the
// session's frame.
Window {
    id: panel

    // The document's window.
    required property var doc

    readonly property bool dark: Theme.dark

    title: "Select Line"
    flags: Qt.Tool | Qt.CustomizeWindowHint | Qt.WindowTitleHint | Qt.WindowCloseButtonHint
    width: 253
    height: 62
    minimumWidth: 253
    maximumWidth: 253
    minimumHeight: 62
    maximumHeight: 62
    color: dark ? "#21201f" : "#ffffff"

    function select() {
        if (panel.doc.selectLine(input.text))
            input.selectAll();
    }
    // Shown or come back to: what it holds is selected, to type over.
    function ready() {
        input.forceActiveFocus();
        input.selectAll();
    }
    onVisibleChanged: if (visible) ready()
    onActiveChanged: if (active) ready()
    Connections {
        target: panel.doc
        function onVisibleChanged() {
            if (!panel.doc.visible)
                panel.close();
        }
    }
    Shortcut { sequences: ["Ctrl+W", "Meta+W", "Escape"]; onActivated: panel.close() }

    Rectangle {
        anchors.fill: parent
        color: panel.dark ? "#21201f" : "#ffffff"
    }

    Rectangle {
        x: 20
        y: 20
        width: 140.5
        height: 24
        radius: 6
        color: panel.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: input.activeFocus ? "transparent" : (panel.dark ? "#2b2a2a" : "#ebebeb")
        Rectangle {
            anchors.fill: parent
            anchors.margins: -3
            radius: parent.radius + 3
            color: "transparent"
            border.width: 3
            border.color: panel.dark ? "#2a5d89" : "#93b0f5"
            visible: input.activeFocus
        }
        TextInput {
            id: input
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            focus: true
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: panel.dark ? "#e0e0e0" : "#2b2b2b"
            selectionColor: Theme.accent.bg
            selectedTextColor: Theme.accent.fg
            selectByMouse: true
            Accessible.name: "Line"
            onAccepted: panel.select()
        }
    }
    PushButton {
        x: 170.5
        y: 20
        width: 62.5
        primary: true
        text: "Select"
        onClicked: panel.select()
    }
}
