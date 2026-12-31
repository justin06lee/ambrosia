import Quickshell
import QtQuick
import QtQuick.Effects
import Ambrosia

// macOS 27.3 Desktop View Options floating utility panel (right-click Desktop ▸
// Show View Options, or ⌘J on Desktop), pixel-matched to macOS 27.3 Golden Gate
// Finder's Desktop ViewOptionsWindow (236 pt wide utility panel: 24 pt title bar,
// Stack By / Sort By pop-ups, ticked Icon size & Grid spacing sliders flanked by
// shaded folded-page and rounded-grid icons, Text size pop-up, Label position
// Bottom/Right radios, and Show item info / Show icon preview checkboxes).
// Every control updates ~/Desktop live.
Item {
    id: hud
    LayoutMirroring.enabled: Tr.isRtl
    LayoutMirroring.childrenInherit: true

    width: 236
    height: 326
    property bool activeControls: true
    readonly property Region blurArea: Region { item: hud; radius: 17 }
    Accessible.role: Accessible.Dialog
    Accessible.name: Tr.t("Desktop View Options")
    property string openPopup: ""

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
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
    readonly property bool curLabelRight: Settings.desktopLabelPosition === "right"

    readonly property string stackLabel: {
        if (curStack === "kind") return Tr.t("Kind");
        if (curStack === "date" || curStack === "modified" || curStack === "added" || curStack === "created" || curStack === "opened")
            return Tr.t("Date Modified");
        if (curStack === "tags") return Tr.t("Tags");
        return Tr.t("None");
    }
    readonly property string sortLabel: Settings.desktopSort === "name" ? Tr.t("Name")
        : Settings.desktopSort === "kind" ? Tr.t("Kind")
        : Settings.desktopSort === "date" ? Tr.t("Date Modified")
        : Settings.desktopSort === "tags" ? Tr.t("Tags") : Tr.t("None")

    // True sRGB measured in .deviceRGB 2x Retina on macOS 27.3 Golden Gate Finder Desktop ViewOptionsWindow.
    readonly property color titleFill: Theme.dark ? "#2f2c2b" : "#ffffff"
    readonly property color titleSep: Theme.dark ? "#383735" : "#e8e8e8"
    readonly property color ground: Theme.dark ? "#262322" : "#ffffff"
    readonly property color sepColor: Theme.dark ? "#464342" : "#e8e8e8"
    readonly property color ctrlFill: Theme.dark ? "#393737" : "#efefef"
    readonly property color ctrlPressed: Theme.dark ? "#474545" : "#dcdcdc"
    readonly property color cbOff: Theme.dark ? "#3f3e3e" : "#e9e9e9"
    readonly property color cbOnBg: activeControls ? Theme.accent.bg : (Theme.dark ? "#494848" : "#e0e0e0")
    readonly property color cbOnInk: activeControls ? Theme.accent.fg : (Theme.dark ? "#e3e2e2" : "#212121")
    readonly property color trackFill: activeControls ? Theme.accent.bg : (Theme.dark ? "#585656" : "#cbcbcb")
    readonly property color trackBg: Theme.dark ? "#393838" : "#e6e6e6"
    readonly property color tickColor: Theme.dark ? "#636262" : "#c5c5c5"
    readonly property color iconGlyph: Theme.dark ? "#a7a7a7" : "#8b8b8b"
    readonly property color ink: Theme.dark ? "#e1e1e1" : "#2c2c2c"
    readonly property color bodyInk: Theme.dark ? "#e1e1e1" : "#2c2c2c"
    readonly property color titleInk: activeControls ? ink : (Theme.dark ? "#71706f" : "#bbbbbb")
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
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (mp.canClick) { hud.openPopup = (hud.openPopup === mp.popupId ? "" : mp.popupId); event.accepted = true; } }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (mp.canClick) { hud.openPopup = (hud.openPopup === mp.popupId ? "" : mp.popupId); event.accepted = true; } }

        Rectangle {
            anchors.fill: parent
            radius: 6
            color: (popMa.pressed && mp.canClick) ? hud.ctrlPressed : hud.ctrlFill
            border.width: mp.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
            border.color: mp.activeFocus ? Theme.accent.bg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.42) : Qt.rgba(0, 0, 0, 0.32))

            Label {
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.rightMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                style: Theme.text.caption
                text: mp.current
                font.pixelSize: 11
                font.weight: 400
                color: hud.bodyInk
            }

            Canvas {
                width: 10; height: 11
                anchors.right: parent.right
                anchors.rightMargin: 6.5
                anchors.verticalCenter: parent.verticalCenter
                property color inkColor: hud.bodyInk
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
                        required property var modelData
                        readonly property string itemValue: typeof modelData === "string" ? modelData : String(modelData.value ?? "")
                        readonly property string itemText: typeof modelData === "string" ? modelData : String(modelData.label ?? modelData.value ?? "")
                        width: parent.width; height: 20; radius: 4
                        color: itemMa.containsMouse ? Theme.accent.bg : "transparent"
                        Label {
                            anchors.left: parent.left
                            anchors.leftMargin: 16
                            anchors.right: parent.right
                            anchors.rightMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignLeft
                            elide: Text.ElideRight
                            text: parent.itemText
                            font.pixelSize: 11
                            color: itemMa.containsMouse ? Theme.accent.fg : hud.ink
                        }
                        Label {
                            visible: parent.itemText === mp.current
                            anchors.left: parent.left
                            anchors.leftMargin: 4
                            anchors.verticalCenter: parent.verticalCenter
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
                                mp.picked(parent.itemValue);
                            }
                        }
                    }
                }
            }
        }
    }

    component OptionSlider: Item {
        id: sl
        LayoutMirroring.enabled: false
        LayoutMirroring.childrenInherit: true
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
                color: hud.trackFill
            }
        }

        // Tick dots below track (2×2 pt circles, center y = 15.0 pt)
        Repeater {
            model: sl.ticks
            delegate: Rectangle {
                required property int index
                x: 3.75 + (sl.ticks > 1 ? index * (sl.width - 10.0) / (sl.ticks - 1) : 0)
                y: 14.0
                width: 2; height: 2; radius: 1
                color: hud.tickColor
            }
        }

        // macOS 27.3 vertical capsule thumb (borderless raised white glass pill)
        Rectangle {
            id: slKnob
            x: Math.round(sl.thumbX * 2) / 2
            y: 0
            width: sl.thumbW
            height: sl.thumbH
            radius: sl.thumbW / 2
            color: "#ffffff"
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: (Theme.increaseContrast || Theme.showBorders) ? Qt.rgba(0, 0, 0, 0.55) : "transparent"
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

    component OptionRadio: Item {
        id: rd
        property string text: ""
        property bool checked: false
        signal selected()
        height: 14
        width: Math.max(56, 20 + rdLbl.implicitWidth)
        activeFocusOnTab: true
        Accessible.role: Accessible.RadioButton
        Accessible.name: text
        Accessible.checked: checked
        Keys.onSpacePressed: (event) => { rd.selected(); event.accepted = true; }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } rd.selected(); event.accepted = true; }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } rd.selected(); event.accepted = true; }

        Rectangle {
            id: ring
            anchors.left: parent.left
            y: 0; width: 14; height: 14; radius: 7
            color: rd.checked ? hud.cbOnBg : hud.cbOff
            border.width: rd.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
            border.color: rd.activeFocus ? Theme.accent.bg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.35) : Qt.rgba(0, 0, 0, 0.28))

            Rectangle {
                visible: rd.checked
                anchors.centerIn: parent
                width: 5; height: 5; radius: 2.5
                color: hud.cbOnInk
            }
        }
        Label {
            id: rdLbl
            anchors.left: ring.right
            anchors.leftMargin: 4
            anchors.verticalCenter: ring.verticalCenter
            anchors.verticalCenterOffset: 0.5
            style: Theme.text.caption
            text: rd.text
            font.pixelSize: 11
            font.weight: 400
            color: hud.bodyInk
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { hud.openPopup = ""; rd.selected(); }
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
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } chk.toggled(); event.accepted = true; }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } chk.toggled(); event.accepted = true; }

        Rectangle {
            id: cbBox
            anchors.left: parent.left
            y: 0; width: 14; height: 14; radius: 3.5
            color: chk.checked ? hud.cbOnBg : hud.cbOff
            border.width: chk.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
            border.color: chk.activeFocus ? Theme.accent.bg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.35) : Qt.rgba(0, 0, 0, 0.28))

            Canvas {
                visible: chk.checked
                anchors.fill: parent
                property color stroke: hud.cbOnInk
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
            anchors.left: cbBox.right
            anchors.leftMargin: 4
            anchors.verticalCenter: cbBox.verticalCenter
            anchors.verticalCenterOffset: 0.5
            style: Theme.text.caption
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

    // 24 pt macOS 27.3 utility title bar with spherical close button & centered "Desktop"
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
            anchors.left: parent.left
            anchors.leftMargin: 8
            y: 8
            width: 10
            height: 10
            radius: 5
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: Tr.t("Close Desktop View Options")
            Keys.onSpacePressed: (event) => { Popups.close(); event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } Popups.close(); event.accepted = true; }
            Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } Popups.close(); event.accepted = true; }
            color: hud.activeControls
                ? (closeMa.pressed ? "#b83b33" : (Theme.dark ? "#d4554c" : "#de463c"))
                : (Theme.dark ? "#585656" : "#efeff3")
            border.width: closeHudBtn.activeFocus ? 1.5 : (!hud.activeControls ? 0.5 : 0)
            border.color: closeHudBtn.activeFocus ? Theme.accent.bg : (Theme.dark ? "#9a9999" : "#d0d0d5")
            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.75
                radius: width / 2
                gradient: Gradient {
                    GradientStop { position: 0.0; color: hud.activeControls ? (Theme.dark ? "#fa6a5f" : "#ff736a") : (Theme.dark ? "#5e5b5a" : "#f5f5f9") }
                    GradientStop { position: 0.55; color: hud.activeControls ? (Theme.dark ? "#f55a50" : "#fb746e") : (Theme.dark ? "#585656" : "#efeff3") }
                    GradientStop { position: 1.0; color: hud.activeControls ? (Theme.dark ? "#ef6b63" : "#f78b84") : (Theme.dark ? "#545352" : "#f1f2f5") }
                }
            }
            Rectangle {
                visible: hud.activeControls
                x: 2.0; y: 1.3; width: parent.width - 4.0; height: 2.2; radius: 1.1
                color: Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(1, 1, 1, 0.30)
            }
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
            anchors.verticalCenterOffset: 0.5
            style: Theme.text.caption
            text: Tr.t("Desktop")
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: hud.activeControls ? Theme.axesFor(11, Theme.dark, 400) : ({ "opsz": 11, "GRAD": Theme.dark ? 480 : 465 })
            color: hud.titleInk
        }
    }
    Rectangle {
        x: 0; y: 24
        width: parent.width; height: 0.5
        color: hud.titleSep
    }

    // Body — exact macOS 27.3 Desktop ViewOptionsWindow coordinates (236 × 302 pt)
    Item {
        id: body
        x: 0; y: 24
        width: 236
        height: 302

        // Stack By & Sort By (y = 0..63.5)
        Label {
            id: stackByLbl
            anchors.left: parent.left; anchors.leftMargin: 20
            y: 11.5
            style: Theme.text.caption
            text: Tr.t("Stack By:")
            font.pixelSize: 11; font.weight: 400
            color: hud.ink
        }
        MiniPopUp {
            popupId: "stackBy"
            label: Tr.t("Stack By")
            z: hud.openPopup === "stackBy" ? 30 : 2
            anchors.right: parent.right; anchors.rightMargin: 20
            y: 8
            width: Math.min(134, Math.max(88, body.width - 40 - Math.max(stackByLbl.implicitWidth, sortByLbl.implicitWidth) - 6))
            current: hud.stackLabel
            items: [
                { value: "None", label: Tr.t("None") },
                { value: "Kind", label: Tr.t("Kind") },
                { value: "Date Modified", label: Tr.t("Date Modified") },
                { value: "Tags", label: Tr.t("Tags") },
            ]
            onPicked: v => {
                if (v === "None") { Settings.desktopStacks = false; }
                else {
                    Settings.desktopStackGroup = v === "Date Modified" ? "date" : v.toLowerCase();
                    Settings.desktopStacks = true;
                }
            }
        }

        Label {
            id: sortByLbl
            anchors.left: parent.left; anchors.leftMargin: 20
            y: 39.5
            style: Theme.text.caption
            text: Tr.t("Sort By:")
            font.pixelSize: 11; font.weight: 400
            color: hud.ink
        }
        MiniPopUp {
            popupId: "sortBy"
            label: Tr.t("Sort By")
            z: hud.openPopup === "sortBy" ? 30 : 2
            anchors.right: parent.right; anchors.rightMargin: 20
            y: 36
            width: Math.min(134, Math.max(88, body.width - 40 - Math.max(stackByLbl.implicitWidth, sortByLbl.implicitWidth) - 6))
            current: hud.sortLabel
            canClick: !Settings.desktopStacks
            items: [
                { value: "None", label: Tr.t("None") },
                { value: "Name", label: Tr.t("Name") },
                { value: "Kind", label: Tr.t("Kind") },
                { value: "Date Modified", label: Tr.t("Date Modified") },
                { value: "Tags", label: Tr.t("Tags") },
            ]
            onPicked: v => {
                Settings.desktopSort = v === "Date Modified" ? "date" : v.toLowerCase();
            }
        }

        HSep { y: 63.5 }

        // Icon size (y = 73.5..112)
        Label {
            id: iconSizeLbl
            anchors.left: parent.left; anchors.leftMargin: 20
            y: Tr.isRtl ? 68.5 : 73.5
            style: Theme.text.caption
            text: Tr.t("Icon size:")
            font.pixelSize: 11; font.weight: 400
            color: hud.ink
        }
        Label {
            anchors.left: iconSizeLbl.right; anchors.leftMargin: 6
            y: Tr.isRtl ? 68.5 : 73.5
            style: Theme.text.caption
            text: hud.curIconSize + "×" + hud.curIconSize
            font.pixelSize: 11; font.weight: 400
            font.features: ({ "tnum": 1 })
            font.letterSpacing: Theme.hasArabicScript(text) ? 0 : 0.35
            color: hud.ink
        }

        // Small shaded folded-page icon left of Icon size slider (macOS 27.3)
        Canvas {
            x: 21.5; y: 91.5; width: 13.5; height: 17.5
            property bool isDark: Theme.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                const ox = 0.5, oy = 0.5, pw = 12.2, ph = 14.3, r = 1.0, fold = 4.5;
                const tracePage = () => {
                    ctx.beginPath();
                    ctx.moveTo(ox + r, oy);
                    ctx.lineTo(ox + pw - fold, oy);
                    ctx.lineTo(ox + pw, oy + fold);
                    ctx.lineTo(ox + pw, oy + ph - r);
                    ctx.quadraticCurveTo(ox + pw, oy + ph, ox + pw - r, oy + ph);
                    ctx.lineTo(ox + r, oy + ph);
                    ctx.quadraticCurveTo(ox, oy + ph, ox, oy + ph - r);
                    ctx.lineTo(ox, oy + r);
                    ctx.quadraticCurveTo(ox, oy, ox + r, oy);
                    ctx.closePath();
                };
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
                tracePage();
                const grad = ctx.createLinearGradient(0, oy, 0, oy + ph);
                grad.addColorStop(0.0, "#ececec");
                grad.addColorStop(0.5, "#f3f3f3");
                grad.addColorStop(1.0, "#f9f9f9");
                ctx.fillStyle = grad;
                ctx.fill();
                ctx.save();
                tracePage();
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

        OptionSlider {
            x: 44; y: 90
            label: Tr.t("Icon size")
            minVal: 16
            maxVal: 128
            defaultVal: Theme.size.desktop.icon
            stepSize: 4
            ticks: 9
            value: hud.curIconSize
            onMoved: nextVal => Settings.desktopIconSize = Math.round(nextVal)
        }

        // Large shaded folded-page icon right of Icon size slider (macOS 27.3)
        Canvas {
            x: 188.5; y: 84.5; width: 23.5; height: 32.0
            property bool isDark: Theme.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                const ox = 0.5, oy = 0.5, pw = 22.2, ph = 28.0, r = 1.5, fold = 8.2;
                const tracePage = () => {
                    ctx.beginPath();
                    ctx.moveTo(ox + r, oy);
                    ctx.lineTo(ox + pw - fold, oy);
                    ctx.lineTo(ox + pw, oy + fold);
                    ctx.lineTo(ox + pw, oy + ph - r);
                    ctx.quadraticCurveTo(ox + pw, oy + ph, ox + pw - r, oy + ph);
                    ctx.lineTo(ox + r, oy + ph);
                    ctx.quadraticCurveTo(ox, oy + ph, ox, oy + ph - r);
                    ctx.lineTo(ox, oy + r);
                    ctx.quadraticCurveTo(ox, oy, ox + r, oy);
                    ctx.closePath();
                };
                if (!isDark) {
                    ctx.fillStyle = "rgba(0, 0, 0, 0.08)";
                    ctx.beginPath();
                    ctx.roundedRect(ox + 0.5, oy + ph - 0.3, pw - 1.0, 2.0, 1.0, 1.0);
                    ctx.fill();
                    ctx.fillStyle = "rgba(0, 0, 0, 0.19)";
                    ctx.beginPath();
                    ctx.roundedRect(ox + 0.6, oy + ph - 0.5, pw - 1.2, 1.2, 0.6, 0.6);
                    ctx.fill();
                } else {
                    ctx.fillStyle = "rgba(0, 0, 0, 0.25)";
                    ctx.beginPath();
                    ctx.roundedRect(ox + 0.5, oy + ph - 0.3, pw - 1.0, 1.2, 0.6, 0.6);
                    ctx.fill();
                }
                tracePage();
                const grad = ctx.createLinearGradient(0, oy, 0, oy + ph);
                grad.addColorStop(0.0, "#ececec");
                grad.addColorStop(0.5, "#f3f3f3");
                grad.addColorStop(1.0, "#fafafa");
                ctx.fillStyle = grad;
                ctx.fill();
                ctx.save();
                tracePage();
                ctx.clip();
                if (!isDark) {
                    ctx.strokeStyle = "#e6e6e6";
                    ctx.lineWidth = 1.0;
                    ctx.stroke();
                }
                const fx = ox + pw - fold, fy = oy + fold;
                const shB = ctx.createLinearGradient(0, fy, 0, fy + 2.8);
                shB.addColorStop(0.0, "rgba(0, 0, 0, 0.18)");
                shB.addColorStop(0.55, "rgba(0, 0, 0, 0.05)");
                shB.addColorStop(1.0, "rgba(0, 0, 0, 0.0)");
                ctx.fillStyle = shB;
                ctx.fillRect(fx, fy, fold + 0.4, 2.8);
                const shL = ctx.createLinearGradient(fx, 0, fx - 2.8, 0);
                shL.addColorStop(0.0, "rgba(0, 0, 0, 0.17)");
                shL.addColorStop(0.55, "rgba(0, 0, 0, 0.05)");
                shL.addColorStop(1.0, "rgba(0, 0, 0, 0.0)");
                ctx.fillStyle = shL;
                ctx.fillRect(fx - 2.8, oy, 2.8, fold);
                ctx.beginPath();
                ctx.moveTo(fx, oy);
                ctx.lineTo(fx, fy - 0.8);
                ctx.quadraticCurveTo(fx, fy, fx + 0.8, fy);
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

        // Grid spacing (y = 118.5..160)
        Label {
            anchors.left: parent.left; anchors.leftMargin: 20
            y: Tr.isRtl ? 115.5 : 118.5
            style: Theme.text.caption
            text: Tr.t("Grid spacing:")
            font.pixelSize: 11; font.weight: 400
            color: hud.ink
        }

        // Small 2×2 grid icon
        Canvas {
            x: 22.5; y: 137.5; width: 12; height: 12
            property color stroke: hud.iconGlyph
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

        OptionSlider {
            x: 44; y: 135
            label: Tr.t("Grid spacing")
            minVal: -16
            maxVal: 14
            defaultVal: 0
            stepSize: 2
            ticks: 8
            value: hud.curSpacing
            onMoved: nextVal => Settings.desktopGridSpacing = Math.round(nextVal)
        }

        // Large 3×3 grid icon
        Canvas {
            x: 187.0; y: 131.0; width: 26.5; height: 26.5
            property color stroke: hud.iconGlyph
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
                        ctx.roundedRect(1.0 + c * step, 1.0 + r * step, s, s, 1.2, 1.2);
                        ctx.stroke();
                    }
                }
            }
        }

        HSep { y: 167.5 }

        // Text size & Label position (y = 177..247.5)
        Label {
            id: textSizeLbl
            anchors.left: parent.left; anchors.leftMargin: 20
            y: 180.5
            style: Theme.text.caption
            text: Tr.t("Text size:")
            font.pixelSize: 11; font.weight: 400
            color: hud.ink
        }
        MiniPopUp {
            popupId: "textSize"
            label: Tr.t("Text size")
            z: hud.openPopup === "textSize" ? 30 : 2
            anchors.left: textSizeLbl.right; anchors.leftMargin: 8
            y: 177; width: 64
            current: String(hud.curTextSize)
            items: ["10", "11", "12", "13", "14", "15", "16"]
            onPicked: v => {
                const n = parseInt(v, 10);
                if (Number.isFinite(n)) Settings.desktopTextSize = Math.max(10, Math.min(16, n));
            }
        }

        Label {
            anchors.left: parent.left; anchors.leftMargin: 20
            y: 205.5
            style: Theme.text.caption
            text: Tr.t("Label position:")
            font.pixelSize: 11; font.weight: 400
            color: hud.ink
        }
        OptionRadio {
            id: bottomRadio
            anchors.left: parent.left; anchors.leftMargin: 20
            y: 226
            text: Tr.t("Bottom")
            checked: !hud.curLabelRight
            onSelected: Settings.desktopLabelPosition = "bottom"
        }
        OptionRadio {
            anchors.left: bottomRadio.right; anchors.leftMargin: 12
            y: 226
            text: Tr.t("Right")
            checked: hud.curLabelRight
            onSelected: Settings.desktopLabelPosition = "right"
        }

        HSep { y: 247.5 }

        // Checkboxes (y = 257..295)
        OptionCheck {
            anchors.left: parent.left; anchors.leftMargin: 20
            y: 257
            text: Tr.t("Show item info")
            checked: Settings.desktopShowItemInfo
            onToggled: Settings.desktopShowItemInfo = !Settings.desktopShowItemInfo
        }
        OptionCheck {
            anchors.left: parent.left; anchors.leftMargin: 20
            y: 277
            text: Tr.t("Show icon preview")
            checked: Settings.desktopShowPreview
            onToggled: Settings.desktopShowPreview = !Settings.desktopShowPreview
        }
    }
}
