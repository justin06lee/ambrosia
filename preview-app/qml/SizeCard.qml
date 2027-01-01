import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Preview

// Tools ▸ Adjust Size…: macOS 27.3 Preview's 415×414 pt sheet measured in true
// sRGB from live macOS 27.3 Dark & Light captures (out/ref/r779-preview-sheets-27/):
// Image Dimensions card (Fit into presets, Width/Height fields with proportional
// lock bracket, unit pop-up, Resolution + unit pop-up, Scale proportionally &
// Resample image checkboxes), Resulting Size card, and Cancel / OK buttons.
Rectangle {
    id: sheet

    required property var window
    property size was: Qt.size(0, 0)
    property bool locked: true
    property bool resample: true
    property string fitPreset: "custom"
    property string unit: "pixels"
    property real dpi: 144
    property string dpiUnit: "ppi"
    property real originalBytes: 0
    property bool forceFocusWidth: false
    property var then: null

    function formatBytes(bytes) {
        if (!(bytes > 0)) return qsTr("0 bytes");
        if (bytes < 1000) return qsTr("%1 bytes").arg(Math.round(bytes));
        if (bytes < 1000000) return Math.max(1, Math.round(bytes / 1000)) + " KB";
        if (bytes < 1000000000) return (bytes / 1000000).toFixed(1).replace(/\.0$/, "") + " MB";
        return (bytes / 1000000000).toFixed(2).replace(/\.00$/, "") + " GB";
    }
    readonly property real estimatedBytes: {
        if (!(originalBytes > 0) || !fine || was.width <= 0 || was.height <= 0)
            return 0;
        if (!resample) return originalBytes;
        return Math.max(1, Math.round(originalBytes * (across * down) / (was.width * was.height)));
    }

    readonly property real pxPerUnit: {
        const effDpi = dpiUnit === "ppcm" ? dpi * 2.54 : dpi;
        if (unit === "pixels") return 1;
        if (unit === "inches") return effDpi;
        if (unit === "cm") return effDpi / 2.54;
        if (unit === "mm") return effDpi / 25.4;
        if (unit === "points") return effDpi / 72.0;
        return 1; // percent handled per-axis
    }
    readonly property int across: {
        const v = parseFloat(wide.input.text);
        if (!(v > 0)) return 0;
        return unit === "percent" ? Math.max(1, Math.round(was.width * v / 100)) : Math.max(1, Math.round(v * pxPerUnit));
    }
    readonly property int down: {
        const v = parseFloat(tall.input.text);
        if (!(v > 0)) return 0;
        return unit === "percent" ? Math.max(1, Math.round(was.height * v / 100)) : Math.max(1, Math.round(v * pxPerUnit));
    }
    readonly property bool fine: across >= 1 && down >= 1 && across <= 30000 && down <= 30000

    function formatAxis(px, isWidth) {
        if (unit === "pixels") return String(Math.round(px));
        if (unit === "percent") {
            const base = isWidth ? was.width : was.height;
            return base > 0 ? (100 * px / base).toFixed(2).replace(/\.00$/, "") : "100";
        }
        return (px / pxPerUnit).toFixed(2);
    }

    function syncFieldsFromPixels(wPx, hPx) {
        wide.input.text = formatAxis(wPx, true);
        tall.input.text = formatAxis(hPx, false);
    }

    function follow(typedWidth) {
        fitPreset = "custom";
        if (!locked || was.width <= 0 || was.height <= 0)
            return;
        const typed = parseFloat((typedWidth ? wide : tall).input.text);
        if (!(typed > 0))
            return;
        if (unit === "percent") {
            if (typedWidth) tall.input.text = wide.input.text;
            else wide.input.text = tall.input.text;
            return;
        }
        const px = typed * pxPerUnit;
        if (typedWidth)
            tall.input.text = formatAxis(Math.max(1, px * was.height / was.width), false);
        else
            wide.input.text = formatAxis(Math.max(1, px * was.width / was.height), true);
    }

    function applyPreset(key) {
        fitPreset = key;
        const presets = {
            "320x240": [320, 240], "640x480": [640, 480], "800x600": [800, 600],
            "1024x768": [1024, 768], "1280x1024": [1280, 1024], "1920x1080": [1920, 1080]
        };
        const target = presets[key];
        if (!target || was.width <= 0 || was.height <= 0)
            return;
        if (locked) {
            const s = Math.min(target[0] / was.width, target[1] / was.height);
            syncFieldsFromPixels(Math.max(1, Math.round(was.width * s)), Math.max(1, Math.round(was.height * s)));
        } else {
            syncFieldsFromPixels(target[0], target[1]);
        }
    }

    function selectWidth() {
        wide.input.forceActiveFocus();
        wide.input.selectAll();
    }

    function ask(size, then, initialDpi, initialBytes) {
        was = size;
        locked = true;
        resample = true;
        fitPreset = "custom";
        unit = "pixels";
        dpi = (initialDpi && initialDpi > 0) ? initialDpi : 72;
        dpiUnit = "ppi";
        originalBytes = (initialBytes && initialBytes > 0) ? initialBytes : 0;
        resField.input.text = String(Math.round(dpi));
        syncFieldsFromPixels(size.width, size.height);
        sheet.then = then;
        visible = true;
        selectWidth();
    }
    function done(ok) {
        if (ok && !fine)
            return;
        const then = sheet.then, across = sheet.across, down = sheet.down;
        const effDpi = dpiUnit === "ppcm" ? dpi * 2.54 : dpi;
        const doResample = sheet.resample;
        sheet.then = null;
        visible = false;
        window.takeKeys();
        if (ok && then)
            then(across, down, effDpi, doResample);
    }

    visible: false
    radius: window.corner
    color: "#33000000"
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: (wheel) => wheel.accepted = true }

    readonly property color sheetBg: Theme.dark ? Theme.tintGround("#272625", 0.055, true) : "#ffffff"
    readonly property color cardBg: Theme.dark ? Theme.tintGround("#2f2e2d", 0.05, true) : "#f8f8f8"
    readonly property color popupBg: Theme.dark ? "#494642" : "#e7e7e7"
    readonly property color fieldBg: Theme.dark ? "#1a1a1a" : "#fefefe"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (Theme.dark ? "#8e8c8a" : "#707070")
        : (Theme.dark ? "#44413e" : "#d9d9d9")
    readonly property color cancelBg: Theme.dark ? "#433d3a" : "#efefef"
    readonly property color ink: Theme.dark ? "#e3e3e3" : "#2b2b2b"
    readonly property color headingInk: Theme.dark ? "#e3e3e3" : "#2b2b2b"

    component Field: Rectangle {
        id: field
        property alias input: entry
        property string name
        property bool forceFocused: false
        readonly property bool focused: entry.activeFocus || forceFocused
        signal typed()
        width: 106
        height: 26
        radius: 7
        color: sheet.fieldBg
        border.width: focused ? 0 : 1
        border.color: sheet.fieldRim
        Accessible.role: Accessible.EditableText
        Accessible.name: name
        Rectangle {
            visible: field.focused
            anchors.fill: parent
            anchors.margins: -2
            radius: field.radius + 2.5
            color: "transparent"
            border.width: 3.5
            border.color: Theme.dark ? "#2f729f" : "#93b3f7"
        }
        TextInput {
            id: entry
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            topPadding: 0.5
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: Theme.isRtl ? TextInput.AlignRight : TextInput.AlignLeft
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, Theme.dark)
            color: Theme.dark ? "#ffffff" : "#000000"
            persistentSelection: field.forceFocused
            selectionColor: Theme.accentName === "blue" ? (Theme.dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
            selectedTextColor: Theme.dark ? "#ffffff" : "#000000"
            renderType: Text.NativeRendering
            selectByMouse: true
            clip: true
            onTextEdited: field.typed()
            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.done(true); }
            Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.done(true); }
            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.done(false); }
            Keys.onUpPressed: {
                const v = parseFloat(text);
                if (!isNaN(v)) {
                    text = String(Math.round((v + 1) * 100) / 100);
                    field.typed();
                }
            }
            Keys.onDownPressed: {
                const v = parseFloat(text);
                if (!isNaN(v) && v > 1) {
                    text = String(Math.max(1, Math.round((v - 1) * 100) / 100));
                    field.typed();
                }
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => {
                    if (mouse.button === Qt.RightButton) {
                        entry.forceActiveFocus();
                        szCtxMenu.open();
                    }
                }
            }
            Platform.Menu {
                id: szCtxMenu
                onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                Platform.MenuItem { text: qsTr("Undo"); enabled: entry.canUndo; onTriggered: { entry.undo(); field.typed(); } }
                Platform.MenuItem { text: qsTr("Redo"); enabled: entry.canRedo; onTriggered: { entry.redo(); field.typed(); } }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Cut"); enabled: entry.selectedText.length > 0; onTriggered: { entry.cut(); field.typed(); } }
                Platform.MenuItem { text: qsTr("Copy"); enabled: entry.selectedText.length > 0; onTriggered: entry.copy() }
                Platform.MenuItem { text: qsTr("Paste"); enabled: entry.canPaste; onTriggered: { entry.paste(); field.typed(); } }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Select All"); enabled: entry.text.length > 0; onTriggered: entry.selectAll() }
            }
        }
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 415
        height: 414
        radius: 18
        color: sheet.sheetBg
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.34
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        // Section 1 heading: Image Dimensions.
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 31
            y: 20.5
            z: 1
            text: qsTr("Image Dimensions")
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11, text)
            font.variableAxes: Theme.axesFor(11, Theme.dark)
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Section 1 grouped card (x=20, y=32, 375×222, r=13).
        Rectangle {
            id: dimCard
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 32
            height: 222
            radius: 13
            color: sheet.cardBg

            // Fit into row (y=20).
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 9
                y: 20.5 + Math.round((24 - height) / 2)
                width: 72
                horizontalAlignment: Theme.isRtl ? Text.AlignLeft : Text.AlignRight
                text: qsTr("Fit into:")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, Theme.dark)
                color: sheet.ink
                renderType: Text.NativeRendering
            }
            PrefPopup {
                anchors.left: parent.left
                anchors.leftMargin: 89
                y: 20
                width: 124
                color: sheet.popupBg
                items: [
                    { text: qsTr("Custom"), value: "custom" },
                    { text: "320 × 240", value: "320x240" },
                    { text: "640 × 480", value: "640x480" },
                    { text: "800 × 600", value: "800x600" },
                    { text: "1024 × 768", value: "1024x768" },
                    { text: "1280 × 1024", value: "1280x1024" },
                    { text: "1920 × 1080", value: "1920x1080" }
                ]
                current: sheet.fitPreset
                onChosen: (v) => sheet.applyPreset(v)
            }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 221
                y: 20.5 + Math.round((24 - height) / 2)
                text: qsTr("pixels")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, Theme.dark)
                color: sheet.ink
                renderType: Text.NativeRendering
            }

            // Width row (y=63).
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 9
                y: 63.5 + Math.round((26 - height) / 2)
                width: 72
                horizontalAlignment: Theme.isRtl ? Text.AlignLeft : Text.AlignRight
                text: qsTr("Width:")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, Theme.dark)
                color: sheet.ink
                renderType: Text.NativeRendering
            }
            Field {
                id: wide
                anchors.left: parent.left
                anchors.leftMargin: 88
                y: 63
                name: qsTr("Width")
                forceFocused: sheet.forceFocusWidth
                input.KeyNavigation.tab: tall.input
                input.KeyNavigation.backtab: resField.input
                onTyped: sheet.follow(true)
            }

            // Height row (y=97).
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 9
                y: 97.5 + Math.round((26 - height) / 2)
                width: 72
                horizontalAlignment: Theme.isRtl ? Text.AlignLeft : Text.AlignRight
                text: qsTr("Height:")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, Theme.dark)
                color: sheet.ink
                renderType: Text.NativeRendering
            }
            Field {
                id: tall
                anchors.left: parent.left
                anchors.leftMargin: 88
                y: 97
                name: qsTr("Height")
                input.KeyNavigation.tab: resField.input
                input.KeyNavigation.backtab: wide.input
                onTyped: sheet.follow(false)
            }

            // Proportional lock bracket connecting Width and Height.
            Item {
                id: lockBracket
                visible: sheet.locked
                anchors.left: parent.left
                anchors.leftMargin: 200
                y: 73.5
                width: 26
                height: 37
                Item {
                    anchors.fill: parent
                    LayoutMirroring.enabled: false
                    LayoutMirroring.childrenInherit: true
                    transform: Scale { origin.x: lockBracket.width / 2; xScale: Theme.isRtl ? -1 : 1 }
                    Rectangle { x: 0; y: 0; width: 12.5; height: 2.0; color: "#000000" }
                    Rectangle { x: 10.5; y: 0; width: 2.0; height: 37; color: "#000000" }
                    Rectangle { x: 0; y: 35.0; width: 12.5; height: 2.0; color: "#000000" }
                    Glyph {
                        x: 12.25
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset: 0.75
                        name: "lock"
                        size: 13.0
                        color: Theme.dark ? "#acaaa9" : "#878787"
                    }
                }
            }

            // Units pop-up (x=235, y=81, w=124).
            PrefPopup {
                anchors.left: parent.left
                anchors.leftMargin: 235
                y: 81
                width: 124
                color: sheet.popupBg
                items: [
                    { text: qsTr("pixels"), value: "pixels" },
                    { text: qsTr("percent"), value: "percent" },
                    { text: qsTr("inches"), value: "inches" },
                    { text: "cm", value: "cm" },
                    { text: "mm", value: "mm" },
                    { text: qsTr("points"), value: "points" }
                ]
                current: sheet.unit
                onChosen: (v) => {
                    const wPx = sheet.across || sheet.was.width;
                    const hPx = sheet.down || sheet.was.height;
                    sheet.unit = v;
                    sheet.syncFieldsFromPixels(wPx, hPx);
                }
            }

            // Resolution row (y=131).
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 5
                y: 131.5 + Math.round((26 - height) / 2)
                width: 76
                horizontalAlignment: Theme.isRtl ? Text.AlignLeft : Text.AlignRight
                text: qsTr("Resolution:")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, Theme.dark)
                color: sheet.ink
                renderType: Text.NativeRendering
            }
            Field {
                id: resField
                anchors.left: parent.left
                anchors.leftMargin: 88
                y: 131
                name: qsTr("Resolution")
                input.text: String(Math.round(sheet.dpi))
                input.KeyNavigation.tab: wide.input
                input.KeyNavigation.backtab: tall.input
                onTyped: {
                    const v = parseFloat(input.text);
                    if (v > 0) sheet.dpi = v;
                }
            }
            PrefPopup {
                anchors.left: parent.left
                anchors.leftMargin: 235
                y: 132
                width: 124
                color: sheet.popupBg
                items: [
                    { text: qsTr("pixels/inch"), value: "ppi" },
                    { text: qsTr("pixels/cm"), value: "ppcm" }
                ]
                current: sheet.dpiUnit
                onChosen: (v) => sheet.dpiUnit = v
            }

            // Checkboxes (x=89, y=164 & y=186).
            PrefCheck {
                anchors.left: parent.left
                anchors.leftMargin: 89
                y: 164
                dark: Theme.dark
                front: true
                text: qsTr("Scale proportionally")
                checked: sheet.locked
                onToggled: {
                    sheet.locked = !sheet.locked;
                    sheet.follow(true);
                }
            }
            PrefCheck {
                anchors.left: parent.left
                anchors.leftMargin: 89
                y: 186
                dark: Theme.dark
                front: true
                text: qsTr("Resample image")
                checked: sheet.resample
                onToggled: sheet.resample = !sheet.resample
            }
        }

        // Section 2 heading: Resulting Size.
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 31
            y: 262.5
            z: 1
            text: qsTr("Resulting Size")
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11, text)
            font.variableAxes: Theme.axesFor(11, Theme.dark)
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Section 2 grouped card (x=20, y=274, 375×76, r=13).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 274
            height: 76
            radius: 13
            color: sheet.cardBg

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.right: parent.right
                anchors.rightMargin: 16
                y: 10.5
                horizontalAlignment: Theme.isRtl ? Text.AlignRight : Text.AlignLeft
                text: !sheet.fine || sheet.was.width <= 0 ? " "
                    : qsTr("%1 percent").arg(Math.round(100 * Math.sqrt((sheet.across * sheet.down) / (sheet.was.width * sheet.was.height))))
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, Theme.dark)
                color: sheet.ink
                renderType: Text.NativeRendering
            }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.right: parent.right
                anchors.rightMargin: 16
                y: 50.5
                horizontalAlignment: Theme.isRtl ? Text.AlignRight : Text.AlignLeft
                text: !sheet.fine || sheet.was.width <= 0 ? " "
                    : (sheet.originalBytes > 0
                        ? qsTr("%1 (was %2)").arg(sheet.formatBytes(sheet.estimatedBytes)).arg(sheet.formatBytes(sheet.originalBytes))
                        : qsTr("%1 × %2 pixels (was %3 × %4)").arg(sheet.across).arg(sheet.down).arg(sheet.was.width).arg(sheet.was.height))
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, Theme.dark)
                color: sheet.ink
                renderType: Text.NativeRendering
            }
        }

        // Bottom Cancel & OK buttons (y=370, h=24, w=66 each).
        Rectangle {
            id: cancelBtn
            objectName: "previewSizeCancelBtn"
            anchors.right: okBtn.left
            anchors.rightMargin: 12
            y: 370
            width: 66
            height: 24
            radius: 6
            color: cancelArea.pressed ? (Theme.dark ? "#444343" : "#dcdcdc") : sheet.cancelBg
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Cancel")
            Keys.onSpacePressed: (event) => { sheet.done(false); event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.done(false); event.accepted = true; }
            Rectangle {
                visible: cancelBtn.activeFocus
                anchors.fill: parent; anchors.margins: -3; radius: 9
                color: "transparent"; border.width: 2.5
                border.color: Theme.dark ? "#286d9b" : "#97b7fb"
            }
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 500
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, Theme.dark, 500)
                color: sheet.ink
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelArea; anchors.fill: parent; onClicked: sheet.done(false) }
        }
        Rectangle {
            id: okBtn
            objectName: "previewSizeOkBtn"
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 370
            width: 66
            height: 24
            radius: 6
            enabled: sheet.fine
            color: !sheet.fine ? (Theme.dark ? "#383737" : "#e9e9e9") : (okArea.pressed ? Theme.accent.pressed : Theme.accent.bg)
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            activeFocusOnTab: sheet.fine
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("OK")
            Keys.onSpacePressed: (event) => { sheet.done(true); event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.done(true); event.accepted = true; }
            Rectangle {
                visible: okBtn.activeFocus
                anchors.fill: parent; anchors.margins: -3; radius: 9
                color: "transparent"; border.width: 2.5
                border.color: Theme.dark ? "#286d9b" : "#97b7fb"
            }
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 600
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, Theme.dark, 600)
                color: !sheet.fine ? (Theme.dark ? "#767574" : "#a8a8a8") : "#ffffff"
                renderType: Text.NativeRendering
            }
            MouseArea { id: okArea; anchors.fill: parent; enabled: sheet.fine; onClicked: sheet.done(true) }
        }
    }

    FocusTrap {
        target: card
        active: sheet.visible
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.done(false); }
}
