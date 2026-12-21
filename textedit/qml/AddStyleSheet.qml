import QtQuick
import Ambrosia
import TextEditor

// Add to Favorites, on the Styles sheet: AppKit's Add Style sheet pixel-matched
// to macOS 27.3 Golden Gate (NSFontOptionsPanel.nib, 251×158 pt), asking the
// style's name and whether its font and its ruler are part of it (neither, as
// AppKit starts: its color, underline and the like alone); Cancel and Add. A
// name a favorite of the user's has replaces that one (a Mac asks first);
// the five that are always there keep theirs.
Sheet {
    id: sheet

    cardWidth: 251
    cardHeight: 158
    property var then: null
    property var taken: []
    property bool font: false
    property bool ruler: false
    property alias forceFocus: name.forceFocus
    readonly property bool can: name.text.trim() !== "" && !taken.includes(name.text.trim())

    function ask(taken, then) {
        sheet.taken = taken;
        sheet.then = then;
        font = false;
        ruler = false;
        name.text = "";
        show(name.input);
    }
    function answer(ok) {
        if (ok && !can)
            return;
        const then = sheet.then;
        sheet.then = null;
        visible = false;
        if (then)
            then(ok ? { name: name.text.trim(), font: font, ruler: ruler } : null);
    }
    onAccepted: answer(true)
    onCancelled: answer(false)

    Label { x: 20; y: 20; style: Theme.text.caption; text: "Type a name for the style:" }
    SheetField {
        id: name
        dark: sheet.dark
        x: 19
        y: 41
        width: 213
        height: 24
    }
    PrefCheck {
        dark: sheet.dark
        x: 20
        y: 72
        box: 14
        size: 11
        offFill: sheet.dark ? "#393838" : "#e6e6e6"
        text: "Include the font as part of the style"
        checked: sheet.font
        onToggled: sheet.font = !sheet.font
    }
    PrefCheck {
        dark: sheet.dark
        x: 20
        y: 92
        box: 14
        size: 11
        offFill: sheet.dark ? "#393838" : "#e6e6e6"
        text: "Include the ruler as part of the style"
        checked: sheet.ruler
        onToggled: sheet.ruler = !sheet.ruler
    }
    PushButton {
        dark: sheet.dark
        x: 79
        y: 122
        width: 72
        small: true
        text: "Cancel"
        onClicked: sheet.answer(false)
    }
    PushButton {
        dark: sheet.dark
        x: 159
        y: 122
        width: 72
        small: true
        primary: !sheet.matchNib
        text: "Add"
        enabled: sheet.matchNib || sheet.can
        onClicked: sheet.answer(true)
    }
}
