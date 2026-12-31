import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Settings

// A sheet to choose one of many (a language, a time zone, an app): a title and
// a search field over a list, as System Settings' Add language sheet has it,
// 515 wide, its rows 23 tall.
Sheet {
    id: sheet

    property string title
    property var items: [] // [{value, text}]
    signal picked(string value)

    property string chosen
    readonly property var shown: {
        const words = search.text.trim().toLowerCase();
        return words === "" ? items : items.filter(each =>
            each.text.toLowerCase().includes(words)
            || (each.sub && each.sub.toLowerCase().includes(words)));
    }

    sheetWidth: 515
    below: 24
    onOpenChanged: {
        chosen = "";
        search.text = "";
        if (open) search.forceActiveFocus();
    }
    function stepChoice(delta) {
        const list = shown;
        if (!list || list.length === 0) return;
        let idx = -1;
        for (let i = 0; i < list.length; i++) {
            if (list[i].value === chosen) { idx = i; break; }
        }
        const next = idx < 0 ? (delta > 0 ? 0 : list.length - 1) : Math.max(0, Math.min(list.length - 1, idx + delta));
        chosen = list[next].value;
        chooserList.positionViewAtIndex(next, ListView.Contain);
    }
    onAccepted: {
        if (chosen === "")
            return;
        picked(chosen);
        close();
    }

    Item {
        width: parent.width
        height: 26
        Label {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: sheet.title
            font.weight: 600
        }
        Rectangle {
            anchors.right: parent.right
            width: 162
            height: 26
            radius: 13
            color: Look.face
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: Theme.increaseContrast
                ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
                : (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
            Rectangle {
                visible: search.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: 16
                color: "transparent"
                border.width: 3
                border.color: Look.focusRing
            }
            Glyph {
                anchors.left: parent.left; anchors.leftMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                size: 14
                name: "search"
                color: Theme.color.label.secondary
            }
            Label {
                visible: search.text === ""
                anchors.left: parent.left; anchors.leftMargin: 26
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Search")
                color: Theme.color.label.tertiary
            }
            TextInput {
                id: search
                anchors.left: parent.left; anchors.leftMargin: 26
                width: parent.width - 34
                anchors.verticalCenter: parent.verticalCenter
                font.family: Theme.uiFont
                font.pixelSize: Theme.text.body.size
                color: Theme.color.label.primary
                selectionColor: Theme.textHighlight
                selectedTextColor: Theme.color.label.primary
                renderType: Text.NativeRendering
                selectByMouse: true
                activeFocusOnTab: true
                clip: true
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Search")
                Keys.onDownPressed: sheet.stepChoice(1)
                Keys.onUpPressed: sheet.stepChoice(-1)
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; searchMenu.open(); }
                }
                Platform.Menu {
                    id: searchMenu
                    onAboutToShow: { const w = search.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen++; }
                    onAboutToHide: { const w = search.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen = Math.max(0, w.menusOpen - 1); }
                    Platform.MenuItem { text: qsTr("Cut"); enabled: search.selectedText.length > 0; onTriggered: search.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: search.selectedText.length > 0; onTriggered: search.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: search.canPaste; onTriggered: search.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: search.text.length > 0; onTriggered: search.selectAll() }
                }
            }
        }
    }
    Rectangle {
        width: parent.width
        height: 300
        radius: Look.boxRadius
        color: Look.box
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: Theme.increaseContrast
            ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
            : (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
        ListView {
            id: chooserList
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: sheet.shown
            delegate: Rectangle {
                id: row
                required property var modelData
                readonly property bool isChosen: sheet.chosen === modelData.value
                width: ListView.view.width
                height: 24
                radius: 6
                color: isChosen ? Look.accentBlue : "transparent"
                Label {
                    anchors.left: parent.left; anchors.leftMargin: 12
                    width: parent.width - 24
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: row.modelData.sub ? row.modelData.text + " — " + row.modelData.sub : row.modelData.text
                    color: row.isChosen ? Theme.accent.fg : Theme.color.label.primary
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: sheet.chosen = row.modelData.value
                    onDoubleClicked: sheet.accepted()
                }
            }
        }
    }

    trailing: [
        PushButton {
            text: qsTr("Cancel")
            minimumWidth: 80
            onClicked: sheet.close()
        },
        PushButton {
            text: qsTr("Add")
            primary: true
            minimumWidth: 80
            enabled: sheet.chosen !== ""
            onClicked: sheet.accepted()
        }
    ]
}
