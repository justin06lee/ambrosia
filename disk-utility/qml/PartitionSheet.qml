import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Edit ▸ Partition… & Toolbar Partition button, pixel-matched to macOS 27.3
// Golden Gate Disk Utility's SUPartitionSheetController (786×517 pt modal sheet:
// interactive gradient partition pie chart with used-space hatch wedge, [ + | − ]
// segmented bar, recessed center well, Device Information, Partition Information
// Name/Format/Size+Unit, ? help button, Revert, Cancel, Apply).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property alias cardItem: card
    property bool showPie: true
    property bool showIcon: true
    property string icon: "internal"
    property string deviceName: "Disk"
    property string deviceModel: "APPLE SSD AP0512Z Media"
    property string schemeName: "GUID Partition Map"
    property string deviceSizeText: "500.28 GB"
    property real totalGB: 500.28
    property var partitions: [
        { name: "Untitled", format: "APFS", sizeGB: 500.28, usedGB: 142.6 }
    ]
    property var initialPartitions: []
    property int selectedIndex: 0
    property string sizeUnit: "GB"
    property string openPopup: ""
    property bool helpOpen: false
    property bool canResize: true
    property bool hasChanges: false
    property string usedNote: ""
    property var onApply: null

    readonly property var currentPart: (selectedIndex >= 0 && selectedIndex < partitions.length)
        ? partitions[selectedIndex] : { name: "", format: "APFS", sizeGB: 0, usedGB: 0 }
    readonly property color ground: dark ? "#292624" : "#ffffff"
    readonly property color wellFill: dark ? "#272423" : "#f8f8f8"
    readonly property color wellRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#848280" : "#787878")
        : (dark ? "#222120" : "#e1e1e1")
    readonly property color fieldFill: dark ? "#191818" : "#fefefe"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#3d3b3a" : "#d9d9d9")
    readonly property color btnFace: dark ? "#3b3938" : "#efefef"
    readonly property color btnDisabled: dark ? "#32302e" : "#f6f6f6"
    readonly property color wellBtnFace: dark ? "#3a3837" : "#e7e7e7"
    readonly property color btnPressed: dark ? "#4a4847" : "#dfdfdf"
    readonly property color divColor: dark ? "#646363" : "#b4b4b4"
    readonly property color ink: dark ? "#f0efee" : "#262626"
    readonly property color bodyInk: dark ? "#e8e7e6" : "#262626"
    readonly property color disabledInk: dark ? "#6e6d6d" : "#bcbcbc"

    function formatSizeLabel(sizeGB) {
        if (sizeUnit === "MB")
            return Math.round(sizeGB * 1000) + " MB";
        if (sizeUnit === "TB")
            return (sizeGB / 1000).toFixed(2).replace(/\.00$/, "") + " TB";
        return Number(sizeGB).toFixed(1).replace(/\.0$/, "") + " GB";
    }

    function open(iconKind, devName, devModel, scheme, sizeStr, totalGbVal, parts, then) {
        icon = iconKind || "internal";
        deviceName = devName || "Disk";
        deviceModel = devModel || devName || "Disk";
        schemeName = scheme || "GUID Partition Map";
        deviceSizeText = sizeStr || "500 GB";
        totalGB = Math.max(0.01, totalGbVal || 500);
        const list = (parts && parts.length > 0) ? parts : [{ name: devName || "Untitled", format: "APFS", sizeGB: totalGB, usedGB: 0 }];
        partitions = list.map(p => ({ name: p.name, format: p.format, sizeGB: p.sizeGB, usedGB: p.usedGB || 0 }));
        initialPartitions = list.map(p => ({ name: p.name, format: p.format, sizeGB: p.sizeGB, usedGB: p.usedGB || 0 }));
        selectedIndex = 0;
        sizeUnit = "GB";
        openPopup = "";
        helpOpen = false;
        hasChanges = false;
        usedNote = "";
        onApply = then;
        syncFields();
        visible = true;
    }

    function syncFields() {
        const p = currentPart;
        nameInput.text = p.name;
        const val = sizeUnit === "MB" ? Math.round(p.sizeGB * 1000)
            : sizeUnit === "TB" ? (p.sizeGB / 1000).toFixed(2)
            : Number(p.sizeGB).toFixed(2).replace(/\.00$/, "");
        sizeInput.text = String(val);
        pieCanvas.requestPaint();
    }

    function addPartition() {
        if (partitions.length >= 8) return;
        const next = partitions.map(p => ({ name: p.name, format: p.format, sizeGB: p.sizeGB, usedGB: p.usedGB }));
        const idx = Math.max(0, Math.min(selectedIndex, next.length - 1));
        const half = Math.max(0.05, next[idx].sizeGB / 2);
        next[idx].sizeGB = half;
        next.splice(idx + 1, 0, { name: "Untitled " + (next.length + 1), format: next[idx].format, sizeGB: half, usedGB: 0 });
        partitions = next;
        selectedIndex = idx + 1;
        hasChanges = true;
        syncFields();
    }

    function removePartition() {
        if (partitions.length <= 1) return;
        const next = partitions.map(p => ({ name: p.name, format: p.format, sizeGB: p.sizeGB, usedGB: p.usedGB }));
        const removed = next.splice(selectedIndex, 1)[0];
        const target = Math.max(0, selectedIndex - 1);
        next[target].sizeGB += removed.sizeGB;
        partitions = next;
        selectedIndex = target;
        hasChanges = true;
        syncFields();
    }

    function revert() {
        if (!hasChanges) return;
        partitions = initialPartitions.map(p => ({ name: p.name, format: p.format, sizeGB: p.sizeGB, usedGB: p.usedGB }));
        selectedIndex = 0;
        hasChanges = false;
        syncFields();
    }

    function dismiss() {
        openPopup = "";
        helpOpen = false;
        visible = false;
        if (window && window.takeKeys) window.takeKeys();
    }

    function applyNow() {
        if (!hasChanges) return;
        const cb = onApply;
        const res = partitions.slice();
        dismiss();
        if (cb) cb(res);
    }

    anchors.fill: parent
    visible: false

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#44000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 786
        height: 517
        radius: 16
        color: sheet.ground
        border.width: 1
        border.color: sheet.dark ? "#3a3838" : "#e8e8e8"
        layer.enabled: true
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
            onPressed: {
                sheet.openPopup = "";
                sheet.helpOpen = false;
            }
        }

        // 64×64 Disk Icon (x=28, y=20)
        DiskIcon {
            visible: sheet.showIcon
            anchors.left: parent.left
            anchors.leftMargin: 28
            y: 20
            kind: sheet.icon
        }

        // Heading: x=107, y=20, 13 pt Bold
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 107
            y: 20; width: 658
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: qsTr("Partition device “%1”?").arg(sheet.deviceName)
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 700
            font.variableAxes: ({ "opsz": 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Description: x=107, y=44, w=666, 11 pt Regular
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 107
            y: 44; width: 666
            horizontalAlignment: Text.AlignLeft
            wrapMode: Text.WordWrap
            text: qsTr("Click add (+) to increase the number of partitions on the device. Click on each partition to change the name and format. Drag the resize control or enter the size of each partition and click Apply.")
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ "opsz": 11 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.bodyInk
            renderType: Text.NativeRendering
        }

        // Recessed central well (y=92.5..453.5, height=361)
        Rectangle {
            anchors.left: parent.left; y: 92.5; width: parent.width; height: 361
            color: sheet.wellFill

            Rectangle { anchors.left: parent.left; y: 0; width: parent.width; height: 1; color: sheet.wellRim }
            Rectangle { anchors.left: parent.left; y: parent.height - 1; width: parent.width; height: 1; color: sheet.wellRim }
        }

        // Interactive Partition Pie Chart (x=27.5, y=108.5, 288×288)
        Canvas {
            id: pieCanvas
            visible: sheet.showPie
            anchors.left: parent.left
            anchors.leftMargin: 27.5
            y: 108.5; width: 288; height: 288
            property int sel: sheet.selectedIndex
            property bool dark: sheet.dark
            onSelChanged: requestPaint()
            onDarkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                const cx = width / 2, cy = height / 2, r = 141.0;
                const total = Math.max(0.001, sheet.partitions.reduce((s, p) => s + Math.max(0.001, p.sizeGB), 0));
                let a0 = -Math.PI / 2;
                const fills = dark ? ["#2e4f78", "#2d5f4e", "#5b4875", "#705330"] : ["#cde5ff", "#cef0e1", "#e5d8fa", "#fde8c8"];
                const grad = ctx.createLinearGradient(0, cy - r, 0, cy + r);
                grad.addColorStop(0.0, "#74befa");
                grad.addColorStop(0.5, "#4aa8fb");
                grad.addColorStop(1.0, "#008efd");

                for (let i = 0; i < sheet.partitions.length; i++) {
                    const p = sheet.partitions[i];
                    const span = (Math.max(0.001, p.sizeGB) / total) * Math.PI * 2;
                    ctx.beginPath();
                    if (sheet.partitions.length === 1) {
                        ctx.arc(cx, cy, r, 0, Math.PI * 2);
                    } else {
                        ctx.moveTo(cx, cy);
                        ctx.arc(cx, cy, r, a0, a0 + span);
                        ctx.closePath();
                    }
                    ctx.fillStyle = (i === sheet.selectedIndex) ? grad : fills[i % fills.length];
                    ctx.fill();

                    // Diagonal hatch wedge for used space starting at a0
                    const usedFrac = Math.max(0, Math.min(1, (p.usedGB || 0) / Math.max(0.001, p.sizeGB)));
                    if (usedFrac > 0.005) {
                        const usedSpan = Math.max(0.06, usedFrac * span);
                        ctx.save();
                        ctx.beginPath();
                        ctx.moveTo(cx, cy);
                        ctx.arc(cx, cy, r, a0, a0 + usedSpan);
                        ctx.closePath();
                        ctx.clip();
                        ctx.strokeStyle = "rgba(0, 74, 158, 0.42)";
                        ctx.lineWidth = 0.85;
                        for (let h = -r; h <= r * 2; h += 4.5) {
                            ctx.beginPath();
                            ctx.moveTo(cx - r, cy - r + h);
                            ctx.lineTo(cx + r, cy - r + h - r * 0.55);
                            ctx.stroke();
                        }
                        ctx.restore();
                        // Left vertical radius edge at a0
                        ctx.beginPath();
                        ctx.moveTo(cx, cy);
                        ctx.lineTo(cx + Math.cos(a0) * r, cy + Math.sin(a0) * r);
                        ctx.strokeStyle = "rgba(0, 82, 175, 0.55)";
                        ctx.lineWidth = 0.8;
                        ctx.stroke();
                    }

                    if (sheet.partitions.length > 1) {
                        ctx.strokeStyle = dark ? "#272423" : "#f8f8f8";
                        ctx.lineWidth = 2;
                        ctx.stroke();
                    }

                    // Label in slice (for single partition, sits near lower third as on macOS 27.3)
                    const mid = a0 + span / 2;
                    const lx = sheet.partitions.length === 1 ? cx : cx + Math.cos(mid) * (r * 0.56);
                    const ly = sheet.partitions.length === 1 ? cy + 92 : cy + Math.sin(mid) * (r * 0.56);
                    ctx.fillStyle = "#ffffff";
                    ctx.font = '600 10.5px "' + Theme.uiFont + '", sans-serif';
                    ctx.textAlign = "center";
                    ctx.textBaseline = "middle";
                    ctx.fillText(p.name, lx, ly - 6.0);
                    ctx.fillText(sheet.formatSizeLabel(p.sizeGB), lx, ly + 7.0);
                    a0 += span;
                }

                // 2.5 pt selection/outer ring
                ctx.beginPath();
                ctx.arc(cx, cy, r + 1.25, 0, Math.PI * 2);
                ctx.strokeStyle = dark ? "#284963" : "#a8c7f7";
                ctx.lineWidth = 2.5;
                ctx.stroke();
            }

            MouseArea {
                anchors.fill: parent
                onClicked: (mouse) => {
                    const dx = mouse.x - width / 2, dy = mouse.y - height / 2;
                    if (dx * dx + dy * dy > 142 * 142) return;
                    let ang = Math.atan2(dy, dx) + Math.PI / 2;
                    if (ang < 0) ang += Math.PI * 2;
                    const frac = ang / (Math.PI * 2);
                    const total = Math.max(0.001, sheet.partitions.reduce((s, p) => s + Math.max(0.001, p.sizeGB), 0));
                    let acc = 0;
                    for (let i = 0; i < sheet.partitions.length; i++) {
                        acc += Math.max(0.001, sheet.partitions[i].sizeGB) / total;
                        if (frac <= acc) {
                            sheet.selectedIndex = i;
                            sheet.syncFields();
                            break;
                        }
                    }
                }
            }
        }

        // [ + | − ] Segmented Control (x=139.5, y=413.5, w=64, h=24, radius=6)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 139.5
            y: 413.5; width: 64; height: 24; radius: 6
            color: sheet.wellBtnFace

            Item {
                anchors.fill: parent
                LayoutMirroring.enabled: false
                LayoutMirroring.childrenInherit: true

                // Plus segment
                Item {
                    anchors.left: parent.left; y: 0; width: 32; height: parent.height
                    Canvas {
                        anchors.centerIn: parent; width: 12; height: 12
                        property color stroke: sheet.canResize ? sheet.bodyInk : sheet.disabledInk
                        onStrokeChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d");
                            if (!ctx) return;
                            ctx.clearRect(0, 0, width, height);
                            ctx.strokeStyle = stroke; ctx.lineWidth = 1.3; ctx.lineCap = "round";
                            ctx.beginPath(); ctx.moveTo(6, 1.8); ctx.lineTo(6, 10.2); ctx.moveTo(1.8, 6); ctx.lineTo(10.2, 6); ctx.stroke();
                        }
                    }
                    MouseArea { anchors.fill: parent; enabled: sheet.canResize; onClicked: sheet.addPartition() }
                }

                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 5; width: 1; height: 14; color: sheet.divColor }

                // Minus segment
                Item {
                    anchors.right: parent.right; y: 0; width: 32; height: parent.height
                    Canvas {
                        anchors.centerIn: parent; width: 12; height: 12
                        property color stroke: sheet.partitions.length > 1 ? sheet.bodyInk : sheet.disabledInk
                        onStrokeChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d");
                            if (!ctx) return;
                            ctx.clearRect(0, 0, width, height);
                            ctx.strokeStyle = stroke; ctx.lineWidth = 1.3; ctx.lineCap = "round";
                            ctx.beginPath(); ctx.moveTo(1.8, 6); ctx.lineTo(10.2, 6); ctx.stroke();
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: sheet.partitions.length > 1
                        onClicked: sheet.removePartition()
                    }
                }
            }
        }

        // === Right Column: Device Information ===
        Text { anchors.left: parent.left; anchors.leftMargin: 356; y: 142.5; horizontalAlignment: Text.AlignLeft; text: qsTr("Device Information"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 700; font.variableAxes: ({ "opsz": 13 }); color: sheet.ink; renderType: Text.NativeRendering }

        Text { anchors.left: parent.left; anchors.leftMargin: 348; y: 167; width: 61; horizontalAlignment: Text.AlignRight; text: qsTr("Device:"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400; font.variableAxes: ({ "opsz": 13 }); color: sheet.bodyInk; renderType: Text.NativeRendering }
        Text { anchors.left: parent.left; anchors.leftMargin: 417; y: 167; width: 352; horizontalAlignment: Text.AlignLeft; elide: Text.ElideRight; textFormat: Text.PlainText; text: sheet.deviceModel; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400; font.variableAxes: ({ "opsz": 13 }); color: sheet.bodyInk; renderType: Text.NativeRendering }

        Text { anchors.left: parent.left; anchors.leftMargin: 348; y: 191; width: 61; horizontalAlignment: Text.AlignRight; text: qsTr("Scheme:"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400; font.variableAxes: ({ "opsz": 13 }); color: sheet.bodyInk; renderType: Text.NativeRendering }
        Text { anchors.left: parent.left; anchors.leftMargin: 417; y: 191; width: 352; horizontalAlignment: Text.AlignLeft; elide: Text.ElideRight; textFormat: Text.PlainText; text: qsTr(sheet.schemeName); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400; font.variableAxes: ({ "opsz": 13 }); color: sheet.bodyInk; renderType: Text.NativeRendering }

        Text { anchors.left: parent.left; anchors.leftMargin: 348; y: 215; width: 61; horizontalAlignment: Text.AlignRight; text: qsTr("Size:"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400; font.variableAxes: ({ "opsz": 13 }); color: sheet.bodyInk; renderType: Text.NativeRendering }
        Text { anchors.left: parent.left; anchors.leftMargin: 417; y: 215; width: 352; horizontalAlignment: Text.AlignLeft; elide: Text.ElideRight; textFormat: Text.PlainText; text: sheet.deviceSizeText; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400; font.variableAxes: ({ "opsz": 13 }); color: sheet.bodyInk; renderType: Text.NativeRendering }

        // === Right Column: Partition Information ===
        Text { anchors.left: parent.left; anchors.leftMargin: 356; y: 250.5; horizontalAlignment: Text.AlignLeft; text: qsTr("Partition Information"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 700; font.variableAxes: ({ "opsz": 13 }); color: sheet.ink; renderType: Text.NativeRendering }

        Text { anchors.left: parent.left; anchors.leftMargin: 348; y: 279; width: 61; horizontalAlignment: Text.AlignRight; text: qsTr("Name:"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400; font.variableAxes: ({ "opsz": 13 }); color: sheet.bodyInk; renderType: Text.NativeRendering }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 416; y: 274; width: 351.5; height: 26; radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: nameInput.activeFocus ? (sheet.dark ? "#2f72a1" : "#8daef2") : sheet.fieldRim
            TextInput {
                id: nameInput
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
                color: sheet.ink
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.ink
                selectByMouse: true
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.applyNow(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.applyNow(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                onTextEdited: {
                    const next = sheet.partitions.slice();
                    if (next[sheet.selectedIndex]) {
                        next[sheet.selectedIndex] = Object.assign({}, next[sheet.selectedIndex], { name: text });
                        sheet.partitions = next;
                        sheet.hasChanges = true;
                        pieCanvas.requestPaint();
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            nameInput.forceActiveFocus();
                            partNameCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: partNameCtxMenu
                    onAboutToShow: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen++
                    onAboutToHide: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen = Math.max(0, sheet.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: nameInput.canUndo; onTriggered: { nameInput.undo(); nameInput.textEdited(); } }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: nameInput.canRedo; onTriggered: { nameInput.redo(); nameInput.textEdited(); } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: nameInput.selectedText.length > 0; onTriggered: { nameInput.cut(); nameInput.textEdited(); } }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: nameInput.canPaste; onTriggered: { nameInput.paste(); nameInput.textEdited(); } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: nameInput.text.length > 0; onTriggered: nameInput.selectAll() }
                }
            }
        }

        Text { anchors.left: parent.left; anchors.leftMargin: 348; y: 311; width: 61; horizontalAlignment: Text.AlignRight; text: qsTr("Format:"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400; font.variableAxes: ({ "opsz": 13 }); color: sheet.bodyInk; renderType: Text.NativeRendering }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 417; y: 307; width: 350; height: 24; radius: 6
            color: fmtMa.pressed ? sheet.btnPressed : sheet.wellBtnFace
            Text {
                anchors.left: parent.left; anchors.leftMargin: 12; anchors.right: parent.right; anchors.rightMargin: 22
                anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
                horizontalAlignment: Text.AlignLeft; elide: Text.ElideRight
                text: sheet.currentPart.format
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400; font.variableAxes: ({ "opsz": 13 })
                color: sheet.bodyInk; renderType: Text.NativeRendering
            }
            Canvas {
                width: 10; height: 14
                anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                property color inkColor: sheet.ink
                onInkColorChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = inkColor; ctx.lineWidth = 1.55; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(2.4, 5.4); ctx.lineTo(5, 2.8); ctx.lineTo(7.6, 5.4); ctx.moveTo(2.4, 8.6); ctx.lineTo(5, 11.2); ctx.lineTo(7.6, 8.6); ctx.stroke();
                }
            }
            MouseArea { id: fmtMa; anchors.fill: parent; onClicked: sheet.openPopup = (sheet.openPopup === "format" ? "" : "format") }
        }

        Text { anchors.left: parent.left; anchors.leftMargin: 348; y: 343; width: 61; horizontalAlignment: Text.AlignRight; text: qsTr("Size:"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400; font.variableAxes: ({ "opsz": 13 }); color: sheet.bodyInk; renderType: Text.NativeRendering }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 416; y: 338; width: 66; height: 26; radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: sizeInput.activeFocus ? (sheet.dark ? "#2f72a1" : "#8daef2") : sheet.fieldRim
            TextInput {
                id: sizeInput
                enabled: sheet.canResize
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
                color: sheet.canResize ? sheet.ink : sheet.disabledInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.ink
                selectByMouse: true
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.applyNow(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.applyNow(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                Keys.onUpPressed: {
                    const v = parseFloat(text);
                    if (!isNaN(v)) { text = String(Math.round((v + 1) * 100) / 100); textEdited(); }
                }
                Keys.onDownPressed: {
                    const v = parseFloat(text);
                    if (!isNaN(v) && v > 1) { text = String(Math.max(1, Math.round((v - 1) * 100) / 100)); textEdited(); }
                }
                onTextEdited: {
                    const v = parseFloat(text);
                    if (!isNaN(v) && v > 0) {
                        const gb = sheet.sizeUnit === "MB" ? v / 1000 : sheet.sizeUnit === "TB" ? v * 1000 : v;
                        const next = sheet.partitions.slice();
                        if (next[sheet.selectedIndex]) {
                            next[sheet.selectedIndex] = Object.assign({}, next[sheet.selectedIndex], { sizeGB: gb });
                            sheet.partitions = next;
                            sheet.hasChanges = true;
                            pieCanvas.requestPaint();
                        }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            sizeInput.forceActiveFocus();
                            partSizeCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: partSizeCtxMenu
                    onAboutToShow: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen++
                    onAboutToHide: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen = Math.max(0, sheet.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: sizeInput.canUndo; onTriggered: { sizeInput.undo(); sizeInput.textEdited(); } }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: sizeInput.canRedo; onTriggered: { sizeInput.redo(); sizeInput.textEdited(); } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: sizeInput.selectedText.length > 0; onTriggered: { sizeInput.cut(); sizeInput.textEdited(); } }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: sizeInput.selectedText.length > 0; onTriggered: sizeInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: sizeInput.canPaste; onTriggered: { sizeInput.paste(); sizeInput.textEdited(); } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: sizeInput.text.length > 0; onTriggered: sizeInput.selectAll() }
                }
            }
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 489; y: 339; width: 67.5; height: 24; radius: 6
            color: unitMa.pressed ? sheet.btnPressed : sheet.wellBtnFace
            Text {
                anchors.left: parent.left; anchors.leftMargin: 12; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
                text: sheet.sizeUnit
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400; font.variableAxes: ({ "opsz": 13 })
                color: sheet.bodyInk; renderType: Text.NativeRendering
            }
            Canvas {
                width: 10; height: 14
                anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                property color inkColor: sheet.ink
                onInkColorChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = inkColor; ctx.lineWidth = 1.55; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(2.4, 5.4); ctx.lineTo(5, 2.8); ctx.lineTo(7.6, 5.4); ctx.moveTo(2.4, 8.6); ctx.lineTo(5, 11.2); ctx.lineTo(7.6, 8.6); ctx.stroke();
                }
            }
            MouseArea { id: unitMa; anchors.fill: parent; onClicked: sheet.openPopup = (sheet.openPopup === "unit" ? "" : "unit") }
        }

        // Format / Unit popups
        Rectangle {
            visible: sheet.openPopup === "format"
            z: 30; anchors.left: parent.left; anchors.leftMargin: 417; y: 333; width: 260; height: fmtCol.implicitHeight + 8; radius: 7
            color: sheet.dark ? "#2b2b2b" : "#f8f8f8"; border.width: 1; border.color: sheet.dark ? "#464646" : "#d8d8d8"
            Column {
                id: fmtCol; anchors.left: parent.left; anchors.leftMargin: 4; anchors.right: parent.right; anchors.rightMargin: 4; y: 4
                Repeater {
                    model: [
                        { key: "APFS", label: "APFS" },
                        { key: "APFS (Encrypted)", label: qsTr("APFS (Encrypted)") },
                        { key: "Mac OS Extended", label: qsTr("HFS+ (Journaled)") },
                        { key: "Btrfs", label: "Btrfs" },
                        { key: "ext4", label: "ext4" },
                        { key: "ExFAT", label: "ExFAT" },
                        { key: "MS-DOS (FAT)", label: qsTr("MS-DOS (FAT)") },
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        width: parent.width; height: 22; radius: 4
                        color: fMa.containsMouse ? "#017aff" : "transparent"
                        Text { anchors.left: parent.left; anchors.leftMargin: 16; anchors.verticalCenter: parent.verticalCenter; text: modelData.label; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: sheet.dark ? 500 : 400; font.variableAxes: ({ "opsz": 12 }); color: fMa.containsMouse ? "#ffffff" : sheet.bodyInk; renderType: Text.NativeRendering }
                        MouseArea {
                            id: fMa; anchors.fill: parent; hoverEnabled: true
                            onClicked: {
                                const next = sheet.partitions.slice();
                                next[sheet.selectedIndex] = Object.assign({}, next[sheet.selectedIndex], { format: modelData.key });
                                sheet.partitions = next;
                                sheet.hasChanges = true;
                                sheet.openPopup = "";
                            }
                        }
                    }
                }
            }
        }
        Rectangle {
            visible: sheet.openPopup === "unit"
            z: 30; anchors.left: parent.left; anchors.leftMargin: 489; y: 365; width: 72; height: unitCol.implicitHeight + 8; radius: 7
            color: sheet.dark ? "#2b2b2b" : "#f8f8f8"; border.width: 1; border.color: sheet.dark ? "#464646" : "#d8d8d8"
            Column {
                id: unitCol; anchors.left: parent.left; anchors.leftMargin: 4; anchors.right: parent.right; anchors.rightMargin: 4; y: 4
                Repeater {
                    model: ["MB", "GB", "TB"]
                    delegate: Rectangle {
                        required property string modelData
                        width: parent.width; height: 22; radius: 4
                        color: uMa.containsMouse ? "#017aff" : "transparent"
                        Text { anchors.left: parent.left; anchors.leftMargin: 14; anchors.verticalCenter: parent.verticalCenter; text: modelData; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: sheet.dark ? 500 : 400; font.variableAxes: ({ "opsz": 12 }); color: uMa.containsMouse ? "#ffffff" : sheet.bodyInk; renderType: Text.NativeRendering }
                        MouseArea {
                            id: uMa; anchors.fill: parent; hoverEnabled: true
                            onClicked: { sheet.sizeUnit = modelData; sheet.openPopup = ""; sheet.syncFields(); }
                        }
                    }
                }
            }
        }

        // Partition used size & resize note (x=417, y=371)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 417; y: 371; width: 348
            horizontalAlignment: Text.AlignLeft
            wrapMode: Text.WordWrap
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            text: sheet.usedNote !== ""
                ? sheet.usedNote
                : (qsTr("This volume has %1 used space.").arg(sheet.sizeUnit === "MB"
                    ? ((sheet.currentPart.usedGB || 0) * 1000).toFixed(1) + " MB"
                    : Number(sheet.currentPart.usedGB || 0).toFixed(1) + " GB")
                   + (sheet.canResize ? "" : ("\n" + qsTr("This volume can’t be resized."))))
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400; font.variableAxes: ({ "opsz": 11 }); color: sheet.bodyInk; renderType: Text.NativeRendering
        }

        // === Bottom Footer Buttons (y=473.5) ===
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 473.5; width: 24; height: 24; radius: 12
            color: helpMa.pressed ? sheet.btnPressed : sheet.btnFace
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: -1.5; text: "?"; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: 500; font.variableAxes: ({ "opsz": 15 }); color: sheet.bodyInk; renderType: Text.NativeRendering }
            MouseArea { id: helpMa; anchors.fill: parent; onClicked: sheet.helpOpen = !sheet.helpOpen }
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 56; y: 473.5; width: 63.5; height: 24; radius: 6
            color: !sheet.hasChanges ? sheet.btnDisabled : (revMa.pressed ? sheet.btnPressed : sheet.btnFace)
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0; text: qsTr("Revert"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400; font.variableAxes: ({ "opsz": 13 }); color: sheet.hasChanges ? sheet.bodyInk : sheet.disabledInk; renderType: Text.NativeRendering }
            MouseArea { id: revMa; anchors.fill: parent; enabled: sheet.hasChanges; onClicked: sheet.revert() }
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 614; y: 473.5; width: 70; height: 24; radius: 6
            color: canMa.pressed ? sheet.btnPressed : sheet.btnFace
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0; text: qsTr("Cancel"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400; font.variableAxes: ({ "opsz": 13 }); color: sheet.bodyInk; renderType: Text.NativeRendering }
            MouseArea { id: canMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 696; y: 473.5; width: 70; height: 24; radius: 6
            color: !sheet.hasChanges ? sheet.btnDisabled : (appMa.pressed ? Theme.accent.pressed : Theme.accent.bg)
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0; text: qsTr("Apply"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.hasChanges ? 500 : 400; font.variableAxes: ({ "opsz": 13 }); color: sheet.hasChanges ? "#ffffff" : sheet.disabledInk; renderType: Text.NativeRendering }
            MouseArea { id: appMa; anchors.fill: parent; enabled: sheet.hasChanges; onClicked: sheet.applyNow() }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
        if (sheet.openPopup !== "") sheet.openPopup = "";
        else if (sheet.helpOpen) sheet.helpOpen = false;
        else sheet.dismiss();
    }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: { if (sheet.openPopup !== "") sheet.openPopup = ""; else if (sheet.helpOpen) sheet.helpOpen = false; else sheet.dismiss(); }
    }


    FocusTrap {
        active: sheet.visible
        paused: sheet.helpOpen
        target: card
    }
}
