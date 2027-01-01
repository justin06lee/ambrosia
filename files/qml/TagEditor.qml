import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Effects
import Ambrosia
import Files

// Tags… from the shortcut menu: Finder's tag popover. The tags every item
// has are tokens in a field; typing a name and Return gives it to all (a
// new tag joins the sidebar), ⌫ in the empty field takes the last away, and
// the tags they don't all have are listed under it, a click to add one.
Controls.Popup {
    id: editor

    property var urls: []
    property var common: []
    readonly property string heading: {
        if (urls.length === 1) {
            const p = String(urls[0]).replace(/\/+$/, "");
            const slash = p.lastIndexOf("/");
            const rawName = slash >= 0 ? p.slice(slash + 1) : p;
            let name = rawName;
            try { name = decodeURIComponent(rawName); } catch (e) {}
            return name !== "" ? qsTr("Assign tags to “%1”").arg(name) : qsTr("Assign tags");
        }
        return urls.length > 1 ? qsTr("Assign tags to %1 items").arg(urls.length) : qsTr("Assign tags");
    }
    function refresh() { common = urls.length > 0 ? Tags.common(urls) : []; }
    function openAt(x, y) {
        refresh();
        input.text = "";
        const root = parent;
        editor.x = Math.max(4, Math.min(x, root.width - width - 4));
        editor.y = y + implicitHeight + 4 <= root.height ? y : Math.max(4, y - implicitHeight);
        open();
        input.forceActiveFocus();
    }
    function add(name) {
        if (name.trim() === "")
            return;
        Tags.add(urls, name);
        refresh();
    }

    Connections {
        target: Tags
        function onChanged() { if (editor.opened) editor.refresh(); }
    }

    parent: Controls.Overlay.overlay
    width: 226
    padding: 0
    focus: true
    closePolicy: Controls.Popup.CloseOnEscape | Controls.Popup.CloseOnPressOutside

    background: Rectangle {
        radius: 22
        color: Theme.dark ? "#3e3e3d" : "#fbfbfb"
        border.width: 0.5
        border.color: Theme.dark ? "#787775" : "#e0e1e2"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.5 : 0.2
            shadowBlur: 0.8
            shadowVerticalOffset: 4
            blurMax: 24
        }
    }

    contentItem: Column {
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        topPadding: 4
        bottomPadding: 14
        spacing: 0

        Label {
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 10
            height: 18
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideMiddle
            text: editor.heading
            font.pixelSize: 12
            font.weight: 500
            color: Theme.dark ? "#e8e8e8" : "#3a3a3a"
        }
        Item { width: 1; height: 3 }
        Rectangle {
            id: tagField
            anchors.left: parent.left
            anchors.leftMargin: 4
            anchors.right: parent.right
            anchors.rightMargin: 4
            height: Math.max(25, tokens.implicitHeight + 7)
            radius: 6
            color: Theme.dark ? "#1d1d1d" : "#ffffff"
            border.width: 1
            border.color: Theme.dark ? "#525151" : "#dcdcdc"
            TapHandler { onTapped: input.forceActiveFocus() }
            Flow {
                id: tokens
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.right: parent.right
                anchors.rightMargin: 6
                y: 3.5
                spacing: 3
                Repeater {
                    model: editor.common
                    Rectangle {
                        id: token
                        required property string modelData
                        readonly property string color_: Tags.colorOf(modelData)
                        width: tokenText.implicitWidth + 10
                        height: 18
                        radius: 3
                        color: Finder.tagToken(color_)
                        Label {
                            id: tokenText
                            anchors.centerIn: parent
                            text: Tags.displayName(token.modelData)
                            color: Finder.tagTokenText(token.color_)
                        }
                    }
                }
                TextInput {
                    id: input
                    width: Math.max(60, contentWidth + 8)
                    height: 18
                    verticalAlignment: TextInput.AlignVCenter
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: Theme.color.label.primary
                    selectionColor: Theme.textHighlight
                    selectedTextColor: Theme.color.label.primary
                    selectByMouse: true
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                        editor.add(text);
                        text = "";
                    }
                    Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } Keys.returnPressed(event); }
                    Keys.onPressed: (event) => {
                        if (event.key === Qt.Key_Backspace && text === "" && editor.common.length > 0) {
                            Tags.remove(editor.urls, editor.common[editor.common.length - 1]);
                            editor.refresh();
                            event.accepted = true;
                        }
                    }
                    Label {
                        visible: false
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Add Tags…")
                        color: Theme.color.label.tertiary
                    }
                }
            }
        }
        Item { width: 1; height: 17 }
        // The tags not on every item yet, those matching what's typed.
        Column {
            width: editor.width
            Repeater {
                model: Tags.all.filter(tag => editor.common.indexOf(tag.name) < 0
                    && tag.name.toLowerCase().indexOf(input.text.trim().toLowerCase()) >= 0)
                Item {
                    id: choice
                    required property var modelData
                    width: parent.width
                    height: 19
                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        height: parent.height
                        radius: 5
                        visible: pick.hovered
                        color: Theme.accent.bg
                    }
                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 19
                        anchors.verticalCenter: parent.verticalCenter
                        width: 10
                        height: 10
                        radius: 5
                        color: choice.modelData.color !== "" ? Finder.tagFill[choice.modelData.color] : "transparent"
                        border.width: 1
                        border.color: choice.modelData.color !== "" ? Finder.tagRim[choice.modelData.color] : Theme.color.label.tertiary
                    }
                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: 34
                        anchors.verticalCenter: parent.verticalCenter
                        text: choice.modelData.label ?? Tags.displayName(choice.modelData.name)
                        color: pick.hovered ? Theme.accent.fg : Theme.color.label.primary
                    }
                    HoverHandler { id: pick }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            editor.add(choice.modelData.name);
                            input.text = "";
                        }
                    }
                }
            }
        }
    }
}
