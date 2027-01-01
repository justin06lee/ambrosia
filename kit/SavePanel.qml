import QtCore
import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import Qt.labs.platform as Platform
import Ambrosia

// The Save panel an app of ours shows (Saving.qml shows it), measured from
// macOS 27's small Save sheet in Dark (2026-11-28, raised behind everything
// by a program of our own): 370 wide with corners of 16, over the middle
// of the window it belongs to. Save As and Where 26 tall from 99 to 331,
// 19 and 55 down, their names in the quiet color ending at 93; Cancel and
// Save 79 by 26, 8 apart, 19 from the right and from the foot. With
// nothing of the app's own the buttons come 19 under Where (145 tall); an
// app's pop-ups (a file format) stand between two rules, the first 18
// under Where, the buttons 21 under the second. What an app puts there
// beside a pop-up (a slider, a checkbox, a number, a line of words) is laid
// out as ImageKit's export options are (measured the same way, 2026-12-03):
// the names end at one line and what they name starts 6 after it, the lot
// in the middle; a slider's track 180 by 6 with a white knob 20 by 15, its
// ends named in 11 under it, 31 in all. A Mac's has a Tags field
// between the two rows, which nothing here is behind; its arrow button
// opens the sheet out into the whole browser, which here is Files' own
// panel (Saving.browse): what is chosen there is the answer.
//
// `job` is what is saved (Saving.qml says what it holds). A name already
// taken is asked about on the panel itself. The panel is made anew each
// time and is gone when it closes.
Window {
    id: panel

    property var job: null

    property bool dark: Theme.dark
    property bool forceActive: false
    property bool forceFocus: false
    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    readonly property bool looksActive: active || forceActive || (menusOpen > 0 && menuOpenedWhileActive)
    onActiveChanged: if (active) menusOpen = 0
    readonly property QtObject colors: dark ? Theme.darkColors : Theme.lightColors
    // Sampled directly in true sRGB from live active macOS 27.3 Golden Gate compact NSSavePanel (Dark & Light).
    readonly property color titleBar: dark ? "#292623" : "#ffffff"
    readonly property color titleBarLine: "transparent"
    readonly property color titleInk: dark ? "#a29c9e" : "#646463"
    readonly property color ground: dark ? "#292623" : "#ffffff"
    readonly property color panelRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#8c8a85" : "#8c8c8c") : (dark ? "#42413d" : "transparent")
    readonly property color rule: Theme.increaseContrast ? (dark ? "#82807e" : "#969696") : (dark ? "#3f3d3b" : "#e5e5e5")
    readonly property color field: dark ? "#191918" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#858483" : "#8c8c8c") : (dark ? "#333231" : "#eeeeee")

    Platform.Menu {
        id: saveEditMenu
        property var field: null
        readonly property bool isSecret: saveEditMenu.field !== null && (saveEditMenu.field.echoMode === TextInput.Password || saveEditMenu.field.echoMode === TextInput.PasswordEchoOnEdit)
        onAboutToShow: panel.menusOpen++
        onAboutToHide: panel.menusOpen = Math.max(0, panel.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Cut"); visible: !saveEditMenu.isSecret; enabled: !saveEditMenu.isSecret && saveEditMenu.field !== null && !saveEditMenu.field.readOnly && saveEditMenu.field.selectedText.length > 0; onTriggered: if (saveEditMenu.field) saveEditMenu.field.cut() }
        Platform.MenuItem { text: qsTr("Copy"); visible: !saveEditMenu.isSecret; enabled: !saveEditMenu.isSecret && saveEditMenu.field !== null && saveEditMenu.field.selectedText.length > 0; onTriggered: if (saveEditMenu.field) saveEditMenu.field.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: saveEditMenu.field !== null && !saveEditMenu.field.readOnly && saveEditMenu.field.canPaste; onTriggered: if (saveEditMenu.field) saveEditMenu.field.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: saveEditMenu.field !== null && saveEditMenu.field.text.length > 0; onTriggered: if (saveEditMenu.field) saveEditMenu.field.selectAll() }
    }
    readonly property color focusRing: Theme.accentName === "blue" ? (dark ? "#276c9a" : "#97b7fb") : Qt.alpha(Theme.accent.bg, dark ? 0.55 : 0.42)
    readonly property color selectionFill: Theme.accentName === "blue" ? (dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
    readonly property color push: dark ? "#3b3937" : "#efefef"
    readonly property color ink: dark ? "#e4e4e3" : "#282828"
    readonly property color quiet: dark ? "#a6a5a4" : "#8b8b8b"

    // Where this app last saved (one file for every app, a part each).
    Settings {
        id: kept
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/save.conf"
        category: Qt.application.name
        property string folder: ""
    }

    property string folder: ""
    property var places: []
    property var availableTags: []
    function tagDotColor(name) {
        const map = Object.assign(Object.create(null), {
            red: "#ff3b30", orange: "#ff9500", yellow: "#ffcc00",
            green: "#34c759", blue: "#007aff", purple: "#af52de", gray: "#8e8e93",
        });
        return map[name] ?? "transparent";
    }
    function appendTagSuggestion(tagName) {
        const parts = tagsInput.text.split(",");
        const prefix = parts.slice(0, -1).map(s => s.trim()).filter(Boolean);
        if (!prefix.includes(tagName))
            prefix.push(tagName);
        tagsInput.text = prefix.join(", ") + ", ";
        tagsInput.cursorPosition = tagsInput.text.length;
    }
    // Each row's choice, by its key.
    property var values: ({})
    // The rows that show for the choices made: a row may ask (`shown`).
    readonly property var rows: (job?.rows ?? []).filter(row => !row.shown || row.shown(values))
    function rowHeight(row) {
        switch (row?.kind) {
        case "slider": return 31;
        case "check": return 18;
        case "words": return 16;
        default: return 26;
        }
    }
    // Where each row starts under the first rule, and where they end.
    readonly property var rowTops: {
        const tops = [];
        let y = 13;
        for (const row of rows) {
            tops.push(y);
            y += rowHeight(row) + 6;
        }
        return tops;
    }
    // Asking about a name already taken: the path, or "".
    property string taken: ""
    property bool takenFolder: false
    property bool done: false

    readonly property string extension: {
        const given = job?.extension ?? "";
        return typeof given === "function" ? given(values) : given;
    }
    // The file's name from what was typed: no slashes, the extension added
    // unless it ends in it already.
    function fileName() {
        const typed = input.text.replace(/\0/g, "").trim().replace(/\//g, ":");
        if (typed === "" || typed === "." || typed === "..")
            return "";
        return extension !== "" && !typed.toLowerCase().endsWith(extension.toLowerCase()) ? typed + extension : typed;
    }
    readonly property bool able: fileName() !== "" && folder !== ""

    function present() {
        if (!job) return;
        places = Places.list();
        availableTags = Places.knownTags();
        const wanted = job.folder ?? "";
        folder = wanted !== "" && Places.isFolder(wanted) ? wanted
               : kept.folder !== "" && Places.isFolder(kept.folder) ? kept.folder : Places.documents();
        const chosen = Object.create(null);
        for (const row of job.rows ?? []) {
            if (!row || !row.key || row.key === "__proto__" || row.key === "constructor" || row.key === "prototype")
                continue;
            chosen[row.key] = row.current;
        }
        values = chosen;
        if (job.changed)
            job.changed(values, panel.set);
        input.text = job.name ?? "Untitled";
        tagsInput.text = "";
        taken = "";
        takenFolder = false;
        input.forceActiveFocus();
        input.selectAll();
    }
    function choose(key, value) {
        if (!key || key === "__proto__" || key === "constructor" || key === "prototype" || values[key] === value)
            return;
        const chosen = Object.assign(Object.create(null), values);
        chosen[key] = value;
        values = chosen;
        if (job && job.changed)
            job.changed(values, panel.set);
    }
    // What the job itself says of a row (a size it worked out): no word
    // back to it, and none once the panel has gone.
    function set(key, value) {
        if (!panel.visible || done || !key || key === "__proto__" || key === "constructor" || key === "prototype" || values[key] === value)
            return;
        const chosen = Object.assign(Object.create(null), values);
        chosen[key] = value;
        values = chosen;
    }
    function accept() {
        if (taken !== "") {
            if (takenFolder)
                cancel();
            else
                finish(taken);
            return;
        }
        if (!able)
            return;
        const name = fileName();
        if (name === "")
            return;
        const path = (folder === "/" ? "" : folder) + "/" + name;
        if (Places.exists(path)) {
            // (A document that is itself a folder, `package`, replaces
            // one of its kind like a file.)
            takenFolder = Places.isFolder(path) && !(job && job.package === true && extension !== "" && name.toLowerCase().endsWith(extension.toLowerCase()));
            taken = path;
            alertKeys.forceActiveFocus();
            return;
        }
        finish(path);
    }
    function finish(path) {
        done = true;
        kept.folder = folder;
        const then = job?.save;
        const chosen = Object.assign({}, values);
        const tagText = tagsInput.text.trim();
        const tagList = tagText !== "" ? tagText.split(",").map(s => s.trim()).filter(s => s !== "") : [];
        if (tagList.length > 0)
            chosen.tags = tagList;
        values = Object.create(null);
        close();
        if (typeof then === "function")
            then(path, chosen);
        if (tagList.length > 0)
            Places.applyTags(path, tagList);
    }
    function cancel() {
        if (taken !== "") {
            taken = "";
            input.forceActiveFocus();
            return;
        }
        close();
    }
    // Any other folder: Files' panel takes over, and the small one goes.
    function browse() {
        if (!job) {
            close();
            return;
        }
        done = true;
        const name = fileName() || ((job.name ?? "Untitled") + extension);
        const from = folder, held = job, chosen = values;
        close();
        Saving.browse(held, from, name, chosen);
    }

    title: job?.title ?? qsTr("Save")
    flags: Qt.Dialog | Qt.FramelessWindowHint
    modality: Qt.WindowModal
    readonly property int formTop: 163
    readonly property int rowsHeight: rows.length === 0 ? 0
        : rowTops[rows.length - 1] + rowHeight(rows[rows.length - 1]) + 12
    readonly property int tall: taken !== "" ? Math.max(145, Math.ceil(19 + alert.height + 19 + 24 + 20))
                              : rows.length === 0 ? 210 : formTop + 1 + rowsHeight + 1 + 21 + 24 + 20
    readonly property int wide: 370
    width: wide
    height: tall
    minimumWidth: wide
    maximumWidth: wide
    minimumHeight: tall
    maximumHeight: tall
    color: "transparent"

    property bool shaded: false
    onVisibleChanged: {
        if (visible && !shaded) {
            shaded = true;
            Places.shade(panel, 20);
        }
        // Closed by anything but Save: nothing was chosen.
        if (!visible) {
            if (!done)
                values = Object.create(null);
            if (!done && job && job.cancel)
                job.cancel();
        }
    }

    // ⌘W is the document's Close, and the panel belongs to its window: it
    // is claimed here before shortcuts are looked at (as PrintPanel.qml),
    // and does nothing, as on a Mac with a sheet up. Standard macOS Save
    // panel folder shortcuts: ⌘D / ⇧⌘D Desktop, ⇧⌘O Documents, ⇧⌘H Home,
    // ⌥⌘L Downloads, ⇧⌘G Browse, ⌘↑ Enclosing Folder; ⌘. cancels.
    function claims(event) {
        const cmd = event.modifiers & (Qt.ControlModifier | Qt.MetaModifier);
        const shift = event.modifiers & Qt.ShiftModifier;
        const alt = event.modifiers & Qt.AltModifier;
        if (!cmd)
            return false;
        if (!shift && !alt)
            return event.key === Qt.Key_W || event.key === Qt.Key_S || event.key === Qt.Key_D || event.key === Qt.Key_Period || event.key === Qt.Key_Up;
        if (shift && !alt)
            return event.key === Qt.Key_D || event.key === Qt.Key_O || event.key === Qt.Key_H || event.key === Qt.Key_G || event.key === Qt.Key_I;
        if (alt && !shift)
            return event.key === Qt.Key_L;
        return false;
    }
    function parentFolder(path) {
        const clean = String(path ?? "").replace(/\/+$/, "");
        const slash = clean.lastIndexOf("/");
        if (slash <= 0)
            return "/";
        return clean.slice(0, slash);
    }
    function typed(event) {
        if (claims(event)) {
            const shift = event.modifiers & Qt.ShiftModifier;
            const alt = event.modifiers & Qt.AltModifier;
            if (event.key === Qt.Key_Period || (event.key === Qt.Key_W && !shift && !alt))
                cancel();
            else if (taken === "") {
                if (event.key === Qt.Key_S && !shift && !alt)
                    accept();
                else if (event.key === Qt.Key_Up && !shift && !alt && folder !== "" && folder !== "/") {
                    const up = parentFolder(folder);
                    if (Places.isFolder(up))
                        folder = up;
                } else if (event.key === Qt.Key_D && Places.desktop() !== "")
                    folder = Places.desktop();
                else if (shift && event.key === Qt.Key_O && Places.documents() !== "")
                    folder = Places.documents();
                else if (shift && event.key === Qt.Key_H && Places.home() !== "")
                    folder = Places.home();
                else if (alt && event.key === Qt.Key_L && Places.downloads() !== "")
                    folder = Places.downloads();
                else if (shift && event.key === Qt.Key_G)
                    browse();
                else if (shift && event.key === Qt.Key_I) {
                    const icloud = Places.home() + "/iCloud Drive";
                    if (Places.isFolder(icloud))
                        folder = icloud;
                }
            }
            event.accepted = true;
        } else if (event.key === Qt.Key_Escape) {
            cancel();
            event.accepted = true;
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            accept();
            event.accepted = true;
        }
    }

    component Words: Text {
        property int px: 13
        color: panel.ink
        font.family: Theme.uiFont
        font.pixelSize: px
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(px, text)
        font.variableAxes: ({ "opsz": px })
        textFormat: Text.PlainText
        renderType: Text.NativeRendering
    }

    // A push button, 24 tall rounded rect (macOS 26 compact NSSavePanel); the
    // one Return presses takes the accent color while the panel is in front.
    component Push: Rectangle {
        id: button
        property string text
        property bool primary: false
        signal pressed()

        width: 79
        height: 24
        radius: 6
        readonly property bool lit: primary && enabled && panel.looksActive
        color: lit ? (Theme.accentName === "blue" ? "#007aff" : Theme.accent.bg) : panel.push
        Accessible.role: Accessible.Button
        Accessible.name: text
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            visible: area.pressed
            color: panel.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.08)
        }
        Words {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: button.text
            font.weight: button.lit ? 600 : 400
            color: button.lit ? Theme.accent.fg : panel.ink
            opacity: button.enabled ? 1 : 0.35
        }
        MouseArea { id: area; anchors.fill: parent; onClicked: button.pressed() }
    }

    Rectangle {
        id: body
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        radius: 16
        color: panel.ground
        border.width: 1
        border.color: panel.panelRim

        // 32 pt macOS 27.3 seamless compact Save header (no divider rule).
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 1
            anchors.rightMargin: 1
            y: 1
            height: 31
            topLeftRadius: 15
            topRightRadius: 15
            color: panel.titleBar
            Words {
                visible: panel.taken === ""
                anchors.left: parent.left
                anchors.leftMargin: 19
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                text: panel.title
                font.weight: Font.Bold
                color: panel.looksActive ? panel.titleInk : panel.quiet
            }
            DragHandler { target: null; onActiveChanged: if (active) panel.startSystemMove() }
        }
        Rectangle {
            visible: panel.titleBarLine.a > 0
            y: 32
            width: parent.width
            height: 0.5
            color: panel.titleBarLine
        }

        // The panel moves with its window; a drag on it does nothing.
        FocusScope {
            id: form
            visible: panel.taken === ""
            anchors.fill: parent
            focus: true
            Keys.onShortcutOverride: (event) => event.accepted = panel.claims(event)
            Keys.onPressed: (event) => panel.typed(event)

            Words { anchors.left: parent.left; width: 90; horizontalAlignment: Text.AlignRight; y: 48.5 + (24 - height) / 2; text: panel.job?.prompt ?? qsTr("Save As:"); color: panel.quiet }
            Item {
                anchors.left: parent.left
                anchors.leftMargin: 100
                y: 48
                width: 230
                height: 24
                Rectangle {
                    visible: (input.activeFocus || panel.forceFocus) && panel.looksActive
                    anchors.fill: parent
                    anchors.margins: -3
                    radius: 9.5
                    color: "transparent"
                    border.width: 3
                    border.color: panel.focusRing
                }
                Rectangle {
                    anchors.fill: parent
                    radius: 7
                    color: panel.field
                    border.width: 1
                    border.color: (input.activeFocus || panel.forceFocus) && panel.looksActive ? "transparent" : panel.fieldRim
                }
                TextInput {
                    id: input
                    anchors.left: parent.left
                    anchors.leftMargin: 6
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    clip: true
                    focus: true
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 400
                    font.letterSpacing: Theme.trackingFor(13, text)
                    font.variableAxes: ({ "opsz": 13 })
                    color: panel.dark ? "#ffffff" : "#000000"
                    selectionColor: panel.selectionFill
                    selectedTextColor: panel.dark ? "#ffffff" : "#000000"
                    renderType: Text.NativeRendering
                    selectByMouse: true
                    Accessible.role: Accessible.EditableText
                    Accessible.name: qsTr("Save As")
                    Keys.onShortcutOverride: (event) => event.accepted = panel.claims(event)
                    Keys.onPressed: (event) => panel.typed(event)
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; saveEditMenu.field = input; saveEditMenu.open(); }
                    }
                }
            }
            Words { anchors.left: parent.left; width: 90; horizontalAlignment: Text.AlignRight; y: 84 + (24 - height) / 2; text: qsTr("Tags:"); color: panel.quiet }
            Item {
                anchors.left: parent.left
                anchors.leftMargin: 100
                y: 84
                width: 230
                height: 24
                Rectangle {
                    visible: tagsInput.activeFocus && panel.looksActive
                    anchors.fill: parent
                    anchors.margins: -3
                    radius: 9.5
                    color: "transparent"
                    border.width: 3
                    border.color: panel.focusRing
                }
                Rectangle {
                    anchors.fill: parent
                    radius: 7
                    color: panel.field
                    border.width: 1
                    border.color: tagsInput.activeFocus && panel.looksActive ? "transparent" : panel.fieldRim
                }
                TextInput {
                    id: tagsInput
                    anchors.left: parent.left
                    anchors.leftMargin: 7
                    anchors.right: parent.right
                    anchors.rightMargin: 7
                    anchors.verticalCenter: parent.verticalCenter
                    clip: true
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 400
                    font.variableAxes: ({ "opsz": 13 })
                    color: panel.dark ? "#ffffff" : "#000000"
                    selectionColor: panel.selectionFill
                    selectedTextColor: panel.dark ? "#ffffff" : "#000000"
                    renderType: Text.NativeRendering
                    selectByMouse: true
                    Accessible.role: Accessible.EditableText
                    Accessible.name: qsTr("Tags")
                    onTextEdited: tagSuggestions.highlight = 0
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; saveEditMenu.field = tagsInput; saveEditMenu.open(); }
                    }
                    Keys.onShortcutOverride: (event) => event.accepted = panel.claims(event)
                    Keys.onPressed: (event) => {
                        if (tagSuggestions.visible && tagSuggestions.matches.length > 0 && !(event.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier))) {
                            if (event.key === Qt.Key_Down) {
                                const base = tagSuggestions.highlight < 0 ? -1 : tagSuggestions.highlight;
                                tagSuggestions.highlight = (base + 1) % tagSuggestions.matches.length;
                                event.accepted = true;
                                return;
                            }
                            if (event.key === Qt.Key_Up) {
                                const base = tagSuggestions.highlight < 0 ? 0 : tagSuggestions.highlight;
                                tagSuggestions.highlight = (base - 1 + tagSuggestions.matches.length) % tagSuggestions.matches.length;
                                event.accepted = true;
                                return;
                            }
                            if (event.key === Qt.Key_Tab) {
                                const idx = Math.max(0, Math.min(tagSuggestions.highlight, tagSuggestions.matches.length - 1));
                                panel.appendTagSuggestion(tagSuggestions.matches[idx].name);
                                tagSuggestions.highlight = 0;
                                event.accepted = true;
                                return;
                            }
                        }
                        panel.typed(event);
                    }
                }

                // Inline macOS tag suggestion popover while typing in Tags field.
                Rectangle {
                    id: tagSuggestions
                    property int highlight: 0
                    readonly property string tail: {
                        const parts = tagsInput.text.split(",");
                        return parts[parts.length - 1].trim().toLowerCase();
                    }
                    readonly property var existing: tagsInput.text.split(",").slice(0, -1).map(s => s.trim().toLowerCase())
                    readonly property var matches: {
                        if (!tagsInput.activeFocus) return [];
                        return panel.availableTags.filter(t =>
                            !existing.includes(t.name.toLowerCase())
                            && (tail === "" || t.name.toLowerCase().includes(tail))
                        ).slice(0, 5);
                    }
                    visible: matches.length > 0 && tagsInput.activeFocus
                    z: 20
                    anchors.left: parent.left
                    anchors.right: parent.right
                    y: parent.height + 4
                    height: matches.length * 24 + 8
                    radius: 8
                    color: panel.dark ? "#333130" : "#ffffff"
                    border.width: 1
                    border.color: panel.panelRim

                    Column {
                        anchors.left: parent.left
                        anchors.leftMargin: 4
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        y: 4
                        Repeater {
                            model: tagSuggestions.matches
                            Item {
                                id: sugRow
                                required property var modelData
                                required property int index
                                readonly property bool selected: sugMouse.containsMouse || tagSuggestions.highlight === index
                                width: parent.width
                                height: 24
                                Rectangle {
                                    anchors.fill: parent
                                    radius: 5
                                    color: sugRow.selected ? Theme.accent.bg : "transparent"
                                }
                                Rectangle {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 8
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 10
                                    height: 10
                                    radius: 5
                                    color: panel.tagDotColor(sugRow.modelData.color)
                                    border.width: color === "transparent" ? 1 : 0
                                    border.color: panel.quiet
                                }
                                Words {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 24
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: sugRow.modelData.name
                                    color: sugRow.selected ? Theme.accent.fg : panel.ink
                                }
                                MouseArea {
                                    id: sugMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onEntered: tagSuggestions.highlight = sugRow.index
                                    onPressed: (mouse) => {
                                        mouse.accepted = true;
                                        panel.appendTagSuggestion(sugRow.modelData.name);
                                    }
                                }
                            }
                        }
                    }
                }
            }
            Words { anchors.left: parent.left; width: 90; horizontalAlignment: Text.AlignRight; y: 120 + (24 - height) / 2; text: qsTr("Where:"); color: panel.quiet }
            PrefPopup {
                id: where
                anchors.left: parent.left
                anchors.leftMargin: 100
                y: 121
                width: 198
                height: 24
                dark: panel.dark
                color: panel.push
                textInset: 30
                // Tab stays in the field, as on a Mac.
                activeFocusOnTab: false
                // Where it goes, the places at hand, and any other.
                items: (panel.places.some(place => place.path === panel.folder) || panel.folder === "" ? []
                            : [{ text: Places.name(panel.folder), value: panel.folder }, { text: "" }])
                    .concat(panel.places.map(place => ({ text: place.name, value: place.path })))
                    .concat([{ text: "" }, { text: qsTr("Other…"), value: "other:" }])
                current: panel.folder
                onChosen: (value) => value === "other:" ? panel.browse() : panel.folder = value
                // Crisp macOS 27.3 blue folder icon inside Where pop-up (x=13..27 pt).
                Shape {
                    anchors.left: parent.left
                    anchors.leftMargin: 13
                    y: 6
                    width: 14
                    height: 12
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeWidth: -1
                        fillColor: "#3aaaf6"
                        PathSvg { path: "M1.4 0.4h3.6c.45 0 .85.2 1.15.55l.75.95H12.6c.75 0 1.4.65 1.4 1.4v7.3c0 .75-.65 1.4-1.4 1.4h-11.2C.65 12 0 11.35 0 10.6V1.8C0 1.05.65.4 1.4.4z" }
                    }
                    ShapePath {
                        strokeWidth: 0.5
                        strokeColor: "#2e96dc"
                        fillColor: "#63c8ff"
                        PathSvg { path: "M1.4 3.0h11.2c.75 0 1.4.65 1.4 1.4v6.2c0 .75-.65 1.4-1.4 1.4h-11.2C.65 12 0 11.35 0 10.6V4.4c0-.75.65-1.4 1.4-1.4z" }
                    }
                }
            }
            // The whole browser.
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 306
                y: 121
                width: 24
                height: 24
                radius: 7
                color: panel.push
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Show more options")
                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    visible: more.pressed
                    color: panel.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.08)
                }
                Shape {
                    anchors.centerIn: parent
                    width: 14
                    height: 14
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: panel.ink
                        strokeWidth: 1.5
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathSvg { path: "M2.5 4.8L7 9.3l4.5-4.5" }
                    }
                }
                MouseArea { id: more; anchors.fill: parent; onClicked: panel.browse() }
            }

            // The app's own, between two rules: the names end at one
            // line, what they name starts 6 after it, the lot in the middle.
            Rectangle { visible: panel.rows.length > 0; y: panel.formTop; width: parent.width; height: 1; color: panel.rule }
            Item {
                id: own
                // The widest name and the widest thing named, of the rows
                // that show (a line of words is as wide as it comes, and
                // counts only when it is all there is).
                readonly property real names: {
                    let widest = 0;
                    for (let i = 0; i < lines.count; i++)
                        widest = Math.max(widest, lines.itemAt(i)?.nameWidth ?? 0);
                    return Math.ceil(widest);
                }
                readonly property real things: {
                    let widest = 0, words = 0;
                    for (let i = 0; i < lines.count; i++) {
                        const line = lines.itemAt(i);
                        if (!line)
                            continue;
                        if (line.kind === "words")
                            words = Math.max(words, line.thingWidth);
                        else
                            widest = Math.max(widest, line.thingWidth);
                    }
                    return Math.ceil(widest > 0 ? widest : words);
                }
                anchors.horizontalCenter: parent.horizontalCenter
                y: panel.formTop + 1
                width: names + 6 + things
                height: panel.rowsHeight
                Repeater {
                    id: lines
                    model: panel.rows.length
                    Item {
                        id: line
                        required property int index
                        readonly property var row: panel.rows[index] ?? ({})
                        readonly property string kind: row.kind ?? "popup"
                        readonly property real nameWidth: name.implicitWidth
                        readonly property real thingWidth: kind === "slider" || kind === "password" ? 184
                            : kind === "check" ? check.implicitWidth
                            : kind === "words" ? words.implicitWidth
                            : kind === "field" ? 50 + 6 + unit.implicitWidth
                            : choice.natural
                        y: panel.rowTops[index] ?? 0
                        width: own.width
                        height: panel.rowHeight(row)
                        // A slider's name stands by its track, not by the
                        // words under it.
                        Words {
                            id: name
                            anchors.left: parent.left
                            width: own.names
                            horizontalAlignment: Text.AlignRight
                            y: line.kind === "slider" ? 0 : Math.round((line.height - height) / 2)
                            text: line.row.label ?? ""
                        }
                        PrefPopup {
                            id: choice
                            visible: line.kind === "popup"
                            anchors.left: parent.left
                            anchors.leftMargin: own.names + 6
                            height: 26
                            dark: panel.dark
                            color: panel.push
                            // Every pop-up as wide as the widest thing.
                            readonly property real natural: Math.max(150, Math.min(250, implicitWidth + 16))
                            width: Math.max(natural, own.things)
                            activeFocusOnTab: false
                            items: line.row.items ?? []
                            current: panel.values[line.row.key]
                            onChosen: (value) => panel.choose(line.row.key, value)
                        }
                        // The slider: 0 to 1, told as it moves.
                        Item {
                            id: slide
                            visible: line.kind === "slider"
                            anchors.left: parent.left
                            anchors.leftMargin: own.names + 6
                            width: 184
                            height: 31
                            readonly property real at: {
                                const v = Number(panel.values[line.row.key] ?? 0);
                                return Number.isFinite(v) ? Math.max(0, Math.min(1, v)) : 0;
                            }
                            Accessible.role: Accessible.Slider
                            Accessible.name: (line.row.label ?? "").replace(/:$/, "")
                            Item {
                                anchors.fill: parent
                                LayoutMirroring.enabled: false
                                LayoutMirroring.childrenInherit: true
                                Rectangle {
                                    id: track
                                    x: 2
                                    y: 5
                                    width: 180
                                    height: 6
                                    radius: 3
                                    color: panel.dark ? Qt.rgba(1, 1, 1, 0.13) : Qt.rgba(0, 0, 0, 0.1)
                                    Rectangle {
                                        width: Math.max(height, knob.x + knob.width / 2)
                                        height: parent.height
                                        radius: 3
                                        color: panel.active ? Theme.accent.bg : panel.dark ? Qt.rgba(1, 1, 1, 0.3) : Qt.rgba(0, 0, 0, 0.25)
                                    }
                                    Rectangle {
                                        id: knob
                                        x: Math.round(slide.at * (track.width - width))
                                        y: Math.round((track.height - height) / 2)
                                        width: 20
                                        height: 15
                                        radius: 7.5
                                        color: "#ffffff"
                                        border.width: panel.dark ? 0 : 0.5
                                        border.color: Qt.rgba(0, 0, 0, 0.2)
                                    }
                                }
                                MouseArea {
                                    x: 0
                                    y: -3
                                    width: parent.width
                                    height: 22
                                    preventStealing: true
                                    function put(mouse) {
                                        const at = (mouse.x - 2 - knob.width / 2) / (track.width - knob.width);
                                        panel.choose(line.row.key, Math.round(Math.max(0, Math.min(1, at)) * 100) / 100);
                                    }
                                    onPressed: (mouse) => put(mouse)
                                    onPositionChanged: (mouse) => put(mouse)
                                }
                                Words { anchors.left: parent.left; y: 17; px: 11; text: line.row.least ?? "" }
                                Words { anchors.right: parent.right; y: 17; px: 11; text: line.row.most ?? "" }
                            }
                        }
                        PrefCheck {
                            id: check
                            visible: line.kind === "check"
                            anchors.left: parent.left
                            anchors.leftMargin: own.names + 6
                            y: 1
                            activeFocusOnTab: false
                            text: line.row.text ?? ""
                            checked: panel.values[line.row.key] === true
                            onToggled: panel.choose(line.row.key, !checked)
                        }
                        Words {
                            id: words
                            visible: line.kind === "words"
                            anchors.left: parent.left
                            anchors.leftMargin: own.names + 6
                            y: Math.round((line.height - height) / 2)
                            text: panel.values[line.row.key] ?? ""
                        }
                        // A number, and what it counts.
                        Rectangle {
                            visible: line.kind === "field"
                            anchors.left: parent.left
                            anchors.leftMargin: own.names + 6
                            width: 50
                            height: 26
                            radius: 6
                            color: panel.field
                            border.width: 1
                            border.color: number.activeFocus && panel.active ? "transparent" : panel.fieldRim
                            Rectangle {
                                visible: number.activeFocus && panel.active
                                anchors.fill: parent
                                anchors.margins: -3
                                radius: 9
                                color: "transparent"
                                border.width: 3
                                border.color: panel.focusRing
                            }
                            TextInput {
                                id: number
                                anchors.left: parent.left
                                anchors.leftMargin: 7
                                anchors.right: parent.right
                                anchors.rightMargin: 7
                                anchors.verticalCenter: parent.verticalCenter
                                clip: true
                                font.family: Theme.uiFont
                                font.pixelSize: 13
                                font.weight: 400
                                font.variableAxes: ({ "opsz": 13 })
                                color: panel.ink
                                selectionColor: Theme.textHighlight
                                selectedTextColor: panel.ink
                                renderType: Text.NativeRendering
                                selectByMouse: true
                                validator: IntValidator {
                                    bottom: typeof line.row.least === "number" ? line.row.least : 1
                                    top: typeof line.row.most === "number" ? line.row.most : 9999
                                }
                                Accessible.role: Accessible.EditableText
                                Accessible.name: (line.row.label ?? "").replace(/:$/, "")
                                Component.onCompleted: text = String(panel.values[line.row.key] ?? "")
                                onTextEdited: {
                                    if (acceptableInput) {
                                        const v = parseInt(text, 10);
                                        if (!isNaN(v))
                                            panel.choose(line.row.key, v);
                                    }
                                }
                                Keys.onShortcutOverride: (event) => event.accepted = panel.claims(event)
                                Keys.onPressed: (event) => panel.typed(event)
                            }
                            Words { id: unit; anchors.left: parent.right; anchors.leftMargin: 6; anchors.verticalCenter: parent.verticalCenter; text: line.row.unit ?? "" }
                        }
                        // A masked password field (e.g., Preview PDF Export encryption).
                        Rectangle {
                            visible: line.kind === "password"
                            anchors.left: parent.left
                            anchors.leftMargin: own.names + 6
                            width: 184
                            height: 26
                            radius: 6
                            color: panel.field
                            border.width: 1
                            border.color: secret.activeFocus && panel.active ? "transparent" : panel.fieldRim
                            Rectangle {
                                visible: secret.activeFocus && panel.active
                                anchors.fill: parent
                                anchors.margins: -3
                                radius: 9
                                color: "transparent"
                                border.width: 3
                                border.color: panel.focusRing
                            }
                            TextInput {
                                id: secret
                                anchors.left: parent.left
                                anchors.leftMargin: 7
                                anchors.right: parent.right
                                anchors.rightMargin: 7
                                anchors.verticalCenter: parent.verticalCenter
                                clip: true
                                echoMode: TextInput.Password
                                font.family: Theme.uiFont
                                font.pixelSize: 13
                                font.weight: 400
                                font.variableAxes: ({ "opsz": 13 })
                                color: panel.ink
                                selectionColor: Theme.textHighlight
                                selectedTextColor: panel.ink
                                renderType: Text.NativeRendering
                                selectByMouse: true
                                Accessible.role: Accessible.EditableText
                                Accessible.name: (line.row.label ?? "").replace(/:$/, "")
                                Accessible.passwordEdit: true
                                Component.onCompleted: text = String(panel.values[line.row.key] ?? "")
                                onTextEdited: panel.choose(line.row.key, text)
                                Keys.onShortcutOverride: (event) => event.accepted = panel.claims(event)
                                Keys.onPressed: (event) => panel.typed(event)
                                MouseArea {
                                    anchors.fill: parent
                                    acceptedButtons: Qt.RightButton
                                    onPressed: (mouse) => {
                                        mouse.accepted = true;
                                        secret.forceActiveFocus();
                                        saveEditMenu.field = secret;
                                        saveEditMenu.open();
                                    }
                                }
                            }
                        }
                    }
                }
            }
            Rectangle { visible: panel.rows.length > 0; y: panel.formTop + 1 + panel.rowsHeight; width: parent.width; height: 1; color: panel.rule }

            Push {
                anchors.left: parent.left
                anchors.leftMargin: 184
                y: panel.tall - 20 - 24
                text: qsTr("Cancel")
                onPressed: panel.cancel()
            }
            Push {
                anchors.left: parent.left
                anchors.leftMargin: 271
                y: panel.tall - 20 - 24
                text: panel.job?.acceptText ?? qsTr("Save")
                primary: true
                enabled: panel.able
                onPressed: panel.accept()
            }
        }

        // A name already taken: asked about here, in the panel's own
        // width (a Mac raises an alert over its sheet), the buttons where
        // the panel's are.
        FocusScope {
            id: alertKeys
            visible: panel.taken !== ""
            anchors.fill: parent
            Keys.onShortcutOverride: (event) => event.accepted = panel.claims(event)
            Keys.onPressed: (event) => panel.typed(event)
            Column {
                id: alert
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 19
                spacing: 6
                Words {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    wrapMode: Text.Wrap
                    font.weight: 700
                    text: panel.takenFolder ? qsTr("“%1” is a folder and can’t be replaced.").arg(panel.taken.replace(/^.*\//, ""))
                                            : qsTr("“%1” already exists. Do you want to replace it?").arg(panel.taken.replace(/^.*\//, ""))
                }
                Words {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    wrapMode: Text.Wrap
                    px: 11
                    text: panel.takenFolder ? qsTr("Choose another name.")
                        : qsTr("A file or folder with the same name already exists in the folder %1. Replacing it will overwrite its current contents.").arg(Places.name(panel.folder))
                }
            }
            Push {
                visible: !panel.takenFolder
                anchors.left: parent.left
                anchors.leftMargin: 184
                y: panel.tall - 20 - 24
                text: qsTr("Cancel")
                onPressed: panel.cancel()
            }
            Push {
                anchors.left: parent.left
                anchors.leftMargin: 271
                y: panel.tall - 20 - 24
                text: panel.takenFolder ? qsTr("OK") : qsTr("Replace")
                primary: true
                onPressed: panel.accept()
            }
        }
    }

    FocusTrap {
        active: panel.visible
        target: panel.contentItem
        returnFocusOnClose: false
    }
}
