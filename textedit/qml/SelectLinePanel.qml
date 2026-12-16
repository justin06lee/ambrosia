import QtQuick
import QtQuick.Window
import QtQuick.Shapes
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

    readonly property int titleBar: 32
    title: "Select Line"
    flags: Qt.Tool | Qt.FramelessWindowHint
    width: 253
    height: 62 + titleBar
    minimumWidth: 253
    maximumWidth: 253
    minimumHeight: 62 + titleBar
    maximumHeight: 62 + titleBar
    color: "transparent"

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
        radius: 14
        color: panel.dark ? "#21201f" : "#ffffff"
        border.width: 1
        border.color: panel.dark ? "#43403e" : "#18000000"
        clip: true

        PanelBar {
            panel: panel
            title: "Select Line"
            dark: panel.dark
            standard: true
        }

        Item {
            y: panel.titleBar
            width: parent.width
            height: parent.height - panel.titleBar

            // AppKit's field in macOS 26 draws a point outside its frame:
            // 142.5 by 26, corners 8, its rim a tenth of white in Dark and
            // of black in Light.
            Rectangle {
                x: 19
                y: 19
                width: 142.5
                height: 26
                radius: 8
                color: panel.dark ? "#171717" : "#ffffff"
                border.width: 1
                border.color: panel.dark ? "#353534" : "#d9d9d9"
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -2
                    radius: parent.radius + 2
                    color: "transparent"
                    border.width: 2
                    border.color: panel.dark ? "#2a5f8c" : "#90aef5"
                    visible: input.activeFocus && panel.active
                }
                Text {
                    anchors.fill: input
                    verticalAlignment: Text.AlignVCenter
                    visible: input.text === ""
                    text: "Line number"
                    font: input.font
                    color: panel.dark ? "#989898" : "#7e7e7e"
                    renderType: Text.NativeRendering
                }
                TextInput {
                    id: input
                    anchors.fill: parent
                    anchors.leftMargin: 7
                    anchors.rightMargin: 7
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
                y: 18
                width: 62.5
                // A twelfth of white over the panel in Dark, of black in Light.
                face: panel.dark ? "#323130" : "#ebebeb"
                // (Blue only while the panel is the key window, as AppKit's.)
                primary: panel.active
                text: "Select"
                onClicked: panel.select()
            }
        }
    }
}
