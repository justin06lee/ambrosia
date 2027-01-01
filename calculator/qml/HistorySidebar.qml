import QtQuick
import QtQuick.Shapes
import Qt.labs.platform as Platform
import Ambrosia
import "history.mjs" as History
import "calc.mjs" as Calc

// The sums worked out, down the window's left (View ▸ Show History),
// measured from macOS 27's Calculator (2026-12-03): 220 wide on a ground a
// shade warmer than the keys'; each day's heading 36 tall (11 bold, a
// hairline 10.5 over the first sum), each sum 64 tall, what was asked small
// and gray over what it came to, the chosen one on a rounded fill 10 in
// from each side. A click on one shows it again in the display, to be
// carried on from; with Command or Shift several are chosen (the fills of
// neighbors run together), ↑ and ↓ go from one to the next, and a right
// click offers Copy and Delete, as a Mac's rows do. What a sum came to is written to three places here,
// whatever Decimal Places says (a Mac's: 2 ÷ 3 is 0.667 in the list).
// With none, a clock and "No History".
Rectangle {
    id: sidebar
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    // The window: `history`, `chosen`, `leadEntry`, `now`, `looksActive`,
    // `chooseEntry`, `copy`, `askDelete`, `historySearchOpen`, `historyQuery`.
    required property var window
    readonly property bool searchShown: window.historySearchOpen || window.historyQuery.length > 0
    readonly property var listed: History.rows(window.history, window.now, window.historyQuery)
    function focusSearch() {
        searchInput.forceActiveFocus();
        searchInput.selectAll();
    }
    function written(text) {
        if (text === "Not a number") return qsTr("Not a number");
        return window.grouped ? text : Calc.ungrouped(text);
    }
    function localizeHeading(h) {
        switch (String(h ?? "")) {
        case "Today": return qsTr("Today");
        case "Yesterday": return qsTr("Yesterday");
        case "Previous 7 Days": return qsTr("Previous 7 Days");
        case "Previous 30 Days": return qsTr("Previous 30 Days");
        case "January": return qsTr("January");
        case "February": return qsTr("February");
        case "March": return qsTr("March");
        case "April": return qsTr("April");
        case "May": return qsTr("May");
        case "June": return qsTr("June");
        case "July": return qsTr("July");
        case "August": return qsTr("August");
        case "September": return qsTr("September");
        case "October": return qsTr("October");
        case "November": return qsTr("November");
        case "December": return qsTr("December");
        default: return String(h ?? "");
        }
    }

    width: 220
    color: "#312b25"

    Rectangle {
        anchors.right: parent.right
        width: 1 / Math.max(0.5, Screen.devicePixelRatio || 1)
        height: parent.height
        color: "#544d4a"
        z: 1
    }

    // Inline search bar (⌘F / Edit ▸ Find…) for filtering calculation history.
    Rectangle {
        id: searchBar
        visible: sidebar.searchShown
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.right: parent.right
        anchors.rightMargin: 10
        y: 50
        height: 24
        radius: 7
        color: "#24201c"
        border.width: 1
        border.color: searchInput.activeFocus ? "#ff9c00" : ((Theme.increaseContrast || Theme.showBorders) ? "#7d7773" : "#4a4440")
        z: 2

        Shape {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            width: 12
            height: 12
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "#8e8883"
                strokeWidth: 1.3
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathSvg { path: "M5.2 1.8a3.4 3.4 0 1 0 0 6.8a3.4 3.4 0 1 0 0-6.8ZM7.8 7.8L10.4 10.4" }
            }
        }
        Text {
            visible: searchInput.text.length === 0
            anchors.left: parent.left
            anchors.leftMargin: 24
            anchors.right: parent.right
            anchors.rightMargin: 8
            horizontalAlignment: Text.AlignLeft
            anchors.verticalCenter: parent.verticalCenter
            text: qsTr("Search History")
            color: "#7f7975"
            font.family: Theme.uiFont
            font.pixelSize: 12
            renderType: Text.NativeRendering
        }
        TextInput {
            id: searchInput
            anchors.left: parent.left
            anchors.leftMargin: 24
            anchors.right: parent.right
            anchors.rightMargin: text.length > 0 ? 22 : 6
            horizontalAlignment: TextInput.AlignLeft
            anchors.verticalCenter: parent.verticalCenter
            text: sidebar.window.historyQuery
            color: "#ececeb"
            selectionColor: "#ff9c00"
            selectedTextColor: "#1a1816"
            font.family: Theme.uiFont
            font.pixelSize: 12
            clip: true
            selectByMouse: true
            Accessible.role: Accessible.EditableText
            Accessible.name: qsTr("Search History")
            onTextEdited: sidebar.window.historyQuery = text
            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                sidebar.window.closeHistorySearch();
                event.accepted = true;
            }
            Keys.onDownPressed: (event) => {
                const first = sidebar.listed.find(r => r.heading === undefined);
                if (first) {
                    sidebar.window.chooseEntry(first.index, "");
                    sidebar.window.focusKeypad();
                }
                event.accepted = true;
            }
            Keys.onPressed: (event) => {
                if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                    sidebar.window.closeHistorySearch();
                    event.accepted = true;
                }
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => { mouse.accepted = true; histSearchMenu.open(); }
            }
            Platform.Menu {
                id: histSearchMenu
                onAboutToShow: if (sidebar.window) sidebar.window.menusOpen++
                onAboutToHide: if (sidebar.window) sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
                Platform.MenuItem { text: qsTr("Cut"); enabled: searchInput.selectedText.length > 0; onTriggered: { searchInput.cut(); sidebar.window.historyQuery = searchInput.text; } }
                Platform.MenuItem { text: qsTr("Copy"); enabled: searchInput.selectedText.length > 0; onTriggered: searchInput.copy() }
                Platform.MenuItem { text: qsTr("Paste"); enabled: searchInput.canPaste; onTriggered: { searchInput.paste(); sidebar.window.historyQuery = searchInput.text; } }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Select All"); enabled: searchInput.text.length > 0; onTriggered: searchInput.selectAll() }
                Platform.MenuItem { text: qsTr("Clear"); enabled: searchInput.text.length > 0; onTriggered: { searchInput.text = ""; sidebar.window.historyQuery = ""; } }
            }
            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                const first = sidebar.listed.find(r => r.heading === undefined);
                if (first)
                    sidebar.window.chooseEntry(first.index, "");
                sidebar.window.focusKeypad();
                event.accepted = true;
            }
        }
        Rectangle {
            visible: searchInput.text.length > 0
            anchors.right: parent.right
            anchors.rightMargin: 5
            anchors.verticalCenter: parent.verticalCenter
            width: 14
            height: 14
            radius: 7
            color: clearSearchArea.pressed ? "#78726d" : "#5a5551"
            Text {
                anchors.centerIn: parent
                text: "×"
                color: "#24201c"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 700
            }
            MouseArea {
                id: clearSearchArea
                anchors.fill: parent
                onClicked: {
                    sidebar.window.historyQuery = "";
                    searchInput.forceActiveFocus();
                }
            }
        }
    }

    ListView {
        id: list
        y: sidebar.searchShown ? 80 : 52
        width: parent.width
        height: parent.height - y - 8
        clip: true
        topMargin: sidebar.searchShown ? 4 : 10
        boundsBehavior: Flickable.StopAtBounds
        model: sidebar.listed
                ScrollKeeper { scopeKey: "history" }
        delegate: Item {
            id: row
            required property var modelData
            readonly property bool heading: modelData.heading !== undefined
            required property int index
            readonly property bool chosen: !heading && sidebar.window.chosen.includes(modelData.index)
            // (The sum over or under it in the list is chosen too: no
            // round corners between them.)
            function chosenAt(place) {
                const other = sidebar.listed[place];
                return other !== undefined && other.heading === undefined && sidebar.window.chosen.includes(other.index);
            }
            readonly property bool joinedAbove: chosen && chosenAt(index - 1)
            readonly property bool joinedBelow: chosen && chosenAt(index + 1)
            width: list.width
            height: heading ? 36 : 64

            Text {
                visible: row.heading
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.right: parent.right
                anchors.rightMargin: 16
                horizontalAlignment: Text.AlignLeft
                y: 1
                height: 15
                verticalAlignment: Text.AlignVCenter
                text: sidebar.localizeHeading(row.modelData.heading ?? "")
                color: "#847e7a"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: 700
                font.variableAxes: ({ "opsz": 12 })
                renderType: Text.NativeRendering
            }
            Rectangle {
                visible: row.heading
                y: 25.5
                width: parent.width
                // One of the screen's dots.
                height: 1 / Math.max(0.5, Screen.devicePixelRatio || 1)
                color: "#544e4a"
            }

            Rectangle {
                visible: row.chosen
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.rightMargin: 10
                height: parent.height
                radius: 8
                topLeftRadius: row.joinedAbove ? 0 : 8
                topRightRadius: row.joinedAbove ? 0 : 8
                bottomLeftRadius: row.joinedBelow ? 0 : 8
                bottomRightRadius: row.joinedBelow ? 0 : 8
                color: "#464646"
            }
            Text {
                visible: !row.heading
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.right: parent.right
                anchors.rightMargin: 16
                horizontalAlignment: Text.AlignLeft
                y: 29 - baselineOffset
                elide: Text.ElideLeft
                // A sum that was converted: what it came to with its
                // unit, over the same in the other.
                text: row.heading ? "" : sidebar.written(row.modelData.entry.unit ? Calc.format(row.modelData.entry.value, 3) + " " + row.modelData.entry.unit : row.modelData.entry.asked)
                color: row.chosen ? "#b0b0b0" : "#a9a7a5"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 600
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
            }
            Text {
                visible: !row.heading
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.right: parent.right
                anchors.rightMargin: 16
                horizontalAlignment: Text.AlignLeft
                y: 44 - baselineOffset
                elide: Text.ElideRight
                text: row.heading ? "" : sidebar.written(row.modelData.entry.unit
                    ? (row.modelData.entry.money ? Calc.money(row.modelData.entry.other) : Calc.format(row.modelData.entry.other, 3)) + " " + row.modelData.entry.otherUnit
                    : Calc.format(row.modelData.entry.value, 3))
                color: row.chosen ? "#eeeeee" : "#ececeb"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 600
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                anchors.fill: parent
                enabled: !row.heading
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: (mouse) => {
                    if (mouse.button === Qt.RightButton) {
                        // (On one not chosen: it alone is, first.)
                        if (!row.chosen)
                            sidebar.window.chooseEntry(row.modelData.index, "");
                        rowMenu.open();
                        return;
                    }
                    sidebar.window.chooseEntry(row.modelData.index, mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier) ? "toggle"
                                               : mouse.modifiers & Qt.ShiftModifier ? "range" : "");
                }
            }
        }
    }
    // The one an arrow key took the choice to stays in sight.
    Connections {
        target: sidebar.window
        function onLeadEntryChanged() {
            const place = sidebar.listed.findIndex(row => row.index === sidebar.window.leadEntry);
            if (place >= 0)
                list.positionViewAtIndex(place, ListView.Contain);
        }
    }
    Platform.Menu {
        id: rowMenu
        onAboutToShow: sidebar.window.menusOpen += 1
        onAboutToHide: sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Copy"); onTriggered: sidebar.window.copy() }
        Platform.MenuItem { text: qsTr("Copy Expression"); onTriggered: sidebar.window.copyExpression() }
        Platform.MenuItem { text: qsTr("Delete"); onTriggered: sidebar.window.askDelete() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Search History…"); onTriggered: sidebar.window.openHistorySearch() }
        Platform.MenuItem { text: qsTr("Copy All History"); enabled: sidebar.window.history.length > 0; onTriggered: sidebar.window.copyAllHistory() }
        Platform.MenuItem { text: qsTr("Save History As…"); enabled: sidebar.window.history.length > 0; onTriggered: sidebar.window.saveHistoryAs() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Clear All History…"); enabled: sidebar.window.history.length > 0; onTriggered: sidebar.window.askClearHistory() }
    }

    // Nothing worked out yet, or search matched nothing.
    Item {
        visible: sidebar.window.history.length === 0 || sidebar.listed.length === 0
        anchors.horizontalCenter: parent.horizontalCenter
        y: 195.5
        Shape {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 30
            height: 30
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "#aaa7a5"
                strokeWidth: 2
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: "M15 2.5a12.5 12.5 0 1 0 0 25a12.5 12.5 0 1 0 0-25ZM15 8.5V15H9.5" }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 43
            text: sidebar.window.history.length === 0 ? qsTr("No History") : qsTr("No Results")
            color: "#aaa7a5"
            font.family: Theme.uiFont
            font.pixelSize: 17
            font.weight: 600
            font.variableAxes: ({ "opsz": 17 })
            renderType: Text.NativeRendering
        }
    }
}
