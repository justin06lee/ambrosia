import QtQuick
import Qt.labs.platform as Platform
import Ambrosia

// An item's tags, a token each, then a field for another, as Get Info and
// the preview show them: Return adds what is typed (a new tag joins the
// sidebar), ⌫ in the empty field takes the last away.
Rectangle {
    id: field

    required property var item // an ItemInfo
    // Get Info rules the field's edge while it is empty or typed in; the
    // preview's is only its fill.
    property bool ruled: true
    // Where the tokens and the typing start, and how big "Add Tags…" is.
    property real inset: 4
    property real textTop: 9
    property int placeholderSize: 13
    property color placeholderColor: Theme.color.label.secondary
    property real boxRadius: 5
    property color ruleColor: Finder.infoRule

    radius: boxRadius
    color: "transparent"
    border.width: ruled ? 1 : 0
    border.color: tagInput.activeFocus ? "transparent" : (field.item.tags.length === 0 ? field.ruleColor : "transparent")
    Rectangle {
        visible: field.ruled && tagInput.activeFocus
        anchors.fill: parent
        anchors.margins: -2.5
        radius: 7.5
        color: "transparent"
        border.width: 2.5
        border.color: Finder.focusRing
    }
    TapHandler { onTapped: tagInput.forceActiveFocus() }

    Flow {
        x: field.inset
        y: field.item.tags.length > 0 ? 2 : field.textTop
        width: parent.width - 2 * field.inset
        spacing: 2
        Repeater {
            model: field.item.tags
            Rectangle {
                id: token
                required property string modelData
                readonly property string color_: Tags.colorOf(modelData)
                width: tokenText.implicitWidth + 9
                height: 14
                radius: 2
                color: Finder.tagToken(color_)
                Label {
                    id: tokenText
                    anchors.centerIn: parent
                    font.pixelSize: 11
                    text: Tags.displayName(token.modelData)
                    color: Finder.tagTokenText(token.color_)
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    enabled: !tagInput.readOnly
                    onPressed: (mouse) => {
                        mouse.accepted = true;
                        tokenMenu.tagName = token.modelData;
                        tokenMenu.open();
                    }
                }
            }
        }
        TextInput {
            id: tagInput
            width: Math.max(80, contentWidth + 8)
            height: 14
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            readOnly: !field.item.url.toString().startsWith("file:")
            Accessible.role: Accessible.EditableText
            Accessible.name: qsTr("Tags")
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: Theme.color.label.primary
            selectionColor: Theme.textHighlight
            selectedTextColor: Theme.color.label.primary
            selectByMouse: true
            renderType: Text.NativeRendering
            function commitTyped(raw) {
                if (readOnly)
                    return;
                const parts = String(raw || "").split(",");
                for (let i = 0; i < parts.length; ++i) {
                    const one = parts[i].trim();
                    if (one !== "")
                        Tags.add([field.item.url], one);
                }
            }
            onTextEdited: {
                if (!readOnly && text.indexOf(",") >= 0) {
                    const idx = text.lastIndexOf(",");
                    commitTyped(text.slice(0, idx));
                    text = text.slice(idx + 1).replace(/^\s+/, "");
                }
            }
            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                if (text.trim() !== "")
                    commitTyped(text);
                text = "";
            }
            Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } Keys.returnPressed(event); }
            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                text = "";
                focus = false;
            }
            Keys.onPressed: (event) => {
                if (!readOnly && event.key === Qt.Key_Backspace && text === "" && field.item.tags.length > 0) {
                    Tags.remove([field.item.url], field.item.tags[field.item.tags.length - 1]);
                    event.accepted = true;
                }
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => {
                    mouse.accepted = true;
                    tagInput.forceActiveFocus();
                    tagInputMenu.open();
                }
            }
            Label {
                visible: field.item.tags.length === 0 && tagInput.text === ""
                x: -1
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: field.placeholderSize
                font.weight: 400
                text: qsTr("Add Tags…")
                color: field.placeholderColor
            }
        }
    }

    Platform.Menu {
        id: tokenMenu
        property string tagName: ""
        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
        Platform.MenuItem {
            text: tokenMenu.tagName !== "" ? qsTr("Remove Tag “%1”").arg(tokenMenu.tagName.replace(/&/g, "&&")) : qsTr("Remove Tag")
            enabled: !tagInput.readOnly && tokenMenu.tagName !== ""
            onTriggered: Tags.remove([field.item.url], tokenMenu.tagName)
        }
        Platform.MenuItem {
            text: qsTr("Copy Tag Name")
            enabled: tokenMenu.tagName !== ""
            onTriggered: FileOps.copyText(tokenMenu.tagName)
        }
    }
    Platform.Menu {
        id: tagInputMenu
        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Cut"); enabled: !tagInput.readOnly && tagInput.selectedText.length > 0; onTriggered: tagInput.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: tagInput.selectedText.length > 0; onTriggered: tagInput.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: !tagInput.readOnly && tagInput.canPaste; onTriggered: tagInput.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: tagInput.text.length > 0; onTriggered: tagInput.selectAll() }
    }
}
