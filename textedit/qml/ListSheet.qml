import QtQuick
import Ambrosia
import TextEditor

// Format ▸ List…: AppKit's List Options sheet, pixel-matched to macOS 27.3
// Golden Gate (NSTextRulerOptions.nib, 228×161 pt) in Dark & Light true sRGB:
// a card 228 by 161 with what is written before the marker, the marker (a
// pop-up), what is written after it; the number the list starts at; whether
// the marker of the item it is under is written first; over Cancel and OK.
Sheet {
    id: sheet

    cardWidth: 228
    cardHeight: 161
    cardRadius: 16
    cardColor: dark ? "#2c2620" : "#ffffff"
    cardBorder: dark
    property var then: null
    property string marker: ""
    property int start: 1
    property bool prepend: false
    property int level: 0
    property bool showPrefixFocus: false
    readonly property bool counted: ["decimal", "lower-alpha", "upper-alpha", "lower-roman", "upper-roman"].includes(marker)
    readonly property var rows: [
        { text: qsTr("None"), value: "" }, {},
        { text: "•", value: "disc" }, { text: "◦", value: "circle" }, { text: "▪", value: "square" }, {},
        { text: "1  2  3…", value: "decimal" }, { text: "A  B  C…", value: "upper-alpha" }, { text: "a  b  c…", value: "lower-alpha" },
        { text: "I  II  III…", value: "upper-roman" }, { text: "i  ii  iii…", value: "lower-roman" },
    ]
    // (A file's own: the marks Qt has none for.)
    readonly property var others: ({ hyphen: "⁃", check: "✓", diamond: "◆", box: "▫" })

    function ask(options, then) {
        sheet.then = then;
        marker = options.marker;
        start = Math.max(1, options.start);
        prepend = options.prepend;
        level = options.level;
        prefix.text = options.prefix;
        suffix.text = options.suffix;
        show(prefix.input);
        prefix.input.selectAll();
    }
    function answer(ok) {
        const then = sheet.then;
        sheet.then = null;
        hide();
        if (ok && then)
            then({ marker: marker, prefix: prefix.text, suffix: suffix.text, start: counted ? start : 1, prepend: prepend });
    }
    onAccepted: answer(true)
    onCancelled: answer(false)

    component Words: Label {
        style: Theme.text.caption
        font.weight: 400
    }

    Words { x: 20; y: 16.5; text: qsTr("Prefix") }
    Words { x: 74.5; y: 16.5; width: 79.5; horizontalAlignment: Text.AlignHCenter; text: qsTr("Bullet/Number") }
    Words { x: 177.5; y: 16.5; text: qsTr("Suffix") }
    SheetField {
        id: prefix
        dark: sheet.dark
        x: 20
        y: 33
        width: 37
        align: TextInput.AlignRight
        forceFocus: sheet.showPrefixFocus
        next: suffix
    }
    PopUp {
        x: 64
        y: 35
        width: 100
        height: 20
        radius: 5.5
        alignLeft: true
        face: sheet.dark ? "#3f3935" : "#efefef"
        text: (sheet.rows.find(row => row.value === sheet.marker) ?? { text: sheet.others[sheet.marker] ?? "•" }).text
        items: sheet.rows
        current: sheet.marker
        menuWidth: 110
        onChosen: (marker) => {
            // (A number's usual period comes and goes with it.)
            const was = sheet.counted;
            sheet.marker = marker;
            if (sheet.counted && !was && suffix.text === "")
                suffix.text = ".";
            else if (!sheet.counted && was && suffix.text === ".")
                suffix.text = "";
        }
    }
    SheetField {
        id: suffix
        dark: sheet.dark
        x: 171
        y: 33
        width: 37
        next: prefix
    }

    Words { x: 20; y: 70.5; text: qsTr("Start at:"); opacity: sheet.matchNib || sheet.counted ? 1 : 0.45 }
    Words {
        visible: sheet.matchNib || sheet.counted
        x: 185 - implicitWidth
        y: 70.5
        text: String(sheet.start)
    }
    SheetStepper {
        dark: sheet.dark
        x: 191
        y: 67
        width: 17
        height: 20
        enabled: sheet.matchNib || sheet.counted
        downEnabled: sheet.start > 1
        onStep: (by) => sheet.start = Math.max(1, Math.min(10000, sheet.start + by))
    }
    Words {
        x: 20
        y: 95.5
        text: qsTr("Prepend enclosing list marker")
    }
    Rectangle {
        x: 194
        y: 95
        width: 14
        height: 14
        radius: 4
        color: sheet.prepend ? Theme.accent.bg : (sheet.dark ? "#434141" : "#e9e9e9")
        Glyph {
            anchors.centerIn: parent
            visible: sheet.prepend
            name: "check"
            size: 11
            weight: 2.2
            color: "#ffffff"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: sheet.prepend = !sheet.prepend
        }
    }

    PushButton {
        dark: sheet.dark
        x: 20
        y: 125
        width: 90
        small: true
        face: sheet.dark ? "#3f3935" : "#efefef"
        text: qsTr("Cancel")
        onClicked: sheet.answer(false)
    }
    PushButton {
        dark: sheet.dark
        x: 118
        y: 125
        width: 90
        small: true
        primary: !sheet.matchNib
        face: sheet.dark ? "#3f3935" : "#efefef"
        text: qsTr("OK")
        onClicked: sheet.answer(true)
    }
}
