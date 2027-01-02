import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import Calculator
import "units.mjs" as Units

// The units to choose from, in a popover over the line whose unit is
// being changed, measured from macOS 27's Calculator (2026-12-03): 330 by
// 444 with an arrow 13 long under its middle that points at the line's
// figures; a search field ("Search all units"), the kinds of measure in
// a row that scrolls sideways (orange, the one shown white on a capsule),
// and that kind's units, each 46 tall with its sign small under its name,
// the one in use orange with a tick. Under the currencies a foot says
// whose rates they are and how old. A window of its own (an xdg popup):
// it is larger than the calculator. Escape or a click outside closes it.
Window {
    id: picker

    // The window it belongs to (`unitTop`, `unitBottom`, `setUnit`).
    required property var window
    // Which line's unit is being chosen, and the kind shown.
    property bool below: false
    property string category: "Currency"
    property string query: ""
    property int highlighted: -1
    readonly property string current: below ? window.unitBottom : window.unitTop
    readonly property var categoryTabs: (window.recentUnits && window.recentUnits.length > 0)
        ? [{ name: "Recents" }].concat(Units.categories)
        : Units.categories
    readonly property var listed: query.trim() !== ""
        ? Units.found(query)
        : (category === "Recents" ? Units.recentUnits(window.recentUnits) : Units.unitsOf(category))
    readonly property bool money: query.trim() === "" && category === "Currency"
    // Now, for the foot's "Updated … ago".
    property double now: Date.now()
    // Room around the card for its shadow.
    readonly property int margin: 24
    readonly property int arrow: 13

    // Opens with its arrow's tip on `item` (in the window's content).
    function openOver(item, lower) {
        const at = item.mapToItem(null, 0, 0);
        below = lower;
        now = Date.now();
        query = "";
        highlighted = -1;
        search.text = "";
        category = Units.categoryOf(current) || "Currency";
        x = window.x + Math.round(at.x - width / 2);
        y = window.y + Math.round(at.y - (height - margin));
        show();
        requestActivate();
        search.forceActiveFocus();
        const index = listed.findIndex((one) => one.id === current);
        list.positionViewAtIndex(Math.max(0, index), ListView.Beginning);
        kinds.positionViewAtIndex(Math.max(0, categoryTabs.findIndex((one) => one.name === category)), ListView.Contain);
        if (category === "Currency")
            App.wantRates();
    }
    function choose(id) {
        window.setUnit(below, id);
        close();
    }
    onCategoryChanged: {
        highlighted = -1;
        list.positionViewAtBeginning();
        if (visible && category === "Currency")
            App.wantRates();
    }
    onQueryChanged: {
        highlighted = query.trim() !== "" && listed.length > 0 ? 0 : -1;
    }
    function stepHighlight(delta) {
        if (listed.length === 0) {
            highlighted = -1;
            return;
        }
        if (highlighted < 0)
            highlighted = delta > 0 ? 0 : listed.length - 1;
        else
            highlighted = (highlighted + delta + listed.length) % listed.length;
        list.positionViewAtIndex(highlighted, ListView.Contain);
    }

    Connections {
        target: App
        function onRatesChanged() { picker.now = Date.now(); }
    }

    width: 330 + 2 * margin
    height: 460 + arrow + 2 * margin
    flags: Qt.Popup | Qt.FramelessWindowHint | Qt.NoDropShadowWindowHint
    color: "transparent"
    transientParent: window

    Item {
        id: card
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true
        x: picker.margin
        y: picker.margin
        width: 330
        height: 460 + picker.arrow
        focus: true
        Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } picker.close(); }

        // The card and its arrow: one seamless unified outline with one shadow.
        Item {
            id: ground
            anchors.fill: parent
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "black"
                shadowOpacity: 0.48
                shadowBlur: 0.9
                shadowVerticalOffset: 6
                blurMax: 32
                autoPaddingEnabled: true
            }
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: "#3d3935"
                    strokeColor: Theme.increaseContrast ? "#a8a7a5" : Theme.showBorders ? Qt.rgba(1, 1, 1, 0.42) : "#53504d"
                    strokeWidth: (Theme.increaseContrast || Theme.showBorders) ? 1.25 : 1
                    joinStyle: ShapePath.RoundJoin
                    PathSvg {
                        path: "M 22.5 0.5 L 307.5 0.5 Q 329.5 0.5 329.5 22.5 L 329.5 437.5 Q 329.5 459.5 307.5 459.5 L 179 459.5 Q 175 459.9 172.5 463.1 L 166.8 470.9 Q 165 472.9 163.2 470.9 L 157.5 463.1 Q 155 459.9 151 459.5 L 22.5 459.5 Q 0.5 459.5 0.5 437.5 L 0.5 22.5 Q 0.5 0.5 22.5 0.5 Z"
                    }
                }
            }
        }

        // Search all units.
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 10
            y: 9
            height: 26
            radius: 13
            color: "#1c1c1c"
            border.width: 1
            border.color: search.activeFocus ? "transparent"
                : Theme.increaseContrast ? "#9e9d9b"
                : Theme.showBorders ? Qt.rgba(1, 1, 1, 0.36)
                : "#4f4b46"

            Rectangle {
                visible: search.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: parent.radius + 3
                color: "transparent"
                border.width: 3
                border.color: "#8c5a18"
            }

            Shape {
                anchors.left: parent.left
                anchors.leftMargin: 7
                y: 6.5
                width: 13
                height: 13
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: "#a7a6a5"
                    strokeWidth: 1.4
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    PathSvg { path: "M5.5 1a4.5 4.5 0 1 0 0 9a4.5 4.5 0 1 0 0-9ZM8.8 8.8 12 12" }
                }
            }
            TextInput {
                id: search
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.rightMargin: text.length > 0 ? 24 : 10
                height: parent.height
                topPadding: 0.5
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                selectByMouse: true
                color: "white"
                selectionColor: "#885310"
                selectedTextColor: "white"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                onTextEdited: picker.query = text
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } picker.close(); }
                Keys.onDownPressed: picker.stepHighlight(1)
                Keys.onUpPressed: picker.stepHighlight(-1)
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                    const idx = picker.highlighted >= 0 ? picker.highlighted : 0;
                    if (picker.listed.length > idx) picker.choose(picker.listed[idx].id);
                }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                    const idx = picker.highlighted >= 0 ? picker.highlighted : 0;
                    if (picker.listed.length > idx) picker.choose(picker.listed[idx].id);
                }
                Keys.onPressed: (event) => {
                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                        picker.close();
                        event.accepted = true;
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; unitSearchMenu.open(); }
                }
                Platform.Menu {
                    id: unitSearchMenu
                    onAboutToShow: { const w = picker.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen++; }
                    onAboutToHide: { const w = picker.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen = Math.max(0, w.menusOpen - 1); }
                    Platform.MenuItem { text: qsTr("Cut"); enabled: search.selectedText.length > 0; onTriggered: search.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: search.selectedText.length > 0; onTriggered: search.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: search.canPaste; onTriggered: search.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: search.text.length > 0; onTriggered: search.selectAll() }
                    Platform.MenuItem { text: qsTr("Clear"); enabled: search.text.length > 0; onTriggered: { search.text = ""; picker.query = ""; } }
                }
                Accessible.name: qsTr("Search all units")

                Text {
                    visible: search.text === ""
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    text: qsTr("Search all units")
                    color: "#a7a6a5"
                    font: search.font
                    renderType: Text.NativeRendering
                }
            }
            Rectangle {
                visible: search.text.length > 0
                anchors.right: parent.right
                anchors.rightMargin: 5
                anchors.verticalCenter: parent.verticalCenter
                width: 14
                height: 14
                radius: 7
                color: clearUnitArea.pressed ? "#78726d" : "#5a5551"
                Text {
                    anchors.centerIn: parent
                    text: "×"
                    color: "#1c1c1c"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: 700
                    font.variableAxes: ({ "opsz": 11 })
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: clearUnitArea
                    anchors.fill: parent
                    onClicked: {
                        search.text = "";
                        picker.query = "";
                        search.forceActiveFocus();
                    }
                }
            }
        }

        // The kinds of measure.
        ListView {
            id: kinds
            anchors.left: parent.left
            anchors.right: parent.right
            y: 42
            height: 49
            orientation: ListView.Horizontal
            clip: true
            leftMargin: 12
            rightMargin: 10
            spacing: 0
            opacity: picker.query.trim() === "" ? 1 : 0.4
            model: picker.categoryTabs
            delegate: Item {
                id: kind
                required property var modelData
                readonly property bool shown: picker.query.trim() === "" && picker.category === modelData.name
                width: kindName.implicitWidth + 21
                height: kinds.height
                Accessible.role: Accessible.Button
                Accessible.name: qsTr(modelData.name)

                Rectangle {
                    visible: kind.shown
                    y: 3.5
                    width: parent.width
                    height: 24.5
                    radius: 12.25
                    color: "#ff9d00"
                }
                Text {
                    id: kindName
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 4
                    height: 24.5
                    verticalAlignment: Text.AlignVCenter
                    text: qsTr(kind.modelData.name)
                    color: kind.shown ? "white" : "#ff9d00"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: 600
                    font.letterSpacing: Theme.trackingFor(11, text)
                    font.variableAxes: ({ "opsz": 11 })
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        search.text = "";
                        picker.query = "";
                        picker.category = kind.modelData.name;
                        kinds.positionViewAtIndex(Math.max(0, picker.categoryTabs.findIndex((one) => one.name === kind.modelData.name)), ListView.Contain);
                    }
                }
            }
        }
        // Horizontal scrollbar under categories when overflowing (matches macOS 27.3).
        Rectangle {
            visible: kinds.contentWidth > kinds.width
            anchors.left: parent.left
            anchors.leftMargin: 3
            anchors.right: parent.right
            anchors.rightMargin: 3
            y: 77
            height: 11
            radius: 5.5
            color: "#141414"
            Rectangle {
                height: parent.height
                radius: 5.5
                color: "#7c7c7c"
                width: Math.max(24, Math.round(parent.width * Math.min(1, kinds.visibleArea.widthRatio)))
                x: Math.round(parent.width * Math.max(0, Math.min(1 - kinds.visibleArea.widthRatio, kinds.visibleArea.xPosition)))
            }
        }
        Rectangle {
            y: 91
            width: parent.width
            height: 1
            color: "#575651"
        }

        // That kind's units, or the ones found.
        ListView {
            id: list
            y: 92
            width: parent.width
            height: (picker.money ? 320 : 368) - 4
            clip: true
            model: picker.listed
            delegate: Item {
                id: row
                required property var modelData
                required property int index
                readonly property bool inUse: modelData.id === picker.current
                width: list.width
                height: 46
                Accessible.role: Accessible.Button
                Accessible.name: qsTr(modelData.name)

                Rectangle {
                    visible: rowArea.pressed || row.index === picker.highlighted
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    y: 4
                    height: 38
                    radius: 8
                    color: "#424140"
                }
                // The one in use: a tick before it.
                Shape {
                    visible: row.inUse
                    anchors.left: parent.left
                    anchors.leftMargin: 9
                    y: 19
                    width: 9
                    height: 8.5
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: "#ff9d00"
                        strokeWidth: 1.5
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathSvg { path: "M1 4.6 3.5 7.4 8.2 1.1" }
                    }
                }
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 27.5
                    anchors.right: parent.right
                    anchors.rightMargin: 20
                    horizontalAlignment: Text.AlignLeft
                    y: 21.5 - baselineOffset
                    elide: Text.ElideRight
                    text: row.modelData.name
                    color: row.inUse ? "#ff9d00" : "white"
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 500
                    font.letterSpacing: Theme.trackingFor(13, text)
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                }
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 27.5
                    anchors.right: parent.right
                    anchors.rightMargin: 20
                    horizontalAlignment: Text.AlignLeft
                    y: 34 - baselineOffset
                    text: row.modelData.symbol
                    color: row.inUse ? "#ff9d00" : "#8e8c89"
                    font.family: Theme.uiFont
                    font.pixelSize: 10
                    font.weight: 500
                    font.letterSpacing: Theme.trackingFor(10, text)
                    font.variableAxes: ({ "opsz": 10 })
                    renderType: Text.NativeRendering
                }
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 27.5
                    anchors.right: parent.right
                    anchors.rightMargin: 17
                    y: parent.height - 1
                    height: 0.5
                    color: "#585651"
                }
                MouseArea {
                    id: rowArea
                    anchors.fill: parent
                    onClicked: picker.choose(row.modelData.id)
                }
            }
        }
        // Vertical scrollbar track + thumb on trailing edge of units list.
        Rectangle {
            visible: list.contentHeight > list.height
            anchors.right: parent.right
            anchors.rightMargin: 3
            y: 95
            width: 11
            height: list.height - 4
            radius: 5.5
            color: "#141414"
            Rectangle {
                width: parent.width
                radius: 5.5
                color: "#7c7c7c"
                height: Math.max(24, Math.round(parent.height * Math.min(1, list.visibleArea.heightRatio)))
                y: Math.round(parent.height * Math.max(0, Math.min(1 - list.visibleArea.heightRatio, list.visibleArea.yPosition)))
            }
        }
        Text {
            visible: picker.listed.length === 0
            anchors.horizontalCenter: parent.horizontalCenter
            y: 240
            text: qsTr("No Results")
            color: "#a9a8a7"
            font.family: Theme.uiFont
            font.pixelSize: 17
            font.weight: 600
            font.variableAxes: ({ "opsz": 17 })
            renderType: Text.NativeRendering
        }

        // Whose rates the currencies go by, and how old they are.
        Item {
            visible: picker.money
            y: 411.5
            width: parent.width
            height: 48.5

            Rectangle {
                width: parent.width
                height: 0.5
                color: "#504b49"
            }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("European Central Bank")
                color: "#989796"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 700
                font.letterSpacing: Theme.trackingFor(11, text)
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
            }
            Text {
                anchors.right: parent.right
                anchors.rightMargin: 17.5
                anchors.verticalCenter: parent.verticalCenter
                text: Units.updated(App.ratesAt, picker.now, {
                    none: qsTr("No rates yet"),
                    justNow: qsTr("Updated just now"),
                    minOne: qsTr("Updated %1 minute ago"),
                    minMany: qsTr("Updated %1 minutes ago"),
                    hourOne: qsTr("Updated %1 hour ago"),
                    hourMany: qsTr("Updated %1 hours ago"),
                    dayOne: qsTr("Updated %1 day ago"),
                    dayMany: qsTr("Updated %1 days ago"),
                })
                color: "#989796"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 400
                font.letterSpacing: Theme.trackingFor(11, text)
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
            }
        }
    }
}
