import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Preview

// Go ▸ Go to Page… (⌥⌘G), pixel-matched to live active macOS 27.3 Preview's
// 184×92 pt sheet (radius 22): "Go to page:" (11 pt) beside a 74.5×22
// left-aligned text field with 3 pt focus ring, and two 66×24 buttons.
Rectangle {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property var window
    property int pages: 1
    property var then: null
    property bool forceFocus: false
    readonly property bool useLogical: Boolean(window && window.pdf && Prefs.logicalPages)
    function resolvePage(raw) {
        const clean = String(raw || "").trim();
        if (clean === "") return 0;
        if (useLogical && window.doc) {
            const idx = window.doc.pageIndexForLabel(clean);
            if (idx >= 0) return idx + 1;
        }
        const n = parseInt(clean, 10) || 0;
        return (n >= 1 && n <= pages) ? n : 0;
    }
    readonly property int page: resolvePage(entry.text)
    readonly property bool fine: page >= 1 && page <= pages

    function ask(current, pages, then) {
        sheet.pages = pages;
        entry.text = String(current);
        sheet.then = then;
        visible = true;
        entry.forceActiveFocus();
        entry.selectAll();
    }
    function done(ok) {
        const typed = resolvePage(entry.text);
        if (ok && (typed < 1 || typed > pages))
            return;
        const then = sheet.then;
        sheet.then = null;
        visible = false;
        window.takeKeys();
        if (ok && then)
            then(typed);
    }

    visible: false
    radius: window.corner
    color: Theme.dark ? "#20000000" : "#2d000000"
    // Nothing under the card takes a click while it asks.
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: (wheel) => wheel.accepted = true }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 184
        height: 92
        radius: 22
        color: Theme.dark ? "#312d2b" : "#ffffff"
        layer.enabled: true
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
            anchors.verticalCenter: pageBox.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: qsTr("Go to page:")
            style: Theme.text.caption
            font.weight: Theme.dark ? 500 : 400
            color: Theme.dark ? "#e4e4e4" : "#262626"
        }

        Rectangle {
            id: pageBox
            readonly property bool focused: entry.activeFocus || sheet.forceFocus
            anchors.left: parent.left
            anchors.leftMargin: 89.5
            y: 20
            width: 74.5
            height: 22
            radius: 6
            color: Theme.dark ? "#191818" : "#ffffff"
            border.width: 1
            border.color: focused ? "transparent" : ((Theme.increaseContrast || Theme.showBorders) ? (Theme.dark ? "#888685" : "#8c8c8c") : (Theme.dark ? "#353332" : "#dcdcdc"))
            Accessible.role: Accessible.EditableText
            Accessible.name: qsTr("Page")
            Rectangle {
                visible: pageBox.focused
                anchors.fill: parent
                anchors.margins: -3
                radius: 9
                color: "transparent"
                border.width: 3
                border.color: Theme.accentName === "blue" ? (Theme.dark ? "#3374a2" : "#8daef2") : Qt.alpha(Theme.accent.bg, Theme.dark ? 0.55 : 0.42)
            }
            TextInput {
                id: entry
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: TextInput.AlignLeft
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Theme.dark ? 500 : 400
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                color: Theme.dark ? "#e4e4e4" : "#262626"
                selectionColor: Theme.accentName === "blue" ? (Theme.dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
                selectedTextColor: Theme.dark ? "#ffffff" : "#000000"
                selectByMouse: true
                clip: true
                IntValidator { id: numericValidator; bottom: 1; top: 99999 }
                validator: sheet.useLogical ? null : numericValidator
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.done(true); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.done(true); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.done(false); }
                Keys.onUpPressed: {
                    const cur = Math.max(1, Math.min(sheet.pages, (sheet.resolvePage(text) || 1) + 1));
                    text = sheet.useLogical ? sheet.window.pageLabelFor(cur - 1) : String(cur);
                    selectAll();
                }
                Keys.onDownPressed: {
                    const cur = Math.max(1, Math.min(sheet.pages, (sheet.resolvePage(text) || 1) - 1));
                    text = sheet.useLogical ? sheet.window.pageLabelFor(cur - 1) : String(cur);
                    selectAll();
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; goEntryMenu.open(); }
                }
                Platform.Menu {
                    id: goEntryMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: entry.canUndo; onTriggered: entry.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: entry.canRedo; onTriggered: entry.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: entry.selectedText.length > 0; onTriggered: entry.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: entry.selectedText.length > 0; onTriggered: entry.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: entry.canPaste; onTriggered: entry.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: entry.text.length > 0; onTriggered: entry.selectAll() }
                }
            }
        }

        PushButton {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 48
            width: 66
            height: 24
            radius: 5.5
            face: Theme.dark ? "#44403d" : "#efefef"
            text: qsTr("Cancel")
            onClicked: sheet.done(false)
        }
        PushButton {
            anchors.left: parent.left
            anchors.leftMargin: 98
            y: 48
            width: 66
            height: 24
            radius: 5.5
            text: qsTr("OK")
            primary: true
            enabled: sheet.fine
            onClicked: sheet.done(true)
        }
    }
    FocusTrap {
        active: sheet.visible
        target: card
        initialFocus: entry
        selectInitialText: true
    }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: sheet.done(false)
    }
}
