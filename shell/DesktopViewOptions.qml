import Quickshell
import QtQuick
import Ambrosia

// macOS 27.3 Desktop View Options floating utility panel (right-click Desktop ▸
// Show View Options, or ⌘J on Desktop), pixel-matched to macOS 27.3 Golden Gate
// Finder's ViewOptionsWindow (236 pt wide utility panel: 24 pt title bar, inline
// Stack By / Sort By pop-ups, ticked Icon size & Grid spacing sliders flanked by
// page/grid glyphs, Text size pop-up, Show item info / Show icon preview, and
// centered Use Defaults button). Every control updates ~/Desktop live.
Item {
    id: hud

    width: 236
    height: 368
    readonly property Region blurArea: Region { item: hud; radius: 17 }
    Accessible.role: Accessible.Dialog
    Accessible.name: "Desktop View Options"
    property string openPopup: ""

    Keys.onEscapePressed: (event) => {
        if (hud.openPopup !== "") hud.openPopup = "";
        else Popups.close();
        event.accepted = true;
    }
    Keys.onPressed: (event) => {
        const cmd = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
        if (cmd && (event.key === Qt.Key_Period || event.key === Qt.Key_J)) {
            if (hud.openPopup !== "") hud.openPopup = "";
            else Popups.close();
            event.accepted = true;
        }
    }

    readonly property int curIconSize: Settings.desktopIconSize > 0 ? Settings.desktopIconSize : Theme.size.desktop.icon
    readonly property int curSpacing: Settings.desktopGridSpacing || 0
    readonly property int curTextSize: Settings.desktopTextSize > 0 ? Settings.desktopTextSize : Theme.text.callout.size
    readonly property string curStack: Settings.desktopStacks ? (Settings.desktopStackGroup || "kind") : "none"

    readonly property string stackLabel: curStack === "kind" ? "Kind"
        : curStack === "date" ? "Date Modified"
        : curStack === "tags" ? "Tags" : "None"
    readonly property string sortLabel: Settings.desktopSort === "name" ? "Name"
        : Settings.desktopSort === "kind" ? "Kind"
        : Settings.desktopSort === "date" ? "Date Modified"
        : Settings.desktopSort === "tags" ? "Tags" : "None"

    // True sRGB measured in .deviceRGB 2x Retina on macOS 27.3 Golden Gate Finder ViewOptionsWindow.
    readonly property color titleFill: Theme.dark ? "#2e2d2c" : "#ffffff"
    readonly property color titleSep: Theme.dark ? "#383737" : "#e8e8e8"
    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color sepColor: Theme.dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color ctrlFill: Theme.dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: Theme.dark ? "#444343" : "#dcdcdc"
    readonly property color cbOff: Theme.dark ? "#393838" : "#e6e6e6"
    readonly property color trackBg: Theme.dark ? "#393838" : "#e6e6e6"
    readonly property color tickColor: Theme.dark ? "#5c5c5c" : "#d0d0d0"
    readonly property color iconGlyph: Theme.dark ? "#a7a7a7" : "#808080"
    readonly property color ink: Theme.dark ? "#fafafa" : "#060606"
    readonly property color bodyInk: Theme.dark ? "#e0e0e0" : "#242424"
    readonly property color disabledInk: Theme.dark ? "#6d6d6d" : "#b8b8b8"

    Glass {
        anchors.fill: parent
        material: "regular"
        tint: hud.ground
        rimColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(1, 1, 1, 0.80)
        edgeColor: (Theme.increaseContrast || Theme.showBorders)
            ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
            : (Theme.dark ? "#464444" : "#d6d6d6")
        radius: 17
        shadow: Theme.color.shadow.popover
        ring: true
    }

    // Absorb clicks inside the HUD so Overlay's background MouseArea doesn't dismiss it.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: hud.openPopup = ""
    }

    component HSep: Rectangle {
        x: 0; width: 236; height: 1
        color: hud.sepColor
    }

    component MiniPopUp: Item {
        id: mp
        property string popupId: ""
        property string label: ""
        property string current: ""
        property var items: []
        property bool canClick: true
        signal picked(string value)
        height: 20
        opacity: canClick ? 1 : 0.45
        activeFocusOnTab: canClick
        Accessible.role: Accessible.ComboBox
        Accessible.name: label || popupId
        Keys.onSpacePressed: (event) => { if (mp.canClick) { hud.openPopup = (hud.openPopup === mp.popupId ? "" : mp.popupId); event.accepted = true; } }
        Keys.onReturnPressed: (event) => { if (mp.canClick) { hud.openPopup = (hud.openPopup === mp.popupId ? "" : mp.popupId); event.accepted = true; } }
        Keys.onEnterPressed: (event) => { if (mp.canClick) { hud.openPopup = (hud.openPopup === mp.popupId ? "" : mp.popupId); event.accepted = true; } }

        Rectangle {
            anchors.fill: parent
            radius: 6
            color: (popMa.pressed && mp.canClick) ? hud.ctrlPressed : hud.ctrlFill
            border.width: mp.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
            border.color: mp.activeFocus ? Theme.accent.bg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.42) : Qt.rgba(0, 0, 0, 0.32))

            Label {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 26
                elide: Text.ElideRight
                text: mp.current
                font.pixelSize: 11
                font.weight: 400
                color: hud.bodyInk
            }

            Canvas {
                width: 9; height: 12
                anchors.right: parent.right
                anchors.rightMargin: 6.5
                anchors.verticalCenter: parent.verticalCenter
                property color inkColor: hud.ink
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
            enabled: mp.canClick
            cursorShape: mp.canClick ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: hud.openPopup = (hud.openPopup === mp.popupId ? "" : mp.popupId)
        }

        Rectangle {
            visible: hud.openPopup === mp.popupId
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
                        color: itemMa.containsMouse ? Theme.accent.bg : "transparent"
                        Label {
                            x: 16; anchors.verticalCenter: parent.verticalCenter
                            text: modelData
                            font.pixelSize: 11
                            color: itemMa.containsMouse ? Theme.accent.fg : hud.ink
                        }
                        Label {
                            visible: modelData === mp.current
                            x: 4; anchors.verticalCenter: parent.verticalCenter
                            text: "✓"
                            font.pixelSize: 10
                            color: itemMa.containsMouse ? Theme.accent.fg : hud.ink
                        }
                        MouseArea {
                            id: itemMa
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                hud.openPopup = "";
                                mp.picked(modelData);
                            }
                        }
                    }
                }
            }
        }
    }

    component OptionSlider: Item {
        id: sl
        property string label: ""
        property real minVal: 0
        property real maxVal: 100
        property real value: 50
        property real defaultVal: 50
        property real stepSize: 4
        property int ticks: 9
        signal moved(real nextVal)
        readonly property real frac: Math.max(0, Math.min(1, (value - minVal) / Math.max(0.001, maxVal - minVal)))
        readonly property real thumbW: 10
        readonly property real thumbH: 18
        readonly property real thumbX: frac * (width - thumbW)
        width: 132
        height: 20
        activeFocusOnTab: true
        Accessible.role: Accessible.Slider
        Accessible.name: label

        function nudge(dir) {
            const next = Math.max(sl.minVal, Math.min(sl.maxVal, Math.round((sl.value + dir * sl.stepSize) / sl.stepSize) * sl.stepSize));
            sl.moved(next);
        }
        Keys.onLeftPressed: (event) => { nudge(-1); event.accepted = true; }
        Keys.onRightPressed: (event) => { nudge(1); event.accepted = true; }
        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Home) { sl.moved(sl.minVal); event.accepted = true; }
            else if (event.key === Qt.Key_End) { sl.moved(sl.maxVal); event.accepted = true; }
        }

        // Track (y = 7..11, height 4 pt)
        Rectangle {
            x: 0; y: 7; width: sl.width; height: 4; radius: 2
            color: hud.trackBg
            Rectangle {
                x: 0; y: 0
                width: Math.max(4, sl.thumbX + sl.thumbW / 2)
                height: 4; radius: 2
                color: Theme.accent.bg
            }
        }

        // Tick dots below track (y = 14 pt)
        Repeater {
            model: sl.ticks
            delegate: Rectangle {
                required property int index
                x: 4.5 + (sl.ticks > 1 ? index * (sl.width - 10.5) / (sl.ticks - 1) : 0)
                y: 14
                width: 1.5; height: 1.5; radius: 0.75
                color: hud.tickColor
            }
        }

        // macOS 27 vertical capsule thumb (10 × 18 pt)
        Rectangle {
            id: slKnob
            x: Math.round(sl.thumbX * 2) / 2
            y: -1
            width: sl.thumbW
            height: sl.thumbH
            radius: sl.thumbW / 2
            color: "#ffffff"
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : (Theme.dark ? 0 : 0.5)
            border.color: (Theme.increaseContrast || Theme.showBorders) ? Qt.rgba(0, 0, 0, 0.55) : (Theme.dark ? "transparent" : "#d8d8d8")
        }
        Rectangle {
            visible: sl.activeFocus
            x: slKnob.x - 2
            y: slKnob.y - 2
            width: slKnob.width + 4
            height: slKnob.height + 4
            radius: height / 2
            color: "transparent"
            border.width: 2
            border.color: Theme.accent.bg
        }
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: (wheel) => {
                if (wheel.angleDelta.y !== 0) {
                    sl.nudge(wheel.angleDelta.y > 0 ? 1 : -1);
                    wheel.accepted = true;
                }
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateAt(mx) {
                const f = Math.max(0, Math.min(1, (mx - sl.thumbW / 2) / Math.max(1, sl.width - sl.thumbW)));
                const raw = sl.minVal + f * (sl.maxVal - sl.minVal);
                const stepped = Math.round(raw / sl.stepSize) * sl.stepSize;
                sl.moved(Math.max(sl.minVal, Math.min(sl.maxVal, stepped)));
            }
            onPressed: mouse => { hud.openPopup = ""; updateAt(mouse.x); }
            onPositionChanged: mouse => { if (pressed) updateAt(mouse.x); }
            onDoubleClicked: sl.moved(sl.defaultVal)
        }
    }

    component OptionCheck: Item {
        id: chk
        property string text: ""
        property bool checked: false
        signal toggled()
        height: 14
        width: 196
        activeFocusOnTab: true
        Accessible.role: Accessible.CheckBox
        Accessible.name: text
        Accessible.checked: checked
        Keys.onSpacePressed: (event) => { chk.toggled(); event.accepted = true; }
        Keys.onReturnPressed: (event) => { chk.toggled(); event.accepted = true; }
        Keys.onEnterPressed: (event) => { chk.toggled(); event.accepted = true; }

        Rectangle {
            id: cbBox
            x: 0; y: 0; width: 14; height: 14; radius: 3.5
            color: chk.checked ? Theme.accent.bg : hud.cbOff
            border.width: chk.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
            border.color: chk.activeFocus ? Theme.accent.bg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.35) : Qt.rgba(0, 0, 0, 0.28))

            Canvas {
                visible: chk.checked
                anchors.fill: parent
                property color stroke: Theme.accent.fg
                onStrokeChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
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
            anchors.verticalCenter: cbBox.verticalCenter
            text: chk.text
            font.pixelSize: 11
            font.weight: 400
            color: hud.bodyInk
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { hud.openPopup = ""; chk.toggled(); }
        }
    }

    // 24 pt macOS 27.3 utility title bar with top-left red close button & centered "Desktop"
    Item {
        id: titleBar
        x: 0; y: 0
        width: parent.width
        height: 24
        clip: true

        Rectangle {
            x: 0; y: 0
            width: parent.width
            height: parent.height + 17
            radius: 17
            color: hud.titleFill
        }

        Rectangle {
            id: closeHudBtn
            x: 8
            y: 7
            width: 10
            height: 10
            radius: 5
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: "Close Desktop View Options"
            Keys.onSpacePressed: (event) => { Popups.close(); event.accepted = true; }
            Keys.onReturnPressed: (event) => { Popups.close(); event.accepted = true; }
            Keys.onEnterPressed: (event) => { Popups.close(); event.accepted = true; }
            color: closeMa.pressed ? "#d64840" : "#ff5f57"
            border.width: closeHudBtn.activeFocus ? 1.5 : 0.5
            border.color: closeHudBtn.activeFocus ? Theme.accent.bg : "#e0443e"
            MouseArea {
                id: closeMa
                anchors.fill: parent
                anchors.margins: -3
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Popups.close()
            }
        }

        Label {
            anchors.centerIn: parent
            text: "Desktop"
            font.pixelSize: 12
            font.weight: 600
            color: hud.ink
        }
    }
    Rectangle {
        x: 0; y: 24
        width: parent.width; height: 0.5
        color: hud.titleSep
    }

    // Body — macOS 27.3 ViewOptionsWindow exact vertical cadence
    Item {
        id: body
        x: 0; y: 24
        width: 236
        height: 344

        // Stack By & Sort By (y = 0..66)
        Label {
            x: 20; y: 14
            text: "Stack By:"
            font.pixelSize: 11; font.weight: 400
            color: hud.ink
        }
        MiniPopUp {
            popupId: "stackBy"
            label: "Stack By"
            z: hud.openPopup === "stackBy" ? 30 : 2
            x: 82; y: 11; width: 134
            current: hud.stackLabel
            items: ["None", "Kind", "Date Modified", "Tags"]
            onPicked: v => {
                if (v === "None") { Settings.desktopStacks = false; }
                else {
                    Settings.desktopStackGroup = v === "Date Modified" ? "date" : v.toLowerCase();
                    Settings.desktopStacks = true;
                }
            }
        }

        Label {
            x: 20; y: 42
            text: "Sort By:"
            font.pixelSize: 11; font.weight: 400
            color: hud.ink
        }
        MiniPopUp {
            popupId: "sortBy"
            label: "Sort By"
            z: hud.openPopup === "sortBy" ? 30 : 2
            x: 82; y: 39; width: 134
            current: hud.sortLabel
            canClick: !Settings.desktopStacks
            items: ["None", "Name", "Kind", "Date Modified", "Tags"]
            onPicked: v => {
                Settings.desktopSort = v === "Date Modified" ? "date" : v.toLowerCase();
            }
        }

        HSep { y: 66.5 }

        // Icon size (y = 76..118)
        Label {
            x: 20; y: 76
            text: "Icon size:"
            font.pixelSize: 11; font.weight: 400
            color: hud.ink
        }
        Label {
            x: 78; y: 76
            text: hud.curIconSize + "×" + hud.curIconSize
            font.pixelSize: 11; font.weight: 400
            color: hud.ink
        }

        // Small folded-page icon left of Icon size slider
        Canvas {
            x: 22; y: 95; width: 12; height: 14
            property bool isDark: Theme.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                const fold = 4.2;
                ctx.beginPath();
                ctx.moveTo(0.8, 0.8);
                ctx.lineTo(width - fold, 0.8);
                ctx.lineTo(width - 0.8, fold);
                ctx.lineTo(width - 0.8, height - 0.8);
                ctx.lineTo(0.8, height - 0.8);
                ctx.closePath();
                ctx.fillStyle = "#f4f4f4";
                ctx.fill();
                if (!isDark) {
                    ctx.strokeStyle = "#d4d4d4";
                    ctx.lineWidth = 0.7;
                    ctx.stroke();
                }
                ctx.beginPath();
                ctx.moveTo(width - fold, 0.8);
                ctx.lineTo(width - fold, fold);
                ctx.lineTo(width - 0.8, fold);
                ctx.closePath();
                ctx.fillStyle = isDark ? "#c8c8c8" : "#dadada";
                ctx.fill();
            }
        }

        OptionSlider {
            x: 44; y: 93
            label: "Icon size"
            minVal: 32
            maxVal: 96
            defaultVal: Theme.size.desktop.icon
            stepSize: 4
            ticks: 9
            value: hud.curIconSize
            onMoved: nextVal => Settings.desktopIconSize = Math.round(nextVal)
        }

        // Large folded-page icon right of Icon size slider
        Canvas {
            x: 189; y: 88; width: 22; height: 28
            property bool isDark: Theme.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                const fold = 7.5;
                ctx.beginPath();
                ctx.moveTo(0.8, 0.8);
                ctx.lineTo(width - fold, 0.8);
                ctx.lineTo(width - 0.8, fold);
                ctx.lineTo(width - 0.8, height - 0.8);
                ctx.lineTo(0.8, height - 0.8);
                ctx.closePath();
                ctx.fillStyle = "#f4f4f4";
                ctx.fill();
                if (!isDark) {
                    ctx.strokeStyle = "#d4d4d4";
                    ctx.lineWidth = 0.8;
                    ctx.stroke();
                }
                ctx.beginPath();
                ctx.moveTo(width - fold, 0.8);
                ctx.lineTo(width - fold, fold);
                ctx.lineTo(width - 0.8, fold);
                ctx.closePath();
                ctx.fillStyle = isDark ? "#c8c8c8" : "#dadada";
                ctx.fill();
            }
        }

        // Grid spacing (y = 122..164)
        Label {
            x: 20; y: 122
            text: "Grid spacing:"
            font.pixelSize: 11; font.weight: 400
            color: hud.ink
        }

        // Small 2×2 grid icon
        Canvas {
            x: 22.5; y: 141.5; width: 12; height: 12
            property color stroke: hud.iconGlyph
            onStrokeChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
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

        OptionSlider {
            x: 44; y: 139
            label: "Grid spacing"
            minVal: -12
            maxVal: 28
            defaultVal: 0
            stepSize: 4
            ticks: 8
            value: hud.curSpacing
            onMoved: nextVal => Settings.desktopGridSpacing = Math.round(nextVal)
        }

        // Large 3×3 grid icon
        Canvas {
            x: 187.5; y: 135.5; width: 25; height: 25
            property color stroke: hud.iconGlyph
            onStrokeChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = stroke;
                ctx.lineWidth = 1.5;
                const s = 6.0, step = 8.4;
                for (let r = 0; r < 3; r++) {
                    for (let c = 0; c < 3; c++) {
                        ctx.beginPath();
                        ctx.roundedRect(1.0 + c * step, 1.0 + r * step, s, s, 1.2, 1.2);
                        ctx.stroke();
                    }
                }
            }
        }

        HSep { y: 170.5 }

        // Text size pop-up (y = 180..204)
        Label {
            x: 20; y: 185
            text: "Text size:"
            font.pixelSize: 11; font.weight: 400
            color: hud.ink
        }
        MiniPopUp {
            popupId: "textSize"
            label: "Text size"
            z: hud.openPopup === "textSize" ? 30 : 2
            x: 82; y: 182; width: 64
            current: String(hud.curTextSize)
            items: ["10", "11", "12", "13", "14", "15", "16"]
            onPicked: v => {
                const n = parseInt(v, 10);
                if (Number.isFinite(n)) Settings.desktopTextSize = Math.max(10, Math.min(16, n));
            }
        }

        // Checkboxes (y = 218..260)
        OptionCheck {
            x: 20; y: 218
            text: "Show item info"
            checked: Settings.desktopShowItemInfo
            onToggled: Settings.desktopShowItemInfo = !Settings.desktopShowItemInfo
        }
        OptionCheck {
            x: 20; y: 242
            text: "Show icon preview"
            checked: Settings.desktopShowPreview
            onToggled: Settings.desktopShowPreview = !Settings.desktopShowPreview
        }

        HSep { y: 274.5 }

        // Centered "Use Defaults" button (y = 298, matching macOS 27.3 ViewOptionsWindow)
        Rectangle {
            id: resetBtn
            anchors.horizontalCenter: parent.horizontalCenter
            y: 298
            width: 122
            height: 22
            radius: 6
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: "Use Defaults"
            Keys.onSpacePressed: (event) => { resetMa.clicked(null); event.accepted = true; }
            Keys.onReturnPressed: (event) => { resetMa.clicked(null); event.accepted = true; }
            Keys.onEnterPressed: (event) => { resetMa.clicked(null); event.accepted = true; }
            color: resetMa.pressed ? hud.ctrlPressed : hud.ctrlFill
            border.width: resetBtn.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
            border.color: resetBtn.activeFocus ? Theme.accent.bg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.42) : Qt.rgba(0, 0, 0, 0.32))
            Label {
                anchors.centerIn: parent
                text: "Use Defaults"
                font.pixelSize: 11
                font.weight: 500
                color: hud.bodyInk
            }
            MouseArea {
                id: resetMa
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    hud.openPopup = "";
                    Settings.desktopStacks = false;
                    Settings.desktopStackGroup = "kind";
                    Settings.desktopSort = "name";
                    Settings.desktopIconSize = 0;
                    Settings.desktopGridSpacing = 0;
                    Settings.desktopTextSize = 0;
                    Settings.desktopShowItemInfo = false;
                    Settings.desktopShowPreview = true;
                }
            }
        }
    }
}
