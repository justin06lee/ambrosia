import QtQuick
import Ambrosia
import TextEditor

// Format ▸ Font ▸ Styles…: AppKit's Styles sheet, pixel-matched to macOS 27.3
// Golden Gate (NSFontOptionsPanel.nib, 450×225 pt) in Dark & Light true sRGB:
// a card 450 by 225 with Document Styles | Favorite Styles, a box showing
// the style (a word in it, and what it is said to be under that), then
// either five steps through the document's styles (first, back, the one
// where the selection is, on, last) or the favorites' pop-up; along the
// foot Add to Favorites or Remove from Favorites, Select, Apply and Done
// (Escape; none answers Return, as AppKit's).
Sheet {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    cardWidth: 450
    cardHeight: 225
    cardRadius: 16
    cardColor: dark ? "#322e2a" : "#ffffff"
    cardBorder: dark
    readonly property var hands: window ? window.editor : null
    property bool favorites: false
    // The document's styles and which is shown.
    property var found: []
    property int at: 0
    // The favorite shown, by name.
    property string chosen: "Default"
    readonly property var builtIn: [
        { name: "Default", font: true, whole: true, ruler: { props: {}, said: "Left aligned, Spacing 0.0×" },
          style: { family: Prefs.richFamily, size: Prefs.richSize, bold: false, italic: false, underline: false, strike: false, color: "", background: "", script: "" } },
        { name: "Bold", style: { bold: true } },
        { name: "Italic", style: { italic: true } },
        { name: "Struck through", style: { strike: true } },
        { name: "Underlined", style: { underline: true } },
    ]
    property var kept: []
    readonly property var all: builtIn.concat(kept)
    readonly property var favorite: all.find(each => each.name === chosen) ?? builtIn[0]
    readonly property bool own: kept.some(each => each.name === chosen)
    // What is shown: { style, whole, font, ruler, name }.
    readonly property var shown: favorites ? favorite : { style: found[at] ?? {}, whole: true, font: true }
    readonly property var look: shown.style ?? {}

    function key(style) {
        return JSON.stringify(style);
    }
    function face(style) {
        return style.bold && style.italic ? "Bold Italic" : style.bold ? "Bold" : style.italic ? "Italic" : "";
    }
    // As AppKit says one: its font, then its ruler; with neither, what it
    // sets.
    function said(entry) {
        const style = entry.style ?? {}, parts = [];
        if (entry.font && style.family) {
            const f = face(style);
            parts.push(style.family + (f ? " " + f : "") + " " + Number(style.size ?? 12).toFixed(1));
        }
        if (entry.ruler)
            parts.push(entry.ruler.said ?? "Left aligned");
        if (parts.length === 0) {
            if (style.bold) parts.push("Bold");
            if (style.italic) parts.push("Italic");
            if (style.underline) parts.push("Underlined");
            if (style.strike) parts.push("Struck through");
            if (style.color) parts.push("Colored");
        }
        return parts.join(", ");
    }
    function read() {
        try {
            const list = JSON.parse(Prefs.favoriteStyles || "[]");
            kept = Array.isArray(list) ? list.filter(each => each && typeof each.name === "string" && each.style) : [];
        } catch (error) {
            kept = [];
        }
    }
    function ask() {
        read();
        found = hands.styles();
        const here = key(hands.styleHere());
        at = Math.max(0, found.findIndex(each => key(each) === here));
        if (!all.some(each => each.name === chosen))
            chosen = "Default";
        show();
    }
    function step(to) {
        const here = key(hands.styleHere());
        at = to === "first" ? 0 : to === "last" ? found.length - 1
           : to === "here" ? Math.max(0, found.findIndex(each => key(each) === here))
           : Math.max(0, Math.min(found.length - 1, at + (to === "on" ? 1 : -1)));
    }
    function apply() {
        const entry = shown;
        hide();
        hands.applyStyle(entry.style ?? {}, entry.whole === true, entry.ruler ?? {});
        window.redraw();
    }
    // The next stretch in the style shown, after what is chosen now.
    function select() {
        const edit = window.edit;
        if (!edit || favorites)
            return;
        const next = hands.nextInStyle(look, edit.selectionEnd);
        if (next.start !== undefined)
            edit.select(next.start, next.end);
    }
    // Add to Favorites: asked its name and what of it to keep.
    function add(name, font, ruler) {
        const style = Object.assign({}, look);
        if (!font) {
            for (const part of ["family", "size", "bold", "italic"])
                delete style[part];
        }
        const entry = { name: name, font: font, whole: true, style: style };
        if (ruler) {
            const now = hands.rulerHere();
            entry.ruler = { props: now.props, tabs: now.tabs, said: now.said };
        }
        kept = kept.filter(each => each.name !== name).concat([entry]);
        Prefs.favoriteStyles = JSON.stringify(kept);
        chosen = name;
        favorites = true;
    }
    function remove() {
        if (!own)
            return;
        kept = kept.filter(each => each.name !== chosen);
        Prefs.favoriteStyles = JSON.stringify(kept);
        chosen = "Default";
    }
    signal adding()
    signal selecting(var style, var ruler)
    onCancelled: hide()

    component Words: Label {
        style: Theme.text.caption
    }

    // Document Styles | Favorite Styles.
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 115.5
        y: 20
        width: 219
        height: 20
        radius: 5
        color: sheet.dark ? "#474340" : "#efefef"
        Accessible.role: Accessible.PageTabList
        Row {
            anchors.fill: parent
            Repeater {
                model: [qsTr("Document Styles"), qsTr("Favorite Styles")]
                Rectangle {
                    id: part
                    required property string modelData
                    required property int index
                    readonly property bool on: sheet.favorites === (index === 1)
                    width: 109.5
                    height: 20
                    radius: 5
                    color: on ? (sheet.matchNib ? (sheet.dark ? "#4f4d4d" : "#cdcdcd") : (Theme.accentName === "blue" ? (sheet.dark ? "#127eff" : "#0078fa") : Theme.accent.bg)) : "transparent"
                    Accessible.role: Accessible.PageTab
                    Accessible.name: modelData
                    Words {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: 0.5
                        text: part.modelData
                        font.weight: part.on && !sheet.matchNib ? 500 : 400
                        color: part.on && !sheet.matchNib ? "#ffffff" : Theme.color.label.primary
                    }
                    MouseArea { anchors.fill: parent; onClicked: sheet.favorites = part.index === 1 }
                }
            }
        }
    }

    // The style: a word in it on the document's paper, and what it is.
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 48
        width: 410
        height: 95
        radius: 6
        color: sheet.matchNib ? "#ffffff" : (sheet.dark ? "#282724" : "#ffffff")
        clip: true
        Text {
            visible: !sheet.matchNib
            anchors.horizontalCenter: parent.horizontalCenter
            y: 33.5 - height / 2
            textFormat: Text.PlainText
            text: sheet.favorites ? sheet.favorite.name : (sheet.look.family || "Helvetica")
            font.family: sheet.shown.font && sheet.look.family ? sheet.look.family : Theme.uiFont
            font.pixelSize: sheet.shown.font && sheet.look.size ? Math.max(6, Math.min(44, Math.round(sheet.look.size))) : 13
            font.weight: sheet.look.bold ? 700 : 400
            font.italic: sheet.look.italic === true
            font.underline: sheet.look.underline === true
            font.strikeout: sheet.look.strike === true
            color: sheet.look.color && sheet.hands ? sheet.hands.shownName(sheet.look.color) : sheet.dark ? "#ffffff" : "#000000"
            renderType: Text.NativeRendering
        }
        Text {
            visible: !sheet.matchNib
            anchors.left: parent.left
            anchors.leftMargin: 19
            y: 72.5
            width: 372
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: sheet.said(sheet.shown)
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(11, text)
            font.variableAxes: ({ "opsz": 11 })
            color: sheet.dark ? "#99ffffff" : "#99000000"
            renderType: Text.NativeRendering
        }
    }

    // Through the document's styles (five separate bordered pills as macOS 27.3).
    // Step glyphs (|< < • > >|) stay physically LTR so direction matches icon arrows.
    Item {
        visible: sheet.matchNib || !sheet.favorites
        anchors.left: parent.left
        anchors.leftMargin: sheet.matchNib ? 82 : 156
        y: 153.5
        width: 138
        height: 16
        LayoutMirroring.enabled: false
        LayoutMirroring.childrenInherit: true
        Row {
            anchors.fill: parent
            spacing: 2
            Repeater {
                model: [
                    { to: "first", glyph: "stepFirst", name: "First style", can: sheet.at > 0 },
                    { to: "back", glyph: "stepBack", name: "Previous style", can: sheet.at > 0 },
                    { to: "here", glyph: "stepHere", name: "Style of the selection", can: true },
                    { to: "on", glyph: "stepOn", name: "Next style", can: sheet.at < sheet.found.length - 1 },
                    { to: "last", glyph: "stepLast", name: "Last style", can: sheet.at < sheet.found.length - 1 },
                ]
                Rectangle {
                    id: cell
                    required property var modelData
                    required property int index
                    width: 26
                    height: 16
                    radius: 4
                    color: press.pressed && cell.modelData.can ? (sheet.dark ? "#54504c" : "#ebebeb") : (sheet.dark ? "#322e2a" : "#ffffff")
                    border.width: 1
                    border.color: sheet.dark ? "#4c4844" : "#ececec"
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.name
                    Glyph { anchors.centerIn: parent; name: cell.modelData.glyph; size: 12; opacity: cell.modelData.can || sheet.matchNib ? 1 : 0.6 }
                    MouseArea { id: press; anchors.fill: parent; onClicked: if (cell.modelData.can) sheet.step(cell.modelData.to) }
                }
            }
        }
    }
    PopUp {
        visible: sheet.matchNib || sheet.favorites
        anchors.left: parent.left
        anchors.leftMargin: sheet.matchNib ? 229 : 155
        y: 152
        width: 140
        height: 20
        radius: 5.5
        alignLeft: sheet.matchNib
        face: sheet.dark ? "#474340" : "#efefef"
        text: sheet.chosen
        items: sheet.builtIn.map(each => ({ text: each.name, value: each.name }))
               .concat(sheet.kept.length > 0 ? [{}] : [], sheet.kept.map(each => ({ text: each.name, value: each.name })))
        current: sheet.chosen
        menuWidth: 160
        onChosen: (name) => sheet.chosen = name
    }

    PushButton {
        dark: sheet.dark
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 189
        width: (sheet.matchNib || sheet.favorites) ? 140 : 106
        small: true
        face: sheet.dark ? "#474340" : "#efefef"
        text: (sheet.matchNib || sheet.favorites) ? qsTr("Remove from Favorites") : qsTr("Add to Favorites")
        enabled: sheet.matchNib ? true : (sheet.favorites ? sheet.own : true)
        onClicked: sheet.favorites ? sheet.remove() : sheet.adding()
    }
    PushButton {
        objectName: "stylesSelectBtn"
        dark: sheet.dark
        anchors.left: parent.left
        anchors.leftMargin: 198
        y: 189
        width: 72
        small: true
        face: sheet.dark ? "#474340" : "#efefef"
        text: qsTr("Select")
        enabled: sheet.matchNib || !sheet.favorites
        onClicked: sheet.selecting(sheet.look, sheet.hands ? sheet.hands.rulerHere() : ({}))
    }
    PushButton {
        dark: sheet.dark
        anchors.left: parent.left
        anchors.leftMargin: 278
        y: 189
        width: 72
        small: true
        face: sheet.dark ? "#474340" : "#efefef"
        text: qsTr("Apply")
        onClicked: sheet.apply()
    }
    PushButton {
        dark: sheet.dark
        anchors.left: parent.left
        anchors.leftMargin: 358
        y: 189
        width: 72
        small: true
        face: sheet.dark ? "#474340" : "#efefef"
        text: qsTr("Done")
        onClicked: sheet.hide()
    }
}
