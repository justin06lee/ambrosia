import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Reminders

// File ▸ Save as Template… & File ▸ View Templates… sheet.
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property var window
    property bool dark: Look.dark
    // "save" or "manage"
    property string mode: "manage"
    property string templateName: ""
    property string sourceColor: "#007aff"
    property int sourceCount: 0
    property var templates: []

    signal saveRequested(string name)
    signal createFromTemplate(string id)
    signal deleteTemplate(string id)

    function openSave(list) {
        if (!list)
            return;
        mode = "save";
        templateName = list.name;
        sourceColor = list.color || "#007aff";
        sourceCount = (list.reminders || []).filter(r => r.completed === 0).length;
        visible = true;
        nameInput.forceActiveFocus();
        nameInput.selectAll();
    }
    function openManage(list) {
        mode = "manage";
        templates = list || [];
        visible = true;
    }
    function dismiss() {
        visible = false;
    }

    anchors.fill: parent
    visible: false
    z: 65

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: sheet.dismiss()
    }

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#4a000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: sheet.mode === "save" ? 390 : 450
        height: body.implicitHeight + 36
        radius: 14
        color: sheet.dark ? "#282726" : "#f6f6f6"
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#464544" : "#d4d4d4")
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.5 : 0.24
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 44
        }

        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

        Column {
            id: body
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 18
            spacing: 12

            Label {
                text: sheet.mode === "save" ? qsTr("Save as Template") : qsTr("Templates")
                font.pixelSize: 14
                font.weight: 700
                color: sheet.dark ? "#fbfbfb" : "#050505"
            }

            // Save mode
            Column {
                visible: sheet.mode === "save"
                width: parent.width
                spacing: 10

                Row {
                    spacing: 8
                    Rectangle {
                        width: 10; height: 10; radius: 5
                        anchors.verticalCenter: parent.verticalCenter
                        color: Look.shown(sheet.sourceColor)
                    }
                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: sheet.sourceCount === 1 ? qsTr("1 open reminder will be saved in this template.")
                                                      : qsTr("%1 open reminders will be saved in this template.").arg(sheet.sourceCount)
                        font.pixelSize: 12
                        color: sheet.dark ? "#b8b7b6" : "#666666"
                    }
                }
                Row {
                    width: parent.width
                    spacing: 8
                    Label {
                        width: 52
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignRight
                        text: qsTr("Name:")
                        font.pixelSize: 12
                        color: sheet.dark ? "#e5e5e5" : "#262626"
                    }
                    Rectangle {
                        width: parent.width - 60
                        height: 24
                        radius: 6
                        color: sheet.dark ? "#171717" : "#ffffff"
                        border.width: 1
                        border.color: nameInput.activeFocus ? Theme.accent.bg : (sheet.dark ? "#3f3e3e" : "#dcdcdc")
                        TextInput {
                            id: nameInput
                            anchors.fill: parent
                            anchors.leftMargin: 7
                            anchors.rightMargin: 7
                            verticalAlignment: TextInput.AlignVCenter
                            clip: true
                            text: sheet.templateName
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            color: sheet.dark ? "#fbfbfb" : "#111111"
                            selectionColor: Theme.textHighlight
                            selectedTextColor: sheet.dark ? "#fbfbfb" : "#111111"
                            selectByMouse: true
                            renderType: Text.NativeRendering
                            onTextEdited: sheet.templateName = text
                            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                                if (sheet.templateName.trim() !== "") {
                                    const chosen = sheet.templateName.trim();
                                    sheet.dismiss();
                                    sheet.saveRequested(chosen);
                                }
                            }
                            Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                                if (sheet.templateName.trim() !== "") {
                                    const chosen = sheet.templateName.trim();
                                    sheet.dismiss();
                                    sheet.saveRequested(chosen);
                                }
                            }
                            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.RightButton
                                onPressed: (mouse) => { mouse.accepted = true; tmplNameMenu.open(); }
                            }
                            Platform.Menu {
                                id: tmplNameMenu
                                onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                                onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                                Platform.MenuItem { text: qsTr("Undo"); enabled: nameInput.canUndo; onTriggered: nameInput.undo() }
                                Platform.MenuItem { text: qsTr("Redo"); enabled: nameInput.canRedo; onTriggered: nameInput.redo() }
                                Platform.MenuSeparator {}
                                Platform.MenuItem { text: qsTr("Cut"); enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.cut() }
                                Platform.MenuItem { text: qsTr("Copy"); enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.copy() }
                                Platform.MenuItem { text: qsTr("Paste"); enabled: nameInput.canPaste; onTriggered: nameInput.paste() }
                                Platform.MenuSeparator {}
                                Platform.MenuItem { text: qsTr("Select All"); enabled: nameInput.text.length > 0; onTriggered: nameInput.selectAll() }
                            }
                        }
                    }
                }
                Item {
                    width: parent.width
                    height: 26
                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8
                        PushButton { width: 72; height: 24; text: qsTr("Cancel"); onClicked: sheet.dismiss() }
                        PushButton {
                            width: 68; height: 24
                            text: qsTr("Save")
                            primary: true
                            enabled: sheet.templateName.trim() !== ""
                            onClicked: {
                                const chosen = sheet.templateName.trim();
                                sheet.dismiss();
                                sheet.saveRequested(chosen);
                            }
                        }
                    }
                }
            }

            // Manage mode
            Column {
                visible: sheet.mode === "manage"
                width: parent.width
                spacing: 10

                Rectangle {
                    width: parent.width
                    height: Math.max(96, Math.min(240, tmplCol.implicitHeight + 8))
                    radius: 8
                    color: sheet.dark ? "#1e1e1e" : "#ffffff"
                    border.width: 1
                    border.color: sheet.dark ? "#3e3e3e" : "#e5e5e5"

                    Label {
                        visible: sheet.templates.length === 0
                        anchors.centerIn: parent
                        width: parent.width - 32
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        text: qsTr("No Templates Yet\nChoose File ▸ Save as Template… to turn any list into a reusable template.")
                        font.pixelSize: 12
                        color: sheet.dark ? "#909090" : "#888888"
                    }

                    Flickable {
                        visible: sheet.templates.length > 0
                        anchors.fill: parent
                        anchors.margins: 4
                        contentHeight: tmplCol.implicitHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        Column {
                            id: tmplCol
                            width: parent.width
                            spacing: 2
                            Repeater {
                                model: sheet.templates
                                delegate: Rectangle {
                                    required property var modelData
                                    width: parent.width
                                    height: 36
                                    radius: 6
                                    color: rowHover.hovered ? (sheet.dark ? "#2c2b2a" : "#f2f2f2") : "transparent"
                                    HoverHandler { id: rowHover }
                                    Rectangle {
                                        anchors.left: parent.left
                                        anchors.leftMargin: 8
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 10; height: 10; radius: 5
                                        color: Look.shown(modelData.color || "#007aff")
                                    }
                                    Column {
                                        anchors.left: parent.left
                                        anchors.leftMargin: 24
                                        anchors.right: parent.right
                                        anchors.rightMargin: 154
                                        anchors.verticalCenter: parent.verticalCenter
                                        Label {
                                            width: parent.width
                                            elide: Text.ElideRight
                                            text: modelData.name
                                            font.pixelSize: 12
                                            font.weight: 600
                                            color: sheet.dark ? "#fbfbfb" : "#111111"
                                        }
                                        Label {
                                            text: (modelData.reminders?.length ?? 0) === 1
                                                ? qsTr("1 reminder") : qsTr("%1 reminders").arg(modelData.reminders?.length ?? 0)
                                            font.pixelSize: 10
                                            color: sheet.dark ? "#9a9a9a" : "#777777"
                                        }
                                    }
                                    Row {
                                        anchors.right: parent.right
                                        anchors.rightMargin: 6
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 6
                                        PushButton {
                                            width: 82; height: 22
                                            text: qsTr("Create List")
                                            primary: true
                                            onClicked: {
                                                const id = modelData.id;
                                                sheet.dismiss();
                                                sheet.createFromTemplate(id);
                                            }
                                        }
                                        PushButton {
                                            width: 54; height: 22
                                            text: qsTr("Delete")
                                            onClicked: sheet.deleteTemplate(modelData.id)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Item {
                    width: parent.width
                    height: 26
                    PushButton {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: 68; height: 24
                        text: qsTr("Done")
                        onClicked: sheet.dismiss()
                    }
                }
            }
        }
    }
    FocusTrap {
        active: sheet.visible
        target: card
        initialFocus: sheet.mode === "save" ? nameInput : null
        selectInitialText: sheet.mode === "save"
    }
}
