import QtQuick
import QtQuick.Window
import QtQuick.Shapes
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
// in it can be used outside one. Nest Table is drawn as a Mac draws it
// but never on: our documents keep no table inside a table. The panel
// draws its own 24 pt bar and lights; one to a document's window, where a
// Mac has one for all. Every size and color is from AppKit's own panel in
// macOS 26, Dark and Light, laid over ours pixel by pixel.
Window {
    id: panel
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    // The document's window, and its Editor.
    required property var doc
    required property var editor

    property bool dark: Theme.dark
    readonly property var table: editor.table
    readonly property bool on: table.rows !== undefined
    // Sampled in true sRGB from live macOS 27.3 Golden Gate TextEdit Table panel (Dark & Light).
    readonly property color ground: dark ? "#222221" : "#ffffff"
    readonly property color ink: dark ? "#e2e1e1" : "#2c2c2c"
    readonly property color faint: dark ? "#5c5c5c" : "#b6b6b6"
    readonly property color digitsOff: dark ? "#515151" : "#bfbfbf"
    readonly property color field: dark ? "#181818" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#888685" : "#8c8c8c") : (dark ? "#343231" : "#eeeeee")
    readonly property color focusRing: Theme.accentName === "blue" ? (dark ? "#276c9b" : "#97b7fb") : Qt.alpha(Theme.accent.bg, dark ? 0.55 : 0.42)
    readonly property color face: dark ? "#373736" : "#efefef"
    readonly property color faceOff: dark ? "#2c2c2b" : "#f6f6f6"
    // The joined buttons' face, chosen part, parting and marks while off.
    readonly property color groupOff: dark ? "#373736" : "#efefef"
    readonly property color chosenOff: dark ? "#4a4846" : "#e1e1e1"
    readonly property color partOn: dark ? "#6f6f6e" : "#bdbdbd"
    readonly property color partOff: dark ? "#646463" : "#b5b5b5"
    readonly property color markOff: dark ? "#6d6d6c" : "#a4a4a4"
    // A stepper's chevrons and the line between its halves.
    readonly property color arrowOff: dark ? "#9e9e9e" : "#7b7b7b"
    readonly property color stepLine: on ? (dark ? "#5a5a59" : "#d2d2d2") : (dark ? "#51514f" : "#dadada")
    readonly property color pressed: dark ? "#464544" : "#dcdcdc"
    readonly property color chosen: dark ? "#585655" : "#d5d5d5"
    readonly property color rule: Theme.increaseContrast ? (dark ? "#858482" : "#969696") : (dark ? "#474644" : "#e8e8e8")

    // The joined buttons' marks, each in its 17 by 24 part: five lines a
    // point thick two apart, or a bar and arrows with heads 6 by 3.
    function bars(list) {
        return list.map(b => `M ${b[0]} ${b[1]} h ${b[2]} v 1 h ${-b[2]} Z`).join(" ");
    }
    function head(x, y, down) {
        return down ? `M ${x - 3} ${y - 3} L ${x + 3} ${y - 3} L ${x} ${y} Z` : `M ${x - 3} ${y + 3} L ${x + 3} ${y + 3} L ${x} ${y} Z`;
    }
    readonly property var marks: ({
        alignLeft: bars([[3.5, 7.5, 10], [3.5, 9.5, 8], [3.5, 11.5, 9], [3.5, 13.5, 6], [3.5, 15.5, 10]]),
        alignCenter: bars([[3.5, 7.5, 10], [5.5, 9.5, 6], [4.5, 11.5, 8], [5.5, 13.5, 6], [3.5, 15.5, 10]]),
        alignJustify: bars([[3.5, 7.5, 10], [3.5, 9.5, 10], [3.5, 11.5, 10], [3.5, 13.5, 10], [3.5, 15.5, 10]]),
        alignRight: bars([[3.5, 7.5, 10], [5.5, 9.5, 8], [4.5, 11.5, 9], [7.5, 13.5, 6], [3.5, 15.5, 10]]),
        uprightTop: bars([[3.5, 7.5, 11]]) + " " + head(9, 8.5, false) + ` M 8.5 11.5 h 1 v 5 h -1 Z`,
        uprightBaseline: bars([[3.5, 6.5, 11], [3.5, 8.5, 11]]) + " " + head(9, 9.5, false) + ` M 8.5 12.5 h 1 v 4 h -1 Z`,
        uprightMiddle: bars([[3.5, 11.5, 11]]) + " " + head(9, 11.5, true) + " " + head(9, 12.5, false) + ` M 8.5 6.5 h 1 v 2 h -1 Z M 8.5 15.5 h 1 v 2 h -1 Z`,
        uprightBottom: bars([[2.5, 15.5, 11]]) + " " + head(8, 15.5, true) + ` M 7.5 7.5 h 1 v 5 h -1 Z`
    })

    readonly property int titleBar: 24
    title: qsTr("Table")
    flags: Qt.Tool | Qt.FramelessWindowHint
    width: 230
    height: 322 + titleBar
    minimumWidth: 230
    maximumWidth: 230
    minimumHeight: 322 + titleBar
    maximumHeight: 322 + titleBar
    color: "transparent"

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
    Shortcut { enabled: !(panel.activeFocusItem && panel.activeFocusItem.inputMethodComposing); sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+.", "Escape"]; onActivated: panel.close() }

    component Title: Text {
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: 700
        font.letterSpacing: Theme.trackingFor(11, text)
        font.variableAxes: ({ "opsz": 11 })
        topPadding: Theme.hasArabicScript(text) ? -3 : 0.5
        color: panel.ink
        renderType: Text.NativeRendering
    }
    component Rule: Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 20
        width: 190
        height: 1
        color: panel.rule
    }
    // A number in a field 55 wide, set by Return or by leaving it.
    component Count: Rectangle {
        id: number
        property real value: 0
        signal entered(real value)
        width: 57
        height: 24
        radius: 6
        color: panel.field
        border.width: 1
        border.color: digits.activeFocus ? "transparent" : panel.fieldRim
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
            anchors.topMargin: -0.5
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignRight
            enabled: panel.on
            text: String(number.value)
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(11, text)
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            color: panel.on ? panel.ink : panel.digitsOff
            selectionColor: Theme.textHighlight
            selectedTextColor: panel.on ? panel.ink : panel.digitsOff
            selectByMouse: true
            validator: IntValidator { bottom: 0; top: 1000 }
            onEditingFinished: {
                const typed = parseInt(text, 10);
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
        // AppKit's: a chevron to each half, 10.5 across, and a line
        // between them 14 long.
        Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 11.75; width: 14; height: 0.5; color: panel.stepLine }
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: 1.5
                strokeColor: panel.on ? (panel.dark ? "#a6a6a6" : "#7a7a7a") : panel.arrowOff
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.MiterJoin
                PathSvg { path: "M 5.3 8.9 L 10.25 3.85 L 15.2 8.9 M 5.3 15.1 L 10.25 20.15 L 15.2 15.1" }
            }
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
            anchors.verticalCenterOffset: 0.5
            text: push.text
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(11, text)
            font.variableAxes: ({ "opsz": 11 })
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
        color: panel.on ? panel.face : panel.groupOff
        Item {
            anchors.fill: parent
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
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
                        radius: 6
                        visible: four.current === part.modelData || press.pressed
                        color: panel.on ? panel.chosen : panel.chosenOff
                    }
                    Rectangle {
                        visible: part.index > 0 && four.current !== part.modelData && four.current !== four.keys[part.index - 1]
                        y: 5
                        width: 1
                        height: 14
                        color: panel.on ? panel.partOn : panel.partOff
                    }
                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeWidth: -1
                            fillColor: panel.on ? panel.ink : panel.markOff
                            PathSvg { path: panel.marks[four.glyphs[part.index]] }
                        }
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
        color: able ? (panel.dark ? "#41403f" : "#e9e9e9") : (panel.dark ? "#353433" : "#f4f4f4")
        // The color at half strength while off, its rim a little lighter
        // in Dark and a little darker in Light.
        Rectangle {
            anchors.fill: parent
            anchors.margins: 3
            radius: height / 2
            opacity: well.able ? 1 : 0.5
            color: well.shown
            border.width: 1
            border.color: panel.dark ? Qt.tint(well.shown, "#73ffffff") : Qt.tint(well.shown, "#26000000")
        }
        MouseArea {
            anchors.fill: parent
            enabled: well.able
            onClicked: Colors.show(well.shown, (color) => well.picked(color), panel)
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: panel.ground
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: panel.dark ? "#9a9a9a" : "#444444"
        clip: true

        PanelBar {
            panel: panel
            title: qsTr("Table")
            dark: panel.dark
            band: panel.dark ? "#2c2b2a" : "#ffffff"
            line: panel.dark ? "#3a3838" : "#e8e8e8"
        }

        Item {
            y: panel.titleBar
            width: parent.width
            height: parent.height - panel.titleBar

            Title { anchors.left: parent.left; anchors.leftMargin: 20; y: 20; text: qsTr("Rows") }
            Count {
                anchors.left: parent.left
                anchors.leftMargin: 19
                y: 35
                value: panel.table.rows ?? 0
                onEntered: (value) => panel.go(panel.editor.setTableSize(value, panel.table.columns))
            }
            Stepper { anchors.left: parent.left; anchors.leftMargin: 83; y: 35; onStep: (by) => panel.go(panel.editor.setTableSize(panel.table.rows + by, panel.table.columns)) }
            Title { anchors.left: parent.left; anchors.leftMargin: 20; y: 66; text: qsTr("Columns") }
            Count {
                anchors.left: parent.left
                anchors.leftMargin: 19
                y: 81
                value: panel.table.columns ?? 0
                onEntered: (value) => panel.go(panel.editor.setTableSize(panel.table.rows, value))
            }
            Stepper { anchors.left: parent.left; anchors.leftMargin: 83; y: 81; onStep: (by) => panel.go(panel.editor.setTableSize(panel.table.rows, panel.table.columns + by)) }
            Push { anchors.left: parent.left; anchors.leftMargin: 124; y: 34; text: qsTr("Merge Cells"); able: panel.on && Boolean(panel.table.merge); onClicked: panel.go(panel.editor.mergeCells()) }
            Push { anchors.left: parent.left; anchors.leftMargin: 124; y: 60; text: qsTr("Split Cells"); able: panel.on && Boolean(panel.table.split); onClicked: panel.go(panel.editor.splitCells()) }
            Push { anchors.left: parent.left; anchors.leftMargin: 124; y: 88; text: qsTr("Nest Table"); able: false }

            Rule { y: 115.5 }
            Title { anchors.left: parent.left; anchors.leftMargin: 20; y: 125; text: qsTr("Alignment") }
            Four {
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 147
                keys: ["left", "center", "justify", "right"]
                glyphs: ["alignLeft", "alignCenter", "alignJustify", "alignRight"]
                current: panel.table.across ?? "left"
                onPicked: (key) => panel.editor.setCellAlignment(key)
            }
            Four {
                anchors.left: parent.left
                anchors.leftMargin: 142
                y: 147
                keys: ["top", "baseline", "middle", "bottom"]
                glyphs: ["uprightTop", "uprightBaseline", "uprightMiddle", "uprightBottom"]
                current: panel.table.upright ?? "middle"
                onPicked: (key) => panel.editor.setCellUpright(key)
            }

            Rule { y: 180.5 }
            Title { anchors.left: parent.left; anchors.leftMargin: 20; y: 190; text: qsTr("Cell Border") }
            Count {
                anchors.left: parent.left
                anchors.leftMargin: 19
                y: 211
                value: Math.round(panel.table.border ?? 0)
                onEntered: (value) => panel.editor.setCellBorder(Math.min(100, value))
            }
            Stepper { anchors.left: parent.left; anchors.leftMargin: 83; y: 211; onStep: (by) => panel.editor.setCellBorder(Math.max(0, Math.min(100, Math.round(panel.table.border) + by))) }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 109
                y: 216.5
                text: "px"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 400
                font.variableAxes: ({ "opsz": 11 })
                color: panel.ink
                renderType: Text.NativeRendering
            }
            Well {
                anchors.left: parent.left
                anchors.leftMargin: 130
                y: 210
                able: panel.on
                shown: panel.table.borderColor ?? "#cbcbcb"
                onPicked: (color) => panel.editor.setCellBorderColor(String(color).slice(0, 7))
            }

            Rule { y: 243.5 }
            Title { anchors.left: parent.left; anchors.leftMargin: 20; y: 253; text: qsTr("Cell Background") }
            // None or Color Fill: a pop-up button, its menu the system's.
            Rectangle {
                id: fillChoice
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 275
                width: 102
                height: 20
                radius: 6
                color: !panel.on ? panel.faceOff : fillTap.pressed ? panel.pressed : panel.face
                readonly property bool filled: (panel.table.fill ?? "") !== ""
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.right: parent.right
                    anchors.rightMargin: 18
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                    text: fillChoice.filled ? qsTr("Color Fill") : qsTr("None")
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: 400
                    font.letterSpacing: Theme.trackingFor(11, text)
                    font.variableAxes: ({ "opsz": 11 })
                    color: panel.on ? panel.ink : panel.faint
                    renderType: Text.NativeRendering
                }
                Shape {
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 10
                    height: 12
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeWidth: 1.5
                        strokeColor: panel.on ? panel.ink : panel.faint
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.MiterJoin
                        PathSvg { path: "M 2.1 4.9 L 4.75 2.3 L 7.4 4.9 M 2.1 7.1 L 4.75 9.7 L 7.4 7.1" }
                    }
                }
                MouseArea {
                    id: fillTap
                    anchors.fill: parent
                    enabled: panel.on
                    onPressed: fillMenu.open(fillChoice)
                }
                Platform.Menu {
                    id: fillMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("None"); checkable: true; checked: !fillChoice.filled; onTriggered: panel.editor.setCellFill("") }
                    Platform.MenuItem { text: qsTr("Color Fill"); checkable: true; checked: fillChoice.filled; onTriggered: panel.editor.setCellFill(String(fillWell.shown).slice(0, 7)) }
                }
            }
            Well {
                id: fillWell
                anchors.left: parent.left
                anchors.leftMargin: 130
                y: 272
        able: panel.on && fillChoice.filled
        // (The last fill chosen stays in the well while there is none.)
        property color kept: "white"
        shown: (panel.table.fill ?? "") !== "" ? panel.table.fill : kept
        onPicked: (color) => {
            kept = color;
            panel.editor.setCellFill(String(color).slice(0, 7));
        }
    }
        }
    }

    FocusTrap {
        active: panel.visible
        target: panel.contentItem
        returnFocusOnClose: false
    }
}
