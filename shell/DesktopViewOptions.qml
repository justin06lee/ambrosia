import Quickshell
import QtQuick
import Ambrosia

// macOS Desktop View Options floating Liquid Glass HUD (right-click Desktop ▸
// Show View Options, or ⌘J on Desktop). Every control updates ~/Desktop live.
Item {
    id: hud

    width: 280
    height: contentCol.implicitHeight + 28
    readonly property Region blurArea: Region { item: hud; radius: 16 }
    Accessible.role: Accessible.Dialog
    Accessible.name: "Desktop View Options"
    Keys.onEscapePressed: (event) => { Popups.close(); event.accepted = true; }
    Keys.onPressed: (event) => {
        const cmd = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
        if (cmd && (event.key === Qt.Key_Period || event.key === Qt.Key_J)) {
            Popups.close();
            event.accepted = true;
        }
    }

    readonly property int curIconSize: Settings.desktopIconSize > 0 ? Settings.desktopIconSize : Theme.size.desktop.icon
    readonly property int curSpacing: Settings.desktopGridSpacing || 0
    readonly property int curTextSize: Settings.desktopTextSize > 0 ? Settings.desktopTextSize : Theme.text.callout.size
    readonly property string curStack: Settings.desktopStacks ? (Settings.desktopStackGroup || "kind") : "none"

    Glass {
        anchors.fill: parent
        material: "regular"
        tint: Theme.dark ? Qt.rgba(0.14, 0.14, 0.16, 0.72) : Qt.rgba(0.98, 0.98, 0.99, 0.78)
        rimColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(1, 1, 1, 0.78)
        edgeColor: Theme.dark ? Qt.rgba(0, 0, 0, 0.36) : Qt.rgba(0, 0, 0, 0.10)
        radius: 16
        shadow: Theme.color.shadow.popover
        ring: true
    }

    // Absorb clicks inside the HUD so Overlay's background MouseArea doesn't dismiss it.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    component OptionPill: Rectangle {
        id: pill
        property string text: ""
        property bool active: false
        property bool canClick: true
        signal clicked()
        height: 22
        radius: 6
        activeFocusOnTab: canClick
        Accessible.role: Accessible.Button
        Accessible.name: text
        Accessible.checked: active
        Keys.onSpacePressed: (event) => { if (pill.canClick) { pill.clicked(); event.accepted = true; } }
        Keys.onReturnPressed: (event) => { if (pill.canClick) { pill.clicked(); event.accepted = true; } }
        Keys.onEnterPressed: (event) => { if (pill.canClick) { pill.clicked(); event.accepted = true; } }
        color: active
            ? Theme.accent.bg
            : (pillMa.containsMouse && canClick
                ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08))
                : (Theme.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.045)))
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.42) : Qt.rgba(0, 0, 0, 0.32))
            : "transparent"
        opacity: canClick ? 1 : 0.45
        Rectangle {
            visible: pill.activeFocus
            anchors.fill: parent
            anchors.margins: -2
            radius: 8
            color: "transparent"
            border.width: 2
            border.color: Theme.accent.bg
        }
        Label {
            anchors.centerIn: parent
            text: pill.text
            font.pixelSize: 11
            font.weight: pill.active ? 600 : 500
            color: pill.active ? Theme.accent.fg : Theme.color.label.primary
        }
        MouseArea {
            id: pillMa
            anchors.fill: parent
            hoverEnabled: true
            enabled: pill.canClick
            cursorShape: pill.canClick ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: pill.clicked()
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
        signal moved(real nextVal)
        readonly property real frac: Math.max(0, Math.min(1, (value - minVal) / Math.max(0.001, maxVal - minVal)))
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

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 4
            radius: 2
            color: Theme.dark ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(0, 0, 0, 0.14)
            Rectangle {
                width: Math.max(4, parent.width * sl.frac)
                height: parent.height
                radius: 2
                color: Theme.accent.bg
            }
        }
        Rectangle {
            id: slKnob
            x: Math.round((parent.width - width) * sl.frac)
            anchors.verticalCenter: parent.verticalCenter
            width: 14
            height: 14
            radius: 7
            color: "#ffffff"
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
            border.color: (Theme.increaseContrast || Theme.showBorders) ? Qt.rgba(0, 0, 0, 0.55) : Qt.rgba(0, 0, 0, 0.25)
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
                const f = Math.max(0, Math.min(1, mx / Math.max(1, width)));
                const raw = sl.minVal + f * (sl.maxVal - sl.minVal);
                const stepped = Math.round(raw / sl.stepSize) * sl.stepSize;
                sl.moved(Math.max(sl.minVal, Math.min(sl.maxVal, stepped)));
            }
            onPressed: mouse => updateAt(mouse.x)
            onPositionChanged: mouse => { if (pressed) updateAt(mouse.x); }
            onDoubleClicked: sl.moved(sl.defaultVal)
        }
    }

    component OptionCheck: Item {
        id: chk
        property string text: ""
        property bool checked: false
        signal toggled()
        height: 22
        activeFocusOnTab: true
        Accessible.role: Accessible.CheckBox
        Accessible.name: text
        Accessible.checked: checked
        Keys.onSpacePressed: (event) => { chk.toggled(); event.accepted = true; }
        Keys.onReturnPressed: (event) => { chk.toggled(); event.accepted = true; }
        Keys.onEnterPressed: (event) => { chk.toggled(); event.accepted = true; }
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            Rectangle {
                width: 15
                height: 15
                radius: 4
                anchors.verticalCenter: parent.verticalCenter
                color: chk.checked ? Theme.accent.bg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.06))
                border.width: chk.activeFocus ? 2 : (chk.checked ? 0 : 1)
                border.color: chk.activeFocus ? Theme.accent.bg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.24))
                Label {
                    visible: chk.checked
                    anchors.centerIn: parent
                    text: "✓"
                    font.pixelSize: 10
                    font.weight: 700
                    color: Theme.accent.fg
                }
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: chk.text
                font.pixelSize: 12
                color: Theme.color.label.primary
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: chk.toggled()
        }
    }

    Column {
        id: contentCol
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
        spacing: 10

        // Title bar
        Item {
            width: parent.width
            height: 22
            Label {
                anchors.centerIn: parent
                text: "Desktop"
                font.pixelSize: 13
                font.weight: 600
                color: Theme.color.label.primary
            }
            Rectangle {
                id: closeHudBtn
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                width: 18
                height: 18
                radius: 9
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: "Close Desktop View Options"
                Keys.onSpacePressed: (event) => { Popups.close(); event.accepted = true; }
                Keys.onReturnPressed: (event) => { Popups.close(); event.accepted = true; }
                Keys.onEnterPressed: (event) => { Popups.close(); event.accepted = true; }
                color: closeMa.containsMouse
                    ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.14))
                    : (Theme.dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.06))
                border.width: closeHudBtn.activeFocus ? 2 : 0
                border.color: Theme.accent.bg
                Label {
                    anchors.centerIn: parent
                    text: "×"
                    font.pixelSize: 13
                    font.weight: 600
                    color: Theme.color.label.secondary
                }
                MouseArea {
                    id: closeMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Popups.close()
                }
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.color.separator }

        // Stack By
        Column {
            width: parent.width
            spacing: 5
            Label {
                text: "Stack By"
                font.pixelSize: 11
                font.weight: 600
                color: Theme.color.label.secondary
            }
            Row {
                width: parent.width
                spacing: 4
                OptionPill {
                    width: (parent.width - 12) / 4
                    text: "None"
                    active: hud.curStack === "none"
                    onClicked: Settings.desktopStacks = false
                }
                OptionPill {
                    width: (parent.width - 12) / 4
                    text: "Kind"
                    active: hud.curStack === "kind"
                    onClicked: { Settings.desktopStackGroup = "kind"; Settings.desktopStacks = true; }
                }
                OptionPill {
                    width: (parent.width - 12) / 4
                    text: "Date"
                    active: hud.curStack === "date"
                    onClicked: { Settings.desktopStackGroup = "date"; Settings.desktopStacks = true; }
                }
                OptionPill {
                    width: (parent.width - 12) / 4
                    text: "Tags"
                    active: hud.curStack === "tags"
                    onClicked: { Settings.desktopStackGroup = "tags"; Settings.desktopStacks = true; }
                }
            }
        }

        // Sort By
        Column {
            width: parent.width
            spacing: 5
            Label {
                text: "Sort By"
                font.pixelSize: 11
                font.weight: 600
                color: Theme.color.label.secondary
            }
            Row {
                width: parent.width
                spacing: 4
                OptionPill {
                    width: (parent.width - 16) / 5
                    text: "None"
                    active: Settings.desktopSort === "none"
                    canClick: !Settings.desktopStacks
                    onClicked: Settings.desktopSort = "none"
                }
                OptionPill {
                    width: (parent.width - 16) / 5
                    text: "Name"
                    active: Settings.desktopSort === "name"
                    canClick: !Settings.desktopStacks
                    onClicked: Settings.desktopSort = "name"
                }
                OptionPill {
                    width: (parent.width - 16) / 5
                    text: "Kind"
                    active: Settings.desktopSort === "kind"
                    canClick: !Settings.desktopStacks
                    onClicked: Settings.desktopSort = "kind"
                }
                OptionPill {
                    width: (parent.width - 16) / 5
                    text: "Date"
                    active: Settings.desktopSort === "date"
                    canClick: !Settings.desktopStacks
                    onClicked: Settings.desktopSort = "date"
                }
                OptionPill {
                    width: (parent.width - 16) / 5
                    text: "Tags"
                    active: Settings.desktopSort === "tags"
                    canClick: !Settings.desktopStacks
                    onClicked: Settings.desktopSort = "tags"
                }
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.color.separator }

        // Icon Size slider
        Column {
            width: parent.width
            spacing: 3
            Item {
                width: parent.width
                height: 15
                Label {
                    anchors.left: parent.left
                    text: "Icon size"
                    font.pixelSize: 11
                    font.weight: 600
                    color: Theme.color.label.secondary
                }
                Label {
                    anchors.right: parent.right
                    text: hud.curIconSize + " × " + hud.curIconSize
                    font.pixelSize: 11
                    color: Theme.color.label.tertiary
                }
            }
            OptionSlider {
                width: parent.width
                label: "Icon size"
                minVal: 32
                maxVal: 96
                defaultVal: Theme.size.desktop.icon
                stepSize: 4
                value: hud.curIconSize
                onMoved: nextVal => Settings.desktopIconSize = Math.round(nextVal)
            }
        }

        // Grid Spacing slider
        Column {
            width: parent.width
            spacing: 3
            Item {
                width: parent.width
                height: 15
                Label {
                    anchors.left: parent.left
                    text: "Grid spacing"
                    font.pixelSize: 11
                    font.weight: 600
                    color: Theme.color.label.secondary
                }
                Label {
                    anchors.right: parent.right
                    text: hud.curSpacing < -2 ? "Compact" : (hud.curSpacing > 6 ? "Wide" : "Default")
                    font.pixelSize: 11
                    color: Theme.color.label.tertiary
                }
            }
            OptionSlider {
                width: parent.width
                label: "Grid spacing"
                minVal: -12
                maxVal: 28
                defaultVal: 0
                stepSize: 4
                value: hud.curSpacing
                onMoved: nextVal => Settings.desktopGridSpacing = Math.round(nextVal)
            }
        }

        // Text Size stepper
        Item {
            width: parent.width
            height: 24
            Label {
                anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                text: "Text size"
                font.pixelSize: 12
                color: Theme.color.label.primary
            }
            Row {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: 4
                OptionPill {
                    width: 26
                    text: "−"
                    canClick: hud.curTextSize > 10
                    onClicked: Settings.desktopTextSize = Math.max(10, hud.curTextSize - 1)
                }
                Label {
                    width: 34
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignHCenter
                    text: hud.curTextSize + " pt"
                    font.pixelSize: 11
                    font.weight: 500
                    color: Theme.color.label.primary
                }
                OptionPill {
                    width: 26
                    text: "+"
                    canClick: hud.curTextSize < 16
                    onClicked: Settings.desktopTextSize = Math.min(16, hud.curTextSize + 1)
                }
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.color.separator }

        // Checkboxes
        OptionCheck {
            width: parent.width
            text: "Show item info"
            checked: Settings.desktopShowItemInfo
            onToggled: Settings.desktopShowItemInfo = !Settings.desktopShowItemInfo
        }
        OptionCheck {
            width: parent.width
            text: "Show icon preview"
            checked: Settings.desktopShowPreview
            onToggled: Settings.desktopShowPreview = !Settings.desktopShowPreview
        }

        Rectangle { width: parent.width; height: 1; color: Theme.color.separator }

        // Reset to Defaults
        OptionPill {
            width: parent.width
            height: 26
            text: "Use Defaults"
            onClicked: {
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
