import QtQuick
import Qt.labs.platform as Platform
import Ambrosia

// The toolbar's search field, as Finder's search button opens into: the
// magnifier, a token once a suggestion is chosen, what's typed, and the
// clear button, ringed in the accent color while it has the keyboard.
// Under it while typing, Finder's suggestions: "Name Contains" (names
// only) and "Contains" (what's in files); one chosen becomes the token.
Item {
    id: field

    required property var finder
    readonly property string typed: finder.searchText.trim()
    readonly property var suggestions: finder.searchToken || typed === "" ? [] : [
        { header: qsTr("Filenames"), text: qsTr("Name Contains “%1”").arg(typed), mode: "name" },
        { header: qsTr("Content"), text: qsTr("Contains “%1”").arg(typed), mode: "content" },
    ]
    property bool suggesting: false
    property int lit: -1
    readonly property bool suggestionsShown: suggesting && suggestions.length > 0 && input.activeFocus

    function focusField() {
        input.forceActiveFocus();
    }
    function choose(i) {
        const s = suggestions[i];
        suggesting = false;
        lit = -1;
        if (s)
            finder.chooseSearchToken(s.mode);
    }

    implicitWidth: Finder.searchField
    implicitHeight: Finder.control

    Rectangle {
        // The focus ring.
        visible: input.activeFocus
        anchors.fill: parent
        anchors.margins: -Finder.searchRing
        radius: height / 2
        color: "transparent"
        border.width: Finder.searchRing
        border.color: Finder.focusRing
    }
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Finder.searchFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (Theme.dark ? "#9a9a9a" : "#444444") : Finder.capsuleRim
    }
    Glyph {
        anchors.left: parent.left
        anchors.leftMargin: Finder.searchGlyphX - width / 2
        anchors.verticalCenter: parent.verticalCenter
        name: "search"
        size: 16
        color: Theme.color.label.secondary
    }

    // The token: what it searches (NAME, CONTENTS) and the words.
    Row {
        id: token
        visible: field.finder.searchToken !== null
        anchors.left: parent.left
        anchors.leftMargin: Finder.searchTextX + 4
        anchors.verticalCenter: parent.verticalCenter
        Rectangle {
            width: mode.implicitWidth + 17
            height: Finder.tokenHeight
            topLeftRadius: Theme.isRtl ? 0 : 4
            bottomLeftRadius: Theme.isRtl ? 0 : 4
            topRightRadius: Theme.isRtl ? 4 : 0
            bottomRightRadius: Theme.isRtl ? 4 : 0
            color: Finder.tokenMode
            Label {
                id: mode
                anchors.left: parent.left
                anchors.leftMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                text: field.finder.searchToken?.mode === "content" ? qsTr("CONTENTS") : qsTr("NAME")
                style: Theme.text.caption
                font.pixelSize: 10
                font.weight: 700
                color: "white"
            }
            Glyph {
                anchors.right: parent.right
                anchors.rightMargin: 2
                anchors.verticalCenter: parent.verticalCenter
                name: "chevronDown"
                size: 9
                weight: 2.6
                color: "white"
            }
        }
        Rectangle {
            width: words.implicitWidth + 8
            height: Finder.tokenHeight
            topRightRadius: Theme.isRtl ? 0 : 4
            bottomRightRadius: Theme.isRtl ? 0 : 4
            topLeftRadius: Theme.isRtl ? 4 : 0
            bottomLeftRadius: Theme.isRtl ? 4 : 0
            color: Finder.tokenText
            Label {
                id: words
                anchors.left: parent.left
                anchors.leftMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                text: field.finder.searchToken?.text ?? ""
                color: Theme.color.label.primary
            }
        }
    }

    TextInput {
        id: input
        anchors.left: token.visible ? token.right : parent.left
        anchors.leftMargin: token.visible ? 3 : Finder.searchTextX
        anchors.right: clear.left
        anchors.rightMargin: 6
        horizontalAlignment: TextInput.AlignLeft
        anchors.verticalCenter: parent.verticalCenter
        clip: true
        font.family: Theme.uiFont
        font.pixelSize: Theme.text.body.size
        font.weight: Theme.text.body.weight
        font.letterSpacing: Theme.trackingFor(Theme.text.body.size, text)
        color: Theme.color.label.primary
        selectionColor: Theme.textHighlight
        selectedTextColor: Theme.color.label.primary
        selectByMouse: true
        renderType: Text.NativeRendering
        Timer {
            id: filesSearchDebounce
            interval: 80
            onTriggered: field.finder.typeSearch(input.text)
        }
        onTextEdited: {
            field.suggesting = text.trim() !== "";
            field.lit = -1;
            if (text === "") {
                filesSearchDebounce.stop();
                field.finder.typeSearch("");
            } else {
                filesSearchDebounce.restart();
            }
        }
        onActiveFocusChanged: if (!activeFocus) field.suggesting = false
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.RightButton
            onPressed: (mouse) => { mouse.accepted = true; searchMenu.open(); }
        }
        Platform.Menu {
            id: searchMenu
            onAboutToShow: { const w = field.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen++; }
            onAboutToHide: { const w = field.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen = Math.max(0, w.menusOpen - 1); }
            Platform.MenuItem { text: qsTr("Cut"); enabled: input.selectedText.length > 0; onTriggered: { input.cut(); field.finder.typeSearch(input.text); } }
            Platform.MenuItem { text: qsTr("Copy"); enabled: input.selectedText.length > 0; onTriggered: input.copy() }
            Platform.MenuItem { text: qsTr("Paste"); enabled: input.canPaste; onTriggered: { input.paste(); field.finder.typeSearch(input.text); } }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Select All"); enabled: input.text.length > 0; onTriggered: input.selectAll() }
            Platform.MenuItem { text: qsTr("Clear"); enabled: input.text.length > 0; onTriggered: { input.text = ""; field.finder.typeSearch(""); } }
        }
        Keys.onPressed: (event) => {
            const n = field.suggestions.length;
            switch (event.key) {
            case Qt.Key_Down:
                if (n > 0) {
                    field.suggesting = true;
                    field.lit = (field.lit + 1) % n;
                }
                break;
            case Qt.Key_Up:
                if (n > 0 && field.suggesting)
                    field.lit = Math.max(0, field.lit - 1);
                break;
            case Qt.Key_Return:
            case Qt.Key_Enter:
                if (filesSearchDebounce.running) {
                    filesSearchDebounce.stop();
                    field.finder.typeSearch(input.text);
                }
                if (field.suggestionsShown && field.lit >= 0)
                    field.choose(field.lit);
                else
                    field.suggesting = false;
                break;
            case Qt.Key_Escape:
                filesSearchDebounce.stop();
                if (field.suggestionsShown)
                    field.suggesting = false;
                else
                    field.finder.closeSearch();
                break;
            case Qt.Key_Period:
                if (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) {
                    filesSearchDebounce.stop();
                    if (field.suggestionsShown)
                        field.suggesting = false;
                    else
                        field.finder.closeSearch();
                    break;
                }
                return;
            case Qt.Key_Backspace:
                if (text === "" && field.finder.searchToken) {
                    field.finder.removeSearchToken();
                    break;
                }
                return;
            case Qt.Key_Tab:
                // ⌃Tab is the window's: the tab after this one.
                if (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier))
                    field.finder.stepTab(1);
                else
                    field.finder.focusResults();
                break;
            case Qt.Key_Backtab:
                if (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier))
                    field.finder.stepTab(-1);
                else
                    return;
                break;
            default:
                return;
            }
            event.accepted = true;
        }
        Connections {
            target: field.finder
            function onSearchTextChanged() {
                if (input.text !== field.finder.searchText)
                    input.text = field.finder.searchText;
            }
        }
        Component.onCompleted: text = field.finder.searchText
    }

    // The clear button ends the search.
    Rectangle {
        id: clear
        visible: field.finder.searchText !== "" || field.finder.searchToken !== null
        anchors.right: parent.right
        anchors.rightMargin: Finder.searchClearX - width / 2
        anchors.verticalCenter: parent.verticalCenter
        width: Finder.searchClear
        height: width
        radius: width / 2
        color: Finder.clearFill
        Repeater {
            model: [45, -45]
            Rectangle {
                required property var modelData
                anchors.centerIn: parent
                width: 7.5
                height: 1.6
                radius: 0.8
                rotation: modelData
                color: Finder.searchFill
            }
        }
        TapHandler {
            onTapped: field.finder.closeSearch()
        }
    }

    // Finder's suggestions, under the field.
    Rectangle {
        visible: field.suggestionsShown
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 1
        anchors.rightMargin: 1
        y: field.height
        height: Finder.suggestHeight
        radius: 12
        color: Finder.suggestFill
        border.width: 1
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (Theme.dark ? "#9a9a9a" : "#444444") : Finder.menuRim

        Repeater {
            model: field.suggestions
            Item {
                id: suggestion
                required property var modelData
                required property int index
                width: parent.width
                y: 11 + index * 57
                height: 46
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 15
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    y: 0
                    height: 18
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                    text: suggestion.modelData.header
                    style: Theme.text.caption
                    font.weight: 600
                    color: Theme.color.label.tertiary
                }
                Rectangle {
                    visible: field.lit === suggestion.index
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 7
                    anchors.rightMargin: 7
                    y: 18
                    height: 22
                    radius: 7
                    color: Theme.accent.bg
                }
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 17
                    anchors.right: parent.right
                    anchors.rightMargin: 17
                    y: 18
                    height: 22
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                    text: suggestion.modelData.text
                    color: field.lit === suggestion.index ? Theme.accent.fg : Theme.color.label.primary
                }
                HoverHandler {
                    onHoveredChanged: if (hovered) field.lit = suggestion.index
                }
                TapHandler {
                    onTapped: field.choose(suggestion.index)
                }
            }
        }
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 13
            anchors.rightMargin: 13
            y: 59
            height: 1
            color: Finder.suggestRule
        }
    }
}
