import QtQuick
import QtQuick.Effects
import Ambrosia
import DiskUtility

// Edit ▸ Partition… & Toolbar Partition button, pixel-matched to macOS 26
// Disk Utility's SUPartitionSheetController.nib (800×490 pt modal sheet:
// interactive partition pie chart, [ + | − ] segmented bar, recessed center
// well, Device Information, Partition Information Name/Format/Size+Unit,
// ? help button, Revert, Cancel, Apply).
Item {
    id: sheet

    required property var window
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
    property var onApply: null

    readonly property var currentPart: (selectedIndex >= 0 && selectedIndex < partitions.length)
        ? partitions[selectedIndex] : { name: "", format: "APFS", sizeGB: 0, usedGB: 0 }
    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellFill: Theme.dark ? "#1d1d1d" : "#f9f9f9"
    readonly property color wellRim: Theme.dark ? "#1a1a1a" : "#e4e4e4"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#3a3a3a" : "#e0e0e0"
    readonly property color btnFace: Theme.dark ? "#363636" : "#efefef"
    readonly property color wellBtnFace: Theme.dark ? "#353535" : "#e9e9e9"
    readonly property color btnPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color divColor: Theme.dark ? "#707070" : "#bcbcbc"
    readonly property color ink: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: Theme.dark ? "#e5e5e5" : "#262626"
    readonly property color disabledInk: Theme.dark ? "#666666" : "#b8b8b8"

    function open(iconKind, devName, devModel, scheme, sizeStr, totalGbVal, parts, then) {
        icon = iconKind || "internal";
        deviceName = devName || "Disk";
        deviceModel = devModel || devName || "Disk";
        schemeName = scheme || "GUID Partition Map";
        deviceSizeText = sizeStr || "500 GB";
        totalGB = Math.max(1, totalGbVal || 500);
        const list = (parts && parts.length > 0) ? parts : [{ name: devName || "Untitled", format: "APFS", sizeGB: totalGB, usedGB: 0 }];
        partitions = list.map(p => ({ name: p.name, format: p.format, sizeGB: p.sizeGB, usedGB: p.usedGB || 0 }));
        initialPartitions = list.map(p => ({ name: p.name, format: p.format, sizeGB: p.sizeGB, usedGB: p.usedGB || 0 }));
        selectedIndex = 0;
        sizeUnit = "GB";
        openPopup = "";
        helpOpen = false;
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
        const half = Math.max(1, next[idx].sizeGB / 2);
        next[idx].sizeGB = half;
        next.splice(idx + 1, 0, { name: "Untitled " + (next.length + 1), format: next[idx].format, sizeGB: half, usedGB: 0 });
        partitions = next;
        selectedIndex = idx + 1;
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
        syncFields();
    }

    function revert() {
        partitions = initialPartitions.map(p => ({ name: p.name, format: p.format, sizeGB: p.sizeGB, usedGB: p.usedGB }));
        selectedIndex = 0;
        syncFields();
    }

    function dismiss() {
        openPopup = "";
        helpOpen = false;
        visible = false;
        if (window && window.takeKeys) window.takeKeys();
    }

    function applyNow() {
        const cb = onApply;
        const res = partitions.slice();
        dismiss();
        if (cb) cb(res);
    }

    anchors.fill: parent
    visible: false

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#44000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 800
        height: 490
        radius: 16
        color: sheet.ground
        border.width: 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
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

        // 64×64 Disk Icon (x=25, y=20)
        DiskIcon {
            visible: sheet.showIcon
            x: 25; y: 20
            kind: sheet.icon
        }

        // Heading: x=105, y=20, 13 pt Bold
        Text {
            x: 105; y: 20; width: 675
            elide: Text.ElideRight
            text: "Partition device “" + sheet.deviceName + "”?"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 700
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Description: x=105, y=44, w=677, 11 pt Regular
        Text {
            x: 105; y: 44; width: 677
            wrapMode: Text.WordWrap
            text: "Click add (+) to increase the number of partitions on the device. Click on each partition to change the name and format. Drag the resize control or enter the size of each partition and click Apply."
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            lineHeight: 1.25
            color: sheet.bodyInk
            renderType: Text.NativeRendering
        }

        // Recessed central well (y=92..426, height=334)
        Rectangle {
            x: 0; y: 92; width: 800; height: 334
            color: sheet.wellFill

            Rectangle { x: 0; y: 0; width: parent.width; height: 1; color: sheet.wellRim }
            Rectangle { x: 0; y: parent.height - 1; width: parent.width; height: 1; color: sheet.wellRim }
        }

        // Interactive Partition Pie Chart (x=20, y=101, 271.5×271.5)
        Canvas {
            id: pieCanvas
            visible: sheet.showPie
            x: 20; y: 101; width: 271.5; height: 271.5
            property int sel: sheet.selectedIndex
            property bool dark: Theme.dark
            onSelChanged: requestPaint()
            onDarkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                const cx = width / 2, cy = height / 2, r = 122;
                const total = Math.max(0.01, sheet.partitions.reduce((s, p) => s + Math.max(0.1, p.sizeGB), 0));
                let a0 = -Math.PI / 2;
                const fills = dark ? ["#2e4f78", "#2d5f4e", "#5b4875", "#705330"] : ["#cde5ff", "#cef0e1", "#e5d8fa", "#fde8c8"];
                const selFill = dark ? "#017aff" : "#6ab2ff";
                for (let i = 0; i < sheet.partitions.length; i++) {
                    const p = sheet.partitions[i];
                    const span = (Math.max(0.1, p.sizeGB) / total) * Math.PI * 2;
                    ctx.beginPath();
                    ctx.moveTo(cx, cy);
                    ctx.arc(cx, cy, r, a0, a0 + span);
                    ctx.closePath();
                    ctx.fillStyle = (i === sheet.selectedIndex) ? selFill : fills[i % fills.length];
                    ctx.fill();
                    ctx.strokeStyle = dark ? "#1d1d1d" : "#f9f9f9";
                    ctx.lineWidth = 2;
                    ctx.stroke();

                    // Label in slice
                    const mid = a0 + span / 2;
                    const lr = sheet.partitions.length === 1 ? 0 : r * 0.56;
                    ctx.fillStyle = (i === sheet.selectedIndex && dark) ? "#ffffff" : (dark ? "#e8e8e8" : "#1d1d1d");
                    ctx.font = "600 12px Inter, sans-serif";
                    ctx.textAlign = "center";
                    ctx.textBaseline = "middle";
                    ctx.fillText(p.name, cx + Math.cos(mid) * lr, cy + Math.sin(mid) * lr);
                    a0 += span;
                }
                ctx.beginPath();
                ctx.arc(cx, cy, r, 0, Math.PI * 2);
                ctx.strokeStyle = dark ? "#4a4a4a" : "#c8c8c8";
                ctx.lineWidth = 1;
                ctx.stroke();
            }

            MouseArea {
                anchors.fill: parent
                onClicked: (mouse) => {
                    const dx = mouse.x - width / 2, dy = mouse.y - height / 2;
                    if (dx * dx + dy * dy > 124 * 124) return;
                    let ang = Math.atan2(dy, dx) + Math.PI / 2;
                    if (ang < 0) ang += Math.PI * 2;
                    const frac = ang / (Math.PI * 2);
                    const total = Math.max(0.01, sheet.partitions.reduce((s, p) => s + Math.max(0.1, p.sizeGB), 0));
                    let acc = 0;
                    for (let i = 0; i < sheet.partitions.length; i++) {
                        acc += Math.max(0.1, sheet.partitions[i].sizeGB) / total;
                        if (frac <= acc) {
                            sheet.selectedIndex = i;
                            sheet.syncFields();
                            break;
                        }
                    }
                }
            }
        }

        // [ + | − ] Segmented Control (x=124, y=380.5, w=64, h=28.5, radius=6)
        Rectangle {
            x: 124; y: 380.5; width: 64; height: 28.5; radius: 6
            color: sheet.wellBtnFace

            // Plus segment
            Item {
                x: 0; y: 0; width: 32; height: parent.height
                Canvas {
                    anchors.centerIn: parent; width: 12; height: 12
                    property color stroke: sheet.bodyInk
                    onStrokeChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = stroke; ctx.lineWidth = 1.4; ctx.lineCap = "round";
                        ctx.beginPath(); ctx.moveTo(6, 1.5); ctx.lineTo(6, 10.5); ctx.moveTo(1.5, 6); ctx.lineTo(10.5, 6); ctx.stroke();
                    }
                }
                MouseArea { anchors.fill: parent; onClicked: sheet.addPartition() }
            }

            Rectangle { x: 31.5; y: 6; width: 1; height: 16.5; color: sheet.divColor }

            // Minus segment
            Item {
                x: 32; y: 0; width: 32; height: parent.height
                Canvas {
                    anchors.centerIn: parent; width: 12; height: 12
                    property color stroke: sheet.partitions.length > 1 ? sheet.bodyInk : sheet.disabledInk
                    onStrokeChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = stroke; ctx.lineWidth = 1.4; ctx.lineCap = "round";
                        ctx.beginPath(); ctx.moveTo(1.5, 6); ctx.lineTo(10.5, 6); ctx.stroke();
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: sheet.partitions.length > 1
                    onClicked: sheet.removePartition()
                }
            }
        }

        // === Right Column: Device Information (y=126.5..214) ===
        Text { x: 323.5; y: 126.5; text: "Device Information"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 700; color: sheet.ink; renderType: Text.NativeRendering }

        Text { x: 321.5; y: 150.5; width: 57; horizontalAlignment: Text.AlignRight; text: "Device:"; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }
        Text { x: 384.5; y: 150.5; width: 395; elide: Text.ElideRight; text: sheet.deviceModel; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }

        Text { x: 321.5; y: 174.5; width: 57; horizontalAlignment: Text.AlignRight; text: "Scheme:"; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }
        Text { x: 384.5; y: 174.5; width: 395; elide: Text.ElideRight; text: sheet.schemeName; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }

        Text { x: 321.5; y: 198.5; width: 57; horizontalAlignment: Text.AlignRight; text: "Size:"; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }
        Text { x: 384.5; y: 198.5; width: 395; elide: Text.ElideRight; text: sheet.deviceSizeText; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }

        // === Right Column: Partition Information (y=234.5..410) ===
        Text { x: 323.5; y: 234.5; text: "Partition Information"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 700; color: sheet.ink; renderType: Text.NativeRendering }

        Text { x: 321.5; y: 262.5; width: 57; horizontalAlignment: Text.AlignRight; text: "Name:"; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }
        Rectangle {
            x: 383.5; y: 257.5; width: 397.5; height: 26; radius: 6
            color: sheet.fieldFill
            border.width: 1
            border.color: nameInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: nameInput
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont; font.pixelSize: 13
                color: sheet.ink; clip: true
                onTextEdited: {
                    const next = sheet.partitions.slice();
                    if (next[sheet.selectedIndex]) {
                        next[sheet.selectedIndex] = Object.assign({}, next[sheet.selectedIndex], { name: text });
                        sheet.partitions = next;
                        pieCanvas.requestPaint();
                    }
                }
            }
        }

        Text { x: 321.5; y: 294.5; width: 57; horizontalAlignment: Text.AlignRight; text: "Format:"; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }
        Rectangle {
            x: 384.5; y: 290.5; width: 395.5; height: 24; radius: 6
            color: fmtMa.pressed ? sheet.btnPressed : sheet.wellBtnFace
            Text {
                x: 12; anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 34; elide: Text.ElideRight
                text: sheet.currentPart.format
                font.family: Theme.uiFont; font.pixelSize: 13
                color: sheet.bodyInk; renderType: Text.NativeRendering
            }
            Canvas {
                width: 10; height: 14
                anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                property color inkColor: sheet.ink
                onInkColorChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = inkColor; ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(2, 5.2); ctx.lineTo(5, 2.2); ctx.lineTo(8, 5.2); ctx.moveTo(2, 8.8); ctx.lineTo(5, 11.8); ctx.lineTo(8, 8.8); ctx.stroke();
                }
            }
            MouseArea { id: fmtMa; anchors.fill: parent; onClicked: sheet.openPopup = (sheet.openPopup === "format" ? "" : "format") }
        }

        Text { x: 321.5; y: 326.5; width: 57; horizontalAlignment: Text.AlignRight; text: "Size:"; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }
        Rectangle {
            x: 383.5; y: 321.5; width: 66; height: 26; radius: 6
            color: sheet.fieldFill
            border.width: 1
            border.color: sizeInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: sizeInput
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont; font.pixelSize: 13
                color: sheet.ink; clip: true
                onTextEdited: {
                    const v = parseFloat(text);
                    if (!isNaN(v) && v > 0) {
                        const gb = sheet.sizeUnit === "MB" ? v / 1000 : sheet.sizeUnit === "TB" ? v * 1000 : v;
                        const next = sheet.partitions.slice();
                        if (next[sheet.selectedIndex]) {
                            next[sheet.selectedIndex] = Object.assign({}, next[sheet.selectedIndex], { sizeGB: gb });
                            sheet.partitions = next;
                            pieCanvas.requestPaint();
                        }
                    }
                }
            }
        }
        Rectangle {
            x: 456.5; y: 322.5; width: 67.5; height: 24; radius: 6
            color: unitMa.pressed ? sheet.btnPressed : sheet.wellBtnFace
            Text {
                x: 12; anchors.verticalCenter: parent.verticalCenter
                text: sheet.sizeUnit
                font.family: Theme.uiFont; font.pixelSize: 13
                color: sheet.bodyInk; renderType: Text.NativeRendering
            }
            Canvas {
                width: 10; height: 14
                anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                property color inkColor: sheet.ink
                onInkColorChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = inkColor; ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(2, 5.2); ctx.lineTo(5, 2.2); ctx.lineTo(8, 5.2); ctx.moveTo(2, 8.8); ctx.lineTo(5, 11.8); ctx.lineTo(8, 8.8); ctx.stroke();
                }
            }
            MouseArea { id: unitMa; anchors.fill: parent; onClicked: sheet.openPopup = (sheet.openPopup === "unit" ? "" : "unit") }
        }

        // Format / Unit popups
        Rectangle {
            visible: sheet.openPopup === "format"
            z: 30; x: 384.5; y: 316.5; width: 260; height: fmtCol.implicitHeight + 8; radius: 7
            color: Theme.dark ? "#2b2b2b" : "#f8f8f8"; border.width: 1; border.color: Theme.dark ? "#464646" : "#d8d8d8"
            Column {
                id: fmtCol; x: 4; y: 4; width: parent.width - 8
                Repeater {
                    model: ["APFS", "APFS (Encrypted)", "Btrfs", "ext4", "ExFAT", "MS-DOS (FAT)"]
                    delegate: Rectangle {
                        required property string modelData
                        width: parent.width; height: 22; radius: 4
                        color: fMa.containsMouse ? "#017aff" : "transparent"
                        Text { x: 16; anchors.verticalCenter: parent.verticalCenter; text: modelData; font.family: Theme.uiFont; font.pixelSize: 12; color: fMa.containsMouse ? "#ffffff" : sheet.bodyInk; renderType: Text.NativeRendering }
                        MouseArea {
                            id: fMa; anchors.fill: parent; hoverEnabled: true
                            onClicked: {
                                const next = sheet.partitions.slice();
                                next[sheet.selectedIndex] = Object.assign({}, next[sheet.selectedIndex], { format: modelData });
                                sheet.partitions = next;
                                sheet.openPopup = "";
                            }
                        }
                    }
                }
            }
        }
        Rectangle {
            visible: sheet.openPopup === "unit"
            z: 30; x: 456.5; y: 348.5; width: 72; height: unitCol.implicitHeight + 8; radius: 7
            color: Theme.dark ? "#2b2b2b" : "#f8f8f8"; border.width: 1; border.color: Theme.dark ? "#464646" : "#d8d8d8"
            Column {
                id: unitCol; x: 4; y: 4; width: parent.width - 8
                Repeater {
                    model: ["MB", "GB", "TB"]
                    delegate: Rectangle {
                        required property string modelData
                        width: parent.width; height: 22; radius: 4
                        color: uMa.containsMouse ? "#017aff" : "transparent"
                        Text { x: 14; anchors.verticalCenter: parent.verticalCenter; text: modelData; font.family: Theme.uiFont; font.pixelSize: 12; color: uMa.containsMouse ? "#ffffff" : sheet.bodyInk; renderType: Text.NativeRendering }
                        MouseArea {
                            id: uMa; anchors.fill: parent; hoverEnabled: true
                            onClicked: { sheet.sizeUnit = modelData; sheet.openPopup = ""; sheet.syncFields(); }
                        }
                    }
                }
            }
        }

        // Partition used size & footnote
        Text {
            x: 384.5; y: 354.5
            text: Number(sheet.currentPart.usedGB || 0).toFixed(1) + " GB used"
            font.family: Theme.uiFont; font.pixelSize: 11; color: sheet.bodyInk; renderType: Text.NativeRendering
        }
        Text {
            x: 384.5; y: 391
            text: "* Small partition shown larger than actual size."
            font.family: Theme.uiFont; font.pixelSize: 11; color: sheet.bodyInk; renderType: Text.NativeRendering
        }

        // === Bottom Footer Buttons (y=446) ===
        Rectangle {
            x: 20; y: 446; width: 24; height: 24; radius: 12
            color: helpMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text { anchors.centerIn: parent; text: "?"; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }
            MouseArea { id: helpMa; anchors.fill: parent; onClicked: sheet.helpOpen = !sheet.helpOpen }
        }
        Rectangle {
            x: 56; y: 446; width: 63.5; height: 24; radius: 6
            color: revMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text { anchors.centerIn: parent; text: "Revert"; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }
            MouseArea { id: revMa; anchors.fill: parent; onClicked: sheet.revert() }
        }
        Rectangle {
            x: 628; y: 446; width: 70; height: 24; radius: 6
            color: canMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }
            MouseArea { id: canMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }
        Rectangle {
            x: 710; y: 446; width: 70; height: 24; radius: 6
            color: appMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text { anchors.centerIn: parent; text: "Apply"; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }
            MouseArea { id: appMa; anchors.fill: parent; onClicked: sheet.applyNow() }
        }
    }
}
