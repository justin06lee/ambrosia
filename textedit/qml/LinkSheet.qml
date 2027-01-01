import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import TextEditor

// Edit ▸ Link…: AppKit's Link Destination sheet, pixel-matched to macOS 27.3
// Golden Gate (NSTextRulerOptions.nib, 350×135 pt) in Dark & Light true sRGB:
// the window dims a little and a card 350 by 135 in its middle asks where the
// link leads, in a field three lines tall, over Remove Link, Cancel and OK,
// small controls all (11, buttons 20 tall). Return is OK, Escape Cancel.
Rectangle {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool forceFocus: false
    // Called with the address as typed, or "" to take the link away.
    property var then: null

    implicitWidth: 350
    implicitHeight: 135

    function ask(link, then) {
        field.text = link;
        sheet.then = then;
        visible = true;
        field.forceActiveFocus();
        field.selectAll();
    }
    function answer(what) {
        if (typeof what === "string" && /^(javascript|vbscript|data):/i.test(what.trim()))
            return;
        const then = sheet.then;
        sheet.then = null;
        visible = false;
        if (window && window.takeKeys)
            window.takeKeys();
        if (then && what !== null)
            then(what);
    }

    visible: matchNib
    radius: matchNib ? 0 : (window ? window.corner : 0)
    color: matchNib ? (dark ? "#2c2823" : "#ffffff") : (dark ? "#20000000" : "#2d000000")
    // Nothing under the card takes a click while it asks.
    MouseArea { visible: !sheet.matchNib; anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: (wheel) => wheel.accepted = true }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 350
        height: 135
        radius: 17
        color: sheet.dark ? "#2c2823" : "#ffffff"
        border.width: sheet.matchNib ? 0 : 1
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (sheet.dark ? "#9a9a9a" : "#444444") : (sheet.dark ? "#3f3d3d" : "#e5e5e5")
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.3
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 48
        }

        Label {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20.5
            text: qsTr("Link destination:")
            style: Theme.text.caption
            color: sheet.dark ? "#e2e1e1" : "#2c2c2c"
        }
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 19
            y: 42
            width: 312
            height: 47
            radius: 6
            color: sheet.dark ? "#191818" : "#ffffff"
            border.width: 1
            border.color: (field.activeFocus || sheet.forceFocus) ? "transparent" : ((Theme.increaseContrast || Theme.showBorders) ? (sheet.dark ? "#8a8888" : "#8c8c8c") : (sheet.dark ? "#383636" : "#e5e5e5"))
            // The ring a Mac draws round the field that has the keys.
            Rectangle {
                anchors.fill: parent
                anchors.margins: -3
                radius: parent.radius + 3
                visible: field.activeFocus || sheet.forceFocus
                color: "transparent"
                border.width: 3.5
                border.color: Theme.accentName === "blue" ? (sheet.dark ? "#2a6d9a" : "#97b7fb") : Qt.alpha(Theme.accent.bg, sheet.dark ? 0.55 : 0.42)
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.IBeamCursor
                onPressed: {
                    field.forceActiveFocus();
                    field.cursorPosition = field.length;
                }
            }
            TextEdit {
                id: field
                anchors.fill: parent
                anchors.margins: 4
                clip: true
                wrapMode: TextEdit.WrapAnywhere
                textFormat: TextEdit.PlainText
                font.family: Theme.uiFont
                font.pixelSize: Theme.text.caption.size
                font.variableAxes: ({ "opsz": Math.round(Theme.text.caption.size) })
                color: Theme.color.label.primary
                selectionColor: Theme.textHighlight
                selectedTextColor: Theme.color.label.primary
                renderType: Text.NativeRendering
                selectByMouse: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.answer(field.text); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.answer(field.text); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.answer(null); }
                Keys.onPressed: (event) => {
                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                        sheet.answer(null);
                        event.accepted = true;
                    }
                }
                Keys.onTabPressed: (event) => event.accepted = true
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; linkEditMenu.open(); }
                }
                Platform.Menu {
                    id: linkEditMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: field.canUndo; onTriggered: field.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: field.canRedo; onTriggered: field.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: field.selectedText.length > 0; onTriggered: field.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: field.selectedText.length > 0; onTriggered: field.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: field.canPaste; onTriggered: field.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: field.text.length > 0; onTriggered: field.selectAll() }
                }
            }
        }
        PushButton {
            dark: sheet.dark
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 99
            width: 86.5
            small: true
            face: sheet.dark ? "#423e3a" : "#efefef"
            text: qsTr("Remove Link")
            onClicked: sheet.answer("")
        }
        PushButton {
            dark: sheet.dark
            anchors.left: parent.left
            anchors.leftMargin: 210
            y: 99
            width: 56
            small: true
            face: sheet.dark ? "#423e3a" : "#efefef"
            text: qsTr("Cancel")
            onClicked: sheet.answer(null)
        }
        PushButton {
            dark: sheet.dark
            anchors.left: parent.left
            anchors.leftMargin: 274
            y: 99
            width: 56
            small: true
            primary: true
            face: sheet.dark ? "#423e3a" : "#efefef"
            text: qsTr("OK")
            onClicked: sheet.answer(field.text)
        }
    }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.answer(null)
    }


    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
