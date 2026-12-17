import QtQuick
import QtQuick.Effects
import Ambrosia
import Files

// View ▸ Show View Options (⌘J), pixel-matched to macOS 26 Finder's
// ViewOptionsWindow.nib (236 pt wide utility panel; Icon view content 236×509 pt,
// plus List, Column, and Gallery view modes matching the nib's NSTabView).
Item {
    id: sheet

    required property var finder
    property bool activeControls: true
    property bool alwaysOpen: false
    property bool browseInView: false
    property string groupBy: "None"
    property int gridSpacing: 54
    property int textSize: 12
    property bool labelRight: false
    property bool showItemInfo: false
    property bool showIconPreview: true
    property string backgroundMode: "default" // "default" | "color" | "picture"
    property color backgroundColor: "#ffffff"
    property bool listLargeIcon: false
    property bool listRelativeDates: true
    property bool listCalcSizes: false
    property bool colShowIcons: true
    property bool colResizeToFit: false
    property int galleryThumbSize: 1 // 0 small, 1 medium, 2 large
    property bool galleryShowFilename: true
    property string openPopup: ""

    readonly property string mode: finder ? finder.view : "icon"
    readonly property string viewLabel: mode === "icon" ? "icon view"
        : mode === "list" ? "list view"
        : mode === "column" ? "column view" : "gallery view"
    readonly property string sortLabel: {
        const col = finder && finder.model ? finder.model.sortColumn : "name";
        if (col === "kind") return "Kind";
        if (col === "date") return "Date Modified";
        if (col === "size") return "Size";
        return "Name";
    }
    readonly property int bodyHeight: mode === "icon" ? 509
        : mode === "list" ? 548
        : mode === "column" ? 290 : 352

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color sepColor: Theme.dark ? "#424242" : "#eaeaea"
    readonly property color ctrlFill: Theme.dark ? "#363636" : "#efefef"
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color cbOff: Theme.dark ? "#3d3d3d" : "#ebebeb"
    readonly property color cbDisabled: Theme.dark ? "#2f2f2f" : "#f5f5f5"
    readonly property color cbOnBg: activeControls ? "#017aff" : (Theme.dark ? "#484848" : "#e2e2e2")
    readonly property color cbOnInk: activeControls ? "#ffffff" : (Theme.dark ? "#e7e7e7" : "#2c2c2c")
    readonly property color trackFill: activeControls ? "#017aff" : (Theme.dark ? "#5d5d5d" : "#d0d0d0")
    readonly property color trackBg: Theme.dark ? "#3d3d3d" : "#ebebeb"
    readonly property color tickColor: Theme.dark ? "#5c5c5c" : "#d0d0d0"
    readonly property color iconGlyph: Theme.dark ? "#a7a7a7" : "#919191"
    readonly property color ink: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: Theme.dark ? "#e5e5e5" : "#262626"
    readonly property color disabledInk: Theme.dark ? "#666666" : "#b8b8b8"

    function open() {
        openPopup = "";
        visible = true;
    }

    function dismiss() {
        openPopup = "";
        visible = false;
        if (finder && finder.panelFocus) finder.panelFocus();
    }

    function applySort(label) {
        if (!finder || !finder.sortBy) return;
        if (label === "Kind") finder.sortBy("kind");
        else if (label === "Date Modified") finder.sortBy("date");
        else if (label === "Size") finder.sortBy("size");
        else finder.sortBy("name");
    }

    function useAsDefaults() {
        if (!finder) return;
        if (finder.iconSize !== undefined) finder.iconSize = finder.iconSize;
    }

    visible: false

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: {
            if (sheet.openPopup !== "") sheet.openPopup = "";
            else sheet.dismiss();
        }
        onWheel: (wheel) => wheel.accepted = true
    }

    component HSep: Rectangle {
        x: 0; width: 236; height: 1
        color: sheet.sepColor
    }

    component MiniCheck: Item {
        id: mc
        property string label: ""
        property bool checked: false
        property bool checkEnabled: true
        signal toggled()
        height: 14
        width: 210

        Rectangle {
            id: box
            x: 0; y: 0; width: 14; height: 14; radius: 3.5
            color: !mc.checkEnabled ? sheet.cbDisabled
                : mc.checked ? sheet.cbOnBg : sheet.cbOff

            Canvas {
                visible: mc.checked
                anchors.fill: parent
                property color stroke: sheet.cbOnInk
                onStrokeChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = stroke;
                    ctx.lineWidth = 1.65;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(3.4, 7.2);
                    ctx.lineTo(5.9, 9.8);
                    ctx.lineTo(10.6, 4.3);
                    ctx.stroke();
                }
            }
        }

        Label {
            x: 18
            anchors.verticalCenter: box.verticalCenter
            text: mc.label
            font.pixelSize: 11
            font.weight: 400
            color: mc.checkEnabled ? sheet.bodyInk : sheet.disabledInk
        }

        MouseArea {
            anchors.fill: parent
            enabled: mc.checkEnabled
            onClicked: {
                sheet.openPopup = "";
                mc.toggled();
            }
        }
    }

    component MiniRadio: Item {
        id: mr
        property string label: ""
        property bool checked: false
        signal selected()
        height: 14
        width: Math.max(56, 20 + rLbl.implicitWidth)

        Rectangle {
            id: ring
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: mr.checked ? sheet.cbOnBg : sheet.cbOff

            Rectangle {
                visible: mr.checked
                x: 4.5; y: 4.5; width: 5; height: 5; radius: 2.5
                color: sheet.cbOnInk
            }
        }

        Label {
            id: rLbl
            x: 18
            anchors.verticalCenter: ring.verticalCenter
            text: mr.label
            font.pixelSize: 11
            font.weight: 400
            color: sheet.bodyInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                sheet.openPopup = "";
                mr.selected();
            }
        }
    }

    component MiniPopUp: Item {
        id: mp
        property string popupId: ""
        property string current: ""
        property var items: []
        signal picked(string value)
        height: 20

        Rectangle {
            id: face
            anchors.fill: parent
            radius: 5
            color: popMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Label {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 28
                elide: Text.ElideRight
                text: mp.current
                font.pixelSize: 11
                font.weight: 400
                color: sheet.bodyInk
            }

            Canvas {
                width: 9; height: 12
                anchors.right: parent.right
                anchors.rightMargin: 6.5
                anchors.verticalCenter: parent.verticalCenter
                property color inkColor: sheet.ink
                onInkColorChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = inkColor;
                    ctx.lineWidth = 1.25;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.0, 4.5);
                    ctx.lineTo(4.5, 2.0);
                    ctx.lineTo(7.0, 4.5);
                    ctx.moveTo(2.0, 7.5);
                    ctx.lineTo(4.5, 10.0);
                    ctx.lineTo(7.0, 7.5);
                    ctx.stroke();
                }
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            onClicked: sheet.openPopup = (sheet.openPopup === mp.popupId ? "" : mp.popupId)
        }

        Rectangle {
            visible: sheet.openPopup === mp.popupId
            z: 40
            x: 0; y: mp.height + 2
            width: Math.max(mp.width, 118)
            height: popCol.implicitHeight + 8
            radius: 7
            color: Theme.dark ? "#2b2b2b" : "#f8f8f8"
            border.width: 1
            border.color: Theme.dark ? "#464646" : "#d8d8d8"

            Column {
                id: popCol
                x: 4; y: 4; width: parent.width - 8
                Repeater {
                    model: mp.items
                    delegate: Rectangle {
                        required property string modelData
                        width: parent.width; height: 20; radius: 4
                        color: itemMa.containsMouse ? "#017aff" : "transparent"
                        Label {
                            x: 16; anchors.verticalCenter: parent.verticalCenter
                            text: modelData
                            font.pixelSize: 11
                            color: itemMa.containsMouse ? "#ffffff" : sheet.ink
                        }
                        Label {
                            visible: modelData === mp.current
                            x: 4; anchors.verticalCenter: parent.verticalCenter
                            text: "✓"
                            font.pixelSize: 10
                            color: itemMa.containsMouse ? "#ffffff" : sheet.ink
                        }
                        MouseArea {
                            id: itemMa
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                sheet.openPopup = "";
                                mp.picked(modelData);
                            }
                        }
                    }
                }
            }
        }
    }

    component TickSlider: Item {
        id: ts
        property real minVal: 16
        property real maxVal: 128
        property real value: 64
        property int ticks: 9
        signal moved(real v)
        width: 132; height: 20

        readonly property real ratio: Math.max(0, Math.min(1, (value - minVal) / Math.max(1, maxVal - minVal)))
        readonly property real thumbW: 10
        readonly property real thumbH: 18
        readonly property real thumbX: ratio * (width - thumbW)

        // Track (y = 7..11, height 4 pt)
        Rectangle {
            x: 0; y: 7; width: ts.width; height: 4; radius: 2
            color: sheet.trackBg

            Rectangle {
                x: 0; y: 0
                width: Math.max(4, ts.thumbX + ts.thumbW / 2)
                height: 4; radius: 2
                color: sheet.trackFill
            }
        }

        // Tick dots below track (y = 14 pt, x from 4.5 to width-6)
        Repeater {
            model: ts.ticks
            delegate: Rectangle {
                required property int index
                x: 4.5 + (ts.ticks > 1 ? index * (ts.width - 10.5) / (ts.ticks - 1) : 0)
                y: 14
                width: 1.5; height: 1.5; radius: 0.75
                color: sheet.tickColor
            }
        }

        // macOS 26 vertical capsule thumb
        Rectangle {
            x: Math.round(ts.thumbX * 2) / 2
            y: -1
            width: ts.thumbW; height: ts.thumbH; radius: ts.thumbW / 2
            color: "#ffffff"
            border.width: Theme.dark ? 0 : 0.5
            border.color: Theme.dark ? "transparent" : "#d8d8d8"
        }

        MouseArea {
            anchors.fill: parent
            function update(mx) {
                const r = Math.max(0, Math.min(1, (mx - ts.thumbW / 2) / (ts.width - ts.thumbW)));
                ts.moved(ts.minVal + r * (ts.maxVal - ts.minVal));
            }
            onPressed: (mouse) => { sheet.openPopup = ""; update(mouse.x); }
            onPositionChanged: (mouse) => { if (pressed) update(mouse.x); }
        }
    }

    Rectangle {
        id: card
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        width: 236
        height: 28 + sheet.bodyHeight
        radius: 12
        color: sheet.ground
        border.width: 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.20
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 36
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: sheet.openPopup = ""
        }

        // 28 pt utility title bar
        Item {
            id: titleBar
            width: parent.width
            height: 28

            Rectangle {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                width: 12; height: 12; radius: 6
                color: "#ff5f57"
                MouseArea { anchors.fill: parent; onClicked: sheet.dismiss() }
            }

            Label {
                anchors.centerIn: parent
                width: parent.width - 56
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideMiddle
                text: sheet.finder ? sheet.finder.placeName : "Files"
                font.pixelSize: 12
                font.weight: 600
                color: sheet.ink
            }

            HSep { y: 27 }
        }

        // Body — exact ViewOptionsWindow.nib coordinates (236 × bodyHeight pt)
        Item {
            id: body
            x: 0; y: 28
            width: 236
            height: sheet.bodyHeight

            // Top section: Always open in / Browse in view (y = 0..56)
            MiniCheck {
                x: 20; y: 12
                label: "Always open in " + sheet.viewLabel
                checked: sheet.alwaysOpen
                onToggled: sheet.alwaysOpen = !sheet.alwaysOpen
            }
            MiniCheck {
                x: 30; y: 34
                label: "Browse in " + sheet.viewLabel
                checked: sheet.browseInView
                checkEnabled: sheet.alwaysOpen
                onToggled: sheet.browseInView = !sheet.browseInView
            }
            HSep { y: 55.5 }

            // Group By & Sort By (y = 57..121)
            Label {
                x: 20; y: 68
                text: "Group By:"
                font.pixelSize: 11; font.weight: 500
                color: sheet.ink
            }
            MiniPopUp {
                popupId: "groupBy"
                x: 102.5; y: 65; width: 113.5
                current: sheet.groupBy
                items: ["None", "Name", "Kind", "Date Modified", "Size"]
                onPicked: (v) => sheet.groupBy = v
            }

            Label {
                x: 20; y: 96
                text: "Sort By:"
                font.pixelSize: 11; font.weight: 500
                color: sheet.ink
            }
            MiniPopUp {
                popupId: "sortBy"
                x: 102.5; y: 93; width: 113.5
                current: sheet.sortLabel
                items: ["Name", "Kind", "Date Modified", "Size"]
                onPicked: (v) => sheet.applySort(v)
            }
            HSep { y: 120.5 }

            // === TAB 0: ICON VIEW ===
            Item {
                visible: sheet.mode === "icon"
                anchors.fill: parent

                Label {
                    x: 20; y: 130
                    text: "Icon size:"
                    font.pixelSize: 11; font.weight: 500
                    color: sheet.ink
                }
                Label {
                    x: 78; y: 130
                    readonly property int sz: sheet.finder ? sheet.finder.iconSize : 64
                    text: sz + " × " + sz
                    font.pixelSize: 11; font.weight: 500
                    color: sheet.ink
                }

                TickSlider {
                    x: 44; y: 147
                    minVal: 16; maxVal: 128; ticks: 9
                    value: sheet.finder ? sheet.finder.iconSize : 64
                    onMoved: (v) => { if (sheet.finder) sheet.finder.iconSize = Math.round(v / 4) * 4; }
                }

                Label {
                    x: 20; y: 175
                    text: "Grid spacing:"
                    font.pixelSize: 11; font.weight: 500
                    color: sheet.ink
                }

                // Small 2×2 grid icon (x=22.5, y=194.5, 12×12)
                Canvas {
                    x: 22.5; y: 194.5; width: 12; height: 12
                    property color stroke: sheet.iconGlyph
                    onStrokeChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = stroke;
                        ctx.lineWidth = 1.1;
                        const s = 4.6, g = 6.2;
                        for (let r = 0; r < 2; r++) {
                            for (let c = 0; c < 2; c++) {
                                ctx.beginPath();
                                ctx.roundedRect(0.6 + c * g, 0.6 + r * g, s, s, 1.0, 1.0);
                                ctx.stroke();
                            }
                        }
                    }
                }

                TickSlider {
                    x: 44; y: 192
                    minVal: 1; maxVal: 100; ticks: 8
                    value: sheet.gridSpacing
                    onMoved: (v) => sheet.gridSpacing = Math.round(v)
                }

                // Large 3×3 grid icon (x=187.5, y=188.5, 25×25)
                Canvas {
                    x: 187.5; y: 188.5; width: 25; height: 25
                    property color stroke: sheet.iconGlyph
                    onStrokeChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = stroke;
                        ctx.lineWidth = 1.6;
                        const s = 6.0, step = 8.4;
                        for (let r = 0; r < 3; r++) {
                            for (let c = 0; c < 3; c++) {
                                ctx.beginPath();
                                ctx.roundedRect(0.9 + c * step, 0.9 + r * step, s, s, 1.5, 1.5);
                                ctx.stroke();
                            }
                        }
                    }
                }

                HSep { y: 224.5 }

                Label {
                    x: 20; y: 237
                    text: "Text size:"
                    font.pixelSize: 11; font.weight: 500
                    color: sheet.ink
                }
                MiniPopUp {
                    popupId: "textSize"
                    x: 77.5; y: 234; width: 64
                    current: String(sheet.textSize)
                    items: ["10", "11", "12", "13", "14", "15", "16"]
                    onPicked: (v) => sheet.textSize = parseInt(v, 10)
                }

                Label {
                    x: 20; y: 262
                    text: "Label position:"
                    font.pixelSize: 11; font.weight: 500
                    color: sheet.ink
                }
                MiniRadio {
                    x: 20; y: 283
                    label: "Bottom"
                    checked: !sheet.labelRight
                    onSelected: sheet.labelRight = false
                }
                MiniRadio {
                    x: 84.5; y: 283
                    label: "Right"
                    checked: sheet.labelRight
                    onSelected: sheet.labelRight = true
                }

                HSep { y: 304.5 }

                MiniCheck {
                    x: 20; y: 314
                    label: "Show item info"
                    checked: sheet.showItemInfo
                    onToggled: sheet.showItemInfo = !sheet.showItemInfo
                }
                MiniCheck {
                    x: 20; y: 334
                    label: "Show icon preview"
                    checked: sheet.showIconPreview
                    onToggled: sheet.showIconPreview = !sheet.showIconPreview
                }

                HSep { y: 375.5 }

                Label {
                    x: 20; y: 385
                    text: "Background:"
                    font.pixelSize: 11; font.weight: 500
                    color: sheet.ink
                }
                MiniRadio {
                    x: 20; y: 402
                    label: "Default"
                    checked: sheet.backgroundMode === "default"
                    onSelected: sheet.backgroundMode = "default"
                }
                MiniRadio {
                    x: 20; y: 420
                    label: "Color"
                    checked: sheet.backgroundMode === "color"
                    onSelected: sheet.backgroundMode = "color"
                }
                MiniRadio {
                    x: 20; y: 438
                    label: "Picture"
                    checked: sheet.backgroundMode === "picture"
                    onSelected: sheet.backgroundMode = "picture"
                }

                // Color well shown when Background = Color
                Rectangle {
                    visible: sheet.backgroundMode === "color"
                    x: 143; y: 400.5; width: 36; height: 36; radius: 18
                    color: sheet.backgroundColor
                    border.width: 2
                    border.color: Theme.dark ? "#525252" : "#d0d0d0"
                }

                HSep { y: 459.5 }
            }

            // === TAB 1: LIST VIEW ===
            Item {
                visible: sheet.mode === "list"
                anchors.fill: parent

                Label { x: 20; y: 148; text: "Icon size:"; font.pixelSize: 11; font.weight: 500; color: sheet.ink }
                MiniRadio { x: 95; y: 170; label: ""; checked: !sheet.listLargeIcon; onSelected: sheet.listLargeIcon = false }
                MiniRadio { x: 140; y: 170; label: ""; checked: sheet.listLargeIcon; onSelected: sheet.listLargeIcon = true }
                Label { x: 20; y: 197; text: "Text size:"; font.pixelSize: 11; font.weight: 500; color: sheet.ink }
                MiniPopUp {
                    popupId: "listTextSize"
                    x: 77.5; y: 194; width: 64
                    current: String(sheet.textSize)
                    items: ["10", "11", "12", "13", "14", "15", "16"]
                    onPicked: (v) => sheet.textSize = parseInt(v, 10)
                }
                Label { x: 20; y: 222; text: "Show Columns:"; font.pixelSize: 11; font.weight: 500; color: sheet.ink }
                MiniCheck { x: 20; y: 240; label: "Date Modified"; checked: true }
                MiniCheck { x: 20; y: 260; label: "Date Created"; checked: false }
                MiniCheck { x: 20; y: 280; label: "Date Last Opened"; checked: false }
                MiniCheck { x: 20; y: 300; label: "Date Added"; checked: false }
                MiniCheck { x: 20; y: 320; label: "Size"; checked: true }
                MiniCheck { x: 20; y: 340; label: "Kind"; checked: true }
                MiniCheck { x: 20; y: 360; label: "Tags"; checked: false }
                HSep { y: 386 }
                MiniCheck { x: 20; y: 398; label: "Use relative dates"; checked: sheet.listRelativeDates; onToggled: sheet.listRelativeDates = !sheet.listRelativeDates }
                MiniCheck { x: 20; y: 418; label: "Calculate all sizes"; checked: sheet.listCalcSizes; onToggled: sheet.listCalcSizes = !sheet.listCalcSizes }
                MiniCheck { x: 20; y: 438; label: "Show icon preview"; checked: sheet.showIconPreview; onToggled: sheet.showIconPreview = !sheet.showIconPreview }
                HSep { y: 498 }
            }

            // === TAB 2: COLUMN VIEW ===
            Item {
                visible: sheet.mode === "column"
                anchors.fill: parent

                Label { x: 20; y: 133; text: "Text size:"; font.pixelSize: 11; font.weight: 500; color: sheet.ink }
                MiniPopUp {
                    popupId: "colTextSize"
                    x: 77.5; y: 130; width: 64
                    current: String(sheet.textSize)
                    items: ["10", "11", "12", "13", "14", "15", "16"]
                    onPicked: (v) => sheet.textSize = parseInt(v, 10)
                }
                MiniCheck { x: 20; y: 158; label: "Show icons"; checked: sheet.colShowIcons; onToggled: sheet.colShowIcons = !sheet.colShowIcons }
                MiniCheck { x: 20; y: 178; label: "Show icon preview"; checked: sheet.showIconPreview; onToggled: sheet.showIconPreview = !sheet.showIconPreview }
                MiniCheck {
                    x: 20; y: 198
                    label: "Show preview column"
                    checked: sheet.finder ? sheet.finder.showPreview : true
                    onToggled: { if (sheet.finder) sheet.finder.showPreview = !sheet.finder.showPreview; }
                }
                MiniCheck { x: 20; y: 218; label: "Resize columns to fit filenames"; checked: sheet.colResizeToFit; onToggled: sheet.colResizeToFit = !sheet.colResizeToFit }
                HSep { y: 240 }
            }

            // === TAB 3: GALLERY VIEW ===
            Item {
                visible: sheet.mode === "gallery"
                anchors.fill: parent

                Label { x: 20; y: 130; text: "Thumbnail size:"; font.pixelSize: 11; font.weight: 500; color: sheet.ink }
                MiniRadio { x: 29; y: 212; label: "Small"; checked: sheet.galleryThumbSize === 0; onSelected: sheet.galleryThumbSize = 0 }
                MiniRadio { x: 95; y: 212; label: "Medium"; checked: sheet.galleryThumbSize === 1; onSelected: sheet.galleryThumbSize = 1 }
                MiniRadio { x: 165; y: 212; label: "Large"; checked: sheet.galleryThumbSize === 2; onSelected: sheet.galleryThumbSize = 2 }
                HSep { y: 232 }
                MiniCheck {
                    x: 20; y: 243
                    label: "Show preview column"
                    checked: sheet.finder ? sheet.finder.showPreview : true
                    onToggled: { if (sheet.finder) sheet.finder.showPreview = !sheet.finder.showPreview; }
                }
                MiniCheck { x: 20; y: 263; label: "Show icon preview"; checked: sheet.showIconPreview; onToggled: sheet.showIconPreview = !sheet.showIconPreview }
                MiniCheck { x: 20; y: 283; label: "Show filename"; checked: sheet.galleryShowFilename; onToggled: sheet.galleryShowFilename = !sheet.galleryShowFilename }
                HSep { y: 302 }
            }

            // Bottom "Use as Defaults" button (y = bodyHeight - 40, 121×20 pt)
            Rectangle {
                x: 57.5
                y: sheet.bodyHeight - 40
                width: 121; height: 20; radius: 5
                color: uadMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill

                Label {
                    anchors.centerIn: parent
                    text: "Use as Defaults"
                    font.pixelSize: 11; font.weight: 400
                    color: sheet.bodyInk
                }

                MouseArea {
                    id: uadMa
                    anchors.fill: parent
                    onClicked: {
                        sheet.openPopup = "";
                        sheet.useAsDefaults();
                    }
                }
            }
        }
    }
}
