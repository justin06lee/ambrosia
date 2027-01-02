import QtQuick
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import Photos
import "photos.mjs" as Logic

// Info (Window ▸ Info, ⌘I): floating metadata inspector matched to macOS 27.3
// Golden Gate Photos' IPXInfoSummaryContainerView & IPXMetadataEditor* nibs
// (280 pt wide: Title + Favorite heart, Caption, Date + Adjust, Filename,
// 260 pt borderless camera/EXIF summary box, Keywords & folder path).
Window {
    id: panel
    objectName: "photoInfoWindow"

    // The PhotosWindow it is about.
    required property var window
    readonly property var paths: { window.pickRevision; window.showing; return visible ? window.targets() : []; }
    readonly property var about: { Library.revision; return paths.length === 1 ? Library.info(paths[0]) : ({}); }
    readonly property bool isFavorite: { Library.revision; return one && panel.about.path ? Boolean(Library.isFavorite(panel.about.path)) : false; }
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
            const a = Logic.localeDayTitle(minTaken);
            const b = Logic.localeDayTitle(maxTaken);
            span = a === b ? a : (a + " – " + b);
        }
        return { countLabel: panel.window ? panel.window.formatCounts(paths.length, videos) : Logic.countText(paths.length, videos), span: span };
    }
    readonly property bool one: about.name !== undefined
    readonly property bool many: paths.length > 1
    readonly property var exposure: [about.iso, about.focal, about.ev, about.aperture, about.shutter].filter(each => each !== undefined)
    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || App.active
    property bool flushing: false
    function flushEdits() {
        if (flushing)
            return;
        flushing = true;
        try {
            title.keep();
            captionField.keep();
            kwInput.keep();
        } finally {
            flushing = false;
        }
    }
    onActiveChanged: {
        if (active)
            menusOpen = 0;
        else
            flushEdits();
    }
    onClosing: flushEdits()
    readonly property int bar: 32
    readonly property int tall: bar + (one ? column.implicitHeight + 20 : many ? multiColumn.implicitHeight + 20 : 96)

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

    width: 280
    height: 200
    minimumWidth: 280
    maximumWidth: 280
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: qsTr("Info")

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
        if (panel.about.title) lines.push(qsTr("Title:") + " " + panel.about.title);
        if (panel.about.name) lines.push(qsTr("Filename:") + " " + panel.about.name);
        if (panel.about.taken !== undefined)
            lines.push(qsTr("Date:") + " " + Logic.localeDayTitle(panel.about.taken) + " " + Logic.localeTimeText(panel.about.taken, App.hour24));
        if (panel.about.camera) lines.push(qsTr("Camera:") + " " + panel.about.camera);
        if (panel.about.lens) lines.push(qsTr("Lens:") + " " + panel.about.lens);
        if ((panel.about.width ?? 0) > 0) lines.push(qsTr("Dimensions:") + " " + panel.about.width + " × " + panel.about.height);
        if (panel.about.bytes) lines.push(qsTr("Size:") + " " + panel.about.bytes);
        if (panel.exposure.length > 0) lines.push(qsTr("Exposure:") + " " + panel.exposure.join(" · "));
        if (panel.about.path) lines.push(qsTr("Path:") + " " + panel.about.path);
        if (lines.length > 0)
            App.copyText(lines.join("\n"));
    }

    Platform.Menu {
        id: fieldMenu
        property var edit: null
        onAboutToShow: panel.menusOpen += 1
        onAboutToHide: panel.menusOpen = Math.max(0, panel.menusOpen - 1)
        Platform.MenuItem {
            text: qsTr("Cut")
            enabled: fieldMenu.edit !== null && !fieldMenu.edit.readOnly && fieldMenu.edit.selectedText.length > 0
            onTriggered: fieldMenu.edit.cut()
        }
        Platform.MenuItem {
            text: qsTr("Copy")
            enabled: fieldMenu.edit !== null && fieldMenu.edit.selectedText.length > 0
            onTriggered: fieldMenu.edit.copy()
        }
        Platform.MenuItem {
            text: qsTr("Paste")
            enabled: fieldMenu.edit !== null && !fieldMenu.edit.readOnly && fieldMenu.edit.canPaste
            onTriggered: fieldMenu.edit.paste()
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Select All")
            enabled: fieldMenu.edit !== null && fieldMenu.edit.text.length > 0
            onTriggered: fieldMenu.edit.selectAll()
        }
    }
    Platform.Menu {
        id: photoInfoMenu
        onAboutToShow: panel.menusOpen += 1
        onAboutToHide: panel.menusOpen = Math.max(0, panel.menusOpen - 1)
        Platform.MenuItem {
            text: qsTr("Copy Photo Info")
            enabled: panel.one
            onTriggered: panel.copyPhotoInfo()
        }
        Platform.MenuItem {
            text: qsTr("Copy Filename")
            enabled: panel.one && (panel.about.name ?? "") !== ""
            onTriggered: App.copyText(panel.about.name)
        }
        Platform.MenuItem {
            text: qsTr("Copy File Path")
            enabled: panel.one && (panel.about.path ?? "") !== ""
            onTriggered: App.copyText(panel.about.path)
        }
        Platform.MenuSeparator { visible: panel.one && (panel.about.path ?? "") !== "" }
        Platform.MenuItem {
            text: qsTr("Show in Files")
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
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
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
                anchors.left: parent.left
                anchors.leftMargin: 9
                y: 9
                window: panel
                minimizable: false
                zoomable: false
            }
            Label {
                anchors.centerIn: parent
                text: qsTr("Info")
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
            text: qsTr("No Photo Selected")
            font.pixelSize: 15
            font.weight: 600
            color: Look.second
        }

        // Multiple photos selected: summary + batch Title, Caption, Keywords & Date.
        Column {
            id: multiColumn
            visible: panel.many
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: panel.bar + 12
            spacing: 6

            Label {
                width: parent.width
                horizontalAlignment: Text.AlignLeft
                text: qsTr("%1 Selected").arg(panel.multiSummary?.countLabel ?? qsTr("%1 Items").arg(panel.paths.length))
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
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.right: parent.right
                    anchors.rightMargin: 8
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
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } text = ""; focus = false; }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; fieldMenu.edit = batchTitle; fieldMenu.open(); }
                    }
                    Text {
                        visible: batchTitle.text === "" && !batchTitle.activeFocus
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: qsTr("Set Title for All Selected…")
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
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.right: parent.right
                    anchors.rightMargin: 8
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
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } text = ""; focus = false; }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; fieldMenu.edit = batchCaption; fieldMenu.open(); }
                    }
                    Text {
                        visible: batchCaption.text === "" && !batchCaption.activeFocus
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: qsTr("Set Caption for All Selected…")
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
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.right: parent.right
                    anchors.rightMargin: 8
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
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } text = ""; focus = false; }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; fieldMenu.edit = batchKw; fieldMenu.open(); }
                    }
                    Text {
                        visible: batchKw.text === "" && !batchKw.activeFocus
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: qsTr("Add Keywords to All Selected…")
                        font: batchKw.font
                        color: Look.faint
                        renderType: Text.NativeRendering
                    }
                }
            }
            Words {
                width: parent.width
                text: qsTr("Adjust Date and Time…")
                color: multiAdjHover.hovered ? Theme.accent.bg : Look.second
                HoverHandler { id: multiAdjHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: panel.window.openAdjustDateTime() }
            }
        }

        Column {
            id: column
            visible: panel.one
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 10
            y: panel.bar + 8
            spacing: 4

            // Title + Favorite heart (IPXMetadataEditorTitleViewController)
            Item {
                width: parent.width
                height: 22
                TextInput {
                    id: title
                    objectName: "photoInfoTitleInput"
                    anchors.left: parent.left
                    anchors.leftMargin: 4
                    anchors.right: favBtn.left
                    anchors.rightMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    clip: true
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 600
                    font.letterSpacing: Theme.trackingFor(13, text)
                    font.variableAxes: Theme.axesFor(13, Look.dark)
                    color: Look.title
                    selectionColor: Look.selection
                    selectedTextColor: Look.title
                    selectByMouse: true
                    renderType: Text.NativeRendering
                    Accessible.role: Accessible.EditableText
                    Accessible.name: qsTr("Title")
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
                            if (panel.flushing)
                                return;
                            if (title.whose !== (panel.about.path ?? ""))
                                title.keep();
                            if (!title.activeFocus || title.whose !== (panel.about.path ?? ""))
                                title.fill();
                        }
                    }
                    Component.onCompleted: fill()
                    onEditingFinished: keep()
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } text = was; focus = false; }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; fieldMenu.edit = title; fieldMenu.open(); }
                    }
                    Text {
                        visible: title.text === "" && !title.activeFocus
                        anchors.left: parent.left
                        anchors.right: parent.right
                        elide: Text.ElideRight
                        text: qsTr("Add a Title")
                        font: title.font
                        color: Look.faint
                        renderType: Text.NativeRendering
                    }
                }
                Item {
                    id: favBtn
                    objectName: "photoInfoFavBtn"
                    anchors.right: parent.right
                    anchors.rightMargin: 2
                    anchors.verticalCenter: parent.verticalCenter
                    width: 22
                    height: 22
                    Accessible.role: Accessible.Button
                    Accessible.name: panel.isFavorite ? qsTr("Remove from Favorites") : qsTr("Add to Favorites")
                    Glyph {
                        anchors.centerIn: parent
                        name: panel.isFavorite ? "heartFill" : "heart"
                        size: 14
                        color: panel.isFavorite ? "#ff3b30" : (favHover.hovered ? Look.text : Look.second)
                    }
                    HoverHandler { id: favHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: panel.window.toggleFavorite() }
                }
            }

            // Caption right below Title (IPXMetadataEditorCaptionViewController)
            Rectangle {
                width: parent.width
                height: Math.max(24, captionField.contentHeight + 8)
                radius: 6
                color: captionField.activeFocus ? Look.well : "transparent"
                border.width: captionField.activeFocus ? 1 : 0
                border.color: Theme.accent.bg
                TextEdit {
                    id: captionField
                    objectName: "photoInfoCaptionInput"
                    anchors.left: parent.left
                    anchors.leftMargin: 4
                    anchors.right: parent.right
                    anchors.rightMargin: 4
                    y: 4
                    wrapMode: TextEdit.Wrap
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.letterSpacing: Theme.trackingFor(12, text)
                    font.variableAxes: Theme.axesFor(12, Look.dark)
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
                            if (panel.flushing)
                                return;
                            if (captionField.whose !== (panel.about.path ?? ""))
                                captionField.keep();
                            if (!captionField.activeFocus || captionField.whose !== (panel.about.path ?? ""))
                                captionField.fill();
                        }
                    }
                    Component.onCompleted: fill()
                    onActiveFocusChanged: if (!activeFocus) keep()
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } text = was; focus = false; }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; fieldMenu.edit = captionField; fieldMenu.open(); }
                    }
                    Text {
                        visible: captionField.text === "" && !captionField.activeFocus
                        anchors.left: parent.left
                        anchors.right: parent.right
                        elide: Text.ElideRight
                        text: qsTr("Add a Caption")
                        font: captionField.font
                        color: Look.faint
                        renderType: Text.NativeRendering
                    }
                }
            }

            // Date + explicit "Adjust" button (IPXMetadataEditorDateViewController)
            Item {
                visible: panel.about.taken !== undefined
                width: parent.width
                height: 18
                Words {
                    anchors.left: parent.left
                    anchors.leftMargin: 4
                    anchors.right: adjustBtn.left
                    anchors.rightMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    font.pixelSize: 12
                    color: Look.text
                    text: panel.about.taken !== undefined ? qsTr("%1 at %2").arg(Logic.localeDayTitle(panel.about.taken)).arg(Logic.localeTimeText(panel.about.taken, App.hour24)) : ""
                }
                Words {
                    id: adjustBtn
                    objectName: "photoInfoAdjustBtn"
                    anchors.right: parent.right
                    anchors.rightMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Adjust")
                    font.pixelSize: 11
                    font.weight: 500
                    color: adjustHover.hovered ? Theme.accent.bg : Look.second
                    HoverHandler { id: adjustHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: panel.window.openAdjustDateTime() }
                }
            }

            // Filename (IPXMetadataEditorFilenameViewController)
            Words {
                anchors.left: parent.left
                anchors.leftMargin: 4
                anchors.right: parent.right
                anchors.rightMargin: 4
                elide: Text.ElideMiddle
                font.pixelSize: 12
                color: Look.second
                text: panel.about.name ?? ""
            }
            Item { width: 1; height: 4 }

            // Camera / EXIF summary box matched to macOS 27.3 IPXInfoSummaryContainerView (260 pt, soft borderless card)
            Rectangle {
                id: summaryCard
                width: parent.width
                height: well.height + 12
                radius: 10
                color: Look.dark ? "#2f2d2c" : "#ebebeb"
                border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                border.color: Look.dark ? "#6e6c6a" : "#8c8c8c"
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onClicked: photoInfoMenu.open()
                }
                Column {
                    id: well
                    anchors.left: parent.left
                    anchors.leftMargin: 6
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    y: 6
                    spacing: 2

                    Item {
                        width: parent.width
                        height: 18
                        Text {
                            anchors.left: parent.left
                            anchors.right: kind.visible ? kind.left : parent.right
                            anchors.rightMargin: kind.visible ? 6 : 0
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: panel.about.camera ?? qsTr("No camera information")
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            font.weight: 400
                            font.letterSpacing: Theme.trackingFor(12, text)
                            font.variableAxes: Theme.axesFor(12, Look.dark)
                            color: panel.about.camera !== undefined ? (Look.dark ? "#f2f2f2" : "#111111") : Look.second
                            renderType: Text.NativeRendering
                        }
                        Rectangle {
                            id: kind
                            visible: (panel.about.kind ?? "") !== ""
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            width: kindWords.implicitWidth + 8
                            height: 15
                            radius: 3.5
                            color: Look.dark ? "#464443" : "#dcdcdc"
                            Words {
                                id: kindWords
                                anchors.centerIn: parent
                                text: panel.about.kind ?? ""
                                font.pixelSize: 9
                                font.weight: 600
                                color: Look.dark ? "#f0f0f0" : "#222222"
                            }
                        }
                    }

                    Text {
                        width: parent.width
                        height: visible ? 17 : 0
                        visible: panel.about.lens !== undefined
                        elide: Text.ElideRight
                        text: panel.about.lens ?? ""
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        font.weight: 400
                        font.letterSpacing: Theme.trackingFor(12, text)
                        font.variableAxes: Theme.axesFor(12, Look.dark)
                        color: Look.dark ? "#f2f2f2" : "#111111"
                        renderType: Text.NativeRendering
                    }

                    Row {
                        width: parent.width
                        height: 18
                        spacing: 12
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: text !== ""
                            text: (panel.about.duration ?? 0) > 0
                                ? Logic.clock(panel.about.duration)
                                : ((panel.about.width ?? 0) > 0 ? Logic.megapixels(panel.about.width, panel.about.height) : "")
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            font.weight: 400
                            font.letterSpacing: Theme.trackingFor(12, text)
                            font.variableAxes: Theme.axesFor(12, Look.dark)
                            color: Look.dark ? "#f2f2f2" : "#111111"
                            renderType: Text.NativeRendering
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: (panel.about.width ?? 0) > 0
                            text: (panel.about.width ?? 0) > 0 ? (panel.about.width + " x " + panel.about.height) : ""
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            font.weight: 400
                            font.letterSpacing: Theme.trackingFor(12, text)
                            font.variableAxes: Theme.axesFor(12, Look.dark)
                            color: Look.dark ? "#f2f2f2" : "#111111"
                            renderType: Text.NativeRendering
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: (panel.about.bytes ?? "") !== ""
                            text: panel.about.bytes ?? ""
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            font.weight: 400
                            font.letterSpacing: Theme.trackingFor(12, text)
                            font.variableAxes: Theme.axesFor(12, Look.dark)
                            color: Look.dark ? "#f2f2f2" : "#111111"
                            renderType: Text.NativeRendering
                        }
                    }

                    // Exposure row (ISO / focal / EV / aperture / shutter, 10 pt)
                    Rectangle {
                        visible: panel.exposure.length > 0
                        width: parent.width
                        height: 0.5
                        color: Look.dark ? "#434140" : "#dadada"
                    }
                    Row {
                        visible: panel.exposure.length > 0
                        width: parent.width
                        height: visible ? 17 : 0
                        spacing: 0
                        Repeater {
                            model: panel.exposure
                            Item {
                                required property string modelData
                                required property int index
                                width: well.width / Math.max(1, panel.exposure.length)
                                height: 17
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: parent.modelData
                                    textFormat: Text.PlainText
                                    font.family: Theme.uiFont
                                    font.pixelSize: 10
                                    font.weight: 400
                                    font.letterSpacing: Theme.trackingFor(10, text)
                                    font.variableAxes: Theme.axesFor(10, Look.dark)
                                    color: Look.dark ? "#f2f2f2" : "#111111"
                                    renderType: Text.NativeRendering
                                }
                            }
                        }
                    }
                }
            }
            Item { width: 1; height: 4 }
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
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.right: parent.right
                    anchors.rightMargin: 8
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
                            if (panel.flushing)
                                return;
                            if (kwInput.whose !== (panel.about.path ?? ""))
                                kwInput.keep();
                            if (!kwInput.activeFocus || kwInput.whose !== (panel.about.path ?? ""))
                                kwInput.fill();
                        }
                    }
                    Component.onCompleted: fill()
                    onEditingFinished: keep()
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } text = was; focus = false; }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; fieldMenu.edit = kwInput; fieldMenu.open(); }
                    }
                    Text {
                        visible: kwInput.text === "" && !kwInput.activeFocus
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: qsTr("Add Keywords (comma-separated)")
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
                            anchors.left: parent.left
                            anchors.leftMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            text: kwChip.modelData
                            font.pixelSize: 10
                            color: Look.text
                        }
                        MouseArea {
                            anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom; width: parent.width - 14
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
                Accessible.name: qsTr("Show in Files")
            }
        }
    }
}
