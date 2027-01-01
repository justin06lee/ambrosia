import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Notes
import "notes.mjs" as Logic

// Edit ▸ Add Link…: the window dims and a card asks where the link goes
// and what it reads (a Mac's words: Link To, Name; its is a popover at the
// selection, this is the card our other questions are). Return adds it,
// Escape doesn't; a link already there can be taken away.
Rectangle {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property var window
    property bool editing: false
    property var then: null
    readonly property string address: Logic.addressOf(where.text)
    readonly property var noteRows: window && window.rows ? window.rows : (window && window.main ? window.main.rows : [])
    readonly property var suggestions: Logic.matchingNotes(noteRows, where.text, window ? window.chosen : "")

    // `then` is told { link, name }, or { remove: true }.
    function ask(link, name, then) {
        editing = link !== "";
        where.text = link;
        named.text = name;
        sheet.then = then;
        visible = true;
        where.forceActiveFocus();
        where.selectAll();
    }
    function done(answer) {
        if (answer && !answer.remove && address === "")
            return;
        const then = sheet.then;
        sheet.then = null;
        visible = false;
        window.takeKeys();
        if (answer && then)
            then(answer);
    }

    visible: false
    radius: window.corner
    color: Look.dim
    // Nothing under the card takes a click while it asks; clicking outside dismisses.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        hoverEnabled: true
        onPressed: sheet.done(null)
        onWheel: (wheel) => wheel.accepted = true
    }

    component Field: Rectangle {
        id: field
        property alias text: entry.text
        property string hint
        property string name
        function selectAll() { entry.selectAll(); }
        function take() { entry.forceActiveFocus(); }
        activeFocusOnTab: false
        onActiveFocusChanged: if (activeFocus) entry.forceActiveFocus()
        height: 24
        radius: 6
        color: Look.field
        border.width: 1
        border.color: entry.activeFocus ? "transparent"
            : Theme.increaseContrast ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
            : Look.fieldRim
        Rectangle {
            visible: entry.activeFocus
            anchors.fill: parent
            anchors.margins: -2.5
            radius: parent.radius + 2.5
            color: "transparent"
            border.width: 2.5
            border.color: Look.focusRing
        }
        Accessible.role: Accessible.EditableText
        Accessible.name: name
        Label {
            visible: entry.text === ""
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            text: field.hint
            color: Theme.color.label.tertiary
        }
        TextInput {
            id: entry
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: Theme.color.label.primary
            selectionColor: Theme.textHighlight
            selectedTextColor: Theme.color.label.primary
            selectByMouse: true
            clip: true
            activeFocusOnTab: true
            Accessible.role: Accessible.EditableText
            Accessible.name: field.placeholder || qsTr("Link")
            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.done({ link: sheet.address, name: named.text.trim() }); }
            Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.done({ link: sheet.address, name: named.text.trim() }); }
            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.done(null); }
            Keys.onPressed: (event) => {
                if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                    sheet.done(null);
                    event.accepted = true;
                }
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => { mouse.accepted = true; linkFieldMenu.open(); }
            }
            Platform.Menu {
                id: linkFieldMenu
                onAboutToShow: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen++
                onAboutToHide: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen = Math.max(0, sheet.window.menusOpen - 1)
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

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 360
        height: column.height + 36
        radius: 16
        color: Look.sheetFill
        border.width: 1
        border.color: Theme.increaseContrast
            ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (Theme.dark ? "#3c3833" : "#e8e8e8")
        MouseArea { anchors.fill: parent; z: -1 }
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.3
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 48
        }

        Column {
            id: column
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.right: parent.right
            anchors.rightMargin: 18
            y: 18
            spacing: 10

            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: sheet.editing ? qsTr("Edit Link") : qsTr("Add Link")
                style: Theme.text.headline
            }
            Item { width: 1; height: 1 }
            Row {
                spacing: 8
                Label { width: 58; height: 22; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: qsTr("Link To:") }
                Field { id: where; width: column.width - 66; hint: qsTr("Enter a URL or search notes…"); name: "Link To" }
            }
            // Matching note suggestions for internal note-to-note links.
            Rectangle {
                visible: sheet.suggestions.length > 0
                anchors.left: parent.left
                anchors.leftMargin: 66
                anchors.right: parent.right
                height: suggCol.implicitHeight + 6
                radius: 7
                color: Look.field
                border.width: 1
                border.color: Look.fieldRim
                Column {
                    id: suggCol
                    anchors.left: parent.left
                    anchors.leftMargin: 3
                    anchors.right: parent.right
                    anchors.rightMargin: 3
                    y: 3
                    Repeater {
                        model: sheet.suggestions
                        delegate: Rectangle {
                            required property var modelData
                            width: parent.width
                            height: 24
                            radius: 5
                            color: suggMa.containsMouse ? Theme.accent.bg : "transparent"
                            Label {
                                anchors.left: parent.left
                                anchors.leftMargin: 7
                                anchors.right: parent.right
                                anchors.rightMargin: 7
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                text: (modelData.title || qsTr("Untitled Note")) + (modelData.folder && modelData.folder !== Logic.home ? "  —  " + modelData.folder : "")
                                font.pixelSize: 12
                                color: suggMa.containsMouse ? "#ffffff" : Theme.color.label.primary
                            }
                            MouseArea {
                                id: suggMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    where.text = Logic.noteLinkOf(modelData);
                                    if (named.text.trim() === "")
                                        named.text = modelData.title;
                                }
                            }
                        }
                    }
                }
            }
            Row {
                spacing: 8
                Label { width: 58; height: 22; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: qsTr("Name:") }
                Field { id: named; width: column.width - 66; hint: qsTr("Optional"); name: "Name" }
            }
            Item { width: 1; height: 2 }
            Item {
                width: parent.width
                height: 24
                PushButton {
                    visible: sheet.editing
                    anchors.left: parent.left
                    height: 24
                    text: qsTr("Remove Link")
                    onClicked: sheet.done({ remove: true })
                }
                Row {
                    anchors.right: parent.right
                    spacing: 8
                    PushButton { width: 76; height: 24; text: qsTr("Cancel"); onClicked: sheet.done(null) }
                    PushButton { width: 76; height: 24; text: qsTr("Done"); primary: true; enabled: sheet.address !== ""; onClicked: sheet.done({ link: sheet.address, name: named.text.trim() }) }
                }
            }
        }
    }
    FocusTrap {
        active: sheet.visible
        target: card
    }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: sheet.done(null)
    }
}
