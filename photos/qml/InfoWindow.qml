import QtQuick
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import Photos
import "photos.mjs" as Logic

// Info (Window ▸ Info, ⌘I): a small panel that says what the chosen
// picture is, as a Mac's does: a title that can be given it, its file's
// name, when it was taken; in a well what took it and how (the camera
// and lens, its size in pixels and on disk, and the exposure: only what
// its file says); and the folder it lies in. With several chosen, or
// none, it says so. The layout is ours in a Mac's manner (its own was
// not measured).
Window {
    id: panel

    // The PhotosWindow it is about.
    required property var window
    readonly property var paths: { window.pickRevision; window.showing; return visible ? window.targets() : []; }
    readonly property var about: { Library.revision; return paths.length === 1 ? Library.info(paths[0]) : ({}); }
    readonly property var multiSummary: {
        Library.revision;
        if (paths.length <= 1)
            return null;
        let videos = 0;
        let minTaken = 0;
        let maxTaken = 0;
        for (let i = 0; i < paths.length; ++i) {
            const inf = Library.info(paths[i]);
            if ((inf.duration ?? 0) > 0)
                videos++;
            const t = inf.taken ?? 0;
            if (t > 0) {
                if (minTaken === 0 || t < minTaken) minTaken = t;
                if (t > maxTaken) maxTaken = t;
            }
        }
        let span = "";
        if (minTaken > 0) {
            const a = Logic.dayTitle(minTaken);
            const b = Logic.dayTitle(maxTaken);
            span = a === b ? a : (a + " – " + b);
        }
        return { countLabel: Logic.countText(paths.length, videos), span: span };
    }
    readonly property bool one: about.name !== undefined
    readonly property bool many: paths.length > 1
    readonly property var exposure: [about.iso, about.focal, about.ev, about.aperture, about.shutter].filter(each => each !== undefined)
    property int menusOpen: 0
    readonly property bool looksActive: active || menusOpen > 0 || App.active
    onActiveChanged: if (active) menusOpen = 0
    readonly property int bar: 32
    readonly property int tall: bar + (one ? column.height + 28 : many ? multiColumn.height + 28 : 96)

    // As tall as what it says, and no other size (as Preview's inspector).
    function fit() {
        minimumHeight = Math.min(minimumHeight, tall);
        maximumHeight = Math.max(maximumHeight, tall);
        height = tall;
        minimumHeight = tall;
        maximumHeight = tall;
    }
    onTallChanged: fit()
    onHeightChanged: if (height !== tall) Qt.callLater(fit)
    Component.onCompleted: fit()
    // KWin keeps its place under this name (../kit/placing.h).
    property string frameName: "info"

    width: 300
    height: 200
    minimumWidth: 300
    maximumWidth: 300
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: "Info"

    // The window's menus stay in the bar while the panel has the keys.
    MenuBar { photos: panel.window }
    onVisibleChanged: if (visible) App.decorate(panel, 16)

    // (⌘W and ⌘I come by the window's menus, which close what is in front.)
    Shortcut { sequences: ["Ctrl+I", "Meta+I"]; onActivated: panel.window.act("info", panel.close) }
    Shortcut { sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+."]; onActivated: panel.window.act("close", panel.close) }

    function copyPhotoInfo() {
        if (!panel.one)
            return;
        const lines = [];
        if (panel.about.title) lines.push("Title: " + panel.about.title);
        if (panel.about.name) lines.push("Filename: " + panel.about.name);
        if (panel.about.taken !== undefined)
            lines.push("Date: " + Logic.dayTitle(panel.about.taken) + " " + Logic.timeText(panel.about.taken, App.hour24));
        if (panel.about.camera) lines.push("Camera: " + panel.about.camera);
        if (panel.about.lens) lines.push("Lens: " + panel.about.lens);
        if ((panel.about.width ?? 0) > 0) lines.push("Dimensions: " + panel.about.width + " × " + panel.about.height);
        if (panel.about.bytes) lines.push("Size: " + panel.about.bytes);
        if (panel.exposure.length > 0) lines.push("Exposure: " + panel.exposure.join(" · "));
        if (panel.about.path) lines.push("Path: " + panel.about.path);
        if (lines.length > 0)
            App.copyText(lines.join("\n"));
    }

    Platform.Menu {
        id: fieldMenu
        property var edit: null
        onAboutToShow: panel.menusOpen += 1
        onAboutToHide: panel.menusOpen = Math.max(0, panel.menusOpen - 1)
        Platform.MenuItem {
            text: "Cut"
            enabled: fieldMenu.edit !== null && !fieldMenu.edit.readOnly && fieldMenu.edit.selectedText.length > 0
            onTriggered: fieldMenu.edit.cut()
        }
        Platform.MenuItem {
            text: "Copy"
            enabled: fieldMenu.edit !== null && fieldMenu.edit.selectedText.length > 0
            onTriggered: fieldMenu.edit.copy()
        }
        Platform.MenuItem {
            text: "Paste"
            enabled: fieldMenu.edit !== null && !fieldMenu.edit.readOnly && fieldMenu.edit.canPaste
            onTriggered: fieldMenu.edit.paste()
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: "Select All"
            enabled: fieldMenu.edit !== null && fieldMenu.edit.text.length > 0
            onTriggered: fieldMenu.edit.selectAll()
        }
    }
    Platform.Menu {
        id: photoInfoMenu
        onAboutToShow: panel.menusOpen += 1
        onAboutToHide: panel.menusOpen = Math.max(0, panel.menusOpen - 1)
        Platform.MenuItem {
            text: "Copy Photo Info"
            enabled: panel.one
            onTriggered: panel.copyPhotoInfo()
        }
        Platform.MenuItem {
            text: "Copy Filename"
            enabled: panel.one && (panel.about.name ?? "") !== ""
            onTriggered: App.copyText(panel.about.name)
        }
        Platform.MenuItem {
            text: "Copy File Path"
            enabled: panel.one && (panel.about.path ?? "") !== ""
            onTriggered: App.copyText(panel.about.path)
        }
        Platform.MenuSeparator { visible: panel.one && (panel.about.path ?? "") !== "" }
        Platform.MenuItem {
            text: "Show in Files"
            visible: panel.one && (panel.about.path ?? "") !== ""
            onTriggered: App.reveal(panel.about.path)
        }
    }

    component Words: Text {
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: Look.second
        textFormat: Text.PlainText
        renderType: Text.NativeRendering
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: Look.cardFill
        border.width: 1
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (Look.dark ? "#9a9a9a" : "#444444") : Look.infoRim

        // The bar: the panel moves by it. Close alone is lit; a panel
        // neither minimizes nor zooms.
        Item {
            width: parent.width
            height: panel.bar
            DragHandler {
                target: null
                onActiveChanged: if (active) panel.startSystemMove()
            }
            TrafficLights {
                x: 9
                y: 9
                window: panel
                minimizable: false
                zoomable: false
            }
            Label {
                anchors.centerIn: parent
                text: "Info"
                font.weight: 700
                color: panel.looksActive ? (Look.dark ? "#9e9d9d" : "#454545") : Look.textInactive
            }
            Rectangle {
                y: parent.height - 0.5
                width: parent.width
                height: 0.5
                color: Look.dark ? "#383635" : "#e5e5e5"
            }
        }

        // None selected.
        Label {
            visible: !panel.one && !panel.many
            anchors.horizontalCenter: parent.horizontalCenter
            y: panel.bar + 24
            text: "No Photo Selected"
            font.pixelSize: 15
            font.weight: 600
            color: Look.second
        }

        // Multiple photos selected: summary + batch Title, Caption, Keywords & Date.
        Column {
            id: multiColumn
            visible: panel.many
            x: 16
            y: panel.bar + 12
            width: parent.width - 32
            spacing: 6

            Label {
                width: parent.width
                text: (panel.multiSummary?.countLabel ?? (panel.paths.length + " Items")) + " Selected"
                font.pixelSize: 15
                font.weight: 700
                color: Look.title
            }
            Words {
                visible: (panel.multiSummary?.span ?? "") !== ""
                width: parent.width
                elide: Text.ElideRight
                text: panel.multiSummary?.span ?? ""
                color: multiDateHover.hovered ? Look.text : Look.second
                HoverHandler { id: multiDateHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: panel.window.openAdjustDateTime() }
            }
            Item { width: 1; height: 4 }
            Rectangle {
                width: parent.width
                height: 26
                radius: 7
                color: Look.well
                border.width: 1
                border.color: batchTitle.activeFocus ? Theme.accent.bg : Look.wellLine
                TextInput {
                    id: batchTitle
                    x: 8
                    width: parent.width - 16
                    height: parent.height
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: Look.text
                    selectionColor: Look.selection
                    selectedTextColor: Look.text
                    selectByMouse: true
                    renderType: Text.NativeRendering
                    onAccepted: {
                        const t = text.trim();
                        if (t !== "") {
                            for (const p of panel.paths)
                                Library.setTitle(p, t);
                            text = "";
                        }
                        focus = false;
                    }
                    Keys.onEscapePressed: { text = ""; focus = false; }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; fieldMenu.edit = batchTitle; fieldMenu.open(); }
                    }
                    Text {
                        visible: batchTitle.text === "" && !batchTitle.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Set Title for All Selected…"
                        font: batchTitle.font
                        color: Look.faint
                        renderType: Text.NativeRendering
                    }
                }
            }
            Rectangle {
                width: parent.width
                height: 26
                radius: 7
                color: Look.well
                border.width: 1
                border.color: batchCaption.activeFocus ? Theme.accent.bg : Look.wellLine
                TextInput {
                    id: batchCaption
                    x: 8
                    width: parent.width - 16
                    height: parent.height
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: Look.text
                    selectionColor: Look.selection
                    selectedTextColor: Look.text
                    selectByMouse: true
                    renderType: Text.NativeRendering
                    onAccepted: {
                        const c = text.trim();
                        if (c !== "") {
                            for (const p of panel.paths)
                                Library.setCaption(p, c);
                            text = "";
                        }
                        focus = false;
                    }
                    Keys.onEscapePressed: { text = ""; focus = false; }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; fieldMenu.edit = batchCaption; fieldMenu.open(); }
                    }
                    Text {
                        visible: batchCaption.text === "" && !batchCaption.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Set Caption for All Selected…"
                        font: batchCaption.font
                        color: Look.faint
                        renderType: Text.NativeRendering
                    }
                }
            }
            Rectangle {
                width: parent.width
                height: 26
                radius: 7
                color: Look.well
                border.width: 1
                border.color: batchKw.activeFocus ? Theme.accent.bg : Look.wellLine
                TextInput {
                    id: batchKw
                    x: 8
                    width: parent.width - 16
                    height: parent.height
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: Look.text
                    selectionColor: Look.selection
                    selectedTextColor: Look.text
                    selectByMouse: true
                    renderType: Text.NativeRendering
                    onAccepted: {
                        const added = Logic.parseKeywords(text);
                        if (added.length > 0) {
                            for (const p of panel.paths) {
                                const merged = Logic.parseKeywords((Library.keywords(p) ?? []).concat(added).join(", "));
                                Library.setKeywords(p, merged);
                            }
                            text = "";
                        }
                        focus = false;
                    }
                    Keys.onEscapePressed: { text = ""; focus = false; }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; fieldMenu.edit = batchKw; fieldMenu.open(); }
                    }
                    Text {
                        visible: batchKw.text === "" && !batchKw.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Add Keywords to All Selected…"
                        font: batchKw.font
                        color: Look.faint
                        renderType: Text.NativeRendering
                    }
                }
            }
            Words {
                width: parent.width
                text: "Adjust Date and Time…"
                color: multiAdjHover.hovered ? Theme.accent.bg : Look.second
                HoverHandler { id: multiAdjHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: panel.window.openAdjustDateTime() }
            }
        }

        Column {
            id: column
            visible: panel.one
            x: 16
            y: panel.bar + 10
            width: parent.width - 32
            spacing: 2

            // The title: typed here, kept by the library.
            Item {
                width: parent.width
                height: 24
                TextInput {
                    id: title
                    width: parent.width
                    anchors.verticalCenter: parent.verticalCenter
                    clip: true
                    font.family: Theme.uiFont
                    font.pixelSize: 15
                    font.weight: 700
                    color: Look.title
                    selectionColor: Look.selection
                    selectedTextColor: Look.title
                    selectByMouse: true
                    renderType: Text.NativeRendering
                    Accessible.role: Accessible.EditableText
                    Accessible.name: "Title"
                    // What the field was filled with: only words typed
                    // since are kept.
                    property string was: ""
                    property string whose: ""
                    function fill() {
                        whose = panel.about.path ?? "";
                        was = panel.about.title ?? "";
                        text = was;
                    }
                    function keep() {
                        if (whose !== "" && text.trim() !== was) {
                            was = text.trim();
                            Library.setTitle(whose, text);
                        }
                    }
                    Connections {
                        target: panel
                        function onAboutChanged() {
                            if (title.whose !== (panel.about.path ?? ""))
                                title.keep();
                            if (!title.activeFocus || title.whose !== (panel.about.path ?? ""))
                                title.fill();
                        }
                    }
                    Component.onCompleted: fill()
                    onEditingFinished: keep()
                    Keys.onEscapePressed: { text = was; focus = false; }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; fieldMenu.edit = title; fieldMenu.open(); }
                    }
                    Text {
                        visible: title.text === "" && !title.activeFocus
                        text: "Add a Title"
                        font: title.font
                        color: Look.faint
                        renderType: Text.NativeRendering
                    }
                }
            }
            Words {
                width: parent.width
                elide: Text.ElideMiddle
                text: panel.about.name ?? ""
            }
            Words {
                width: parent.width
                elide: Text.ElideRight
                visible: panel.about.taken !== undefined
                text: panel.about.taken !== undefined ? Logic.dayTitle(panel.about.taken) + "  " + Logic.timeText(panel.about.taken, App.hour24) : ""
                color: dateRowHover.hovered ? Look.text : Look.second
                HoverHandler { id: dateRowHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: panel.window.openAdjustDateTime() }
            }
            Item { width: 1; height: 8 }

            // What took it, and how.
            Rectangle {
                width: parent.width
                height: well.height
                radius: 10
                color: Look.well
                border.width: 1
                border.color: Look.wellLine
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onClicked: photoInfoMenu.open()
                }
                Column {
                    id: well
                    width: parent.width
                    Item {
                        width: parent.width
                        height: 30
                        Label {
                            x: 10
                            width: parent.width - 20 - kind.width - 8
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: panel.about.camera ?? "No camera information"
                            font.weight: 600
                            color: panel.about.camera !== undefined ? Look.text : Look.second
                        }
                        // The file's kind, on a small plate.
                        Rectangle {
                            id: kind
                            x: parent.width - width - 10
                            anchors.verticalCenter: parent.verticalCenter
                            width: kindWords.implicitWidth + 10
                            height: 16
                            radius: 4
                            color: Look.wellLine
                            Words {
                                id: kindWords
                                anchors.centerIn: parent
                                text: panel.about.kind ?? ""
                                font.pixelSize: 10
                                font.weight: 600
                                color: Look.text
                            }
                        }
                    }
                    Words {
                        x: 10
                        width: parent.width - 20
                        height: visible ? 18 : 0
                        visible: panel.about.lens !== undefined
                        elide: Text.ElideRight
                        text: panel.about.lens ?? ""
                    }
                    Words {
                        x: 10
                        width: parent.width - 20
                        height: 22
                        elide: Text.ElideRight
                        text: {
                            const parts = [];
                            // (A film: how long it is, not how many pixels.)
                            if ((panel.about.duration ?? 0) > 0)
                                parts.push(Logic.clock(panel.about.duration));
                            else if ((panel.about.width ?? 0) > 0)
                                parts.push(Logic.megapixels(panel.about.width, panel.about.height));
                            if ((panel.about.width ?? 0) > 0)
                                parts.push(panel.about.width + " × " + panel.about.height);
                            parts.push(panel.about.bytes ?? "");
                            return parts.join("    ");
                        }
                    }
                    // The exposure, side by side under a line.
                    Rectangle { visible: panel.exposure.length > 0; width: parent.width; height: 1; color: Look.wellLine }
                    Row {
                        visible: panel.exposure.length > 0
                        width: parent.width
                        height: visible ? 28 : 0
                        Repeater {
                            model: panel.exposure
                            Item {
                                required property string modelData
                                required property int index
                                width: well.width / Math.max(1, panel.exposure.length)
                                height: 28
                                Rectangle { visible: parent.index > 0; width: 1; height: parent.height; color: Look.wellLine }
                                Words { anchors.centerIn: parent; text: parent.modelData; color: Look.text }
                            }
                        }
                    }
                }
            }
            Item { width: 1; height: 8 }
            // Caption (persisted in library.json and searchable)
            Rectangle {
                width: parent.width
                height: Math.max(28, captionField.contentHeight + 10)
                radius: 7
                color: Look.well
                border.width: 1
                border.color: captionField.activeFocus ? Theme.accent.bg : Look.wellLine
                TextEdit {
                    id: captionField
                    x: 8
                    y: 5
                    width: parent.width - 16
                    wrapMode: TextEdit.Wrap
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: Look.text
                    selectionColor: Look.selection
                    selectedTextColor: Look.text
                    selectByMouse: true
                    renderType: Text.NativeRendering
                    property string was: ""
                    property string whose: ""
                    function fill() {
                        whose = panel.about.path ?? "";
                        was = panel.about.caption ?? "";
                        text = was;
                    }
                    function keep() {
                        if (whose !== "" && text.trim() !== was) {
                            was = text.trim();
                            Library.setCaption(whose, text);
                        }
                    }
                    Connections {
                        target: panel
                        function onAboutChanged() {
                            if (captionField.whose !== (panel.about.path ?? ""))
                                captionField.keep();
                            if (!captionField.activeFocus || captionField.whose !== (panel.about.path ?? ""))
                                captionField.fill();
                        }
                    }
                    Component.onCompleted: fill()
                    onActiveFocusChanged: if (!activeFocus) keep()
                    Keys.onEscapePressed: { text = was; focus = false; }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; fieldMenu.edit = captionField; fieldMenu.open(); }
                    }
                    Text {
                        visible: captionField.text === "" && !captionField.activeFocus
                        text: "Add a Caption"
                        font: captionField.font
                        color: Look.faint
                        renderType: Text.NativeRendering
                    }
                }
            }
            Item { width: 1; height: 6 }
            // Keywords (comma-separated, rendered as chips & searchable)
            Rectangle {
                width: parent.width
                height: 26
                radius: 7
                color: Look.well
                border.width: 1
                border.color: kwInput.activeFocus ? Theme.accent.bg : Look.wellLine
                TextInput {
                    id: kwInput
                    x: 8
                    width: parent.width - 16
                    height: parent.height
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: Look.text
                    selectionColor: Look.selection
                    selectedTextColor: Look.text
                    selectByMouse: true
                    renderType: Text.NativeRendering
                    property string was: ""
                    property string whose: ""
                    function fill() {
                        whose = panel.about.path ?? "";
                        was = Logic.formatKeywords(panel.about.keywords ?? []);
                        text = was;
                    }
                    function keep() {
                        const parsed = Logic.parseKeywords(text);
                        const norm = Logic.formatKeywords(parsed);
                        if (whose !== "" && norm !== was) {
                            was = norm;
                            Library.setKeywords(whose, parsed);
                        }
                    }
                    Connections {
                        target: panel
                        function onAboutChanged() {
                            if (kwInput.whose !== (panel.about.path ?? ""))
                                kwInput.keep();
                            if (!kwInput.activeFocus || kwInput.whose !== (panel.about.path ?? ""))
                                kwInput.fill();
                        }
                    }
                    Component.onCompleted: fill()
                    onEditingFinished: keep()
                    Keys.onEscapePressed: { text = was; focus = false; }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; fieldMenu.edit = kwInput; fieldMenu.open(); }
                    }
                    Text {
                        visible: kwInput.text === "" && !kwInput.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Add Keywords (comma-separated)"
                        font: kwInput.font
                        color: Look.faint
                        renderType: Text.NativeRendering
                    }
                }
            }
            Flow {
                visible: (panel.about.keywords ?? []).length > 0
                width: parent.width
                spacing: 4
                topPadding: 4
                Repeater {
                    model: panel.about.keywords ?? []
                    Rectangle {
                        id: kwChip
                        required property string modelData
                        width: kwChipLbl.implicitWidth + 22
                        height: 18
                        radius: 4.5
                        color: kwChipHover.hovered ? Qt.alpha(Theme.accent.bg, 0.25) : Look.wellLine
                        HoverHandler { id: kwChipHover; cursorShape: Qt.PointingHandCursor }
                        Words {
                            id: kwChipLbl
                            x: 6
                            anchors.verticalCenter: parent.verticalCenter
                            text: kwChip.modelData
                            font.pixelSize: 10
                            color: Look.text
                        }
                        MouseArea {
                            x: 0; y: 0; width: parent.width - 14; height: parent.height
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                panel.window.query = kwChip.modelData;
                                panel.window.showing = -1;
                            }
                        }
                        Words {
                            anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                            text: "×"
                            font.pixelSize: 10
                            color: kwRemHover.hovered ? Look.text : Look.second
                            HoverHandler { id: kwRemHover; cursorShape: Qt.PointingHandCursor }
                            TapHandler {
                                onTapped: {
                                    const cur = (panel.about.keywords ?? []).filter(k => k !== kwChip.modelData);
                                    Library.setKeywords(panel.about.path, cur);
                                }
                            }
                        }
                    }
                }
            }
            Item { width: 1; height: 8 }
            // Where its file lies: a click shows it in Files.
            Words {
                width: parent.width
                elide: Text.ElideMiddle
                text: panel.about.folder ?? ""
                color: over.hovered ? Look.text : Look.second
                HoverHandler { id: over; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: App.reveal(panel.about.path) }
                Accessible.role: Accessible.Link
                Accessible.name: "Show in Files"
            }
        }
    }
}
