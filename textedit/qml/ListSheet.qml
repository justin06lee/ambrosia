import QtQuick
import Ambrosia
import TextEditor

// Format ▸ List…: AppKit's List Options sheet, laid out by its own views'
// frames (macOS 27's, read from AppKit with no window): a card 228 by 161
// with what is written before the marker, the marker (a pop-up), what is
// written after it; the number the list starts at; whether the marker of
// the item it is under is written first; over Cancel and OK. The pop-up
// has the marks and numbers Qt draws (a Mac's has four more marks, a
// number with a zero before it, and other scripts' numbers); a list from
// a file with another keeps it until one is chosen here. What it sets is
// the Editor's listOptions. Colors are the Link sheet's.
Sheet {
    id: sheet

    cardWidth: 228
    cardHeight: 161
    cardRadius: 16
    cardColor: Theme.dark ? "#2b2827" : "#ffffff"
    cardBorder: Theme.dark
    property var then: null
    property string marker: ""
    property int start: 1
    property bool prepend: false
    property int level: 0
    property bool showPrefixFocus: false
    readonly property bool counted: ["decimal", "lower-alpha", "upper-alpha", "lower-roman", "upper-roman"].includes(marker)
    readonly property var rows: [
        { text: "None", value: "" }, {},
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
    }

    Words { x: 20; y: 16; text: "Prefix" }
    Words { x: 74.5; y: 16; width: 79.5; horizontalAlignment: Text.AlignHCenter; text: "Bullet/Number" }
    Words { x: 177.5; y: 16; text: "Suffix" }
    SheetField {
        id: prefix
        x: 20
        y: 33
        width: 36
        align: TextInput.AlignRight
        forceFocus: sheet.showPrefixFocus
        next: suffix
    }
    PopUp {
        x: 64
        y: 35
        width: 100.5
        height: 20
        radius: 5.5
        alignLeft: true
        face: Theme.dark ? "#3e3b3a" : "#efefef"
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
        x: 172
        y: 33
        width: 36
        next: prefix
    }

    Words { x: 20; y: 70; text: "Start at:"; opacity: sheet.counted ? 1 : 0.45 }
    Words {
        visible: sheet.counted
        x: 185 - implicitWidth
        y: 70
        text: String(sheet.start)
    }
    SheetStepper {
        x: 191
        y: 67
        width: 17
        height: 20
        enabled: sheet.counted
        downEnabled: sheet.start > 1
        onStep: (by) => sheet.start = Math.max(1, Math.min(10000, sheet.start + by))
    }
    Words {
        x: 20
        y: 96
        text: "Prepend enclosing list marker"
    }
    Rectangle {
        x: 194
        y: 95
        width: 14
        height: 14
        radius: 4
        color: sheet.prepend ? "#007aff" : (Theme.dark ? "#434141" : "#e9e9e9")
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
        x: 20
        y: 125
        width: 90
        small: true
        face: Theme.dark ? "#3e3b3a" : "#efefef"
        text: "Cancel"
        onClicked: sheet.answer(false)
    }
    PushButton {
        x: 118
        y: 125
        width: 90
        small: true
        primary: true
        text: "OK"
        onClicked: sheet.answer(true)
    }
}
