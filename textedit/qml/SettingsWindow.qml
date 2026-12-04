import QtQuick
import QtQuick.Window
import Ambrosia
import TextEditor

// TextEdit's Settings, from the TextEdit menu or ⌘,: laid out as macOS
// 27's by measure (Dark, 2026-11-28): 439 wide, a box 22 in from each
// side from 65 down with the two tabs' control astride its top edge, the
// headings in bold with their rows under them, and Restore All Defaults
// under the box. Only what our TextEdit does is here (a Mac's has
// properties, spelling and HTML too), so the box ends sooner; both tabs
// share the taller one's height, as a Mac's share theirs. Each control
// sets Prefs, which every window reads live. A plain window in the
// session's frame; y's below are the Mac's less its 32 bar.
Window {
    id: settings

    readonly property real bar: Theme.size.titlebar.height
    readonly property bool dark: Qt.styleHints.colorScheme === Qt.ColorScheme.Dark
    readonly property QtObject colors: dark ? Theme.darkColors : Theme.lightColors
    readonly property color ink: colors.label.primary
    // The Mac's box is its bar's color on a ground a little darker.
    readonly property color ground: dark ? Qt.darker(colors.bg.window, 1.2) : colors.bg.window
    readonly property color boxFill: dark ? colors.bg.window : Qt.rgba(0, 0, 0, 0.03)
    readonly property color boxEdge: dark ? Qt.rgba(1, 1, 1, 0.065) : Qt.rgba(0, 0, 0, 0.08)
    readonly property color face: dark ? Qt.rgba(1, 1, 1, 0.075) : Qt.rgba(0, 0, 0, 0.06)
    property int tab: 0

    title: "Settings"
    flags: Qt.Window | Qt.CustomizeWindowHint | Qt.WindowTitleHint | Qt.WindowCloseButtonHint | Qt.WindowMinimizeButtonHint
    readonly property real tall: 455 - bar
    width: 439
    height: tall
    minimumWidth: 439
    maximumWidth: 439
    minimumHeight: tall
    maximumHeight: tall
    color: ground

    // Text on a line whose middle is at the Mac's y.
    component Line: Text {
        property real mid
        y: mid - settings.bar - height / 2
        color: settings.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }
    component Heading: Line {
        x: 43
        font.weight: Font.Bold
    }
    component Check: PrefCheck {
        property real mid
        x: 50
        y: mid - settings.bar - 7
        box: 14
        // (Its words end inside the box: the longest stand a little closer.)
        room: 409 - x - 14 - 8.5
    }
    // One of a set: a ring, filled in the accent color with a white dot
    // when it is the choice (gray in a window that isn't in front).
    component Radio: Item {
        id: radio
        property real mid
        property bool chosen
        property string text
        signal picked()
        x: 50
        y: mid - settings.bar - 7
        width: 14 + 6 + label.implicitWidth
        height: 14
        Accessible.role: Accessible.RadioButton
        Accessible.name: text
        Accessible.checked: chosen
        Rectangle {
            width: 14
            height: 14
            radius: 7
            color: radio.chosen && settings.active ? Theme.accent.bg
                 : radio.chosen ? (settings.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.16))
                 : settings.dark ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(0, 0, 0, 0.07)
            Rectangle {
                anchors.centerIn: parent
                visible: radio.chosen
                width: 6
                height: 6
                radius: 3
                color: settings.active ? Theme.accent.fg : settings.dark ? "#dddddd" : "#ffffff"
            }
        }
        Text {
            id: label
            x: 20
            anchors.verticalCenter: parent.verticalCenter
            text: radio.text
            color: settings.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: radio.picked() }
    }
    // A whole number in a dark field; Return, Tab or a click elsewhere
    // takes it, within its limits.
    component NumberField: Rectangle {
        id: field
        property real mid
        property int value
        property int least: 1
        property int most: 999
        signal took(int value)
        x: 90
        y: mid - settings.bar - 11
        width: 47
        height: 22
        radius: 5
        color: settings.dark ? "#191818" : "#ffffff"
        border.width: input.activeFocus ? 2 : settings.dark ? 0 : 0.5
        border.color: input.activeFocus ? Theme.accent.bg : Qt.rgba(0, 0, 0, 0.15)
        TextInput {
            id: input
            anchors.fill: parent
            leftPadding: 7
            rightPadding: 7
            verticalAlignment: TextInput.AlignVCenter
            text: field.value
            color: settings.ink
            selectionColor: Theme.accent.bg
            selectedTextColor: Theme.accent.fg
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            selectByMouse: true
            validator: IntValidator { bottom: 0; top: 9999 }
            activeFocusOnTab: true
            onActiveFocusChanged: if (activeFocus) selectAll()
            onEditingFinished: {
                const typed = parseInt(text);
                const next = isNaN(typed) ? field.value : Math.max(field.least, Math.min(field.most, typed));
                text = Qt.binding(() => field.value);
                if (next !== field.value)
                    field.took(next);
            }
        }
    }
    component Push: Rectangle {
        id: push
        property string text
        signal clicked()
        width: Math.ceil(pushLabel.implicitWidth) + 24
        height: 22
        radius: 6
        color: pushTap.pressed ? Qt.tint(settings.face, settings.dark ? "#18ffffff" : "#18000000") : settings.face
        Accessible.role: Accessible.Button
        Accessible.name: text
        Text {
            id: pushLabel
            anchors.centerIn: parent
            text: push.text
            color: settings.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { id: pushTap; anchors.fill: parent; onClicked: push.clicked() }
    }

    // The box, 65 to 406 down in the Mac's terms (two rows more than first
    // measured against: spelling's, and the one about rich text alone).
    Rectangle {
        x: 22
        y: 65 - settings.bar
        width: settings.width - 44
        height: 341
        radius: 6
        color: settings.boxFill
        border.width: 1
        border.color: settings.boxEdge
    }
    // The tabs, astride the box's top edge.
    Rectangle {
        id: tabs
        readonly property var names: ["New Document", "Open and Save"]
        x: (settings.width - width) / 2
        y: 53 - settings.bar
        width: 240
        height: 24
        radius: 7
        color: settings.dark ? Qt.tint(settings.boxFill, "#0affffff") : Qt.tint(settings.ground, "#0f000000")
        border.width: 0.5
        border.color: settings.boxEdge
        Repeater {
            model: tabs.names
            Rectangle {
                required property string modelData
                required property int index
                x: index * tabs.width / 2 + 1
                y: 1
                width: tabs.width / 2 - 2
                height: tabs.height - 2
                radius: 6
                color: settings.tab !== index ? "transparent" : settings.dark ? Qt.rgba(1, 1, 1, 0.13) : "#ffffff"
                Text {
                    anchors.centerIn: parent
                    text: parent.modelData
                    color: settings.ink
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    renderType: Text.NativeRendering
                }
                MouseArea { anchors.fill: parent; onClicked: settings.tab = parent.index }
            }
        }
    }

    Item {
        id: fontRows
        visible: settings.tab === 0
        readonly property real buttonX: Math.max(127, 43 + Math.ceil(Math.max(plainLabel.implicitWidth, richLabel.implicitWidth)) + 7)

        Heading { mid: 92.5; text: "Format" }
        // Our letters run wider than a Mac's: the line is fitted to the box.
        Line { x: 43; mid: 113; width: 352; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 11; text: "Use the Format menu to choose settings for an open document." }
        Radio { mid: 131; text: "Rich text"; chosen: Prefs.rich; onPicked: Prefs.rich = true }
        // Beside the two, as on a Mac (its place there not measured).
        Check { x: 226; mid: 131; text: "Wrap to page"; checked: Prefs.wrapToPage; onToggled: Prefs.wrapToPage = !checked }
        Radio { mid: 148.5; text: "Plain text"; chosen: !Prefs.rich; onPicked: Prefs.rich = false }

        Heading { mid: 175.5; text: "Window Size" }
        Line { x: 43; mid: 197.5; text: "Width:" }
        NumberField { mid: 197.5; value: Prefs.columns; least: 20; most: 400; onTook: (value) => Prefs.columns = value }
        Line { x: 146; mid: 197.5; text: "characters" }
        Line { x: 43; mid: 226; text: "Height:" }
        NumberField { mid: 226; value: Prefs.lines; least: 5; most: 200; onTook: (value) => Prefs.lines = value }
        Line { x: 146; mid: 226; text: "lines" }

        Heading { mid: 253; text: "Font" }
        // The two buttons start where the longer label ends (127 on a Mac).
        Line { id: plainLabel; x: 43; mid: 275; text: "Plain text font:" }
        Push { id: plainChange; x: fontRows.buttonX; y: 275 - settings.bar - 11; text: "Change…"; onClicked: fonts.choose(true, Prefs.plainFont, Prefs.plainSize) }
        Line { x: plainChange.x + plainChange.width + 11; mid: 275; text: Prefs.plainFont + " " + Prefs.plainSize }
        Line { id: richLabel; x: 43; mid: 299; text: "Rich text font:" }
        Push { x: fontRows.buttonX; y: 299 - settings.bar - 11; text: "Change…"; onClicked: fonts.choose(false, Prefs.richFamily, Prefs.richSize) }
        Line { x: plainChange.x + plainChange.width + 11; mid: 299; text: Prefs.richFamily + " " + Prefs.richSize }

        Heading { mid: 326; text: "Options" }
        Check { mid: 348; text: "Check spelling as you type"; checked: Prefs.spelling; onToggled: Prefs.spelling = !checked }
        Check { mid: 368; text: "Show ruler"; checked: Prefs.ruler; onToggled: Prefs.ruler = !checked }
        // The second column starts clear of the longest row beside it
        // (by eye: a Mac's wasn't measured).
        Check { x: 254; mid: 348; text: "Smart quotes"; checked: Prefs.smartQuotes; onToggled: Prefs.smartQuotes = !checked }
        Check { x: 254; mid: 368; text: "Smart dashes"; checked: Prefs.smartDashes; onToggled: Prefs.smartDashes = !checked }
        Check { mid: 388; text: "Smart quotes and dashes in rich text documents only"; checked: Prefs.smartRichOnly; onToggled: Prefs.smartRichOnly = !checked }
    }

    Item {
        id: encodingRows
        visible: settings.tab === 1
        readonly property real popX: Math.max(123, 43 + Math.ceil(Math.max(openingLabel.implicitWidth, savingLabel.implicitWidth)) + 8)
        readonly property var encodings: [
            { text: "Automatic", value: "auto" },
            {},
            { text: "Unicode (UTF-8)", value: "utf-8" },
            { text: "Unicode (UTF-16)", value: "utf-16" },
            { text: "Western (ISO Latin 1)", value: "latin1" },
        ]

        // (The rows for web pages stand by the others' rhythm: a Mac's
        // weren't measured, its TextEdit being in use that day.)
        Heading { mid: 86.5; text: "When Opening a File:" }
        Check { mid: 106; text: "Display HTML files as HTML code instead of formatted text"; checked: Prefs.htmlAsCode; onToggled: Prefs.htmlAsCode = !checked }
        Check { mid: 126; text: "Display RTF files as RTF code instead of formatted text"; checked: Prefs.rtfAsCode; onToggled: Prefs.rtfAsCode = !checked }

        Heading { mid: 156; text: "When Saving a File:" }
        Check { mid: 176.5; text: "Add “.txt” extension to plain text files"; checked: Prefs.addTxt; onToggled: Prefs.addTxt = !checked }

        Heading { mid: 206; text: "Plain Text File Encoding" }
        // The pop-ups start where the longer label ends (123 on a Mac).
        Line { id: openingLabel; x: 43; mid: 229.5; text: "Opening files:" }
        PrefPopup {
            x: encodingRows.popX; y: 229.5 - settings.bar - 12; width: 371 - x
            items: parent.encodings
            current: Prefs.openEncoding
            onChosen: (value) => Prefs.openEncoding = value
        }
        Line { id: savingLabel; x: 43; mid: 255.5; text: "Saving files:" }
        PrefPopup {
            x: encodingRows.popX; y: 255.5 - settings.bar - 12; width: 371 - x
            items: parent.encodings
            current: Prefs.saveEncoding
            onChosen: (value) => Prefs.saveEncoding = value
        }

        // How a web page is written (html.mjs's options).
        Heading { mid: 285.5; text: "HTML Saving Options" }
        readonly property real pageX: 43 + Math.ceil(typeLabel.implicitWidth) + 8
        Line { id: typeLabel; x: 43; mid: 309; text: "Document type:" }
        PrefPopup {
            x: encodingRows.pageX; y: 309 - settings.bar - 12; width: 371 - x
            items: [{ text: "HTML 4.01 Strict", value: "strict" }, { text: "HTML 4.01 Transitional", value: "transitional" },
                    { text: "XHTML 1.0 Strict", value: "xstrict" }, { text: "XHTML 1.0 Transitional", value: "xtransitional" }]
            current: Prefs.htmlType
            onChosen: (value) => Prefs.htmlType = value
        }
        Line { x: 43; mid: 335; text: "Styling:" }
        PrefPopup {
            x: encodingRows.pageX; y: 335 - settings.bar - 12; width: 371 - x
            items: [{ text: "Embedded CSS", value: "embedded" }, { text: "Inline CSS", value: "inline" }, { text: "No CSS", value: "none" }]
            current: Prefs.htmlStyling
            onChosen: (value) => Prefs.htmlStyling = value
        }
        Line { x: 43; mid: 361; text: "Encoding:" }
        PrefPopup {
            x: encodingRows.pageX; y: 361 - settings.bar - 12; width: 371 - x
            items: [{ text: "Unicode (UTF-8)", value: "utf-8" }, { text: "Unicode (UTF-16)", value: "utf-16" }, { text: "Western (ISO Latin 1)", value: "latin1" }]
            current: Prefs.htmlEncoding
            onChosen: (value) => Prefs.htmlEncoding = value
        }
        Check { mid: 386; text: "Preserve white space"; checked: Prefs.htmlPreserve; onToggled: Prefs.htmlPreserve = !checked }
    }

    Push {
        x: 21
        y: 417 - settings.bar
        height: 24
        text: "Restore All Defaults"
        onClicked: Prefs.restore()
    }

    // Change…: the Fonts panel (the kit's), on the font in use by the
    // family that stands in for it here (Helvetica is a name the system
    // answers to, not a font in its list). Each choice is kept at once.
    QtObject {
        id: fonts
        function choose(plain, family, size) {
            Fonts.show(App, { family: App.family(family), weight: 400, italic: false, size: size }, (chosen, weight, italic, points) => {
                if (plain) {
                    Prefs.plainFamily = chosen;
                    Prefs.plainSize = Math.round(points);
                } else {
                    Prefs.richFamily = chosen;
                    Prefs.richSize = Math.round(points);
                }
            }, settings);
        }
    }

    Shortcut { sequences: ["Ctrl+W"]; onActivated: settings.close() }
}
