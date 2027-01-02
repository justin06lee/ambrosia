import QtQuick
import QtQuick.Window
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Files

// Get Info (⌘I): one item's window. Its name, size and date at the top,
// then Finder's sections, each opened and closed by its title: General,
// More Info, Name & Extension (renames, undoably), Comments, Open with,
// Preview and Sharing & Permissions. The window is as tall as what's open.
// Placed on Finder's measurements, in points.
Window {
    id: win

    required property url startUrl
    readonly property url url: info.url
    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || App.active
    onActiveChanged: if (active) menusOpen = 0
    readonly property Appearance appearance: Appearance {}
    readonly property int titleBar: 32

    width: Finder.infoWidth
    height: Math.min(titleBar + sections.height + 1.5, Screen.desktopAvailableHeight - 40)
    visible: true
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: qsTr("%1 Info").arg(info.name)

    ItemInfo {
        id: info
        Component.onCompleted: url = win.startUrl
        // The fields show the item as it is now (another window renamed it,
        // an undo did), unless they're being edited.
        onChanged: {
            if (!nameInput.activeFocus)
                nameInput.text = name;
            if (!comments.activeFocus)
                comments.text = comment;
        }
        onApplyPrivilegesFinished: (updated, failed) => {
            if (failed > 0) {
                win.applyErrorText = failed === 1
                    ? qsTr("1 enclosed item in “%1” couldn’t be changed.").arg(info.name)
                    : qsTr("%1 enclosed items in “%2” couldn’t be changed.").arg(failed).arg(info.name);
                win.applyErrorOpen = true;
            }
        }
    }

    // Name & Extension: a new name renames the item, as Finder's field does.
    property int renaming: -1
    function rename(name) {
        if (name === "" || name === info.name || renaming >= 0) {
            nameInput.text = info.name;
            return;
        }
        renaming = FileOps.rename(info.url, name);
    }
    Connections {
        target: FileOps
        function onFinished(id, urls, ok) {
            if (id !== win.renaming)
                return;
            win.renaming = -1;
            if (ok && urls.length > 0)
                info.url = urls[0];
            nameInput.text = info.name;
        }
    }
    // Closing the window keeps an edit in progress, as leaving its field does.
    onClosing: {
        if (comments.activeFocus && comments.text !== info.comment)
            info.comment = comments.text;
        if (nameInput.activeFocus && nameInput.text !== info.name)
            rename(nameInput.text);
    }

    function copySummary() {
        const rows = [
            [qsTr("Name:"), info.name],
            [qsTr("Kind:"), info.kind],
            [qsTr("Size:"), info.sizeDetail || info.size],
            [qsTr("Where:"), info.where],
            [qsTr("Created:"), info.created],
            [qsTr("Modified:"), info.modified],
        ].filter(r => r[1] !== "");
        FileOps.copyText(rows.map(r => r[0] + " " + r[1]).join("\n"));
    }

    Shortcut {
        sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+."]
        onActivated: win.close()
    }
    Shortcut {
        sequences: ["Ctrl+Alt+C", "Meta+Alt+C"]
        onActivated: FileOps.copyPathnames([info.url])
    }

    Platform.Menu {
        id: fieldMenu
        property string valueText: ""
        property url pathUrl: ""
        onAboutToShow: win.menusOpen += 1
        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
        Platform.MenuItem {
            text: qsTr("Copy Value")
            enabled: fieldMenu.valueText !== ""
            onTriggered: FileOps.copyText(fieldMenu.valueText)
        }
        Platform.MenuItem {
            text: qsTr("Copy Pathname")
            visible: fieldMenu.pathUrl.toString() !== ""
            onTriggered: FileOps.copyPathnames([fieldMenu.pathUrl])
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Copy All Info")
            onTriggered: win.copySummary()
        }
    }
    Platform.Menu {
        id: inputMenu
        property var field: null
        onAboutToShow: win.menusOpen += 1
        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
        Platform.MenuItem {
            text: qsTr("Cut")
            enabled: inputMenu.field !== null && !inputMenu.field.readOnly && inputMenu.field.selectedText.length > 0
            onTriggered: inputMenu.field.cut()
        }
        Platform.MenuItem {
            text: qsTr("Copy")
            enabled: inputMenu.field !== null && inputMenu.field.selectedText.length > 0
            onTriggered: inputMenu.field.copy()
        }
        Platform.MenuItem {
            text: qsTr("Paste")
            enabled: inputMenu.field !== null && !inputMenu.field.readOnly && inputMenu.field.canPaste
            onTriggered: inputMenu.field.paste()
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Select All")
            enabled: inputMenu.field !== null && inputMenu.field.text.length > 0
            onTriggered: inputMenu.field.selectAll()
        }
    }

    onVisibleChanged: if (visible) App.decorate(win, Finder.infoRadius)
    Component.onCompleted: if (visible) App.decorate(win, Finder.infoRadius)

    // A row of General: its label right-aligned (Medium), its value after it (Regular).
    component Field: Item {
        id: field
        property string label
        property string value
        property bool wrap: false
        property bool secondaryValue: false
        property url copyUrl: ""
        width: parent ? parent.width : 0
        height: Math.max(14, valLbl.lineCount * 14)
        Label {
            anchors.left: parent.left
            anchors.leftMargin: 6
            width: 62.5
            y: 0
            horizontalAlignment: Text.AlignRight
            font.pixelSize: 11
            font.weight: 500
            color: Theme.dark ? "#ffffff" : "#000000"
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            text: field.label
            elide: Text.ElideRight
        }
        Label {
            id: valLbl
            anchors.left: parent.left
            anchors.leftMargin: 72
            anchors.right: parent.right
            anchors.rightMargin: 10
            y: 0
            horizontalAlignment: Text.AlignLeft
            font.pixelSize: 11
            font.weight: 400
            font.letterSpacing: Theme.hasArabicScript(text) ? 0 : 0.03
            color: field.secondaryValue ? (Theme.dark ? "#e2e1e1" : "#2c2c2c") : (Theme.dark ? "#ffffff" : "#000000")
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            text: field.value
            wrapMode: field.wrap ? Text.Wrap : Text.NoWrap
            maximumLineCount: field.wrap ? 2 : 1
            elide: Text.ElideMiddle
        }
        MouseArea {
            anchors.fill: valLbl
            cursorShape: field.copyUrl.toString() !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton) {
                    fieldMenu.valueText = field.value;
                    fieldMenu.pathUrl = field.copyUrl;
                    fieldMenu.open();
                } else if (field.copyUrl.toString() !== "") {
                    FileOps.copyPathnames([field.copyUrl]);
                }
            }
        }
    }

    // macOS 26 Get Info checkbox (Stationery pad, Locked).
    component CheckRow: Item {
        id: chk
        property string text
        property bool checked: false
        signal toggled()
        width: parent ? parent.width : 0
        height: 20
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 55
            y: 0
            width: 14
            height: 14
            radius: 4
            color: chk.checked ? Theme.accent.bg : (Theme.dark ? "#3f3d3b" : "#ebebeb")
            Canvas {
                visible: chk.checked
                anchors.fill: parent
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = "#ffffff";
                    c.lineWidth = 1.6;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(3.4, 7.2);
                    c.lineTo(6.0, 9.8);
                    c.lineTo(10.7, 4.3);
                    c.stroke();
                }
            }
        }
        Label {
            anchors.left: parent.left
            anchors.leftMargin: 73
            anchors.right: parent.right
            anchors.rightMargin: 10
            y: 0
            height: 14
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: 11
            font.weight: 400
            color: Theme.dark ? "#e2e1e1" : "#2c2c2c"
            text: chk.text
        }
        TapHandler { onTapped: chk.toggled() }
    }

    // A box a field is edited in.
    component Box: Rectangle {
        property bool focused: false
        anchors.left: parent ? parent.left : undefined
        anchors.right: parent ? parent.right : undefined
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        radius: 5
        color: Theme.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: focused ? "transparent" : Finder.infoRule
        Rectangle {
            visible: parent.focused
            anchors.fill: parent
            anchors.margins: -2.5
            radius: parent.radius + 2.5
            color: "transparent"
            border.width: 2.5
            border.color: Finder.focusRing
        }
    }

    Rectangle {
        id: frame
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        radius: Finder.infoRadius
        color: Finder.infoPage
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: Theme.dark ? "#9a9a9a" : "#444444"

        // The title bar: elevated macOS 26 Dark bar (#32302d) / white Light bar,
        // traffic lights, item icon, and bold title.
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            y: 0
            height: win.titleBar
            topLeftRadius: Finder.infoRadius
            topRightRadius: Finder.infoRadius
            color: Finder.infoTitleBar
            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }
            TrafficLights {
                anchors.left: parent.left
                anchors.leftMargin: 9
                y: 9
                window: win
            }
            Row {
                id: titleRow
                anchors.left: parent.left
                anchors.leftMargin: 84
                anchors.right: parent.right
                anchors.rightMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                FileIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    size: 14
                    kind: info.isDir ? "folder" : info.preview === "image" ? "image" : "document"
                    tint: info.tint
                }
                Label {
                    id: titleText
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, parent.width - 14 - 4 - (titleChevron.visible ? 13 : 0))
                    elide: Text.ElideMiddle
                    font.pixelSize: 13
                    font.weight: 700
                    text: win.title
                    color: win.looksActive ? (Theme.dark ? "#a7a5a3" : "#565656") : Theme.color.label.secondary
                }
                Glyph {
                    id: titleChevron
                    visible: info.url.toString().startsWith("file://")
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevronDown"
                    size: 10
                    color: win.looksActive ? (Theme.dark ? "#8b8988" : "#9c9c9c") : Theme.color.label.tertiary
                }
            }
            MouseArea {
                anchors.fill: titleRow
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                enabled: info.url.toString().startsWith("file://")
                onClicked: (mouse) => {
                    if (mouse.button === Qt.RightButton || (mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) || mouse.x >= titleChevron.x - 4)
                        titlePathMenu.open();
                }
            }
            Platform.Menu {
                id: titlePathMenu
                onAboutToShow: win.menusOpen += 1
                onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
                readonly property var pathEntries: {
                    const s = info.url.toString();
                    if (!s.startsWith("file://"))
                        return [];
                    let p = "";
                    try { p = decodeURIComponent(s.slice(7)); } catch (e) { p = s.slice(7); }
                    if (p === "" || p === "/")
                        return [{ label: "/", url: "file:///" }];
                    const parts = p.split("/").filter(x => x.length > 0);
                    const out = [];
                    for (let i = parts.length - 1; i >= 0; --i) {
                        const segs = parts.slice(0, i + 1).map(seg => encodeURIComponent(seg)).join("/");
                        out.push({ label: parts[i], url: "file:///" + segs });
                    }
                    out.push({ label: "/", url: "file:///" });
                    return out;
                }
                Instantiator {
                    model: titlePathMenu.pathEntries
                    delegate: Platform.MenuItem {
                        required property var modelData
                        required property int index
                        text: String(modelData.label ?? "").replace(/&/g, "&&")
                        enabled: index > 0
                        onTriggered: App.openWindow(modelData.url)
                    }
                    onObjectAdded: (index, object) => titlePathMenu.insertItem(index, object)
                    onObjectRemoved: (index, object) => titlePathMenu.removeItem(object)
                }
            }
            Rectangle {
                y: win.titleBar
                width: parent.width
                height: 0.5
                color: Finder.infoBarHairline
            }
        }

        Flickable {
            y: win.titleBar
            width: parent.width
            height: parent.height - y
            contentHeight: sections.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: sections
                width: parent.width

                // Its icon, name and size, when it last changed, and its tags.
                Item {
                    width: parent.width
                    height: 119.5 - win.titleBar
                    FileIcon {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        y: 43 - win.titleBar
                        size: 32
                        kind: info.isDir ? "folder" : info.preview === "image" ? "image" : "document"
                        badge: info.badge
                        tint: info.tint
                    }
                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: 49.5
                        anchors.right: sizeLabel.left
                        anchors.rightMargin: 8
                        y: 54 - win.titleBar - baselineOffset
                        horizontalAlignment: Text.AlignLeft
                        font.pixelSize: 13
                        font.weight: 700
                        color: Theme.dark ? "#ffffff" : "#000000"
                        text: info.name
                        elide: Text.ElideMiddle
                    }
                    Label {
                        id: sizeLabel
                        anchors.right: parent.right
                        anchors.rightMargin: 6.5
                        y: 54 - win.titleBar - baselineOffset
                        font.pixelSize: 13
                        font.weight: 500
                        color: Theme.dark ? "#ffffff" : "#000000"
                        text: info.size
                    }
                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: 50
                        anchors.right: parent.right
                        anchors.rightMargin: 9
                        y: 71 - win.titleBar - baselineOffset
                        horizontalAlignment: Text.AlignLeft
                        font.pixelSize: 11
                        font.weight: 400
                        text: qsTr("Modified: %1").arg(info.modifiedShort !== undefined && info.modifiedShort !== "" ? info.modifiedShort : info.modified)
                        color: Theme.dark ? "#a6a5a5" : "#8b8b8b"
                        elide: Text.ElideRight
                    }
                    // Its tags, a token each, then a field for another (top-aligned placeholder like macOS 26).
                    TagField {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 4
                        anchors.rightMargin: 4
                        y: 83 - win.titleBar
                        height: 33
                        inset: 1.5
                        boxRadius: 0
                        ruleColor: Theme.dark ? "#3a3a3a" : "#e8e8e8"
                        placeholderColor: Theme.dark ? "#a6a5a5" : "#8b8b8b"
                        textTop: 2.5
                        placeholderSize: 12
                        item: info
                    }
                }

                InfoSection {
                    id: generalSection
                    title: qsTr("General:")
                    bottomPad: 7.5
                    width: parent.width
                    readonly property url originalUrl: FileOps.aliasTarget(info.url)
                    readonly property string originalPath: {
                        const s = originalUrl.toString();
                        if (!s.startsWith("file://"))
                            return "";
                        try { return decodeURIComponent(s.slice(7)); } catch (e) { return s.slice(7); }
                    }
                    Repeater {
                        model: [[qsTr("Kind:"), info.kind, "", "kind"], [qsTr("Size:"), info.sizeDetail, "", "size"], [qsTr("Where:"), info.where, info.url, "where"],
                                [qsTr("Original:"), generalSection.originalPath, generalSection.originalUrl, "original"],
                                [qsTr("Created:"), info.created, "", "created"], [qsTr("Modified:"), info.modified, "", "modified"]].filter(row => row[1] !== "" && row[1] !== undefined)
                        Field {
                            required property var modelData
                            label: modelData[0]
                            value: modelData[1]
                            secondaryValue: modelData[3] === "size"
                            wrap: modelData[3] === "where" || modelData[3] === "original"
                            copyUrl: modelData[2]
                        }
                    }
                    Item { width: 1; height: 13.5 }
                    CheckRow {
                        visible: !info.isDir
                        text: qsTr("Stationery pad")
                        checked: info.stationery
                        onToggled: info.stationery = !info.stationery
                    }
                    CheckRow {
                        height: 14
                        text: qsTr("Locked")
                        checked: info.locked
                        onToggled: info.locked = !info.locked
                    }
                }

                InfoSection {
                    title: qsTr("More Info:")
                    open: false
                    width: parent.width
                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        horizontalAlignment: Text.AlignLeft
                        height: 14
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: 11
                        text: qsTr("Last opened: %1").arg(info.opened)
                    }
                }

                InfoSection {
                    title: qsTr("Name & Extension:")
                    open: false
                    width: parent.width
                    Box {
                        height: 22
                        focused: nameInput.activeFocus
                        TextInput {
                            id: nameInput
                            anchors.fill: parent
                            anchors.leftMargin: 6
                            anchors.rightMargin: 6
                            horizontalAlignment: TextInput.AlignLeft
                            verticalAlignment: TextInput.AlignVCenter
                            clip: true
                            readOnly: !info.url.toString().startsWith("file:")
                            text: info.name
                            font.family: Theme.uiFont
                            font.pixelSize: 13
                            color: Theme.color.label.primary
                            selectionColor: Theme.textHighlight
                            selectedTextColor: Theme.color.label.primary
                            selectByMouse: true
                            renderType: Text.NativeRendering
                            onEditingFinished: win.rename(text)
                            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                                text = info.name;
                                focus = false;
                            }
                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.RightButton
                                onPressed: (mouse) => {
                                    mouse.accepted = true;
                                    inputMenu.field = nameInput;
                                    inputMenu.open();
                                }
                            }
                        }
                    }
                    Item { width: 1; height: 6; visible: !info.isDir && info.url.toString().startsWith("file:") }
                    CheckRow {
                        visible: !info.isDir && info.url.toString().startsWith("file:")
                        enabled: !Prefs.showAllExtensions
                        opacity: enabled ? 1.0 : 0.45
                        height: 16
                        text: qsTr("Hide extension")
                        checked: info.hideExtension
                        onToggled: if (enabled) info.hideExtension = !info.hideExtension
                    }
                }

                InfoSection {
                    title: qsTr("Comments:")
                    open: false
                    width: parent.width
                    Box {
                        height: 52
                        focused: comments.activeFocus
                        TextEdit {
                            id: comments
                            anchors.fill: parent
                            anchors.margins: 5
                            horizontalAlignment: TextEdit.AlignLeft
                            clip: true
                            text: info.comment
                            wrapMode: TextEdit.Wrap
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            color: Theme.color.label.primary
                            selectionColor: Theme.textHighlight
                            selectedTextColor: Theme.color.label.primary
                            selectByMouse: true
                            renderType: Text.NativeRendering
                            onActiveFocusChanged: if (!activeFocus && text !== info.comment) info.comment = text
                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.RightButton
                                onPressed: (mouse) => {
                                    mouse.accepted = true;
                                    inputMenu.field = comments;
                                    inputMenu.open();
                                }
                            }
                        }
                    }
                }

                InfoSection {
                    id: openWithSection
                    visible: !info.isDir && info.appName !== ""
                    title: qsTr("Open with:")
                    open: false
                    width: parent.width
                    property string pickedAppId: ""
                    property bool appliedFlash: false
                    readonly property var shownApp: {
                        const list = info.openWithApps ?? [];
                        const target = pickedAppId !== "" ? pickedAppId : info.appId;
                        return list.find(a => a.id === target) ?? { id: info.appId, name: info.appName, icon: info.appIcon };
                    }
                    Timer {
                        id: appAppliedTimer
                        interval: 1400
                        onTriggered: openWithSection.appliedFlash = false
                    }
                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        height: 22
                        radius: 5
                        color: openWithMa.pressed ? (Theme.dark ? "#3d3c3a" : "#e5e5e5") : (Theme.dark ? "#333230" : "#ffffff")
                        border.width: 0.5
                        border.color: Finder.infoRule
                        Row {
                            anchors { left: parent.left; leftMargin: 6; right: parent.right; rightMargin: 22; verticalCenter: parent.verticalCenter }
                            spacing: 5
                            Image {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 15
                                height: 15
                                source: openWithSection.shownApp.icon ? ("image://icon/" + openWithSection.shownApp.icon) : ""
                                sourceSize: Qt.size(30, 30)
                            }
                            Label {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 20
                                horizontalAlignment: Text.AlignLeft
                                elide: Text.ElideRight
                                font.pixelSize: 11
                                text: openWithSection.shownApp.id === info.appId ? qsTr("%1 (default)").arg(openWithSection.shownApp.name) : openWithSection.shownApp.name
                            }
                        }
                        Glyph {
                            anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                            name: "chevronDown"
                            size: 10
                            color: Theme.color.label.secondary
                        }
                        MouseArea {
                            id: openWithMa
                            anchors.fill: parent
                            enabled: (info.openWithApps ?? []).length > 0
                            cursorShape: Qt.PointingHandCursor
                            onClicked: openWithMenu.open()
                        }
                    }
                    Item { width: 1; height: 6; visible: (info.openWithApps ?? []).length > 1 }
                    Label {
                        visible: (info.openWithApps ?? []).length > 1
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        horizontalAlignment: Text.AlignLeft
                        font.pixelSize: 10
                        color: Theme.color.label.secondary
                        wrapMode: Text.WordWrap
                        text: qsTr("Use this application to open all documents like this one.")
                    }
                    Item { width: 1; height: 5; visible: (info.openWithApps ?? []).length > 1 }
                    Rectangle {
                        visible: (info.openWithApps ?? []).length > 1
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.max(88, changeAllLbl.implicitWidth + 20)
                        height: 20
                        radius: 5
                        color: changeAllMa.pressed ? (Theme.dark ? "#494846" : "#dedede") : (Theme.dark ? "#3a3937" : "#f0f0f0")
                        border.width: 0.5
                        border.color: Finder.infoRule
                        opacity: openWithSection.pickedAppId !== "" && openWithSection.pickedAppId !== info.appId ? 1.0 : 0.65
                        Label {
                            id: changeAllLbl
                            anchors.centerIn: parent
                            font.pixelSize: 11
                            font.weight: 500
                            text: openWithSection.appliedFlash ? qsTr("Updated") : qsTr("Change All…")
                        }
                        MouseArea {
                            id: changeAllMa
                            anchors.fill: parent
                            enabled: openWithSection.pickedAppId !== "" && openWithSection.pickedAppId !== info.appId
                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: {
                                if (info.setDefaultApp(openWithSection.pickedAppId)) {
                                    openWithSection.pickedAppId = "";
                                    openWithSection.appliedFlash = true;
                                    appAppliedTimer.restart();
                                }
                            }
                        }
                    }
                    Platform.Menu {
                        id: openWithMenu
                        onAboutToShow: win.menusOpen += 1
                        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
                        Instantiator {
                            model: info.openWithApps ?? []
                            delegate: Platform.MenuItem {
                                required property var modelData
                                text: modelData.id === info.appId ? qsTr("%1 (default)").arg(String(modelData.name ?? "").replace(/&/g, "&&")) : String(modelData.name ?? "").replace(/&/g, "&&")
                                checkable: true
                                checked: openWithSection.shownApp.id === modelData.id
                                onTriggered: openWithSection.pickedAppId = modelData.id
                            }
                            onObjectAdded: (index, object) => openWithMenu.insertItem(index, object)
                            onObjectRemoved: (index, object) => openWithMenu.removeItem(object)
                        }
                    }
                }

                InfoSection {
                    title: qsTr("Preview:")
                    topPad: 6
                    bottomPad: 7
                    width: parent.width
                    Item {
                        width: parent.width
                        height: info.preview === "image" ? picture.height : info.preview === "text" ? 480 : 128
                        Rectangle {
                            id: picMask
                            visible: false
                            layer.enabled: true
                            anchors.fill: picture
                            radius: 7
                            color: "black"
                        }
                        Image {
                            id: picture
                            visible: info.preview === "image"
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.leftMargin: 16
                            anchors.rightMargin: 16
                            height: info.pictureSize.width > 0 ? Math.min(480, width * info.pictureSize.height / info.pictureSize.width) : 0
                            source: visible ? (info.thumb !== "" ? info.thumb : info.fileUrl) : ""
                            asynchronous: true
                            fillMode: Image.PreserveAspectFit
                            sourceSize: Qt.size(Math.ceil(width * Screen.devicePixelRatio), Math.ceil(height * Screen.devicePixelRatio))
                            smooth: true
                            mipmap: true
                            layer.enabled: true
                            layer.effect: MultiEffect {
                                maskEnabled: true
                                maskSource: picMask
                                maskThresholdMin: 0.5
                                maskSpreadAtMin: 1.0
                            }
                        }
                        // Text, on a page of a letter's shape.
                        Rectangle {
                            visible: info.preview === "text"
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.leftMargin: 16.5
                            anchors.rightMargin: 16.5
                            height: parent.height
                            radius: 6
                            color: Theme.dark ? "#1e1e1e" : "#ffffff"
                            border.width: 1
                            border.color: Theme.dark ? "#3a3a3a" : Finder.infoRule
                            clip: true
                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 8
                                anchors.right: parent.right
                                anchors.rightMargin: 16
                                topPadding: 3
                                text: visible ? info.text.slice(0, 8000) : ""
                                textFormat: Text.PlainText
                                wrapMode: Text.Wrap
                                font.family: Theme.monoFont
                                font.pixelSize: 11
                                font.weight: 400
                                font.variableAxes: ({ "opsz": 11 })
                                lineHeightMode: Text.FixedHeight
                                lineHeight: 14
                                color: Theme.dark ? "#ffffff" : "#000000"
                                renderType: Text.NativeRendering
                            }
                            Rectangle {
                                anchors { right: parent.right; rightMargin: 3; top: parent.top; topMargin: 4; bottom: parent.bottom; bottomMargin: 4 }
                                width: 9
                                radius: 4.5
                                color: Theme.dark ? "#2c2a29" : "#f5f5f5"
                            }
                        }
                        FileIcon {
                            visible: info.preview === "generic"
                            anchors.horizontalCenter: parent.horizontalCenter
                            size: 128
                            kind: info.isDir ? "folder" : "document"
                            badge: info.badge
                            tint: info.tint
                        }
                    }
                }

                InfoSection {
                    title: qsTr("Sharing & Permissions:")
                    open: false
                    width: parent.width
                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        height: 18
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: 11
                        text: info.access + ":"
                    }
                    Box {
                        height: 18 * (1 + info.permissions.length) + 2
                        color: "transparent"
                        Column {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.leftMargin: 1
                            anchors.rightMargin: 1
                            y: 1
                            Repeater {
                                model: [{ name: qsTr("Name"), privilege: qsTr("Privilege"), head: true }].concat(info.permissions)
                                Rectangle {
                                    required property var modelData
                                    required property int index
                                    width: parent.width
                                    height: 18
                                    color: index % 2 === 0 ? "transparent" : Finder.stripe
                                    Label {
                                        anchors.left: parent.left
                                        anchors.leftMargin: 8
                                        width: Math.max(0, Math.round(parent.width * 0.58) - 14)
                                        horizontalAlignment: Text.AlignLeft
                                        elide: Text.ElideRight
                                        anchors.verticalCenter: parent.verticalCenter
                                        font.pixelSize: 11
                                        text: parent.modelData.name
                                        color: parent.modelData.head ? Theme.color.label.secondary : Theme.color.label.primary
                                    }
                                    Label {
                                        anchors.left: parent.left
                                        anchors.leftMargin: Math.round(parent.width * 0.58)
                                        anchors.right: parent.right
                                        anchors.rightMargin: info.canChangePermissions && !parent.modelData.head ? 16 : 6
                                        horizontalAlignment: Text.AlignLeft
                                        anchors.verticalCenter: parent.verticalCenter
                                        elide: Text.ElideRight
                                        font.pixelSize: 11
                                        text: parent.modelData.privilegeLabel || parent.modelData.privilege
                                        color: parent.modelData.head ? Theme.color.label.secondary : Theme.color.label.primary
                                    }
                                    Glyph {
                                        visible: info.canChangePermissions && !parent.modelData.head
                                        anchors { right: parent.right; rightMargin: 5; verticalCenter: parent.verticalCenter }
                                        name: "chevronDown"
                                        size: 9
                                        color: Theme.color.label.tertiary
                                    }
                                    MouseArea {
                                        visible: info.canChangePermissions && !parent.modelData.head
                                        anchors.left: parent.left
                                        anchors.leftMargin: Math.round(parent.width * 0.54)
                                        anchors.right: parent.right
                                        height: parent.height
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            permMenu.who = parent.modelData.who;
                                            permMenu.currentPriv = parent.modelData.privilege;
                                            permMenu.open();
                                        }
                                    }
                                }
                            }
                        }
                    }
                    Platform.Menu {
                        id: permMenu
                        property int who: 0
                        property string currentPriv: ""
                        onAboutToShow: win.menusOpen += 1
                        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
                        Platform.MenuItem { text: qsTr("Read && Write"); checkable: true; checked: permMenu.currentPriv === "Read & Write"; onTriggered: info.setPrivilege(permMenu.who, "Read & Write") }
                        Platform.MenuItem { text: qsTr("Read only"); checkable: true; checked: permMenu.currentPriv === "Read only"; onTriggered: info.setPrivilege(permMenu.who, "Read only") }
                        Platform.MenuItem { visible: info.isDir; text: qsTr("Write only (Drop Box)"); checkable: true; checked: permMenu.currentPriv === "Write only (Drop Box)"; onTriggered: info.setPrivilege(permMenu.who, "Write only (Drop Box)") }
                        Platform.MenuItem { visible: permMenu.who !== 0; text: qsTr("No Access"); checkable: true; checked: permMenu.currentPriv === "No Access"; onTriggered: info.setPrivilege(permMenu.who, "No Access") }
                    }
                    // macOS Finder Get Info action menu for folders: "Apply to enclosed items…"
                    Item {
                        visible: info.isDir && info.canChangePermissions
                        width: parent.width
                        height: 26
                        Rectangle {
                            id: applyActionBtn
                            objectName: "applyActionBtn"
                            anchors.left: parent.left
                            anchors.leftMargin: 12
                            y: 4
                            width: 34
                            height: 20
                            radius: 5
                            color: applyActionMa.pressed ? (Theme.dark ? "#494846" : "#dedede") : (Theme.dark ? "#3a3937" : "#f0f0f0")
                            border.width: 0.5
                            border.color: Finder.infoRule
                            Row {
                                anchors.centerIn: parent
                                spacing: 3
                                Glyph { name: "gear"; size: 11; color: Theme.color.label.primary; anchors.verticalCenter: parent.verticalCenter }
                                Glyph { name: "chevronDown"; size: 8; color: Theme.color.label.secondary; anchors.verticalCenter: parent.verticalCenter }
                            }
                            MouseArea {
                                id: applyActionMa
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: applyActionMenu.open()
                            }
                        }
                        Platform.Menu {
                            id: applyActionMenu
                            objectName: "applyActionMenu"
                            onAboutToShow: win.menusOpen += 1
                            onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
                            Platform.MenuItem {
                                objectName: "applyToEnclosedMenuItem"
                                text: qsTr("Apply to enclosed items…")
                                enabled: info.isDir && info.canChangePermissions && !info.applyingPrivileges
                                onTriggered: win.applyConfirmOpen = true
                            }
                        }
                    }
                    Item { width: 1; height: 4 }
                }
            }
        }

        // Confirmation sheet before recursively changing enclosed item permissions.
        Rectangle {
            id: applyConfirmOverlay
            objectName: "applyConfirmOverlay"
            visible: win.applyConfirmOpen
            anchors.fill: parent
            radius: Finder.infoRadius
            color: Qt.alpha("#000000", Theme.dark ? 0.42 : 0.22)
            z: 20
            MouseArea { anchors.fill: parent } // modal scrim (outside click does nothing)
            Rectangle {
                anchors.centerIn: parent
                width: parent.width - 24
                height: confirmCol.implicitHeight + 24
                radius: 12
                color: Theme.dark ? "#2c2a29" : "#f6f6f6"
                border.width: 1
                border.color: Theme.dark ? "#4a4846" : "#d8d8d8"
                Column {
                    id: confirmCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    y: 12
                    spacing: 10
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                        wrapMode: Text.WordWrap
                        font.pixelSize: 12
                        font.weight: 600
                        text: qsTr("Are you sure you want to change the permissions of all items enclosed in “%1”?").arg(info.name)
                    }
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                        wrapMode: Text.WordWrap
                        font.pixelSize: 11
                        color: Theme.color.label.secondary
                        text: qsTr("This action can’t be undone.")
                    }
                    Row {
                        anchors.right: parent.right
                        spacing: 8
                        PushButton {
                            objectName: "applyCancelBtn"
                            text: qsTr("Cancel")
                            onClicked: win.applyConfirmOpen = false
                        }
                        PushButton {
                            objectName: "applyOkBtn"
                            text: qsTr("OK")
                            primary: true
                            onClicked: {
                                win.applyConfirmOpen = false;
                                info.applyToEnclosed();
                            }
                        }
                    }
                }
            }
        }

        // Error sheet shown when one or more enclosed items could not be changed.
        Rectangle {
            id: applyErrorOverlay
            objectName: "applyErrorOverlay"
            visible: win.applyErrorOpen
            anchors.fill: parent
            radius: Finder.infoRadius
            color: Qt.alpha("#000000", Theme.dark ? 0.42 : 0.22)
            z: 25
            MouseArea { anchors.fill: parent }
            Rectangle {
                anchors.centerIn: parent
                width: parent.width - 24
                height: errCol.implicitHeight + 24
                radius: 12
                color: Theme.dark ? "#2c2a29" : "#f6f6f6"
                border.width: 1
                border.color: Theme.dark ? "#4a4846" : "#d8d8d8"
                Column {
                    id: errCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    y: 12
                    spacing: 10
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                        wrapMode: Text.WordWrap
                        font.pixelSize: 12
                        font.weight: 600
                        text: qsTr("Some permissions couldn’t be applied.")
                    }
                    Label {
                        objectName: "applyErrorDetail"
                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                        wrapMode: Text.WordWrap
                        font.pixelSize: 11
                        color: Theme.color.label.secondary
                        text: win.applyErrorText
                    }
                    Row {
                        anchors.right: parent.right
                        PushButton {
                            objectName: "applyErrorOkBtn"
                            text: qsTr("OK")
                            primary: true
                            onClicked: win.applyErrorOpen = false
                        }
                    }
                }
            }
        }
    }

    property bool applyConfirmOpen: false
    property bool applyErrorOpen: false
    property string applyErrorText: ""

    // macOS Finder InfoWindowApplyToWindow (424×60) shown while applying permissions to enclosed items.
    Window {
        id: applyPrivsWindow
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        transientParent: win
        modality: Qt.WindowModal
        flags: Qt.Sheet | Qt.FramelessWindowHint
        visible: info.applyingPrivileges
        width: applyPrivsSheet.implicitWidth
        height: applyPrivsSheet.implicitHeight
        color: "transparent"
        InfoWindowApplyPrivilegesSheet {
            id: applyPrivsSheet
            dark: Theme.dark
            statusText: qsTr("Applying privileges to “%1”").arg(info.name)
            progress: info.applyProgress
            onCancelClicked: info.cancelApplyToEnclosed()
        }
    }
}
