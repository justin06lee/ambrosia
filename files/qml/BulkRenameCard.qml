import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Files

// File ▸ Rename N Items…, pixel-matched to macOS 27.3 Golden Gate Finder's BulkRenameWindow
// (489 pt wide; Replace Text 132 pt, Add Text 103 pt, Format 161 pt):
// Replace Text (Find / Replace with), Add Text (text + after/before name), and
// Format (Name and Index / Counter / Date, Custom Format, Start numbers at,
// after/before name) with live "Example:" preview and real batch FileOps.rename.
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var finder: null
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool forceFocus: false
    property alias cardItem: card
    property string modeLabelOverride: ""
    property string exampleOverride: ""
    property alias findText: findInput.text
    property alias replaceText: replaceInput.text
    // Array of { url, name, isDir } for selected items.
    property var targets: []
    property string mode: "replace"        // "replace" | "add" | "format"
    property string addWhere: "after"      // "after" | "before"
    property string formatKind: "index"    // "index" | "counter" | "date"
    property string formatWhere: "after"   // "after" | "before"
    property string openPopup: ""          // "" | "mode" | "addWhere" | "formatKind" | "formatWhere"

    readonly property color ground: dark ? Theme.tintGround("#282727", 0.03, true) : "#ffffff"
    readonly property color fieldFill: dark ? "#191919" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#383636" : "#d9d9d9")
    readonly property color btnFace: dark ? "#3d3a39" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4746" : "#dcdcdc"
    readonly property color hairline: Theme.increaseContrast
        ? (dark ? "#7a7878" : "#8c8c8c")
        : (dark ? "#484646" : "#e5e5e5")
    readonly property color headInk: "#868686"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property int labelWeight: 400
    readonly property color focusRing: Theme.accentName === "blue" ? (dark ? "#286d9b" : "#97b7fb") : Qt.alpha(Theme.accent.bg, dark ? 0.55 : 0.42)

    readonly property int bodyHeight: mode === "replace" ? 67 : (mode === "add" ? 38 : 96)
    readonly property int cardHeight: 25 + bodyHeight + 40

    function splitName(raw, isDir) {
        if (isDir) return { stem: raw, ext: "" };
        const dot = raw.lastIndexOf(".");
        if (dot <= 0) return { stem: raw, ext: "" };
        return { stem: raw.slice(0, dot), ext: raw.slice(dot) };
    }

    function computeName(raw, isDir, idx) {
        const parts = splitName(raw, isDir);
        if (mode === "replace") {
            const f = findInput.text;
            if (!f) return raw;
            return raw.split(f).join(replaceInput.text);
        }
        if (mode === "add") {
            const t = addInput.text;
            if (!t) return raw;
            return addWhere === "before" ? (t + parts.stem + parts.ext) : (parts.stem + t + parts.ext);
        }
        const base = customInput.text;
        const startNum = parseInt(startInput.text, 10);
        const num = (isNaN(startNum) ? 1 : startNum) + idx;
        let suffix = "";
        if (formatKind === "index") suffix = String(num);
        else if (formatKind === "counter") suffix = String(num).padStart(5, "0");
        else {
            const d = new Date();
            const pad = n => String(n).padStart(2, "0");
            suffix = d.getFullYear() + "-" + pad(d.getMonth() + 1) + "-" + pad(d.getDate())
                + " at " + pad(d.getHours()) + "." + pad(d.getMinutes()) + "." + pad(d.getSeconds());
        }
        const combined = formatWhere === "before" ? (suffix + base) : (base + suffix);
        return combined + parts.ext;
    }

    readonly property string exampleText: {
        if (exampleOverride !== "") return exampleOverride;
        const sample = targets.length > 0 ? targets[0] : { name: "photo-this text.jpg", isDir: false };
        return qsTr("Example: %1").arg(computeName(sample.name, !!sample.isDir, 0));
    }

    readonly property bool canRename: {
        if (mode === "replace") return findInput.text.length > 0;
        if (mode === "add") return addInput.text.length > 0;
        return customInput.text.length > 0;
    }

    function open(items) {
        targets = items || [];
        mode = "replace";
        openPopup = "";
        findInput.text = "";
        replaceInput.text = "";
        addInput.text = "";
        customInput.text = "File ";
        startInput.text = "1";
        visible = true;
        findInput.focusInput();
    }

    function dismiss() {
        openPopup = "";
        visible = false;
        finder.panelFocus();
    }

    function applyRename() {
        if (!canRename) return;
        const list = targets.slice();
        visible = false;
        openPopup = "";
        for (let i = 0; i < list.length; i++) {
            const it = list[i];
            const next = computeName(it.name, !!it.isDir, i);
            if (next && next !== it.name && next.indexOf("/") < 0 && next.indexOf("\0") < 0 && next !== "." && next !== "..")
                FileOps.rename(it.url, next);
        }
        finder.panelFocus();
    }

    visible: matchNib

    Rectangle {
        visible: !sheet.matchNib
        anchors.fill: parent
        radius: Finder.windowRadius
        color: sheet.dark ? "#2e000000" : "#22000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    component MiniField: Rectangle {
        id: mf
        property alias input: ti
        property alias text: ti.text
        property string placeholder: ""
        property bool forceFocused: false
        function focusInput() { ti.forceActiveFocus(); }
        height: 24
        radius: 6
        color: sheet.fieldFill
        border.width: 1
        border.color: (ti.activeFocus || mf.forceFocused) ? "transparent" : sheet.fieldRim

        Rectangle {
            visible: ti.activeFocus || mf.forceFocused
            anchors.fill: parent
            anchors.margins: -2
            radius: mf.radius + 2
            color: "transparent"
            border.width: 3
            border.color: sheet.focusRing
        }
        TextInput {
            id: ti
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ "opsz": 11 })
            color: sheet.ink
            selectionColor: Theme.textHighlight
            selectedTextColor: sheet.ink
            clip: true
            selectByMouse: true
            renderType: Text.NativeRendering
            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.applyRename(); }
            Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.applyRename(); }
            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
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
                        ti.forceActiveFocus();
                        miniCtxMenu.open();
                    }
                }
            }
            Platform.Menu {
                id: miniCtxMenu
                onAboutToShow: if (sheet.finder && sheet.finder.menusOpen !== undefined) sheet.finder.menusOpen++
                onAboutToHide: if (sheet.finder && sheet.finder.menusOpen !== undefined) sheet.finder.menusOpen = Math.max(0, sheet.finder.menusOpen - 1)
                Platform.MenuItem { text: qsTr("Undo"); enabled: ti.canUndo; onTriggered: ti.undo() }
                Platform.MenuItem { text: qsTr("Redo"); enabled: ti.canRedo; onTriggered: ti.redo() }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Cut"); enabled: ti.selectedText.length > 0; onTriggered: ti.cut() }
                Platform.MenuItem { text: qsTr("Copy"); enabled: ti.selectedText.length > 0; onTriggered: ti.copy() }
                Platform.MenuItem { text: qsTr("Paste"); enabled: ti.canPaste; onTriggered: ti.paste() }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Select All"); enabled: ti.text.length > 0; onTriggered: ti.selectAll() }
            }
        }
        Label {
            visible: ti.text.length === 0 && mf.placeholder !== ""
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            text: mf.placeholder
            font.pixelSize: 11
            color: sheet.dark ? "#767676" : "#9c9c9c"
        }
    }

    component MiniPop: Rectangle {
        id: mp
        property string key: ""
        property string label: ""
        property var items: []
        signal picked(string value)
        height: 20
        radius: 5
        color: popMa.pressed ? sheet.btnPressed : sheet.btnFace

        Label {
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            elide: Text.ElideRight
            style: Theme.text.caption
            text: mp.label
            weight: sheet.labelWeight
            color: sheet.btnInk
        }
        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 11
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = sheet.btnInk;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.5, 4.2); ctx.lineTo(5.0, 1.8); ctx.lineTo(7.5, 4.2);
                ctx.moveTo(2.5, 6.8); ctx.lineTo(5.0, 9.2); ctx.lineTo(7.5, 6.8);
                ctx.stroke();
            }
        }
        MouseArea {
            id: popMa
            anchors.fill: parent
            onClicked: sheet.openPopup = (sheet.openPopup === mp.key ? "" : mp.key)
        }
        Rectangle {
            visible: sheet.openPopup === mp.key
            anchors.left: parent.left
            y: mp.height + 2
            width: Math.max(mp.width, 136)
            height: popCol.implicitHeight + 8
            radius: 8
            color: sheet.dark ? "#2c2c2c" : "#ffffff"
            border.width: 0.5
            border.color: sheet.fieldRim
            z: 30
            Column {
                id: popCol
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 4 }
                Repeater {
                    model: mp.items
                    Rectangle {
                        required property var modelData
                        width: parent.width; height: 22; radius: 5
                        color: itMa.containsMouse ? Theme.accent.bg : "transparent"
                        Label {
                            anchors.left: parent.left; anchors.leftMargin: 8
                            anchors.right: parent.right; anchors.rightMargin: 8
                            elide: Text.ElideRight
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.text
                            font.pixelSize: 12
                            color: itMa.containsMouse ? "#ffffff" : sheet.ink
                        }
                        MouseArea {
                            id: itMa
                            anchors.fill: parent; hoverEnabled: true
                            onClicked: {
                                sheet.openPopup = "";
                                mp.picked(modelData.value);
                            }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 489
        height: sheet.cardHeight
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3f3d3d" : "#e5e5e5"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: sheet.openPopup = ""
        }

        // Top 25 pt header ("Rename Items:")
        Label {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 4.5
            text: qsTr("Rename Items:")
            font.pixelSize: 13
            weight: sheet.labelWeight
            color: sheet.headInk
        }
        Rectangle { anchors.left: parent.left; anchors.right: parent.right; y: 24.5; height: 1; color: sheet.hairline }

        // Mode pop-up (x=20, y=35, w=148.5, h=20)
        MiniPop {
            key: "mode"
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 35
            width: sheet.modeLabelOverride !== "" ? 148.5 : 106.5
            z: sheet.openPopup === "mode" ? 25 : 5
            label: sheet.modeLabelOverride !== ""
                ? sheet.modeLabelOverride
                : (sheet.mode === "replace" ? qsTr("Replace Text") : (sheet.mode === "add" ? qsTr("Add Text") : qsTr("Format")))
            items: [
                { text: qsTr("Replace Text"), value: "replace" },
                { text: qsTr("Add Text"), value: "add" },
                { text: qsTr("Format"), value: "format" }
            ]
            onPicked: (v) => sheet.mode = v
        }

        // Mode 1: Replace Text (y=25..92)
        Item {
            visible: sheet.mode === "replace"
            anchors.left: parent.left; anchors.right: parent.right; y: 25; height: 67
            Label { anchors.left: parent.left; anchors.leftMargin: 20; y: 41.5; style: Theme.text.caption; text: qsTr("Find:"); weight: sheet.labelWeight; color: sheet.ink }
            MiniField { id: findInput; anchors.left: parent.left; anchors.leftMargin: 53; y: 36; width: 157; height: 24; forceFocused: sheet.forceFocus }
            Label { anchors.left: parent.left; anchors.leftMargin: 237; y: 41.5; style: Theme.text.caption; text: qsTr("Replace with:"); weight: sheet.labelWeight; color: sheet.ink }
            MiniField { id: replaceInput; anchors.left: parent.left; anchors.leftMargin: 313; y: 36; width: 157; height: 24 }
        }

        // Mode 2: Add Text (y=25..63)
        Item {
            visible: sheet.mode === "add"
            anchors.left: parent.left; anchors.right: parent.right; y: 25; height: 38
            MiniField { id: addInput; anchors.left: parent.left; anchors.leftMargin: 177; y: 9; width: 178; height: 22 }
            MiniPop {
                key: "addWhere"
                anchors.left: parent.left; anchors.leftMargin: 363; y: 10; width: 106
                z: sheet.openPopup === "addWhere" ? 25 : 5
                label: sheet.addWhere === "after" ? qsTr("after name") : qsTr("before name")
                items: [{ text: qsTr("after name"), value: "after" }, { text: qsTr("before name"), value: "before" }]
                onPicked: (v) => sheet.addWhere = v
            }
        }

        // Mode 3: Format (y=25..121)
        Item {
            visible: sheet.mode === "format"
            anchors.left: parent.left; anchors.right: parent.right; y: 25; height: 96
            Label { anchors.left: parent.left; anchors.leftMargin: 20; y: 40; text: qsTr("Name Format:"); font.pixelSize: 11; color: sheet.ink }
            MiniPop {
                key: "formatKind"
                anchors.left: parent.left; anchors.leftMargin: 112; y: 37; width: 139
                z: sheet.openPopup === "formatKind" ? 25 : 5
                label: sheet.formatKind === "index" ? qsTr("Name and Index")
                     : sheet.formatKind === "counter" ? qsTr("Name and Counter") : qsTr("Name and Date")
                items: [
                    { text: qsTr("Name and Index"), value: "index" },
                    { text: qsTr("Name and Counter"), value: "counter" },
                    { text: qsTr("Name and Date"), value: "date" }
                ]
                onPicked: (v) => sheet.formatKind = v
            }
            Label { anchors.left: parent.left; anchors.leftMargin: 272; y: 40; text: qsTr("Where:"); font.pixelSize: 11; color: sheet.ink }
            MiniPop {
                key: "formatWhere"
                anchors.left: parent.left; anchors.leftMargin: 372; y: 37; width: 106
                z: sheet.openPopup === "formatWhere" ? 25 : 5
                label: sheet.formatWhere === "after" ? qsTr("after name") : qsTr("before name")
                items: [{ text: qsTr("after name"), value: "after" }, { text: qsTr("before name"), value: "before" }]
                onPicked: (v) => sheet.formatWhere = v
            }
            Label { anchors.left: parent.left; anchors.leftMargin: 20; y: 70; text: qsTr("Custom Format:"); font.pixelSize: 11; color: sheet.ink }
            MiniField { id: customInput; anchors.left: parent.left; anchors.leftMargin: 112; y: 66; width: 139; height: 22 }
            Label { anchors.left: parent.left; anchors.leftMargin: 272; y: 70; text: qsTr("Start numbers at:"); font.pixelSize: 11; color: sheet.ink }
            MiniField { id: startInput; anchors.left: parent.left; anchors.leftMargin: 372; y: 66; width: 106; height: 22; placeholder: "1" }
        }

        // Footer (h=40): divider, live Example preview, Cancel & Rename buttons
        Item {
            y: 25 + sheet.bodyHeight
            width: parent.width
            height: 40

            Rectangle { anchors.left: parent.left; anchors.right: parent.right; y: -0.5; height: 1; color: sheet.hairline }

            Label {
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 14.5
                width: 280
                elide: Text.ElideRight
                style: Theme.text.caption
                text: sheet.exampleText
                weight: sheet.labelWeight
                color: sheet.ink
            }

            Rectangle {
                id: cancelBtn
                objectName: "bulkRenameCancelBtn"
                anchors.left: parent.left
                anchors.leftMargin: 311
                y: 8
                width: 73
                height: 24
                radius: 6
                color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
                border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                border.color: sheet.fieldRim
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Cancel")
                Keys.onSpacePressed: (event) => { sheet.dismiss(); event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); event.accepted = true; }
                Rectangle {
                    visible: cancelBtn.activeFocus
                    anchors.fill: parent; anchors.margins: -3; radius: 9
                    color: "transparent"; border.width: 2.5
                    border.color: sheet.focusRing
                }
                Label {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 0.5
                    text: qsTr("Cancel")
                    font.pixelSize: 13
                    weight: 400
                    color: sheet.btnInk
                }
                MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
            }

            Rectangle {
                id: renameBtn
                objectName: "bulkRenameApplyBtn"
                anchors.left: parent.left
                anchors.leftMargin: 395
                y: 8
                width: 73
                height: 24
                radius: 6
                enabled: sheet.canRename
                color: !sheet.canRename
                    ? (sheet.dark ? "#33312f" : "#f6f6f6")
                    : (renMa.pressed ? Theme.accent.pressed : Theme.accent.bg)
                border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                border.color: sheet.fieldRim
                activeFocusOnTab: sheet.canRename
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Rename")
                Keys.onSpacePressed: (event) => { sheet.applyRename(); event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.applyRename(); event.accepted = true; }
                Rectangle {
                    visible: renameBtn.activeFocus
                    anchors.fill: parent; anchors.margins: -3; radius: 9
                    color: "transparent"; border.width: 2.5
                    border.color: sheet.focusRing
                }
                Label {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 0.5
                    text: qsTr("Rename")
                    font.pixelSize: 13
                    weight: sheet.canRename ? 500 : 400
                    color: sheet.canRename ? "#ffffff" : (sheet.dark ? "#6c6a6a" : "#bebebe")
                }
                MouseArea { id: renMa; anchors.fill: parent; enabled: sheet.canRename; onClicked: sheet.applyRename() }
            }
        }
    }

    FocusTrap {
        target: card
        active: sheet.visible && !sheet.matchNib
        initialFocus: findInput.input
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
}
