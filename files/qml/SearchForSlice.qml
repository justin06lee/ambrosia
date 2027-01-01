import QtQuick
import Ambrosia

// Finder inline search-query slice, pixel-matched to macOS 27.3 Finder's
// SearchForSlice.nib (272×32 pt).
Rectangle {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 272
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    color: embedded ? (dark ? "#201e1d" : "#f6f6f6") : (dark ? "#242222" : "#ffffff")

    property bool dark: Theme.dark
    property bool embedded: false
    property string label: qsTr("Search for:")
    property var suggestions: []
    property bool showSuggestions: false
    property alias text: input.text
    property alias fieldInput: input

    signal accepted(string query)
    signal edited(string query)
    signal cancelled()

    readonly property var filteredSuggestions: {
        const src = Array.isArray(suggestions) ? suggestions : [];
        const q = String(input.text || "").trim().toLowerCase();
        const out = [];
        for (let i = 0; i < src.length; ++i) {
            const item = src[i];
            const name = typeof item === "string" ? item : String((item && item.name) || "");
            if (!name) continue;
            if (q === "" || name.toLowerCase().indexOf(q) >= 0)
                out.push({ name: name, color: (item && item.color) ? String(item.color) : "" });
        }
        return out;
    }

    function pickSuggestion(name) {
        input.text = name;
        showSuggestions = false;
        accepted(name);
    }

    readonly property color headingInk: dark ? "#dadada" : "#515151"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color inputInk: dark ? "#fafafa" : "#060606"

    Text {
        anchors.left: parent.left; anchors.leftMargin: 10; y: 8; height: 15
        text: root.label
        color: root.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ "opsz": 12 })
        renderType: Text.NativeRendering
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        id: fieldBox
        anchors.left: parent.left; anchors.leftMargin: 84
        anchors.right: parent.right; anchors.rightMargin: 9
        y: 4
        height: 24; radius: 7
        color: root.fieldFill
        border.width: input.activeFocus ? 2 : 1
        border.color: input.activeFocus ? Theme.accent.bg : root.fieldBorder

        TextInput {
            id: input
            objectName: "searchForSliceInput"
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            color: root.inputInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            selectByMouse: true
            clip: true
            onActiveFocusChanged: if (activeFocus && root.filteredSuggestions.length > 0) root.showSuggestions = true
            onTextEdited: {
                root.showSuggestions = root.filteredSuggestions.length > 0;
                root.edited(text);
            }
            onAccepted: {
                const trimmed = text.trim();
                const list = root.filteredSuggestions;
                if (list.length > 0) {
                    const exact = list.find(s => s.name.toLowerCase() === trimmed.toLowerCase());
                    if (exact) {
                        root.pickSuggestion(exact.name);
                        return;
                    }
                    if (trimmed !== "") {
                        root.pickSuggestion(list[0].name);
                        return;
                    }
                }
                root.showSuggestions = false;
                root.accepted(text);
            }
            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                if (root.showSuggestions)
                    root.showSuggestions = false;
                else
                    root.cancelled();
                event.accepted = true;
            }
        }
    }

    // Existing tag suggestions dropdown (exact tag names so partial typing never yields empty results)
    Rectangle {
        id: suggestionPopup
        objectName: "searchForSuggestionsPopup"
        visible: root.visible && root.showSuggestions && root.filteredSuggestions.length > 0
        anchors.left: fieldBox.left
        y: fieldBox.y + fieldBox.height + 2
        width: Math.min(260, fieldBox.width)
        height: Math.min(168, sugCol.implicitHeight + 8)
        radius: 8
        z: 30
        color: root.dark ? "#2c2b2a" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#4a4948" : "#d6d6d6"

        Flickable {
            anchors.fill: parent
            anchors.margins: 4
            contentHeight: sugCol.implicitHeight
            clip: true
            Column {
                id: sugCol
                width: parent.width
                Repeater {
                    model: root.filteredSuggestions
                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        objectName: "searchForSuggestion_" + index
                        width: parent.width
                        height: 24
                        radius: 5
                        color: sugMa.containsMouse ? Theme.accent.bg : "transparent"
                        Row {
                            anchors.left: parent.left
                            anchors.leftMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 7
                            Rectangle {
                                visible: modelData.color !== ""
                                anchors.verticalCenter: parent.verticalCenter
                                width: 9; height: 9; radius: 4.5
                                color: Theme.color.palette[modelData.color] ?? modelData.color
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.name
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont
                                font.pixelSize: 12
                                font.variableAxes: ({ "opsz": 12 })
                                renderType: Text.NativeRendering
                                color: sugMa.containsMouse ? "#ffffff" : root.inputInk
                            }
                        }
                        MouseArea {
                            id: sugMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.pickSuggestion(modelData.name)
                        }
                    }
                }
            }
        }
    }
}
