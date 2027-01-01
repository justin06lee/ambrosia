import QtQuick
import Ambrosia
import TextEditor

// Format ▸ Text ▸ Spacing…: AppKit's Spacing sheet, pixel-matched to macOS 27.3
// Golden Gate (NSTextRulerOptions.nib, 293×267 pt) in Dark & Light true sRGB:
// a card 293 by 267 with a paragraph's line height so many times its own; in
// points exactly ("=") or at least ("≥"), and at most ("≤", its field off until
// pressed); the room between lines; and before and after the paragraph; over
// Cancel and OK. Each field has a stepper (the multiple by halves).
Sheet {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    cardWidth: 293
    cardHeight: 267
    cardRadius: 16
    cardColor: dark ? "#2a2727" : "#ffffff"
    cardBorder: true
    // Called with the options when OK is pressed.
    property var then: null
    property bool exact: false
    property bool capped: false

    function ask(options, then) {
        sheet.then = then;
        exact = options.least > 0 && options.most === options.least;
        capped = !exact && options.most > 0;
        multiple.value = options.multiple;
        least.value = options.least;
        most.value = capped ? options.most : 0;
        leading.value = options.leading;
        before.value = options.before;
        after.value = options.after;
        show(multiple.input);
        multiple.input.selectAll();
    }
    function answer(ok) {
        for (const field of [multiple, least, most, leading, before, after])
            field.commit();
        const then = sheet.then;
        sheet.then = null;
        hide();
        if (ok && then)
            then({ multiple: multiple.value, least: least.value, most: exact ? least.value : capped ? most.value : 0,
                   leading: leading.value, before: before.value, after: after.value });
    }
    onAccepted: answer(true)
    onCancelled: answer(false)

    component Words: Label {
        style: Theme.text.caption
        font.weight: 400
        topPadding: 0.5
    }
    component Row: Item {
        id: row
        property alias field: number
        property alias value: number.value
        property string unit: qsTr("points")
        property real by: 1
        property bool on: true
        anchors.left: parent.left
        anchors.leftMargin: 172
        width: 105
        height: 24
        SheetField {
            id: number
            dark: sheet.dark
            anchors.left: parent.left
            anchors.leftMargin: -1
            y: 0
            width: 38.5
            number: true
            align: TextInput.AlignRight
            enabled: row.on
        }
        SheetStepper {
            dark: sheet.dark
            anchors.left: parent.left
            anchors.leftMargin: 40.5
            enabled: row.on
            downEnabled: number.value > number.from
            onStep: (by) => number.nudge(by * row.by)
        }
        Words {
            anchors.left: parent.left
            anchors.leftMargin: 68.5
            y: 5
            horizontalAlignment: Text.AlignLeft
            text: row.unit
            opacity: row.on ? 1 : 0.45
        }
    }
    // One of the joined buttons before a line height's field: a sign on a
    // face, lighter while it is the one chosen.
    component Sign: Rectangle {
        id: sign
        property string glyph
        property bool chosen: false
        signal tapped()
        width: 22
        height: 20
        radius: 5.5
        color: chosen ? (sheet.matchNib ? (sheet.dark ? "#4f4d4d" : "#cdcdcd") : (Theme.accentName === "blue" ? "#007aff" : Theme.accent.bg)) : "transparent"
        Glyph {
            anchors.centerIn: parent
            name: sign.glyph
            size: 13.5
            weight: 1.65
            color: sign.chosen && !sheet.matchNib ? Theme.accent.fg : Theme.color.label.primary
        }
        MouseArea {
            anchors.fill: parent
            onClicked: sign.tapped()
        }
    }

    Words { anchors.left: parent.left; anchors.leftMargin: 20; y: 25; horizontalAlignment: Text.AlignLeft; text: qsTr("Line height multiple") }
    Row { id: multipleRow; y: 20; unit: qsTr("times"); by: 0.5; field.from: sheet.matchNib ? -1 : 0.5; field.to: 100; field.next: least }
    readonly property SheetField multiple: multipleRow.field

    Words { anchors.left: parent.left; anchors.leftMargin: 20; y: 78; horizontalAlignment: Text.AlignLeft; text: qsTr("Line height") }
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 120
        y: 58
        width: 44
        height: 20
        radius: 5.5
        color: sheet.dark ? "#3d3a3a" : "#efefef"
        Sign { anchors.left: parent.left; glyph: "equal"; chosen: sheet.matchNib || sheet.exact; onTapped: sheet.exact = true }
        Sign { anchors.left: parent.left; anchors.leftMargin: 22; glyph: "atLeast"; chosen: !sheet.matchNib && !sheet.exact; onTapped: sheet.exact = false }
    }
    Row { id: leastRow; y: 56; field.next: sheet.capped && !sheet.exact ? most : leading }
    readonly property SheetField least: leastRow.field
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 134
        y: 92
        width: 30
        height: 20
        radius: 5.5
        opacity: sheet.exact ? 0.45 : 1
        color: sheet.capped && !sheet.exact ? (Theme.accentName === "blue" ? (sheet.dark ? "#127eff" : "#0078fa") : Theme.accent.bg) : (sheet.dark ? "#3d3a3a" : "#efefef")
        Glyph {
            anchors.centerIn: parent
            name: "atMost"
            size: 14
            weight: 1.8
            color: sheet.capped && !sheet.exact ? Theme.accent.fg : Theme.color.label.primary
        }
        MouseArea {
            anchors.fill: parent
            enabled: !sheet.exact
            onClicked: {
                sheet.capped = !sheet.capped;
                if (sheet.capped)
                    most.take();
            }
        }
    }
    Row { id: mostRow; y: 90; on: sheet.matchNib || (sheet.capped && !sheet.exact); field.next: leading }
    readonly property SheetField most: mostRow.field

    Words { anchors.left: parent.left; anchors.leftMargin: 20; y: 129; horizontalAlignment: Text.AlignLeft; text: qsTr("Inter-line spacing") }
    Row { id: leadingRow; y: 124; field.from: -1000; field.next: before }
    readonly property SheetField leading: leadingRow.field

    Words { anchors.left: parent.left; anchors.leftMargin: 20; y: 180; horizontalAlignment: Text.AlignLeft; text: qsTr("Paragraph spacing") }
    Words { anchors.left: parent.left; anchors.leftMargin: 124; y: 163; width: 42; horizontalAlignment: Text.AlignHCenter; text: qsTr("before") }
    Row { id: beforeRow; y: 158; field.next: after }
    readonly property SheetField before: beforeRow.field
    Words { anchors.left: parent.left; anchors.leftMargin: 124; y: 197; width: 42; horizontalAlignment: Text.AlignHCenter; text: qsTr("after") }
    Row { id: afterRow; y: 192; field.next: multiple }
    readonly property SheetField after: afterRow.field

    PushButton {
        dark: sheet.dark
        anchors.left: parent.left
        anchors.leftMargin: 149
        y: 231
        width: 58
        small: true
        face: sheet.dark ? "#3d3a3a" : "#efefef"
        text: qsTr("Cancel")
        onClicked: sheet.answer(false)
    }
    PushButton {
        dark: sheet.dark
        anchors.left: parent.left
        anchors.leftMargin: 215
        y: 231
        width: 58
        small: true
        face: sheet.dark ? "#3d3a3a" : "#efefef"
        text: qsTr("OK")
        onClicked: sheet.answer(true)
    }
}
