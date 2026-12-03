import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import QtQuick.Window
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
    readonly property string current: below ? window.unitBottom : window.unitTop
    readonly property var listed: query.trim() !== "" ? Units.found(query) : Units.unitsOf(category)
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
        search.text = "";
        category = Units.categoryOf(current) || "Currency";
        x = window.x + Math.round(at.x - width / 2);
        y = window.y + Math.round(at.y - (height - margin));
        show();
        requestActivate();
        search.forceActiveFocus();
        const index = listed.findIndex((one) => one.id === current);
        list.positionViewAtIndex(Math.max(0, index), ListView.Beginning);
        kinds.positionViewAtIndex(Math.max(0, Units.categories.findIndex((one) => one.name === category)), ListView.Contain);
        if (category === "Currency")
            App.wantRates();
    }
    function choose(id) {
        window.setUnit(below, id);
        close();
    }
    onCategoryChanged: {
        list.positionViewAtBeginning();
        if (visible && category === "Currency")
            App.wantRates();
    }

    Connections {
        target: App
        function onRatesChanged() { picker.now = Date.now(); }
    }

    width: 330 + 2 * margin
    height: 444 + arrow + 2 * margin
    flags: Qt.Popup | Qt.FramelessWindowHint | Qt.NoDropShadowWindowHint
    color: "transparent"
    transientParent: window

    Item {
        id: card
        x: picker.margin
        y: picker.margin
        width: 330
        height: 444 + picker.arrow
        focus: true
        Keys.onEscapePressed: picker.close()

        // The card and its arrow, one shape with one shadow.
        Item {
            id: ground
            anchors.fill: parent
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "black"
                shadowOpacity: 0.45
                shadowBlur: 0.9
                shadowVerticalOffset: 6
                blurMax: 32
                autoPaddingEnabled: true
            }
            Rectangle {
                width: parent.width
                height: 444
                radius: 14
                color: "#2a2928"
                border.width: 0.5
                border.color: "#38ffffff"
            }
            Shape {
                x: parent.width / 2 - 14
                y: 443.5
                width: 28
                height: picker.arrow
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeWidth: -1
                    fillColor: "#2a2928"
                    PathSvg { path: "M0 0 L28 0 Q24 0.4 21.5 3.6 L15.8 11.4 Q14 13.4 12.2 11.4 L6.5 3.6 Q4 0.4 0 0 Z" }
                }
            }
        }

        // Search all units.
        Rectangle {
            x: 10
            y: 10
            width: 310
            height: 24
            radius: 12
            color: "#1d1c1b"
            border.width: 0.5
            border.color: "#30ffffff"

            Shape {
                x: 8
                y: 5.5
                width: 13
                height: 13
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: "#9d9c9b"
                    strokeWidth: 1.4
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    PathSvg { path: "M5.5 1a4.5 4.5 0 1 0 0 9a4.5 4.5 0 1 0 0-9ZM8.8 8.8 12 12" }
                }
            }
            TextInput {
                id: search
                x: 26
                width: parent.width - 36
                height: parent.height
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                color: "white"
                selectionColor: "#7a4a1c"
                selectedTextColor: "white"
                font.family: Theme.uiFont
                font.pixelSize: 13
                onTextEdited: picker.query = text
                Keys.onEscapePressed: picker.close()
                // Return takes the first unit found.
                Keys.onReturnPressed: if (picker.query.trim() !== "" && picker.listed.length > 0) picker.choose(picker.listed[0].id)
                Accessible.name: "Search all units"

                Text {
                    visible: search.text === ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Search all units"
                    color: "#9d9c9b"
                    font: search.font
                }
            }
        }

        // The kinds of measure.
        ListView {
            id: kinds
            x: 10
            y: 42
            width: 310
            height: 49
            orientation: ListView.Horizontal
            clip: true
            leftMargin: 12
            rightMargin: 12
            spacing: 0
            opacity: picker.query.trim() === "" ? 1 : 0.4
            model: Units.categories
            delegate: Item {
                id: kind
                required property var modelData
                readonly property bool shown: picker.query.trim() === "" && picker.category === modelData.name
                width: kindName.implicitWidth + 24
                height: kinds.height
                Accessible.role: Accessible.Button
                Accessible.name: modelData.name

                Rectangle {
                    visible: kind.shown
                    y: 3
                    width: parent.width
                    height: 25
                    radius: 12.5
                    color: "#4d4c4b"
                }
                Text {
                    id: kindName
                    x: 12
                    y: 3
                    height: 25
                    verticalAlignment: Text.AlignVCenter
                    text: kind.modelData.name
                    color: kind.shown ? "white" : "#ff9230"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: 700
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        search.text = "";
                        picker.query = "";
                        picker.category = kind.modelData.name;
                        kinds.positionViewAtIndex(Units.categories.findIndex((one) => one.name === kind.modelData.name), ListView.Contain);
                    }
                }
            }
        }
        Rectangle {
            y: 91
            width: parent.width
            height: 1
            color: "#3d3c3b"
        }

        // That kind's units, or the ones found.
        ListView {
            id: list
            y: 92
            width: parent.width
            height: (picker.money ? 320 : 352) - 4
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
                Accessible.name: modelData.name

                Rectangle {
                    visible: rowArea.pressed
                    x: 8
                    y: 4
                    width: parent.width - 16
                    height: 38
                    radius: 8
                    color: "#3a3938"
                }
                // The one in use: a tick before it.
                Shape {
                    visible: row.inUse
                    x: 15
                    y: 14
                    width: 12
                    height: 12
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: "#ff9230"
                        strokeWidth: 1.8
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathSvg { path: "M1.5 6.6 4.6 10 10.5 1.6" }
                    }
                }
                Text {
                    x: 34
                    width: parent.width - 34 - 20
                    y: 19 - baselineOffset
                    elide: Text.ElideRight
                    text: row.modelData.name
                    color: row.inUse ? "#ff9230" : "white"
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 500
                }
                Text {
                    x: 34
                    y: 33 - baselineOffset
                    text: row.modelData.symbol
                    color: row.inUse ? "#ff9230" : "#6f6e6d"
                    font.family: Theme.uiFont
                    font.pixelSize: 10
                    font.weight: 500
                    renderType: Text.NativeRendering
                }
                Rectangle {
                    x: 34
                    y: parent.height - 0.5
                    width: parent.width - 34 - 17
                    height: 0.5
                    color: "#474645"
                }
                MouseArea {
                    id: rowArea
                    anchors.fill: parent
                    onClicked: picker.choose(row.modelData.id)
                }
            }
        }
        Text {
            visible: picker.listed.length === 0
            anchors.horizontalCenter: parent.horizontalCenter
            y: 240
            text: "No Results"
            color: "#9f9e9d"
            font.family: Theme.uiFont
            font.pixelSize: 17
            font.weight: 600
        }

        // Whose rates the currencies go by, and how old they are.
        Item {
            visible: picker.money
            y: 412
            width: parent.width
            height: 32

            Rectangle {
                width: parent.width
                height: 0.5
                color: "#3d3c3b"
            }
            Text {
                x: 16
                anchors.verticalCenter: parent.verticalCenter
                text: "European Central Bank"
                color: "#8d8c8b"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 700
                renderType: Text.NativeRendering
            }
            Text {
                x: parent.width - 16 - width
                anchors.verticalCenter: parent.verticalCenter
                text: Units.updated(App.ratesAt, picker.now)
                color: "#8d8c8b"
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
            }
        }
    }
}
