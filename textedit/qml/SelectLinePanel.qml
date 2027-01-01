import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import Qt.labs.platform as Platform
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
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    // The document's window.
    required property var doc

    property bool dark: Theme.dark
    property bool forceActive: false

    readonly property int titleBar: 32
    title: qsTr("Select Line")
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
    Shortcut { enabled: !(panel.activeFocusItem && panel.activeFocusItem.inputMethodComposing); sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+.", "Escape"]; onActivated: panel.close() }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: panel.dark ? "#272626" : "#ffffff"
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: panel.dark ? "#9a9a9a" : "#444444"
        clip: true

        PanelBar {
            panel: panel
            title: qsTr("Select Line")
            dark: panel.dark
            standard: true
            forceActive: panel.forceActive
            band: panel.dark ? "#31302e" : "#ffffff"
            line: panel.dark ? "#3f3d3d" : "#e5e5e5"
        }

        Item {
            y: panel.titleBar
            width: parent.width
            height: parent.height - panel.titleBar

            // AppKit's field in macOS 27.3 draws a point outside its frame:
            // 142.5 by 26, corners 8, true sRGB fill & focus ring.
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 19
                y: 19
                width: 142.5
                height: 26
                radius: 8
                readonly property bool lit: (input.activeFocus && panel.active) || panel.forceActive
                color: panel.dark ? "#191919" : "#ffffff"
                border.width: 1
                border.color: lit ? (panel.dark ? "#256b9a" : "#97b7fb") : ((Theme.increaseContrast || Theme.showBorders) ? (panel.dark ? "#9a9a9a" : "#444444") : (panel.dark ? "#383636" : "#d9d9d9"))
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -2.5
                    radius: parent.radius + 2.5
                    color: "transparent"
                    border.width: 3
                    border.color: Theme.accentName === "blue" ? (panel.dark ? "#256b9a" : "#97b7fb") : Qt.alpha(Theme.accent.bg, panel.dark ? 0.55 : 0.42)
                    visible: parent.lit
                }
                Text {
                    anchors.fill: input
                    topPadding: 0.5
                    verticalAlignment: Text.AlignVCenter
                    visible: input.text === ""
                    text: qsTr("Line number")
                    font.family: input.font.family
                    font.pixelSize: input.font.pixelSize
                    font.weight: 400
                    font.letterSpacing: Theme.trackingFor(13, text)
                    font.variableAxes: ({ "opsz": 13 })
                    color: panel.dark ? "#adadad" : "#8a8a8a"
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
                    font.letterSpacing: Theme.trackingFor(13, text)
                    font.variableAxes: ({ "opsz": 13 })
                    color: panel.dark ? "#fafafa" : "#060606"
                    selectionColor: Theme.accentName === "blue" ? (panel.dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
                    selectedTextColor: panel.dark ? "#ffffff" : "#000000"
                    renderType: Text.NativeRendering
                    selectByMouse: true
                    Accessible.name: qsTr("Line")
                    onAccepted: panel.select()
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; lineEditMenu.open(); }
                    }
                    Platform.Menu {
                        id: lineEditMenu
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
                        Platform.MenuItem { text: qsTr("Clear"); enabled: input.text.length > 0; onTriggered: input.text = "" }
                    }
                }
            }
            Rectangle {
                id: selectBtn
                anchors.left: parent.left
                anchors.leftMargin: 170.5
                y: 18
                width: 62.5
                height: 24
                radius: 7
                readonly property bool isPrimary: panel.active || panel.forceActive
                color: isPrimary ? (selectTap.pressed ? Theme.accent.pressed : Theme.accent.bg)
                                 : (selectTap.pressed ? (panel.dark ? "#454343" : "#dcdcdc") : (panel.dark ? "#353333" : "#ebebeb"))
                border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                border.color: isPrimary ? (panel.dark ? "#ffffff" : "#1c1c1e") : (panel.dark ? "#9a9a9a" : "#444444")
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Select")
                Keys.onSpacePressed: panel.select()
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } panel.select(); }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } panel.select(); }
                Text {
                    anchors.centerIn: parent
                    text: qsTr("Select")
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: selectBtn.isPrimary ? Font.DemiBold : Font.Medium
                    font.letterSpacing: Theme.trackingFor(13, text)
                    font.variableAxes: ({ "opsz": 13 })
                    color: selectBtn.isPrimary ? "#ffffff" : (panel.dark ? "#e0e0e0" : "#242424")
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: selectTap
                    anchors.fill: parent
                    onClicked: panel.select()
                }
            }
        }
    }

    FocusTrap {
        active: panel.visible
        target: panel.contentItem
        returnFocusOnClose: false
    }
}
