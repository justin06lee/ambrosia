import QtQuick
import Ambrosia
import TextEditor

// The format bar of a rich text window, each control where macOS 27's
// TextEdit has it (Look.qml): bold, italic, underline and strikethrough;
// the text's color and its highlight; the font's family, style and size;
// the paragraph's alignment, list and line spacing. Each shows what holds
// where the cursor is and changes the selection (or what is typed next).
Item {
    id: bar
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property var window
    readonly property Editor editor: window.editor
    readonly property real menuHeight: Math.max(120, window.height - Look.formatBar - 24)
    readonly property bool editing: size.editing
    // Under Format ▸ Prevent Editing the bar stays, its controls take
    // nothing, and the font's name, style and size show blank, as a Mac's.
    readonly property bool held: window.readOnly

    function toggle(key) {
        switch (key) {
        case "bold": editor.setBold(!editor.bold); break;
        case "italic": editor.setItalic(!editor.italic); break;
        case "underline": editor.setUnderline(!editor.underline); break;
        case "strike": editor.setStrike(!editor.strike); break;
        }
    }

    Segments {
        anchors.left: parent.left
        anchors.leftMargin: 8
        y: Look.controlY
        width: 85.5
        segments: [
            { key: "bold", letter: "B", bold: true, on: !bar.held && bar.editor.bold },
            { key: "italic", letter: "I", italic: true, on: !bar.held && bar.editor.italic },
            { key: "underline", letter: "U", underline: true, on: !bar.held && bar.editor.underline },
            { key: "strike", letter: "S", strike: true, on: !bar.held && bar.editor.strike },
        ]
        onTapped: (key) => bar.toggle(key)
    }
    ColorWell {
        anchors.left: parent.left
        anchors.leftMargin: 98
        y: Look.controlY - 0.5
        shown: bar.editor.color.valid ? bar.editor.color : Look.text
        // The colors offered are the true ones, which a file holds; in
        // Dark the text shows each with its lightness turned over.
        current: bar.editor.color.valid ? bar.editor.storedName(bar.editor.color) : "#000000"
        colors: Look.textColors
        // Black is the text's own color, whatever the appearance.
        onChosen: (color) => bar.editor.setColor(color === "#000000" ? "" : color)
    }
    ColorWell {
        anchors.left: parent.left
        anchors.leftMargin: 123
        y: Look.controlY - 0.5
        marker: true
        shown: (bar.editor.highlight.valid && bar.editor.highlight.a > 0) ? bar.editor.highlight : "transparent"
        current: (bar.editor.highlight.valid && bar.editor.highlight.a > 0) ? bar.editor.storedName(bar.editor.highlight) : ""
        colors: Look.highlights
        onChosen: (color) => bar.editor.setHighlight(color)
    }
    PopUp {
        anchors.left: parent.left
        anchors.leftMargin: 148.5
        y: Look.controlY
        width: 80
        text: bar.held ? "" : bar.editor.family
        items: App.families.map(family => ({ text: family, value: family }))
        current: bar.editor.family
        menuWidth: 200
        menuHeight: bar.menuHeight
        onChosen: (family) => bar.editor.setFamily(family)
    }
    PopUp {
        id: style
        anchors.left: parent.left
        anchors.leftMargin: 233.5
        y: Look.controlY
        width: 80
        readonly property var styles: App.styles(bar.editor.family)
        // The style the cursor's weight and slant are, by the family's
        // own names; failing one, the nearest of the four.
        readonly property string now: {
            const weight = bar.editor.weight, italic = bar.editor.italic;
            const exact = styles.find(name => {
                const is = App.style(bar.editor.family, name);
                return is.weight === weight && is.italic === italic;
            });
            return exact ?? (bar.editor.bold ? (italic ? "Bold Italic" : "Bold") : italic ? "Italic" : "Regular");
        }
        text: bar.held ? "" : now
        items: styles.map(name => ({ text: name, value: name }))
        current: now
        menuHeight: bar.menuHeight
        onChosen: (name) => {
            const is = App.style(bar.editor.family, name);
            bar.editor.setStyle(is.weight, is.italic);
        }
    }
    SizeField {
        id: size
        anchors.left: parent.left
        anchors.leftMargin: 317.5
        y: Look.controlY - 1
        width: 52
        size: bar.held ? 0 : bar.editor.size
        menuHeight: bar.menuHeight
        onChosen: (size) => bar.editor.setSize(size)
        onDone: bar.window.takeKeys()
    }
    Segments {
        anchors.left: parent.left
        anchors.leftMargin: 373.5
        y: Look.controlY
        width: 96
        segments: [
            { key: "left", glyph: "alignLeft", on: !bar.held && bar.editor.alignment === "left" },
            { key: "center", glyph: "alignCenter", on: !bar.held && bar.editor.alignment === "center" },
            { key: "right", glyph: "alignRight", on: !bar.held && bar.editor.alignment === "right" },
            { key: "justify", glyph: "alignJustify", on: !bar.held && bar.editor.alignment === "justify" },
        ]
        onTapped: (key) => bar.editor.setAlignment(key)
    }
    PopUp {
        anchors.left: parent.left
        anchors.leftMargin: 474.5
        y: Look.controlY
        width: 46
        glyph: "list"
        chevron: "chevronDown"
        items: [
            { text: qsTr("None"), value: "" }, {},
            { text: "•", value: "disc" }, { text: "◦", value: "circle" }, { text: "▪", value: "square" }, {},
            { text: "1.  2.  3.", value: "decimal" }, { text: "a.  b.  c.", value: "lower-alpha" }, { text: "A.  B.  C.", value: "upper-alpha" },
            { text: "i.  ii.  iii.", value: "lower-roman" }, { text: "I.  II.  III.", value: "upper-roman" },
        ]
        current: bar.editor.listMarker
        menuWidth: 120
        menuHeight: bar.menuHeight
        onChosen: (marker) => bar.editor.setList(marker)
    }
    PopUp {
        anchors.left: parent.left
        anchors.leftMargin: 525.5
        y: Look.controlY
        width: 51
        text: bar.editor.spacing.toFixed(Math.abs(bar.editor.spacing * 10 - Math.round(bar.editor.spacing * 10)) < 0.01 ? 1 : 2)
        items: [1, 1.2, 1.5, 2].map(spacing => ({ text: spacing.toFixed(1), value: spacing }))
        current: Math.round(bar.editor.spacing * 100) / 100
        menuWidth: 80
        menuHeight: bar.menuHeight
        onChosen: (spacing) => bar.editor.setSpacing(spacing)
    }
    Segments {
        anchors.left: parent.left
        anchors.leftMargin: 581.5
        y: Look.controlY
        width: 47.5
        visible: bar.width >= 636
        segments: [
            { key: "highlight", glyph: "highlighter", on: !bar.held && bar.editor.highlight.valid && bar.editor.highlight.a > 0 },
            { key: "styles", glyph: "stylesRing", on: false },
        ]
        onTapped: (key) => {
            if (key === "highlight")
                bar.editor.setHighlight((bar.editor.highlight.valid && bar.editor.highlight.a > 0) ? "" : "#fff59d");
            else if (key === "styles")
                bar.window.showStyles();
        }
    }
}
