import QtCore
import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Files

// Go ▸ Go to Folder… (⇧⌘G), pixel-matched live to macOS 27.3 Golden Gate
// Finder's floating path sheet: 460×183 pt, radius 16, #2d2b28 Dark / #ffffff Light
// path input with circular × clear button, "Go to:" header, and live accent
// breadcrumb pill showing the resolved segments with the target bolded.
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property var finder
    property string lastPath: ""
    property string canonicalPath: ""
    property var recentPaths: []
    property int selectedRow: 0

    Settings {
        id: gotoKept
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/files.conf"
        category: "goto"
        property string recentsJson: "[]"
    }
    Component.onCompleted: {
        try {
            const parsed = JSON.parse(gotoKept.recentsJson || "[]");
            if (Array.isArray(parsed))
                recentPaths = parsed.filter(x => typeof x === "string" && x.length > 0).slice(0, 8);
        } catch (_) {}
    }
    function noteRecent(raw) {
        if (!raw) return;
        const next = [raw].concat(recentPaths.filter(x => x !== raw)).slice(0, 8);
        recentPaths = next;
        gotoKept.recentsJson = JSON.stringify(next);
    }
    readonly property var recentVisible: {
        const cur = input.text.trim();
        return recentPaths.filter(p => p !== cur).slice(0, 3);
    }

    function safeDecode(s) {
        try { return decodeURIComponent(s); } catch (e) { return s; }
    }

    readonly property string homeDir: {
        const s = Places.place("home").toString();
        return s.startsWith("file://") ? safeDecode(s.slice(7)).replace(/\/+$/, "") : "/home";
    }

    function expand(raw) {
        const t = (raw ?? "").trim();
        if (t === "" || t === "~")
            return homeDir;
        if (t.startsWith("~/"))
            return homeDir + t.slice(1);
        if (t.startsWith("/"))
            return t;
        const cur = finder.url.toString();
        const base = cur.startsWith("file://") ? safeDecode(cur.slice(7)).replace(/\/+$/, "") : homeDir;
        return base + "/" + t;
    }

    readonly property string resolvedPath: {
        const full = expand(input.text);
        return full.length > 1 ? full.replace(/\/+$/, "") : full;
    }

    readonly property var segments: {
        const p = canonicalPath !== "" ? canonicalPath : resolvedPath;
        if (p === "/")
            return ["/"];
        return p.split("/").filter(s => s.length > 0);
    }

    function open(initialText, selectAllText) {
        if (initialText !== undefined) {
            input.text = initialText;
        } else if (lastPath !== "") {
            input.text = lastPath;
        } else {
            const cur = finder.url.toString();
            let p = cur.startsWith("file://") ? safeDecode(cur.slice(7)) : homeDir;
            if (p === homeDir)
                p = "~";
            else if (p.startsWith(homeDir + "/"))
                p = "~" + p.slice(homeDir.length);
            input.text = p;
        }
        visible = true;
        selectedRow = 0;
        input.forceActiveFocus();
        if (selectAllText === false) {
            input.deselect();
            input.cursorPosition = input.text.length;
        } else {
            input.selectAll();
        }
    }

    function dismiss() {
        visible = false;
        finder.panelFocus();
    }

    function submitPath(rawPath) {
        const raw = (rawPath ?? "").trim();
        if (raw === "") {
            dismiss();
            return;
        }
        const full = expand(raw);
        const targetPath = full.length > 1 ? full.replace(/\/+$/, "") : full;
        const encoded = "file://" + targetPath.split("/").map(encodeURIComponent).join("/");
        const targetUrl = Qt.url(encoded);
        lastPath = raw;
        noteRecent(raw);
        visible = false;
        finder.go(targetUrl);
        finder.panelFocus();
    }

    function submit() {
        const hasPrimary = input.text.trim().length > 0;
        if (selectedRow > 0) {
            const idx = hasPrimary ? selectedRow - 1 : selectedRow - 1;
            if (idx >= 0 && idx < recentVisible.length) {
                submitPath(recentVisible[idx]);
                return;
            }
        }
        submitPath(input.text);
    }

    visible: false

    // Clicking outside the floating card dismisses it, over macOS 26's soft window dim.
    Rectangle {
        anchors.fill: parent
        radius: Finder.windowRadius
        color: Theme.dark ? "#2e000000" : "#22000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.min(102, Math.max(44, Math.round((parent.height - height) * 0.41)))
        width: 460
        height: 183
        radius: 16
        color: Theme.dark ? "#2d2b28" : "#ffffff"
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: Theme.dark ? "#8e8c8a" : "#707070"
        clip: true
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.52 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        // Absorb clicks on the card itself.
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // Top 35.5 pt path input header (34.5 pt warm fill + 1 pt divider at y=34.5).
        Rectangle {
            id: topBar
            anchors.left: parent.left
            anchors.right: parent.right
            y: 0
            height: 35.5
            topLeftRadius: 16
            topRightRadius: 16
            color: Theme.dark ? "#292623" : "#ffffff"

            TextInput {
                id: input
                anchors.left: parent.left
                anchors.leftMargin: 15.5
                anchors.right: parent.right
                anchors.rightMargin: 36
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                font.family: Theme.uiFont
                font.pixelSize: 15
                font.weight: 400
                font.variableAxes: Theme.axesFor(15)
                color: Theme.dark ? "#e9e9e8" : "#202020"
                selectionColor: Theme.textHighlight
                selectedTextColor: Theme.dark ? "#e9e9e8" : "#202020"
                clip: true
                selectByMouse: true
                renderType: Text.NativeRendering
                onTextChanged: sheet.selectedRow = 0
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                Keys.onUpPressed: {
                    const maxRow = sheet.recentVisible.length;
                    if (maxRow > 0)
                        sheet.selectedRow = sheet.selectedRow > 0 ? sheet.selectedRow - 1 : maxRow;
                }
                Keys.onDownPressed: {
                    const maxRow = sheet.recentVisible.length;
                    if (maxRow > 0)
                        sheet.selectedRow = sheet.selectedRow < maxRow ? sheet.selectedRow + 1 : 0;
                }
                Keys.onPressed: event => {
                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                        sheet.dismiss();
                        event.accepted = true;
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            mouse.accepted = true;
                            input.forceActiveFocus();
                            gotoCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: gotoCtxMenu
                    onAboutToShow: if (sheet.finder && sheet.finder.menusOpen !== undefined) sheet.finder.menusOpen++
                    onAboutToHide: if (sheet.finder && sheet.finder.menusOpen !== undefined) sheet.finder.menusOpen = Math.max(0, sheet.finder.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: input.canUndo; onTriggered: input.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: input.canRedo; onTriggered: input.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: input.selectedText.length > 0; onTriggered: input.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: input.selectedText.length > 0; onTriggered: input.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: input.canPaste; onTriggered: input.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: input.text.length > 0; onTriggered: input.selectAll() }
                    Platform.MenuItem { text: qsTr("Clear"); enabled: input.text.length > 0; onTriggered: input.text = "" }
                }
            }

            Label {
                visible: input.text.length === 0
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Go to Folder")
                font.pixelSize: 15
                color: Theme.color.label.tertiary
            }

            // Circular × clear button.
            Rectangle {
                visible: input.text.length > 0
                anchors.right: parent.right
                anchors.rightMargin: 17
                anchors.verticalCenter: parent.verticalCenter
                width: 14
                height: 14
                radius: 7
                color: Theme.dark ? "#a6a5a4" : "#8b8b8b"
                opacity: clearArea.pressed ? 0.7 : 1
                Glyph {
                    anchors.centerIn: parent
                    name: "close"
                    size: 12.2
                    color: Theme.dark ? "#292623" : "#ffffff"
                }
                MouseArea {
                    id: clearArea
                    anchors.fill: parent
                    anchors.margins: -4
                    onClicked: {
                        input.text = "";
                        input.forceActiveFocus();
                    }
                }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 1
                color: Theme.increaseContrast
                    ? (Theme.dark ? "#7a7878" : "#8c8c8c")
                    : (Theme.dark ? "#474643" : "#e8e8e8")
            }
        }

        // "Go to:" section label.
        Label {
            anchors.left: parent.left
            anchors.leftMargin: 18
            y: 49.5
            text: qsTr("Go to:")
            font.pixelSize: 12
            font.weight: 600
            color: Theme.dark ? "#686765" : "#c5c5c5"
        }

        // Highlighted live breadcrumb pill.
        Rectangle {
            visible: input.text.trim().length > 0
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 10
            y: 68
            height: 22
            radius: 8
            color: sheet.selectedRow === 0 ? Finder.listSelection : "transparent"
            clip: true

            Row {
                id: crumbRow
                anchors.left: parent.left
                anchors.leftMargin: 7.5
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Repeater {
                    model: sheet.segments
                    Row {
                        required property string modelData
                        required property int index
                        readonly property bool isLast: index === sheet.segments.length - 1
                        spacing: 4
                        Item {
                            visible: index > 0
                            width: 8
                            height: 12
                            anchors.verticalCenter: parent.verticalCenter
                            Glyph {
                                anchors.centerIn: parent
                                anchors.horizontalCenterOffset: 1.5
                                anchors.verticalCenterOffset: 0.5
                                name: "pathSeparator"
                                size: 9.5
                                color: sheet.selectedRow === 0 ? "#ffffff" : Theme.color.label.secondary
                            }
                        }
                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: 0.5
                            text: modelData
                            font.pixelSize: 13
                            font.weight: isLast ? 700 : 450
                            color: sheet.selectedRow === 0 ? "#ffffff" : Theme.color.label.primary
                        }
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: sheet.submitPath(input.text)
            }
        }

        // Recent Go-to folders (up to 3 rows, shown only once history exists).
        Column {
            visible: sheet.recentVisible.length > 0
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 10
            y: input.text.trim().length > 0 ? 96 : 68
            spacing: 2

            Repeater {
                model: sheet.recentVisible
                Rectangle {
                    id: recRow
                    required property string modelData
                    required property int index
                    readonly property bool sel: sheet.selectedRow === index + 1
                    width: parent.width
                    height: 22
                    radius: 7
                    color: sel ? Finder.listSelection : (recMa.containsMouse ? (Theme.dark ? "#1affffff" : "#10000000") : "transparent")

                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: 9
                        anchors.right: parent.right
                        anchors.rightMargin: 9
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideMiddle
                        text: recRow.modelData
                        font.pixelSize: 12
                        color: recRow.sel ? "#ffffff" : Theme.color.label.primary
                    }
                    MouseArea {
                        id: recMa
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: sheet.submitPath(recRow.modelData)
                    }
                }
            }
        }
    }

    FocusTrap {
        target: card
        active: sheet.visible
        initialFocus: input
    }
}
