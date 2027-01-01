import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import Qt.labs.platform as Platform
import Ambrosia
import TextEditor

// The Document Properties panel (File ▸ Show Properties), laid out as
// TextEdit's own in macOS 27 by its frames: 333 by 324 under its title;
// Author, Organization, Copyright, Title, Subject and Keywords each a
// field 22 tall from 86.5 to 320, 30 apart from 10 down, their names at
// 11 ending at 80.5; Comment a field of several lines, 78 tall; and
// under it, for a plain text document, the line that says properties
// aren't saved with it. Keywords are tokens: a comma or Return ends one,
// Backspace takes the last away. What is typed is the document's once
// the field is left or Return is pressed (the comment: once it is left),
// and makes it Edited. The colors are the Table panel's (AppKit's small
// controls in Dark, measured there); a token's color and Light's are
// ours. The window is the session's frame around this; one to a
// document's window, where a Mac has one for all.
Window {
    id: panel
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    // The document's window.
    required property var doc

    property bool dark: Theme.dark
    property bool forceActive: false
    // Sampled in true sRGB from live active macOS 27.3 Golden Gate TextEdit Document Properties panel (Dark & Light).
    readonly property color ground: dark ? "#292624" : "#ffffff"
    readonly property color ink: dark ? "#e3e3e3" : "#272727"
    readonly property color faint: dark ? "#979797" : "#858585"
    readonly property color field: dark ? "#191918" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#858484" : "#8c8c8c") : (dark ? "#313030" : "#eeeeee")
    readonly property color focusRing: Theme.accentName === "blue" ? (dark ? "#276c9b" : "#97b7fb") : Qt.alpha(Theme.accent.bg, dark ? 0.55 : 0.42)
    readonly property color token: dark ? Qt.rgba(0.25, 0.47, 0.85, 0.55) : Qt.rgba(0.25, 0.47, 0.85, 0.25)

    readonly property int titleBar: 24
    title: qsTr("Document Properties")
    flags: Qt.Tool | Qt.FramelessWindowHint
    width: 333
    height: 324 + titleBar
    minimumWidth: 333
    maximumWidth: 333
    minimumHeight: 324 + titleBar
    maximumHeight: 324 + titleBar
    color: "transparent"

    // Leaving takes what is still being typed.
    function settle() {
        if (panel.activeFocusItem && panel.activeFocusItem.settle)
            panel.activeFocusItem.settle();
    }
    onClosing: settle()
    onActiveChanged: if (!active) settle()
    Connections {
        target: panel.doc
        function onVisibleChanged() {
            if (!panel.doc.visible)
                panel.close();
        }
    }
    Shortcut { enabled: !(panel.activeFocusItem && panel.activeFocusItem.inputMethodComposing); sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+.", "Escape", "Ctrl+Alt+P", "Meta+Alt+P"]; onActivated: panel.close() }

    Platform.Menu {
        id: propEditMenu
        property var field: null
        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Undo"); enabled: propEditMenu.field !== null && propEditMenu.field.canUndo; onTriggered: propEditMenu.field.undo() }
        Platform.MenuItem { text: qsTr("Redo"); enabled: propEditMenu.field !== null && propEditMenu.field.canRedo; onTriggered: propEditMenu.field.redo() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Cut"); enabled: propEditMenu.field !== null && propEditMenu.field.selectedText.length > 0; onTriggered: propEditMenu.field.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: propEditMenu.field !== null && propEditMenu.field.selectedText.length > 0; onTriggered: propEditMenu.field.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: propEditMenu.field !== null && propEditMenu.field.canPaste; onTriggered: propEditMenu.field.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: propEditMenu.field !== null && propEditMenu.field.text.length > 0; onTriggered: propEditMenu.field.selectAll() }
    }

    component Name: Text {
        anchors.left: parent.left
        anchors.leftMargin: 6
        width: 72.5
        height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(11, text)
        font.variableAxes: ({ "opsz": 11 })
        color: panel.ink
        renderType: Text.NativeRendering
    }
    // A field's ground, with the ring of the one being typed in.
    component Well: Rectangle {
        property bool lit: false
        anchors.left: parent.left
        anchors.leftMargin: 85.5
        width: 235.5
        height: 24
        radius: 6
        color: panel.field
        border.width: 1
        border.color: lit ? (panel.dark ? "#2c709f" : "#8daef2") : panel.fieldRim
        // AppKit's ring: 2 pt outside the field, its rim tinted, and a
        // half-point line just inside.
        Rectangle {
            anchors.fill: parent
            anchors.margins: -2
            radius: parent.radius + 2
            color: "transparent"
            border.width: 2
            border.color: panel.focusRing
            visible: parent.lit
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: parent.radius - 1
            color: "transparent"
            border.width: 0.5
            border.color: Theme.accentName === "blue" ? (panel.dark ? "#1e6796" : "#97b7fb") : Qt.alpha(Theme.accent.bg, panel.dark ? 0.48 : 0.42)
            visible: parent.lit
        }
    }
    // One property's words on a line.
    component Line: Well {
        id: line
        property string key
        // (The first of them is typed into as the panel opens.)
        property bool first: false
        lit: input.activeFocus || (first && panel.forceActive)
        TextInput {
            id: input
            // (Read by the panel when it closes with this still in hand.)
            function settle() {
                panel.doc.setInfo(line.key, text.trim());
            }
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            activeFocusOnTab: true
            Accessible.role: Accessible.EditableText
            Accessible.name: line.key ? (line.key.charAt(0).toUpperCase() + line.key.slice(1)) : qsTr("Property")
            focus: line.first
            text: panel.doc.info[line.key] ?? ""
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11, text)
            font.variableAxes: ({ "opsz": 11 })
            color: panel.ink
            selectionColor: Theme.accentName === "blue" ? (panel.dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
            selectedTextColor: panel.dark ? "#ffffff" : "#000000"
            renderType: Text.NativeRendering
            selectByMouse: true
            onEditingFinished: settle()
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => { mouse.accepted = true; propEditMenu.field = input; propEditMenu.open(); }
            }
            Connections {
                target: panel.doc
                function onInfoChanged() {
                    if (!input.activeFocus)
                        input.text = panel.doc.info[line.key] ?? "";
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: panel.ground
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: panel.dark ? "#9a9a9a" : "#444444"
        clip: true

        PanelBar {
            panel: panel
            title: qsTr("Document Properties")
            dark: panel.dark
            zoomable: true
            forceActive: panel.forceActive
            band: panel.dark ? "#32302e" : "#ffffff"
            line: panel.dark ? "#3a3838" : "#e8e8e8"
        }

        Item {
            y: panel.titleBar
            width: parent.width
            height: parent.height - panel.titleBar

            Name { y: 14; text: qsTr("Author:") }
    Line { y: 9; key: "author"; first: true }
    Name { y: 44.5; text: qsTr("Organization:") }
    Line { y: 39; key: "company" }
    Name { y: 74.5; text: qsTr("Copyright:") }
    Line { y: 69; key: "copyright" }
    Name { y: 104.5; text: qsTr("Title:") }
    Line { y: 99; key: "title" }
    Name { y: 134.5; text: qsTr("Subject:") }
    Line { y: 129; key: "subject" }

    // Keywords: each a token, and what is being typed after the last.
    Name { y: 164.5; text: qsTr("Keywords:") }
    Well {
        id: keywords
        readonly property var words: panel.doc.info.keywords ?? []
        y: 159
        lit: typing.activeFocus
        clip: false
        Item {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            Row {
                id: tokens
                // (The last ones show when they are more than the field is wide.)
                x: Math.min(3, parent.width - width - 3)
                height: parent.height
                spacing: 3
                Repeater {
                    model: keywords.words
                    Rectangle {
                        required property string modelData
                        anchors.verticalCenter: parent.verticalCenter
                        width: word.implicitWidth + 10
                        height: 16
                        radius: 4
                        color: panel.token
                        Text {
                            id: word
                            anchors.centerIn: parent
                            text: parent.modelData
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            color: panel.ink
                            renderType: Text.NativeRendering
                        }
                    }
                }
                TextInput {
                    id: typing
                    function settle() {
                        const made = text.split(",").map(word => word.trim()).filter(word => word !== "");
                        text = "";
                        if (made.length > 0)
                            panel.doc.setInfo("keywords", keywords.words.concat(made));
                    }
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(30, contentWidth + 8)
                    activeFocusOnTab: true
                    Accessible.role: Accessible.EditableText
                    Accessible.name: qsTr("Keywords")
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: panel.ink
                    selectionColor: Theme.textHighlight
                    selectedTextColor: panel.ink
                    selectByMouse: true
                    onTextEdited: if (text.includes(",")) settle()
                    onEditingFinished: settle()
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; propEditMenu.field = typing; propEditMenu.open(); }
                    }
                    Keys.onPressed: (event) => {
                        if (event.key === Qt.Key_Backspace && text === "" && keywords.words.length > 0) {
                            panel.doc.setInfo("keywords", keywords.words.slice(0, -1));
                            event.accepted = true;
                        }
                    }
                }
            }
        }
        MouseArea {
            anchors.fill: parent
            z: -1
            onPressed: typing.forceActiveFocus()
        }
    }

    Name { y: 191.5; text: qsTr("Comment:") }
    Well {
        y: 189
        height: 80
        lit: comment.activeFocus
        Flickable {
            id: scroller
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            contentHeight: comment.height
            boundsBehavior: Flickable.StopAtBounds
            TextEdit {
                id: comment
                function settle() {
                    panel.doc.setInfo("comment", text.trim());
                }
                width: scroller.width
                height: Math.max(scroller.height, implicitHeight)
                leftPadding: 4
                rightPadding: 4
                topPadding: 3
                bottomPadding: 3
                wrapMode: TextEdit.Wrap
                activeFocusOnTab: true
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Comment")
                text: panel.doc.info.comment ?? ""
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: panel.ink
                selectionColor: Theme.textHighlight
                selectedTextColor: panel.ink
                selectByMouse: true
                // (Tab goes on to the next field, as in a Mac's.)
                Keys.onTabPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
                Keys.onBacktabPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)
                onActiveFocusChanged: if (!activeFocus) settle()
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; propEditMenu.field = comment; propEditMenu.open(); }
                }
                onCursorRectangleChanged: {
                    if (cursorRectangle.y < scroller.contentY)
                        scroller.contentY = cursorRectangle.y;
                    else if (cursorRectangle.y + cursorRectangle.height > scroller.contentY + scroller.height)
                        scroller.contentY = cursorRectangle.y + cursorRectangle.height - scroller.height;
                }
                Connections {
                    target: panel.doc
                    function onInfoChanged() {
                        if (!comment.activeFocus)
                            comment.text = panel.doc.info.comment ?? "";
                    }
                }
            }
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 86.5
        y: 276.5
        width: 237.5
        height: 28
        visible: !panel.doc.rich
        wrapMode: Text.Wrap
        text: qsTr("Document properties are not saved in plain text documents.")
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(11, text)
        font.variableAxes: ({ "opsz": 11 })
        color: panel.ink
        renderType: Text.NativeRendering
    }
        }
    }

    FocusTrap {
        active: panel.visible
        target: panel.contentItem
        returnFocusOnClose: false
    }
}
