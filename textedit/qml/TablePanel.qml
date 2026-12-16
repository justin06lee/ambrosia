import QtQuick
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import TextEditor

// The Table panel (Format ▸ Table…), measured from AppKit's own in macOS
// 27 (shown behind everything by a small program of ours, in Dark): 230
// by 322 under its title; Rows and Columns as a field and a stepper each,
// Merge Cells and Split Cells beside them; the cells' alignment across
// (left, center, justified, right) and upright (top, baseline, middle,
// bottom); Cell Border, its width in px and its color; Cell Background,
// None or Color Fill and its color. Small controls, their titles at 11.
// It is about the table the selection is in (`editor.table`), and nothing
// in it can be used outside one. A Mac's Nest Table isn't here: we have
// no table inside a table. The window is the session's frame around this
// (a Mac's panel has smaller lights and a lower bar); one to a document's
// window, where a Mac has one for all. Light's colors are ours.
Window {
    id: panel

    // The document's window, and its Editor.
    required property var doc
    required property var editor

    property bool dark: Theme.dark
    readonly property var table: editor.table
    readonly property bool on: table.rows !== undefined
    // Sampled directly from live macOS 26 TextEdit Table panel (Dark & Light).
    readonly property color ground: dark ? "#1f1f1e" : "#ffffff"
    readonly property color ink: dark ? "#e8e8e7" : "#1d1d1d"
    readonly property color faint: dark ? "#686766" : "#a8a8a8"
    readonly property color field: dark ? "#191818" : "#ffffff"
    readonly property color fieldRim: dark ? "#353331" : "#ebebeb"
    readonly property color focusRing: dark ? "#2f6490" : "#90aef5"
    readonly property color face: dark ? "#383736" : "#eaeaea"
    readonly property color faceOff: dark ? "#2c2b2a" : "#f4f4f4"
    readonly property color pressed: dark ? "#464544" : "#dcdcdc"
    readonly property color chosen: dark ? "#555453" : "#ffffff"
    readonly property color rule: dark ? "#3a3a39" : "#e5e5e5"

    title: "Table"
    flags: Qt.Tool | Qt.CustomizeWindowHint | Qt.WindowTitleHint | Qt.WindowCloseButtonHint
    width: 230
    height: 322
    minimumWidth: 230
    maximumWidth: 230
    minimumHeight: 322
    maximumHeight: 322
    color: ground

    Rectangle {
        anchors.fill: parent
        color: panel.ground
    }

    // What a change here did to the selection is the document's to show.
    function go(to) {
        doc.tableGo(to);
    }
    Connections {
        target: panel.doc
        function onVisibleChanged() {
            if (!panel.doc.visible)
                panel.close();
        }
    }
    Shortcut { sequences: ["Ctrl+W", "Meta+W", "Escape"]; onActivated: panel.close() }

    component Title: Text {
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: 700
        color: panel.ink
        renderType: Text.NativeRendering
    }
    component Rule: Rectangle {
        x: 20
        width: 190
        height: 1
        color: panel.rule
    }
    // A number in a field 55 wide, set by Return or by leaving it.
    component Count: Rectangle {
        id: number
        property real value: 0
        signal entered(real value)
        width: 55
        height: 22
        radius: 6
        color: panel.field
        border.width: 1
        border.color: digits.activeFocus ? "transparent" : panel.fieldRim
        opacity: panel.on ? 1 : 0.5
        Rectangle {
            visible: digits.activeFocus
            anchors.fill: parent
            anchors.margins: -2.5
            radius: 8.5
            color: "transparent"
            border.width: 2.5
            border.color: panel.focusRing
        }
        TextInput {
            id: digits
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignRight
            enabled: panel.on
            text: String(number.value)
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: panel.ink
            selectionColor: Theme.accent.bg
            selectedTextColor: Theme.accent.fg
            selectByMouse: true
            validator: IntValidator { bottom: 0; top: 1000 }
            onEditingFinished: {
                const typed = parseInt(text);
                if (!isNaN(typed) && typed !== number.value)
                    number.entered(typed);
                else
                    text = String(number.value);
            }
            onActiveFocusChanged: if (activeFocus) selectAll()
        }
        onValueChanged: digits.text = String(value)
    }
    // A stepper: one more by its upper half, one fewer by its lower.
    component Stepper: Rectangle {
        id: stepper
        signal step(int by)
        width: 20
        height: 24
        radius: 6
        color: panel.on ? panel.face : panel.faceOff
        Glyph {
            anchors.centerIn: parent
            name: "chevronUpDown"
            size: 15
            weight: 1.9
            color: panel.on ? panel.ink : panel.faint
        }
        MouseArea {
            anchors.fill: parent
            enabled: panel.on
            onClicked: (mouse) => stepper.step(mouse.y < height / 2 ? 1 : -1)
        }
    }
    component Push: Rectangle {
        id: push
        property string text
        property bool able: true
        signal clicked()
        width: 85
        height: 20
        radius: 6
        color: !able ? panel.faceOff : tap.pressed ? panel.pressed : panel.face
        Text {
            anchors.centerIn: parent
            text: push.text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: push.able ? panel.ink : panel.faint
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: tap
            anchors.fill: parent
            enabled: push.able
            onClicked: push.clicked()
        }
    }
    // Four joined buttons, 17 each, the chosen one on a lighter face.
    component Four: Rectangle {
        id: four
        property var keys: []
        property var glyphs: []
        property string current: ""
        signal picked(string key)
        width: 68
        height: 24
        radius: 6
        color: panel.on ? panel.face : panel.faceOff
        Repeater {
            model: four.keys
            Item {
                id: part
                required property string modelData
                required property int index
                x: index * 17
                width: 17
                height: 24
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 1
                    radius: 5
                    visible: panel.on && (four.current === part.modelData || press.pressed)
                    color: panel.chosen
                    border.width: panel.dark ? 0 : 0.5
                    border.color: "#18000000"
                }
                Rectangle {
                    visible: part.index > 0 && four.current !== part.modelData && four.current !== four.keys[part.index - 1]
                    y: 6
                    width: 1
                    height: 12
                    color: panel.rule
                }
                Glyph {
                    anchors.centerIn: parent
                    name: four.glyphs[part.index]
                    size: 13
                    color: panel.on ? panel.ink : panel.faint
                }
                MouseArea {
                    id: press
                    anchors.fill: parent
                    enabled: panel.on
                    onClicked: four.picked(part.modelData)
                }
            }
        }
    }
    // A color well: the color on a rounded face inside a darker rim; a
    // click brings the Colors panel, which then sets it.
    component Well: Rectangle {
        id: well
        property color shown: "white"
        property bool able: true
        signal picked(color color)
        width: 80
        height: 26
        radius: 13
        color: panel.dark ? "#303030" : "#e0e0e0"
        opacity: able ? 1 : 0.5
        Rectangle {
            anchors.fill: parent
            anchors.margins: 3
            radius: height / 2
            color: well.shown
            border.width: 1
            border.color: panel.dark ? "#40ffffff" : "#30000000"
        }
        MouseArea {
            anchors.fill: parent
            enabled: well.able
            onClicked: Colors.show(well.shown, (color) => well.picked(color), panel)
        }
    }

    Title { x: 20; y: 20; text: "Rows" }
    Count {
        x: 20
        y: 36
        value: panel.table.rows ?? 0
        onEntered: (value) => panel.go(panel.editor.setTableSize(value, panel.table.columns))
    }
    Stepper { x: 83; y: 35; onStep: (by) => panel.go(panel.editor.setTableSize(panel.table.rows + by, panel.table.columns)) }
    Title { x: 20; y: 66; text: "Columns" }
    Count {
        x: 20
        y: 82
        value: panel.table.columns ?? 0
        onEntered: (value) => panel.go(panel.editor.setTableSize(panel.table.rows, value))
    }
    Stepper { x: 83; y: 81; onStep: (by) => panel.go(panel.editor.setTableSize(panel.table.rows, panel.table.columns + by)) }
    Push { x: 124; y: 36; text: "Merge Cells"; able: panel.on && panel.table.merge; onClicked: panel.go(panel.editor.mergeCells()) }
    Push { x: 124; y: 62; text: "Split Cells"; able: panel.on && panel.table.split; onClicked: panel.go(panel.editor.splitCells()) }

    Rule { y: 116 }
    Title { x: 20; y: 125; text: "Alignment" }
    Four {
        x: 20
        y: 147
        keys: ["left", "center", "justify", "right"]
        glyphs: ["alignLeft", "alignCenter", "alignJustify", "alignRight"]
        current: panel.table.across ?? ""
        onPicked: (key) => panel.editor.setCellAlignment(key)
    }
    Four {
        x: 142
        y: 147
        keys: ["top", "baseline", "middle", "bottom"]
        glyphs: ["uprightTop", "uprightBaseline", "uprightMiddle", "uprightBottom"]
        current: panel.table.upright ?? ""
        onPicked: (key) => panel.editor.setCellUpright(key)
    }

    Rule { y: 181 }
    Title { x: 20; y: 190; text: "Cell Border" }
    Count {
        x: 20
        y: 212
        value: Math.round(panel.table.border ?? 0)
        onEntered: (value) => panel.editor.setCellBorder(Math.min(100, value))
    }
    Stepper { x: 83; y: 211; onStep: (by) => panel.editor.setCellBorder(Math.max(0, Math.min(100, Math.round(panel.table.border) + by))) }
    Text {
        x: 109
        y: 216
        text: "px"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: panel.ink
        renderType: Text.NativeRendering
    }
    Well {
        x: 130
        y: 210
        able: panel.on
        shown: panel.table.borderColor ?? "#bfbfbf"
        onPicked: (color) => panel.editor.setCellBorderColor(String(color).slice(0, 7))
    }

    Rule { y: 244 }
    Title { x: 20; y: 253; text: "Cell Background" }
    // None or Color Fill: a pop-up button, its menu the system's.
    Rectangle {
        id: fillChoice
        x: 20
        y: 275
        width: 102
        height: 20
        radius: 6
        color: !panel.on ? panel.faceOff : fillTap.pressed ? panel.pressed : panel.face
        readonly property bool filled: (panel.table.fill ?? "") !== ""
        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: fillChoice.filled ? "Color Fill" : "None"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: panel.on ? panel.ink : panel.faint
            renderType: Text.NativeRendering
        }
        Glyph {
            anchors.right: parent.right
            anchors.rightMargin: 5
            anchors.verticalCenter: parent.verticalCenter
            name: "chevronUpDown"
            size: 13
            weight: 1.9
            color: panel.on ? panel.ink : panel.faint
        }
        MouseArea {
            id: fillTap
            anchors.fill: parent
            enabled: panel.on
            onPressed: fillMenu.open(fillChoice)
        }
        Platform.Menu {
            id: fillMenu
            Platform.MenuItem { text: "None"; checkable: true; checked: !fillChoice.filled; onTriggered: panel.editor.setCellFill("") }
            Platform.MenuItem { text: "Color Fill"; checkable: true; checked: fillChoice.filled; onTriggered: panel.editor.setCellFill(String(fillWell.shown).slice(0, 7)) }
        }
    }
    Well {
        id: fillWell
        x: 130
        y: 272
        able: panel.on
        // (The last fill chosen stays in the well while there is none.)
        property color kept: "white"
        shown: (panel.table.fill ?? "") !== "" ? panel.table.fill : kept
        onPicked: (color) => {
            kept = color;
            panel.editor.setCellFill(String(color).slice(0, 7));
        }
    }
}
