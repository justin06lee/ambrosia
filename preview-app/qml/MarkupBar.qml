import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Effects
import Ambrosia
import Preview

// The Markup toolbar, under the window's own while View ▸ Show Markup
// Toolbar is on: pixel-matched to live active macOS 27.3 Golden Gate Preview
// (36 pt flush strip, 14 tools centered in 573 pt span, true sRGB).
Item {
    id: bar

    required property var window
    readonly property var view: window.view
    readonly property bool ready: view !== null && window.canMarkup
    readonly property var style: view?.style ?? ({ color: "#4d4c4b", width: 3, fill: "", size: 18 })
    readonly property color ink: !ready ? Look.glyphOff : window.looksActive ? Look.markupInk : Look.glyphInactive

    readonly property var colors: ["#e0312f", "#f5871f", "#f8d020", "#3cb44b", "#2f7df6", "#9b51e0", "#000000", "#7f7f7f", "#ffffff", "#8b5a2b", "#ff66b3", "#19b5b5"]
    readonly property var widths: [1, 2, 3, 5, 8]
    readonly property var sizes: [12, 14, 18, 24, 36, 48, 64]

    height: Look.markupBar

    Rectangle {
        anchors.fill: parent
        color: Look.markupFill
    }
    Rectangle {
        y: parent.height
        width: parent.width
        height: 0.5
        color: Look.hairline
    }
    // (A click on the bar's ground is not the picture's.)
    MouseArea { anchors.fill: parent; onPressed: bar.window.takeKeys() }

    component Divider: Rectangle {
        y: 6
        width: 1
        height: 19
        color: Look.markupDivider
    }

    component Tool: Item {
        id: tool
        property string glyph
        property bool lit: false
        property bool menu: false
        property bool dimmed: false
        property string name
        default property alias content: inner.data
        readonly property bool pressed: area.pressed && bar.ready && !dimmed
        signal clicked()
        width: menu ? 38 : 30
        height: Look.markupControl
        opacity: dimmed ? 0.36 : 1.0
        Accessible.role: Accessible.Button
        Accessible.name: name
        Rectangle {
            anchors.centerIn: parent
            width: parent.width - 2
            height: parent.height - 4
            radius: 7
            color: Look.pressed
            visible: tool.pressed
        }
        Glyph {
            visible: tool.glyph !== ""
            x: tool.menu ? 2 : (parent.width - width) / 2
            anchors.verticalCenter: parent.verticalCenter
            name: tool.glyph
            size: 17
            color: tool.lit && bar.ready && bar.window.looksActive ? Look.markupLit : bar.ink
        }
        Item { id: inner; x: 0; width: tool.menu ? parent.width - 12 : parent.width; height: parent.height }
        Glyph {
            visible: tool.menu
            anchors.right: parent.right
            anchors.rightMargin: 2
            anchors.verticalCenter: parent.verticalCenter
            name: "chevronDown"
            size: 8
            color: tool.lit && bar.ready && bar.window.looksActive ? Look.markupLit : bar.ink
        }
        MouseArea {
            id: area
            anchors.fill: parent
            enabled: bar.ready && !tool.dimmed
            onClicked: tool.clicked()
        }
    }
    component Popover: Controls.Popup {
        function openUnder(control) {
            parent = control;
            x = 0;
            y = control.height + 6;
            open();
        }
        padding: 8
        focus: true
        closePolicy: Controls.Popup.CloseOnEscape | Controls.Popup.CloseOnPressOutside
        onClosed: bar.window.takeKeys()
        background: Rectangle {
            radius: 12
            color: Look.menu
            border.width: 1
            border.color: Look.menuRim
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
    }
    // Colors to choose from, twelve of them; `none` adds no color at all.
    component Palette: Popover {
        id: swatches
        property bool none: false
        property string current
        signal chosen(string color)
        contentItem: Column {
            spacing: 8
            Grid {
                columns: 6
                spacing: 6
                Repeater {
                    model: bar.colors
                    Rectangle {
                        required property string modelData
                        width: 22
                        height: 22
                        radius: 11
                        color: modelData
                        border.width: 0.5
                        border.color: Theme.dark ? "#40ffffff" : "#30000000"
                        Accessible.role: Accessible.Button
                        Accessible.name: modelData
                        Rectangle {
                            visible: swatches.current === parent.modelData
                            anchors.centerIn: parent
                            width: 28
                            height: 28
                            radius: 14
                            color: "transparent"
                            border.width: 2
                            border.color: Theme.accent.bg
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                swatches.close();
                                swatches.chosen(parent.modelData);
                            }
                        }
                    }
                }
            }
            Item {
                visible: swatches.none
                width: 162
                height: 24
                Rectangle {
                    anchors.fill: parent
                    radius: 5
                    color: noneArea.containsMouse ? Theme.accent.bg : "transparent"
                }
                Glyph {
                    visible: swatches.current === ""
                    x: 4
                    anchors.verticalCenter: parent.verticalCenter
                    name: "check"
                    size: 13
                    color: noneArea.containsMouse ? Theme.accent.fg : Theme.color.label.primary
                }
                Label {
                    x: 20
                    anchors.verticalCenter: parent.verticalCenter
                    text: "No Fill"
                    color: noneArea.containsMouse ? Theme.accent.fg : Theme.color.label.primary
                }
                MouseArea {
                    id: noneArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        swatches.close();
                        swatches.chosen("");
                    }
                }
            }
        }
    }

    // Exact macOS 27.3 14-tool Markup bar centered in the window (573 pt span -> x0 = 133.5 at 840 pt).
    Item {
        x: (parent.width - width) / 2
        anchors.verticalCenter: parent.verticalCenter
        width: 573
        height: Look.markupControl

        // Group 1: Selection, Instant Alpha, Draw/Sketch
        Tool { x: -3; width: 35; glyph: "selectRect"; menu: true; name: "Rectangular Selection"; lit: bar.ready && bar.view.tool === ""; onClicked: bar.view.tool = "" }
        Tool { x: 38.5; glyph: "magicWand"; name: "Instant Alpha"; onClicked: bar.view.tool = "" }
        Tool { x: 72.5; glyph: "penNib"; name: "Sketch"; lit: bar.ready && bar.view.tool === "sketch"; onClicked: bar.view.tool = bar.view.tool === "sketch" ? "" : "sketch" }

        Divider { x: 112 }

        // Group 2: Shapes, Text, Signature, Adjust Color, Adjust Size
        Tool {
            id: shapesTool
            x: 127.5
            width: 34
            glyph: "shapes"
            menu: true
            name: "Shapes"
            lit: shapes.visible
            onClicked: shapes.openUnder(shapesTool)
        }
        Tool { x: 166.5; glyph: "textBox"; name: "Text"; onClicked: bar.view.addMark("text") }
        Tool { x: 204; width: 35; glyph: "signature"; menu: true; name: "Sign"; onClicked: bar.view.tool = "sketch" }
        Tool { x: 244.5; glyph: "adjustColor"; name: "Adjust Color"; onClicked: bar.window.adjustColor() }
        Tool { x: 278.5; glyph: "adjustSize"; name: "Adjust Size"; onClicked: bar.window.adjustSize() }

        Divider { x: 319 }

        // Group 3: Shape Style, Border Color, Fill Color, Text Style, Note
        Tool {
            id: widthTool
            x: 335
            width: 34
            glyph: "lineWeight"
            menu: true
            name: "Shape Style"
            lit: widthsMenu.visible
            onClicked: widthsMenu.openUnder(widthTool)
        }
        Tool {
            id: colorTool
            x: 383
            width: 34
            menu: true
            name: "Border Color"
            lit: borderColors.visible
            onClicked: borderColors.openUnder(colorTool)
            Rectangle {
                anchors.centerIn: parent
                width: 15
                height: 15
                radius: 4
                color: "transparent"
                border.width: 3
                border.color: bar.style.color
                opacity: bar.ready ? 1 : 0.4
                Rectangle {
                    anchors.fill: parent
                    radius: 4
                    color: "transparent"
                    border.width: 0.75
                    border.color: Look.dark ? "#4b4a49" : "#9a9a9a"
                }
            }
        }
        Tool {
            id: fillTool
            x: 433
            width: 34
            menu: true
            name: "Fill Color"
            lit: fillColors.visible
            onClicked: fillColors.openUnder(fillTool)
            Rectangle {
                id: fillChip
                anchors.centerIn: parent
                width: 15
                height: 15
                radius: 4
                color: bar.style.fill !== "" ? bar.style.fill : "#ffffff"
                border.width: bar.style.fill !== "" ? 0.75 : 1.5
                border.color: bar.style.fill !== "" ? (Theme.dark ? "#40ffffff" : "#30000000") : bar.ink
                opacity: bar.ready ? 1 : 0.4
                clip: true
                // No fill: a crisp red slash across a white rounded tile, as macOS 27.3.
                Rectangle {
                    visible: bar.style.fill === ""
                    anchors.centerIn: parent
                    width: 11
                    height: 1.75
                    radius: 0.875
                    rotation: -45
                    color: Look.dark ? "#ff453a" : "#ff3b30"
                }
            }
        }
        Tool {
            id: sizeTool
            x: 479
            width: 34
            menu: true
            name: "Text Style"
            lit: sizesMenu.visible
            onClicked: sizesMenu.openUnder(sizeTool)
            Label {
                anchors.centerIn: parent
                text: "Aa"
                font.pixelSize: 13
                font.weight: 500
                color: bar.ink
            }
        }
        Tool { x: 517.5; glyph: "noteQuote"; name: "Note"; onClicked: bar.view.addMark("text") }

        // Group 4: Crop (enabled when a selection exists)
        Tool {
            x: 558
            glyph: "crop"
            name: "Crop"
            dimmed: !(bar.view && bar.view.selection && bar.view.selection.width > 0 && bar.view.selection.height > 0)
            onClicked: bar.view.crop()
        }
    }

    PopupMenu {
        id: shapes
        items: [{ text: "Line", value: "line" }, { text: "Arrow", value: "arrow" }, { text: "Rectangle", value: "rect" },
                { text: "Rounded Rectangle", value: "round" }, { text: "Oval", value: "oval" }]
        onChosen: (value) => bar.view.addMark(value)
        onClosed: bar.window.takeKeys()
    }
    Popover {
        id: widthsMenu
        contentItem: Column {
            Repeater {
                model: bar.widths
                Item {
                    id: row
                    required property int modelData
                    width: 132
                    height: 26
                    Rectangle {
                        anchors.fill: parent
                        radius: 5
                        color: rowArea.containsMouse ? Theme.accent.bg : "transparent"
                    }
                    Glyph {
                        visible: bar.style.width === row.modelData
                        x: 4
                        anchors.verticalCenter: parent.verticalCenter
                        name: "check"
                        size: 13
                        color: rowArea.containsMouse ? Theme.accent.fg : Theme.color.label.primary
                    }
                    Rectangle {
                        x: 24
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 36
                        height: row.modelData
                        radius: height / 2
                        color: rowArea.containsMouse ? Theme.accent.fg : Theme.color.label.primary
                    }
                    MouseArea {
                        id: rowArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            widthsMenu.close();
                            bar.view.setStyle("width", row.modelData);
                        }
                    }
                }
            }
        }
    }
    Palette {
        id: borderColors
        current: bar.style.color
        onChosen: (color) => bar.view.setStyle("color", color)
    }
    Palette {
        id: fillColors
        none: true
        current: bar.style.fill
        onChosen: (color) => bar.view.setStyle("fill", color)
    }
    PopupMenu {
        id: sizesMenu
        items: bar.sizes.map(size => ({ text: size + " pt", value: size }))
        current: bar.style.size
        onChosen: (value) => bar.view.setStyle("size", value)
        onClosed: bar.window.takeKeys()
    }
}
