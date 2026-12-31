import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Ambrosia as AmbrosiaKit
import Files

// View ▸ Show View Options (⌘J), pixel-matched live to macOS 27.3 Golden Gate
// Finder's ViewOptionsWindow (236 pt wide utility panel: 24 pt title bar +
// 608 pt Icon view body = 236×632 pt, plus List, Column, and Gallery modes).
Item {
    id: sheet

    property var finder: null
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool activeControls: true
    property bool alwaysOpen: false
    property bool browseInView: false
    property int folderViewTick: 0
    readonly property var folderPref: {
        void folderViewTick;
        if (finder && finder.url && typeof Prefs !== "undefined" && typeof Prefs.folderView === "function")
            return Prefs.folderView(finder.url);
        return ({ view: alwaysOpen ? mode : "", browseIn: browseInView });
    }
    Connections {
        target: typeof Prefs !== "undefined" ? Prefs : null
        ignoreUnknownSignals: true
        function onFolderViewsChanged() { sheet.folderViewTick += 1; }
    }
    property string groupBy: "None"
    property int gridSpacing: 54
    property int textSize: 12
    property bool labelRight: false
    property bool showItemInfo: false
    property bool showIconPreview: true
    property string backgroundMode: "default" // "default" | "color" | "picture"
    property color backgroundColor: "#ffffff"
    property string backgroundPicture: ""
    property bool listLargeIcon: false
    property bool listRelativeDates: true
    property bool listCalcSizes: false
    property bool colShowIcons: true
    property bool colResizeToFit: false
    property int galleryThumbSize: 1 // 0 small, 1 medium, 2 large
    property bool galleryShowFilename: true
    property string openPopup: ""

    readonly property string mode: finder ? finder.view : "icon"
    readonly property string viewLabel: mode === "icon" ? qsTr("icon view")
        : mode === "list" ? qsTr("list view")
        : mode === "column" ? qsTr("column view") : qsTr("gallery view")
    readonly property string groupKey: finder && finder.model ? (finder.model.groupBy || "none") : "none"
    readonly property string sortKey: finder && finder.model ? (finder.model.sortColumn || "name") : "name"
    readonly property string groupLabel: groupKey === "name" ? qsTr("Name")
        : groupKey === "kind" ? qsTr("Kind")
        : groupKey === "date" ? qsTr("Date Modified")
        : groupKey === "size" ? qsTr("Size")
        : qsTr("None")
    readonly property string sortLabel: sortKey === "none" ? qsTr("None")
        : sortKey === "kind" ? qsTr("Kind")
        : sortKey === "date" ? qsTr("Date Modified")
        : sortKey === "size" ? qsTr("Size")
        : qsTr("Name")
    readonly property int titleBarHeight: matchNib ? 0 : 24
    readonly property int bodyHeight: mode === "icon" ? 608
        : mode === "list" ? 548
        : mode === "column" ? 290 : 352

    // True sRGB measured in .deviceRGB 2x Retina on macOS 27.3 Golden Gate Finder.
    readonly property color titleFill: dark ? "#2e2d2c" : "#ffffff"
    readonly property color titleSep: dark ? "#383737" : "#e8e8e8"
    readonly property color ground: dark ? "#242323" : "#ffffff"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color ctrlFill: dark ? "#383737" : "#efefef"
    readonly property color ctrlPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color cbOff: dark ? "#3f3e3e" : "#e9e9e9"
    readonly property color cbDisabled: dark ? "#323131" : "#f4f4f4"
    readonly property color cbOnBg: activeControls ? Theme.accent.bg : (dark ? "#494848" : "#e0e0e0")
    readonly property color cbOnInk: activeControls ? Theme.accent.fg : (dark ? "#e3e2e2" : "#212121")
    readonly property color trackFill: activeControls ? Theme.accent.bg : (dark ? "#585656" : "#cbcbcb")
    readonly property color trackBg: dark ? "#393838" : "#e6e6e6"
    readonly property color tickColor: dark ? "#636262" : "#c5c5c5"
    readonly property color iconGlyph: dark ? "#a7a7a7" : "#8b8b8b"
    readonly property color ink: dark ? "#e1e1e1" : "#2c2c2c"
    readonly property color bodyInk: dark ? "#e1e1e1" : "#2c2c2c"
    readonly property color titleInk: activeControls ? ink : (dark ? "#71706f" : "#bbbbbb")
    readonly property color disabledInk: dark ? "#6d6d6d" : "#b8b8b8"
    readonly property int labelWeight: 400

    function open() {
        openPopup = "";
        visible = true;
    }

    function dismiss() {
        openPopup = "";
        visible = false;
        if (finder && finder.panelFocus) finder.panelFocus();
    }

    function applyGroup(val) {
        groupBy = val;
        if (!finder || !finder.setGroupBy) return;
        const k = String(val || "").toLowerCase();
        if (k === "name") finder.setGroupBy("name");
        else if (k === "kind") finder.setGroupBy("kind");
        else if (k === "date" || k === "date modified") finder.setGroupBy("date");
        else if (k === "size") finder.setGroupBy("size");
        else finder.setGroupBy("none");
    }

    function applySort(val) {
        if (!finder || !finder.sortBy) return;
        const k = String(val || "").toLowerCase();
        if (k === "kind") finder.sortBy("kind");
        else if (k === "date" || k === "date modified") finder.sortBy("date");
        else if (k === "size") finder.sortBy("size");
        else finder.sortBy("name");
    }

    function setIconOpt(key, value) {
        if (!finder) return;
        if (typeof finder.setFolderOption === "function")
            finder.setFolderOption(key, value);
        else
            finder[key] = value;
    }

    function useAsDefaults() {
        if (!finder) return;
        Prefs.saveViewDefaults({
            iconSize: finder.iconSize,
            iconGridSpacing: finder.iconGridSpacing,
            viewTextSize: finder.viewTextSize,
            listTextSize: finder.listTextSize,
            colTextSize: finder.colTextSize,
            listLargeIcon: finder.listLargeIcon,
            iconLabelRight: finder.iconLabelRight,
            iconShowItemInfo: finder.iconShowItemInfo,
            showIconPreview: finder.showIconPreview,
            iconBackgroundMode: finder.iconBackgroundMode,
            iconBackgroundColor: String(finder.iconBackgroundColor),
            iconBackgroundPicture: String(finder.iconBackgroundPicture ?? ""),
            listShowDate: finder.listShowDate,
            listShowSize: finder.listShowSize,
            listShowKind: finder.listShowKind,
            colShowIcons: finder.colShowIcons,
            galleryThumbSize: finder.galleryThumbSize,
            galleryShowFilename: finder.galleryShowFilename,
            groupBy: finder.model ? finder.model.groupBy : "none",
            sortColumn: finder.model ? finder.model.sortColumn : "name",
            sortAscending: finder.model ? finder.model.ascending : true,
        });
        if (finder.url && typeof Prefs.clearFolderOptions === "function")
            Prefs.clearFolderOptions(finder.url);
    }

    visible: false

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: {
            if (sheet.openPopup !== "") sheet.openPopup = "";
            else sheet.dismiss();
        }
    }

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
            anchors.left: parent.left
            y: 0; width: 14; height: 14; radius: 3.5
            color: !mc.checkEnabled ? sheet.cbDisabled
                : mc.checked ? sheet.cbOnBg : sheet.cbOff

            Canvas {
                visible: mc.checked
                anchors.fill: parent
                property color stroke: sheet.cbOnInk
                onStrokeChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = stroke;
                    ctx.lineWidth = 2.05;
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
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.verticalCenter: box.verticalCenter
            anchors.verticalCenterOffset: 0.5
            style: Theme.text.caption
            text: mc.label
            weight: sheet.labelWeight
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
        property bool radioEnabled: true
        signal selected()
        height: 14
        width: Math.max(56, 20 + rLbl.implicitWidth)

        Rectangle {
            id: ring
            anchors.left: parent.left
            y: 0; width: 14; height: 14; radius: 7
            color: !mr.radioEnabled ? sheet.cbDisabled
                : mr.checked ? sheet.cbOnBg : sheet.cbOff

            Rectangle {
                visible: mr.checked
                x: 4.5; y: 4.5; width: 5; height: 5; radius: 2.5
                color: sheet.cbOnInk
            }
        }

        Label {
            id: rLbl
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.verticalCenter: ring.verticalCenter
            anchors.verticalCenterOffset: 0.5
            style: Theme.text.caption
            text: mr.label
            weight: sheet.labelWeight
            color: mr.radioEnabled ? sheet.bodyInk : sheet.disabledInk
        }

        MouseArea {
            anchors.fill: parent
            enabled: mr.radioEnabled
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
            radius: 6
            color: popMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Label {
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.rightMargin: 18
                horizontalAlignment: Text.AlignLeft
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                elide: Text.ElideRight
                style: Theme.text.caption
                text: mp.current
                weight: 400
                color: sheet.bodyInk
            }

            Canvas {
                width: 10; height: 11
                anchors.right: parent.right
                anchors.rightMargin: 6.5
                anchors.verticalCenter: parent.verticalCenter
                property color inkColor: sheet.bodyInk
                onInkColorChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = inkColor;
                    ctx.lineWidth = 1.25;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.6, 4.35);
                    ctx.lineTo(5.0, 2.15);
                    ctx.lineTo(7.4, 4.35);
                    ctx.moveTo(2.6, 7.15);
                    ctx.lineTo(5.0, 9.35);
                    ctx.lineTo(7.4, 7.15);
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
            color: sheet.dark ? "#2b2b2b" : "#f8f8f8"
            border.width: 1
            border.color: sheet.dark ? "#464646" : "#d8d8d8"

            Column {
                id: popCol
                x: 4; y: 4; width: parent.width - 8
                Repeater {
                    model: mp.items
                    delegate: Rectangle {
                        required property var modelData
                        readonly property string itemText: typeof modelData === "object" ? String(modelData.text ?? "") : String(modelData)
                        readonly property string itemValue: typeof modelData === "object" ? String(modelData.value ?? modelData.text ?? "") : String(modelData)
                        width: parent.width; height: 20; radius: 4
                        color: itemMa.containsMouse ? "#017aff" : "transparent"
                        Label {
                            anchors.left: parent.left; anchors.leftMargin: 16
                            anchors.verticalCenter: parent.verticalCenter
                            text: parent.itemText
                            font.pixelSize: 11
                            color: itemMa.containsMouse ? "#ffffff" : sheet.ink
                        }
                        Label {
                            visible: parent.itemText === mp.current || parent.itemValue === mp.current
                            anchors.left: parent.left; anchors.leftMargin: 4
                            anchors.verticalCenter: parent.verticalCenter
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
                                mp.picked(parent.itemValue);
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

        Item {
            anchors.fill: parent
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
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

            // Tick dots below track (2×2 pt circles, center y = 15.0 pt)
            Repeater {
                model: ts.ticks
                delegate: Rectangle {
                    required property int index
                    x: 3.75 + (ts.ticks > 1 ? index * (ts.width - 10.0) / (ts.ticks - 1) : 0)
                    y: 14.0
                    width: 2; height: 2; radius: 1
                    color: sheet.tickColor
                }
            }

            // macOS 27.3 vertical capsule thumb (borderless raised white glass pill)
            Rectangle {
                x: Math.round(ts.thumbX * 2) / 2
                y: 0
                width: ts.thumbW; height: ts.thumbH; radius: ts.thumbW / 2
                color: "#ffffff"
                border.width: 0
                layer.enabled: !Theme.dark
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: "#000000"
                    shadowOpacity: 0.14
                    shadowBlur: 0.58
                    shadowVerticalOffset: 1.5
                    blurMax: 14
                    paddingRect: Qt.rect(6, 4, 6, 10)
                }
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
    }

        Rectangle {
            id: card
            anchors.right: sheet.matchNib ? undefined : parent.right
            anchors.rightMargin: sheet.matchNib ? 0 : 20
            x: sheet.matchNib ? 0 : undefined
            y: sheet.matchNib ? 0 : Math.round((parent.height - height) / 2)
            width: 236
            height: sheet.titleBarHeight + sheet.bodyHeight
            radius: sheet.matchNib ? 0 : 17
            color: sheet.ground
            border.width: !sheet.matchNib && (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: Theme.increaseContrast
                ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
                : (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
            clip: true
            layer.enabled: !sheet.matchNib
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "black"
                shadowOpacity: sheet.dark ? 0.45 : 0.20
                shadowBlur: 1
                shadowVerticalOffset: 8
                blurMax: 36
            }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: sheet.openPopup = ""
        }

        // 24 pt utility title bar (macOS 27.3 Golden Gate)
        Item {
            id: titleBar
            visible: !sheet.matchNib
            width: parent.width
            height: sheet.titleBarHeight
            clip: true

            Rectangle {
                x: 0; y: 0
                width: parent.width
                height: parent.height + card.radius
                radius: card.radius
                color: sheet.titleFill
            }

            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 8
                y: 8
                width: 10; height: 10; radius: 5
                color: sheet.activeControls ? (sheet.dark ? "#d4554c" : "#de463c") : (sheet.dark ? "#585656" : "#efeff3")
                border.width: !sheet.activeControls ? 0.5 : 0
                border.color: sheet.dark ? "#9a9999" : "#d0d0d5"
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 0.75
                    radius: width / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: sheet.activeControls ? (sheet.dark ? "#fa6a5f" : "#ff736a") : (sheet.dark ? "#5e5b5a" : "#f5f5f9") }
                        GradientStop { position: 0.55; color: sheet.activeControls ? (sheet.dark ? "#f55a50" : "#fb746e") : (sheet.dark ? "#585656" : "#efeff3") }
                        GradientStop { position: 1.0; color: sheet.activeControls ? (sheet.dark ? "#ef6b63" : "#f78b84") : (sheet.dark ? "#545352" : "#f1f2f5") }
                    }
                }
                Rectangle {
                    visible: sheet.activeControls
                    x: 2.0; y: 1.3; width: parent.width - 4.0; height: 2.2; radius: 1.1
                    color: sheet.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(1, 1, 1, 0.30)
                }
                MouseArea { anchors.fill: parent; onClicked: sheet.dismiss() }
            }

            Label {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                width: parent.width - 56
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideMiddle
                style: Theme.text.caption
                text: sheet.finder ? sheet.finder.placeName : qsTr("Files")
                weight: 400
                font.variableAxes: sheet.activeControls ? Theme.axesFor(11, sheet.dark, 400) : ({ "opsz": 11, "GRAD": sheet.dark ? 480 : 465 })
                color: sheet.titleInk
            }

        }
        Rectangle {
            visible: !sheet.matchNib
            x: 0; y: sheet.titleBarHeight
            width: parent.width; height: 0.5
            z: 2
            color: sheet.titleSep
        }

        // Body — exact macOS 27.3 ViewOptionsWindow coordinates (236 × bodyHeight pt)
        Item {
            id: body
            x: 0; y: sheet.titleBarHeight
            width: 236
            height: sheet.bodyHeight

            // Top section: Always open in / Browse in view (y = 0..56),
            // persisted per folder in files.conf via Prefs.setFolderView().
            MiniCheck {
                id: alwaysOpenCheck
                anchors.left: parent.left; anchors.leftMargin: 20; y: 12
                label: qsTr("Always open in %1").arg(sheet.viewLabel)
                checked: sheet.folderPref.view === sheet.mode
                checkEnabled: true
                onToggled: {
                    const next = !checked;
                    sheet.alwaysOpen = next;
                    if (!next) sheet.browseInView = false;
                    if (sheet.finder && sheet.finder.url && typeof Prefs !== "undefined" && typeof Prefs.setFolderView === "function") {
                        if (next)
                            Prefs.setFolderView(sheet.finder.url, sheet.mode, sheet.browseInView);
                        else
                            Prefs.clearFolderView(sheet.finder.url);
                        sheet.folderViewTick += 1;
                    }
                }
            }
            MiniCheck {
                id: browseInCheck
                anchors.left: parent.left; anchors.leftMargin: 30; y: 34
                label: qsTr("Browse in %1").arg(sheet.viewLabel)
                checked: alwaysOpenCheck.checked && Boolean(sheet.folderPref.browseIn)
                checkEnabled: alwaysOpenCheck.checked
                onToggled: {
                    const next = !checked;
                    sheet.browseInView = next;
                    if (sheet.finder && sheet.finder.url && typeof Prefs !== "undefined" && typeof Prefs.setFolderView === "function") {
                        Prefs.setFolderView(sheet.finder.url, sheet.mode, next);
                        sheet.folderViewTick += 1;
                    }
                }
            }
            HSep { y: 55.5 }

            // Group By & Sort By (y = 57..121)
            Label {
                anchors.left: parent.left; anchors.leftMargin: 20; y: 68.5
                style: Theme.text.caption
                text: qsTr("Group By:")
                weight: sheet.labelWeight
                color: sheet.ink
            }
            MiniPopUp {
                popupId: "groupBy"
                anchors.left: parent.left; anchors.leftMargin: 82; y: 65; width: 134
                current: sheet.groupLabel
                items: [
                    { text: qsTr("None"), value: "none" },
                    { text: qsTr("Name"), value: "name" },
                    { text: qsTr("Kind"), value: "kind" },
                    { text: qsTr("Date Modified"), value: "date" },
                    { text: qsTr("Size"), value: "size" },
                ]
                onPicked: (v) => sheet.applyGroup(v)
            }

            Label {
                anchors.left: parent.left; anchors.leftMargin: 20; y: 96.5
                style: Theme.text.caption
                text: qsTr("Sort By:")
                weight: sheet.labelWeight
                color: sheet.ink
            }
            MiniPopUp {
                popupId: "sortBy"
                anchors.left: parent.left; anchors.leftMargin: 82; y: 93; width: 134
                current: sheet.sortLabel
                items: [
                    { text: qsTr("Name"), value: "name" },
                    { text: qsTr("Kind"), value: "kind" },
                    { text: qsTr("Date Modified"), value: "date" },
                    { text: qsTr("Size"), value: "size" },
                ]
                onPicked: (v) => sheet.applySort(v)
            }
            HSep { y: 120.5 }

            // === TAB 0: ICON VIEW ===
            Item {
                visible: sheet.mode === "icon"
                anchors.fill: parent

                Label {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 130.5
                    style: Theme.text.caption
                    text: qsTr("Icon size:")
                    weight: sheet.labelWeight
                    color: sheet.ink
                }
                Label {
                    anchors.left: parent.left; anchors.leftMargin: 78; y: 130.5
                    style: Theme.text.caption
                    readonly property int sz: sheet.finder ? sheet.finder.iconSize : 64
                    text: sz + "×" + sz
                    font.features: ({ "tnum": 1 })
                    font.letterSpacing: 0.35
                    weight: sheet.labelWeight
                    color: sheet.ink
                }

                // Small document icon left of Icon size slider (body x=22.0..34.0, y=149.0..163.5)
                Canvas {
                    x: 21.5; y: 148.5; width: 13.5; height: 17.5
                    property bool isDark: Theme.dark
                    onIsDarkChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        const ox = 0.5, oy = 0.5, pw = 12.2, ph = 14.3, r = 1.0, fold = 4.5;
                        const tracePage = (dy) => {
                            ctx.beginPath();
                            ctx.moveTo(ox + r, oy + dy);
                            ctx.lineTo(ox + pw - fold, oy + dy);
                            ctx.lineTo(ox + pw, oy + dy + fold);
                            ctx.lineTo(ox + pw, oy + dy + ph - r);
                            ctx.quadraticCurveTo(ox + pw, oy + dy + ph, ox + pw - r, oy + dy + ph);
                            ctx.lineTo(ox + r, oy + dy + ph);
                            ctx.quadraticCurveTo(ox, oy + dy + ph, ox, oy + dy + ph - r);
                            ctx.lineTo(ox, oy + dy + r);
                            ctx.quadraticCurveTo(ox, oy + dy, ox + r, oy + dy);
                            ctx.closePath();
                        };
                        // Thin bottom contact shadow only (no side/top blur washout)
                        if (!isDark) {
                            ctx.fillStyle = "rgba(0, 0, 0, 0.08)";
                            ctx.beginPath();
                            ctx.roundedRect(ox + 0.4, oy + ph - 0.3, pw - 0.8, 1.5, 0.7, 0.7);
                            ctx.fill();
                            ctx.fillStyle = "rgba(0, 0, 0, 0.18)";
                            ctx.beginPath();
                            ctx.roundedRect(ox + 0.5, oy + ph - 0.5, pw - 1.0, 1.0, 0.5, 0.5);
                            ctx.fill();
                        } else {
                            ctx.fillStyle = "rgba(0, 0, 0, 0.24)";
                            ctx.beginPath();
                            ctx.roundedRect(ox + 0.4, oy + ph - 0.3, pw - 0.8, 1.0, 0.5, 0.5);
                            ctx.fill();
                        }
                        // Crisp page body with soft vertical gradient
                        tracePage(0);
                        const grad = ctx.createLinearGradient(0, oy, 0, oy + ph);
                        grad.addColorStop(0.0, "#ececec");
                        grad.addColorStop(0.5, "#f3f3f3");
                        grad.addColorStop(1.0, "#f9f9f9");
                        ctx.fillStyle = grad;
                        ctx.fill();
                        // Soft crease shadow & inner crisp Light hairline (strictly clipped inside page)
                        ctx.save();
                        tracePage(0);
                        ctx.clip();
                        if (!isDark) {
                            ctx.strokeStyle = "#e6e6e6";
                            ctx.lineWidth = 1.0;
                            ctx.stroke();
                        }
                        const fx = ox + pw - fold, fy = oy + fold;
                        const shB = ctx.createLinearGradient(0, fy, 0, fy + 1.8);
                        shB.addColorStop(0.0, "rgba(0, 0, 0, 0.19)");
                        shB.addColorStop(0.5, "rgba(0, 0, 0, 0.06)");
                        shB.addColorStop(1.0, "rgba(0, 0, 0, 0.0)");
                        ctx.fillStyle = shB;
                        ctx.fillRect(fx, fy, fold + 0.4, 1.8);
                        const shL = ctx.createLinearGradient(fx, 0, fx - 1.8, 0);
                        shL.addColorStop(0.0, "rgba(0, 0, 0, 0.18)");
                        shL.addColorStop(0.55, "rgba(0, 0, 0, 0.05)");
                        shL.addColorStop(1.0, "rgba(0, 0, 0, 0.0)");
                        ctx.fillStyle = shL;
                        ctx.fillRect(fx - 1.8, oy, 1.8, fold);
                        const shC = ctx.createRadialGradient(fx, fy, 0, fx, fy, 1.8);
                        shC.addColorStop(0.0, "rgba(0, 0, 0, 0.16)");
                        shC.addColorStop(0.55, "rgba(0, 0, 0, 0.05)");
                        shC.addColorStop(1.0, "rgba(0, 0, 0, 0.0)");
                        ctx.fillStyle = shC;
                        ctx.fillRect(fx - 1.8, fy, 1.8, 1.8);
                        // Bright turned corner flap in both Light and Dark
                        ctx.beginPath();
                        ctx.moveTo(fx, oy);
                        ctx.lineTo(fx, fy - 0.6);
                        ctx.quadraticCurveTo(fx, fy, fx + 0.6, fy);
                        ctx.lineTo(ox + pw, fy);
                        ctx.closePath();
                        const fg = ctx.createLinearGradient(fx, fy, fx + fold * 0.65, oy + fold * 0.35);
                        fg.addColorStop(0.0, "#fefefe");
                        fg.addColorStop(0.6, "#f4f4f4");
                        fg.addColorStop(1.0, "#ebebeb");
                        ctx.fillStyle = fg;
                        ctx.fill();
                        ctx.restore();
                    }
                }

                TickSlider {
                    x: 44; y: 147
                    minVal: 0; maxVal: 1; ticks: 9
                    // macOS 27 Finder Icon size uses a sqrt scale from 16 to 512 (64 sits at 0.2147).
                    value: {
                        const sz = Math.max(16, Math.min(512, sheet.finder ? sheet.finder.iconSize : 64));
                        return (Math.sqrt(sz) - 4) / (Math.sqrt(512) - 4);
                    }
                    onMoved: (v) => {
                        if (!sheet.finder) return;
                        const root = 4 + Math.max(0, Math.min(1, v)) * (Math.sqrt(512) - 4);
                        sheet.setIconOpt("iconSize", Math.max(16, Math.min(512, Math.round((root * root) / 4) * 4)));
                    }
                }

                // Large document icon right of Icon size slider (body x=189.0..211.0, y=142.0..171.0)
                Canvas {
                    x: 188.5; y: 141.5; width: 23.5; height: 32.0
                    property bool isDark: Theme.dark
                    onIsDarkChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        const ox = 0.5, oy = 0.5, pw = 22.2, ph = 28.0, r = 1.5, fold = 8.2;
                        const tracePage = (dy) => {
                            ctx.beginPath();
                            ctx.moveTo(ox + r, oy + dy);
                            ctx.lineTo(ox + pw - fold, oy + dy);
                            ctx.lineTo(ox + pw, oy + dy + fold);
                            ctx.lineTo(ox + pw, oy + dy + ph - r);
                            ctx.quadraticCurveTo(ox + pw, oy + dy + ph, ox + pw - r, oy + dy + ph);
                            ctx.lineTo(ox + r, oy + dy + ph);
                            ctx.quadraticCurveTo(ox, oy + dy + ph, ox, oy + dy + ph - r);
                            ctx.lineTo(ox, oy + dy + r);
                            ctx.quadraticCurveTo(ox, oy + dy, ox + r, oy + dy);
                            ctx.closePath();
                        };
                        // Crisp thin bottom shadow only (no washed-out blur halo on sides/top)
                        if (!isDark) {
                            ctx.fillStyle = "rgba(0, 0, 0, 0.08)";
                            ctx.beginPath();
                            ctx.roundedRect(ox + 0.5, oy + ph - 0.2, pw - 1.0, 1.7, 0.85, 0.85);
                            ctx.fill();
                            ctx.fillStyle = "rgba(0, 0, 0, 0.14)";
                            ctx.beginPath();
                            ctx.roundedRect(ox + 0.7, oy + ph - 0.5, pw - 1.4, 1.3, 0.65, 0.65);
                            ctx.fill();
                            ctx.fillStyle = "rgba(0, 0, 0, 0.22)";
                            ctx.beginPath();
                            ctx.roundedRect(ox + 0.8, oy + ph - 0.6, pw - 1.6, 0.8, 0.4, 0.4);
                            ctx.fill();
                        } else {
                            ctx.fillStyle = "rgba(0, 0, 0, 0.26)";
                            ctx.beginPath();
                            ctx.roundedRect(ox + 0.6, oy + ph - 0.3, pw - 1.2, 1.0, 0.5, 0.5);
                            ctx.fill();
                        }
                        // Crisp page body with soft vertical gradient
                        tracePage(0);
                        const grad = ctx.createLinearGradient(0, oy, 0, oy + ph);
                        grad.addColorStop(0.0, "#ececec");
                        grad.addColorStop(0.5, "#f3f3f3");
                        grad.addColorStop(1.0, "#f9f9f9");
                        ctx.fillStyle = grad;
                        ctx.fill();
                        // Soft fold crease shadow & inner crisp Light hairline (strictly clipped inside page)
                        ctx.save();
                        tracePage(0);
                        ctx.clip();
                        if (!isDark) {
                            ctx.strokeStyle = "#e6e6e6";
                            ctx.lineWidth = 1.0;
                            ctx.stroke();
                        }
                        const fx = ox + pw - fold, fy = oy + fold;
                        const shB = ctx.createLinearGradient(0, fy, 0, fy + 2.4);
                        shB.addColorStop(0.0, "rgba(0, 0, 0, 0.23)");
                        shB.addColorStop(0.45, "rgba(0, 0, 0, 0.08)");
                        shB.addColorStop(1.0, "rgba(0, 0, 0, 0.0)");
                        ctx.fillStyle = shB;
                        ctx.fillRect(fx, fy, fold + 0.5, 2.4);
                        const shL = ctx.createLinearGradient(fx, 0, fx - 2.4, 0);
                        shL.addColorStop(0.0, "rgba(0, 0, 0, 0.23)");
                        shL.addColorStop(0.45, "rgba(0, 0, 0, 0.08)");
                        shL.addColorStop(1.0, "rgba(0, 0, 0, 0.0)");
                        ctx.fillStyle = shL;
                        ctx.fillRect(fx - 2.4, oy, 2.4, fold);
                        const shC = ctx.createRadialGradient(fx, fy, 0, fx, fy, 2.4);
                        shC.addColorStop(0.0, "rgba(0, 0, 0, 0.20)");
                        shC.addColorStop(0.5, "rgba(0, 0, 0, 0.07)");
                        shC.addColorStop(1.0, "rgba(0, 0, 0, 0.0)");
                        ctx.fillStyle = shC;
                        ctx.fillRect(fx - 2.4, fy, 2.4, 2.4);
                        // Light folded corner flap in both Light and Dark
                        ctx.beginPath();
                        ctx.moveTo(fx, oy);
                        ctx.lineTo(fx, fy - 1.0);
                        ctx.quadraticCurveTo(fx, fy, fx + 1.0, fy);
                        ctx.lineTo(ox + pw, fy);
                        ctx.closePath();
                        const fg = ctx.createLinearGradient(fx, fy, fx + fold * 0.65, oy + fold * 0.35);
                        fg.addColorStop(0.0, "#fefefe");
                        fg.addColorStop(0.55, "#f4f4f4");
                        fg.addColorStop(1.0, "#eaeaea");
                        ctx.fillStyle = fg;
                        ctx.fill();
                        ctx.restore();
                    }
                }

                Label {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 175.5
                    style: Theme.text.caption
                    text: qsTr("Grid spacing:")
                    weight: 400
                    color: sheet.ink
                }

                // Small 2×2 grid icon (x=22.5, y=194.5, 12×12)
                Canvas {
                    x: 22.5; y: 194.5; width: 12; height: 12
                    property color stroke: sheet.iconGlyph
                    onStrokeChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = stroke;
                        ctx.lineWidth = 0.90;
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
                    value: sheet.finder ? sheet.finder.iconGridSpacing : sheet.gridSpacing
                    onMoved: (v) => {
                        const val = Math.round(v);
                        sheet.gridSpacing = val;
                        sheet.setIconOpt("iconGridSpacing", val);
                    }
                }

                // Large 3×3 grid icon (x=187, y=188, 26.5×26.5 -> 25.5×25.5 pt ink)
                Canvas {
                    x: 187.0; y: 188.0; width: 26.5; height: 26.5
                    property color stroke: sheet.iconGlyph
                    onStrokeChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = stroke;
                        ctx.lineWidth = 1.85;
                        const s = 5.9, step = 9.0;
                        for (let r = 0; r < 3; r++) {
                            for (let c = 0; c < 3; c++) {
                                ctx.beginPath();
                                ctx.roundedRect(1.2 + c * step, 1.2 + r * step, s, s, 1.4, 1.4);
                                ctx.stroke();
                            }
                        }
                    }
                }

                HSep { y: 224.5 }

                Label {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 237.5
                    style: Theme.text.caption
                    text: qsTr("Text size:")
                    weight: 400
                    color: sheet.ink
                }
                MiniPopUp {
                    popupId: "textSize"
                    anchors.left: parent.left; anchors.leftMargin: 77.5; y: 234; width: 64
                    current: String(sheet.finder ? sheet.finder.viewTextSize : sheet.textSize)
                    items: ["10", "11", "12", "13", "14", "15", "16"]
                    onPicked: (v) => {
                        const sz = parseInt(v, 10);
                        sheet.textSize = sz;
                        sheet.setIconOpt("viewTextSize", sz);
                    }
                }

                Label {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 262.5
                    style: Theme.text.caption
                    text: qsTr("Label position:")
                    weight: 400
                    color: sheet.ink
                }
                MiniRadio {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 283
                    label: qsTr("Bottom")
                    checked: !(sheet.finder ? sheet.finder.iconLabelRight : sheet.labelRight)
                    onSelected: {
                        sheet.labelRight = false;
                        sheet.setIconOpt("iconLabelRight", false);
                    }
                }
                MiniRadio {
                    anchors.left: parent.left; anchors.leftMargin: 84.5; y: 283
                    label: qsTr("Right")
                    checked: sheet.finder ? sheet.finder.iconLabelRight : sheet.labelRight
                    onSelected: {
                        sheet.labelRight = true;
                        sheet.setIconOpt("iconLabelRight", true);
                    }
                }

                HSep { y: 304.5 }

                MiniCheck {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 314
                    label: qsTr("Show item info")
                    checked: sheet.finder ? sheet.finder.iconShowItemInfo : sheet.showItemInfo
                    onToggled: {
                        const next = !(sheet.finder ? sheet.finder.iconShowItemInfo : sheet.showItemInfo);
                        sheet.showItemInfo = next;
                        sheet.setIconOpt("iconShowItemInfo", next);
                    }
                }
                MiniCheck {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 334
                    label: qsTr("Show icon preview")
                    checked: sheet.finder ? sheet.finder.showIconPreview : sheet.showIconPreview
                    onToggled: {
                        const next = !(sheet.finder ? sheet.finder.showIconPreview : sheet.showIconPreview);
                        sheet.showIconPreview = next;
                        sheet.setIconOpt("showIconPreview", next);
                    }
                }

                HSep { y: 375.5 }

                Label {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 385.5
                    style: Theme.text.caption
                    text: qsTr("Background:")
                    weight: 400
                    color: sheet.ink
                }
                MiniRadio {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 402
                    label: qsTr("Default")
                    checked: (sheet.finder ? sheet.finder.iconBackgroundMode : sheet.backgroundMode) === "default"
                    onSelected: {
                        sheet.backgroundMode = "default";
                        sheet.setIconOpt("iconBackgroundMode", "default");
                    }
                }
                MiniRadio {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 420
                    label: qsTr("Color")
                    checked: (sheet.finder ? sheet.finder.iconBackgroundMode : sheet.backgroundMode) === "color"
                    onSelected: {
                        sheet.backgroundMode = "color";
                        sheet.setIconOpt("iconBackgroundMode", "color");
                    }
                }
                MiniRadio {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 438
                    label: qsTr("Picture")
                    checked: (sheet.finder ? sheet.finder.iconBackgroundMode : sheet.backgroundMode) === "picture"
                    onSelected: {
                        sheet.backgroundMode = "picture";
                        sheet.setIconOpt("iconBackgroundMode", "picture");
                    }
                }

                // Picture drop/choose well shown when Background = Picture
                Rectangle {
                    id: pictureWell
                    visible: (sheet.finder ? sheet.finder.iconBackgroundMode : sheet.backgroundMode) === "picture"
                    anchors.left: parent.left; anchors.leftMargin: 112; y: 400.5; width: 104; height: 50; radius: 6
                    color: sheet.ctrlFill
                    border.width: pictureDrop.containsDrag ? 2 : 1
                    border.color: pictureDrop.containsDrag ? Theme.accent.bg : sheet.sepColor
                    clip: true
                    readonly property string currentPicture: sheet.finder ? String(sheet.finder.iconBackgroundPicture ?? "") : sheet.backgroundPicture

                    Image {
                        anchors.fill: parent
                        anchors.margins: 2
                        visible: pictureWell.currentPicture !== ""
                        source: {
                            const p = pictureWell.currentPicture;
                            if (!p) return "";
                            return (p.startsWith("file://") || p.startsWith("qrc:")) ? p : ("file://" + p.split("/").map(encodeURIComponent).join("/"));
                        }
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                    Label {
                        visible: pictureWell.currentPicture === ""
                        anchors.centerIn: parent
                        width: parent.width - 12
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        style: Theme.text.caption
                        text: qsTr("Drag image here\nor click…")
                        color: sheet.disabledInk
                    }
                    DropArea {
                        id: pictureDrop
                        anchors.fill: parent
                        keys: ["text/uri-list"]
                        onDropped: (drop) => {
                            if (drop.hasUrls && drop.urls.length > 0) {
                                const u = drop.urls[0].toString();
                                sheet.backgroundPicture = u;
                                sheet.setIconOpt("iconBackgroundPicture", u);
                                drop.accept(Qt.CopyAction);
                            }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pictureDialog.open()
                    }
                    Platform.FileDialog {
                        id: pictureDialog
                        title: qsTr("Choose Background Picture")
                        fileMode: Platform.FileDialog.OpenFile
                        nameFilters: ["Images (*.png *.jpg *.jpeg *.webp *.svg *.bmp *.gif)"]
                        onAccepted: {
                            const u = pictureDialog.file.toString();
                            sheet.backgroundPicture = u;
                            sheet.setIconOpt("iconBackgroundPicture", u);
                        }
                    }
                }

                // Color well shown when Background = Color (opens real PopupButton swatch picker)
                Rectangle {
                    id: bgColorWell
                    visible: (sheet.finder ? sheet.finder.iconBackgroundMode : sheet.backgroundMode) === "color"
                    anchors.left: parent.left; anchors.leftMargin: 143; y: 400.5; width: 36; height: 36; radius: 18
                    color: sheet.finder ? sheet.finder.iconBackgroundColor : sheet.backgroundColor
                    border.width: 2
                    border.color: Theme.dark ? "#525252" : "#d0d0d0"
                    activeFocusOnTab: visible
                    Accessible.role: Accessible.ComboBox
                    Accessible.name: qsTr("Background color")
                    Keys.onSpacePressed: (event) => { bgColorPop.open(); event.accepted = true; }
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } bgColorPop.open(); event.accepted = true; }
                    Keys.onDownPressed: (event) => { bgColorPop.open(); event.accepted = true; }

                    AmbrosiaKit.PopupButton {
                        id: bgColorPop
                        objectName: "filesBgColorPopup"
                        anchors.fill: parent
                        opacity: 0
                        activeFocusOnTab: false
                        dark: sheet.dark
                        accessibleLabel: qsTr("Background color")
                        items: [
                            { text: qsTr("White"), value: "#ffffff", swatch: "#ffffff" },
                            { text: qsTr("Warm Paper"), value: "#f5f4f0", swatch: "#f5f4f0" },
                            { text: qsTr("Soft Blue"), value: "#eef5ff", swatch: "#eef5ff" },
                            { text: qsTr("Soft Mint"), value: "#eef8f2", swatch: "#eef8f2" },
                            { text: qsTr("Cream"), value: "#fff8eb", swatch: "#fff8eb" },
                            { text: qsTr("Charcoal"), value: "#2c2b2a", swatch: "#2c2b2a" },
                            { text: qsTr("Slate"), value: "#1f242b", swatch: "#1f242b" },
                            { text: qsTr("Plum"), value: "#2a2433", swatch: "#2a2433" },
                        ]
                        current: String(bgColorWell.color).toLowerCase()
                        onChosen: (v) => {
                            const next = String(v || "#ffffff");
                            sheet.backgroundColor = next;
                            sheet.setIconOpt("iconBackgroundColor", next);
                        }
                        onMenuOpenChanged: if (!menuOpen && bgColorWell.visible) bgColorWell.forceActiveFocus()
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: bgColorPop.open()
                    }
                }

                HSep { y: 459.5 }
            }

            // === TAB 1: LIST VIEW ===
            Item {
                visible: sheet.mode === "list"
                anchors.fill: parent

                Label { anchors.left: parent.left; anchors.leftMargin: 20; y: 148; style: Theme.text.caption; text: qsTr("Icon size:"); weight: sheet.labelWeight; color: sheet.ink }
                MiniRadio { anchors.left: parent.left; anchors.leftMargin: 95; y: 170; label: ""; checked: !(sheet.finder ? sheet.finder.listLargeIcon : sheet.listLargeIcon); onSelected: { sheet.listLargeIcon = false; sheet.setIconOpt("listLargeIcon", false); } }
                MiniRadio { anchors.left: parent.left; anchors.leftMargin: 140; y: 170; label: ""; checked: sheet.finder ? sheet.finder.listLargeIcon : sheet.listLargeIcon; onSelected: { sheet.listLargeIcon = true; sheet.setIconOpt("listLargeIcon", true); } }
                Label { anchors.left: parent.left; anchors.leftMargin: 20; y: 197; style: Theme.text.caption; text: qsTr("Text size:"); weight: sheet.labelWeight; color: sheet.ink }
                MiniPopUp {
                    popupId: "listTextSize"
                    anchors.left: parent.left; anchors.leftMargin: 77.5; y: 194; width: 64
                    current: String(sheet.finder ? sheet.finder.listTextSize : sheet.textSize)
                    items: ["10", "11", "12", "13", "14", "15", "16"]
                    onPicked: (v) => {
                        const sz = parseInt(v, 10);
                        sheet.textSize = sz;
                        sheet.setIconOpt("listTextSize", sz);
                    }
                }
                Label { anchors.left: parent.left; anchors.leftMargin: 20; y: 222; style: Theme.text.caption; text: qsTr("Show Columns:"); weight: sheet.labelWeight; color: sheet.ink }
                MiniCheck { anchors.left: parent.left; anchors.leftMargin: 20; y: 240; label: qsTr("Date Modified"); checked: sheet.finder ? sheet.finder.listShowDate : true; onToggled: sheet.setIconOpt("listShowDate", !(sheet.finder ? sheet.finder.listShowDate : true)) }
                MiniCheck { anchors.left: parent.left; anchors.leftMargin: 20; y: 260; label: qsTr("Date Created"); checked: false; checkEnabled: false }
                MiniCheck { anchors.left: parent.left; anchors.leftMargin: 20; y: 280; label: qsTr("Date Last Opened"); checked: false; checkEnabled: false }
                MiniCheck { anchors.left: parent.left; anchors.leftMargin: 20; y: 300; label: qsTr("Date Added"); checked: false; checkEnabled: false }
                MiniCheck { anchors.left: parent.left; anchors.leftMargin: 20; y: 320; label: qsTr("Size"); checked: sheet.finder ? sheet.finder.listShowSize : true; onToggled: sheet.setIconOpt("listShowSize", !(sheet.finder ? sheet.finder.listShowSize : true)) }
                MiniCheck { anchors.left: parent.left; anchors.leftMargin: 20; y: 340; label: qsTr("Kind"); checked: sheet.finder ? sheet.finder.listShowKind : true; onToggled: sheet.setIconOpt("listShowKind", !(sheet.finder ? sheet.finder.listShowKind : true)) }
                MiniCheck { anchors.left: parent.left; anchors.leftMargin: 20; y: 360; label: qsTr("Tags"); checked: false; checkEnabled: false }
                HSep { y: 386 }
                MiniCheck { anchors.left: parent.left; anchors.leftMargin: 20; y: 398; label: qsTr("Use relative dates"); checked: false; checkEnabled: false }
                MiniCheck { anchors.left: parent.left; anchors.leftMargin: 20; y: 418; label: qsTr("Calculate all sizes"); checked: false; checkEnabled: false }
                MiniCheck {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 438; label: qsTr("Show icon preview")
                    checked: sheet.finder ? sheet.finder.showIconPreview : sheet.showIconPreview
                    onToggled: {
                        const next = !(sheet.finder ? sheet.finder.showIconPreview : sheet.showIconPreview);
                        sheet.showIconPreview = next;
                        sheet.setIconOpt("showIconPreview", next);
                    }
                }
                HSep { y: 498 }
            }

            // === TAB 2: COLUMN VIEW ===
            Item {
                visible: sheet.mode === "column"
                anchors.fill: parent

                Label { anchors.left: parent.left; anchors.leftMargin: 20; y: 133; style: Theme.text.caption; text: qsTr("Text size:"); weight: sheet.labelWeight; color: sheet.ink }
                MiniPopUp {
                    popupId: "colTextSize"
                    anchors.left: parent.left; anchors.leftMargin: 77.5; y: 130; width: 64
                    current: String(sheet.finder ? sheet.finder.colTextSize : sheet.textSize)
                    items: ["10", "11", "12", "13", "14", "15", "16"]
                    onPicked: (v) => {
                        const sz = parseInt(v, 10);
                        sheet.textSize = sz;
                        sheet.setIconOpt("colTextSize", sz);
                    }
                }
                MiniCheck {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 158; label: qsTr("Show icons")
                    checked: sheet.finder ? sheet.finder.colShowIcons : sheet.colShowIcons
                    onToggled: {
                        const next = !(sheet.finder ? sheet.finder.colShowIcons : sheet.colShowIcons);
                        sheet.colShowIcons = next;
                        sheet.setIconOpt("colShowIcons", next);
                    }
                }
                MiniCheck {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 178; label: qsTr("Show icon preview")
                    checked: sheet.finder ? sheet.finder.showIconPreview : sheet.showIconPreview
                    onToggled: {
                        const next = !(sheet.finder ? sheet.finder.showIconPreview : sheet.showIconPreview);
                        sheet.showIconPreview = next;
                        sheet.setIconOpt("showIconPreview", next);
                    }
                }
                MiniCheck {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 198
                    label: qsTr("Show preview column")
                    checked: sheet.finder && sheet.finder.showPreview !== undefined ? sheet.finder.showPreview : true
                    onToggled: { if (sheet.finder) sheet.finder.showPreview = !sheet.finder.showPreview; }
                }
                MiniCheck { anchors.left: parent.left; anchors.leftMargin: 20; y: 218; label: qsTr("Resize columns to fit filenames"); checked: false; checkEnabled: false }
                HSep { y: 240 }
            }

            // === TAB 3: GALLERY VIEW ===
            Item {
                visible: sheet.mode === "gallery"
                anchors.fill: parent

                Label { anchors.left: parent.left; anchors.leftMargin: 20; y: 130; style: Theme.text.caption; text: qsTr("Thumbnail size:"); weight: sheet.labelWeight; color: sheet.ink }
                MiniRadio { anchors.left: parent.left; anchors.leftMargin: 29; y: 212; label: qsTr("Small"); checked: (sheet.finder ? sheet.finder.galleryThumbSize : sheet.galleryThumbSize) === 0; onSelected: { sheet.galleryThumbSize = 0; sheet.setIconOpt("galleryThumbSize", 0); } }
                MiniRadio { anchors.left: parent.left; anchors.leftMargin: 95; y: 212; label: qsTr("Medium"); checked: (sheet.finder ? sheet.finder.galleryThumbSize : sheet.galleryThumbSize) === 1; onSelected: { sheet.galleryThumbSize = 1; sheet.setIconOpt("galleryThumbSize", 1); } }
                MiniRadio { anchors.left: parent.left; anchors.leftMargin: 165; y: 212; label: qsTr("Large"); checked: (sheet.finder ? sheet.finder.galleryThumbSize : sheet.galleryThumbSize) === 2; onSelected: { sheet.galleryThumbSize = 2; sheet.setIconOpt("galleryThumbSize", 2); } }
                HSep { y: 232 }
                MiniCheck {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 243
                    label: qsTr("Show preview column")
                    checked: sheet.finder && sheet.finder.showPreview !== undefined ? sheet.finder.showPreview : true
                    onToggled: { if (sheet.finder) sheet.finder.showPreview = !sheet.finder.showPreview; }
                }
                MiniCheck {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 263; label: qsTr("Show icon preview")
                    checked: sheet.finder ? sheet.finder.showIconPreview : sheet.showIconPreview
                    onToggled: {
                        const next = !(sheet.finder ? sheet.finder.showIconPreview : sheet.showIconPreview);
                        sheet.showIconPreview = next;
                        sheet.setIconOpt("showIconPreview", next);
                    }
                }
                MiniCheck {
                    anchors.left: parent.left; anchors.leftMargin: 20; y: 283; label: qsTr("Show filename")
                    checked: sheet.finder ? sheet.finder.galleryShowFilename : sheet.galleryShowFilename
                    onToggled: {
                        const next = !(sheet.finder ? sheet.finder.galleryShowFilename : sheet.galleryShowFilename);
                        sheet.galleryShowFilename = next;
                        sheet.setIconOpt("galleryShowFilename", next);
                    }
                }
                HSep { y: 302 }
            }

            // Bottom "Use as Defaults" button (y = bodyHeight - 40, 121×20 pt)
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: sheet.bodyHeight - 40
                width: 121; height: 20; radius: 6
                color: uadMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill

                Label {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 0.5
                    style: Theme.text.caption
                    text: qsTr("Use as Defaults")
                    weight: sheet.labelWeight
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

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: bgColorPop.menuOpen
        target: sheet
    }
}
