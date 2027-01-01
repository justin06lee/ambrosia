import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Effects
import Ambrosia

// Restore Volume sheet, pixel-matched to macOS 27.3 Golden Gate Disk Utility
// (480×175 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool showNewVolumeOption: false
    property alias cardItem: card

    property string diskName: qsTr("Disk")
    property string headingText: qsTr("Would you like to restore to “%1”?").arg(diskName)
    property string bodyText: qsTr("“%1” will be erased and replaced with the data from the volume selected below. You can’t undo this action. Choose the volume you would like to restore to “%1”.").arg(diskName)
    property var sourceOptions: []
    property var selectedSource: ""
    property bool sourceMenuOpen: false
    property int menuIndex: 0
    property bool restoreToNewVolume: false
    property string iconKind: "image"
    property var onRestore: null
    property var onPickImage: null

    function sourceLabel(opt) {
        if (opt && typeof opt === "object")
            return String(opt.text || opt.value || "");
        return String(opt || "");
    }

    function sourceKey(opt) {
        if (opt && typeof opt === "object")
            return String(opt.value || opt.text || "");
        return String(opt || "");
    }

    function isValidOption(opt) {
        const lbl = sourceLabel(opt).trim();
        const key = sourceKey(opt).trim();
        return lbl !== "" && key !== "" && lbl !== "No volumes available" && key !== "No volumes available";
    }

    readonly property bool hasValidSource: isValidOption(selectedSource)
    readonly property bool hasSelectableOptions: {
        if (!Array.isArray(sourceOptions))
            return false;
        for (let i = 0; i < sourceOptions.length; ++i) {
            if (isValidOption(sourceOptions[i]))
                return true;
        }
        return false;
    }

    readonly property color ground: dark ? "#2b2828" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3e3b3b" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4c4949" : "#dcdcdc"
    readonly property color chkOffFill: dark ? "#424040" : "#ebebeb"
    readonly property color accentBlue: Theme.accent.bg
    readonly property color headingInk: dark ? "#e2e2e2" : "#262626"
    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color disabledInk: dark ? "#7a7878" : "#a8a8a8"
    readonly property color a11yRim: dark ? "#8e8c8a" : "#707070"

    function openSourceMenu() {
        if (!hasSelectableOptions)
            return;
        const curKey = sourceKey(selectedSource);
        let found = 0;
        for (let i = 0; i < sourceOptions.length; ++i) {
            if (sourceKey(sourceOptions[i]) === curKey) {
                found = i;
                break;
            }
        }
        menuIndex = found;
        sourceMenuOpen = true;
        sheet.forceActiveFocus();
        sourceMenuList.positionViewAtIndex(menuIndex, ListView.Contain);
    }

    function moveMenu(delta) {
        if (!sourceMenuOpen || !Array.isArray(sourceOptions) || sourceOptions.length === 0)
            return;
        const n = sourceOptions.length;
        let idx = menuIndex;
        for (let step = 0; step < n; ++step) {
            idx = Math.max(0, Math.min(n - 1, idx + delta));
            if (isValidOption(sourceOptions[idx])) {
                menuIndex = idx;
                sourceMenuList.positionViewAtIndex(menuIndex, ListView.Contain);
                return;
            }
            if ((delta < 0 && idx === 0) || (delta > 0 && idx === n - 1))
                return;
        }
    }

    function acceptMenuSelection() {
        if (!sourceMenuOpen || !Array.isArray(sourceOptions))
            return;
        if (menuIndex >= 0 && menuIndex < sourceOptions.length && isValidOption(sourceOptions[menuIndex]))
            selectedSource = sourceOptions[menuIndex];
        sourceMenuOpen = false;
    }

    function open(icon, name, sources, cb) {
        iconKind = icon || "image";
        diskName = name || qsTr("Disk");
        headingText = qsTr("Restore to “%1”?").arg(diskName);
        bodyText = qsTr("“%1” will be erased and replaced with the data from the volume selected below. You can’t undo this action. Choose the volume you would like to restore to “%1”.").arg(diskName);
        sourceOptions = (sources && sources.length > 0) ? sources : ["No volumes available"];
        selectedSource = sourceOptions[0] || "";
        sourceMenuOpen = false;
        menuIndex = 0;
        restoreToNewVolume = false;
        onRestore = cb || null;
        visible = true;
        sheet.forceActiveFocus();
    }

    function dismiss() {
        sourceMenuOpen = false;
        visible = false;
        onRestore = null;
    }

    function submit() {
        if (!hasValidSource)
            return;
        const cb = onRestore;
        const src = selectedSource;
        const toNew = restoreToNewVolume;
        dismiss();
        if (cb)
            cb(src, toNew);
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 480
        height: 175
        anchors.centerIn: parent
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: (sheet.matchNib || !sheet.dark) ? 0 : 1
        border.color: "#454242"
        clip: !sheet.sourceMenuOpen

        MouseArea {
            anchors.fill: parent
            visible: sheet.sourceMenuOpen
            z: 20
            onClicked: sheet.sourceMenuOpen = false
        }

        // 64×64 volume/disk icon slot (x=20, y=20)
        DiskIcon {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20
            width: 64
            height: 64
            kind: sheet.iconKind
            visible: !sheet.matchNib
        }

        // Heading (NSTextField x=90 + 2pt inset = 92, y=20.5, w=368, h=16)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 92
            y: 20.5
            width: 368
            height: 16
            horizontalAlignment: Text.AlignLeft
            text: sheet.headingText
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, sheet.dark, 700)
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Body text (NSTextField x=90 + 2pt inset = 92, y=44.5, w=368, h=42)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 92
            y: 44.5
            width: 368
            horizontalAlignment: Text.AlignLeft
            textFormat: Text.PlainText
            text: sheet.bodyText
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.letterSpacing: Theme.trackingFor(11, text)
            font.variableAxes: Theme.axesFor(11, sheet.dark)
            renderType: Text.NativeRendering
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            wrapMode: Text.WordWrap
        }

        // "Restore from:" label (NSTextField x=18 + 2pt = 20, y=99.5, w=82, h=16)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 99.5
            width: 82
            height: 16
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Restore from:")
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        // Source popup (x=110, y=95, w=270.5, h=24)
        Rectangle {
            objectName: "restorePopup"
            anchors.left: parent.left
            anchors.leftMargin: 110
            y: 95
            width: 270.5
            height: 24
            z: sheet.sourceMenuOpen ? 30 : 0
            radius: 6
            color: (sheet.hasSelectableOptions && popArea.pressed) ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.a11yRim

            // Small drive badge inside source popup (x=14, y=5, 12×14 pt)
            Rectangle {
                visible: !sheet.matchNib
                anchors.left: parent.left
                anchors.leftMargin: 14
                y: 5
                width: 12
                height: 14
                radius: 2
                color: sheet.dark ? "#b2b2b6" : "#b8b8bc"
                border.width: 0.5
                border.color: Qt.rgba(0, 0, 0, 0.25)
                Rectangle {
                    y: parent.height - 3
                    width: parent.width
                    height: 3
                    bottomLeftRadius: 2
                    bottomRightRadius: 2
                    color: "#7e7e84"
                }
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 30
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 0.5
                height: parent.height
                horizontalAlignment: Text.AlignLeft
                text: sheet.sourceLabel(sheet.selectedSource)
                color: sheet.hasValidSource ? sheet.btnInk : sheet.disabledInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, sheet.dark)
                renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }

            Canvas {
                anchors.right: parent.right
                anchors.rightMargin: 8.75
                y: 5.25
                width: 10
                height: 14
                property color ink: sheet.btnInk
                onInkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink;
                    c.lineWidth = 1.38;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(2.1, 5.4);
                    c.lineTo(5.0, 2.5);
                    c.lineTo(7.9, 5.4);
                    c.moveTo(2.1, 8.6);
                    c.lineTo(5.0, 11.5);
                    c.lineTo(7.9, 8.6);
                    c.stroke();
                }
            }

            MouseArea {
                id: popArea
                anchors.fill: parent
                enabled: sheet.hasSelectableOptions
                onClicked: {
                    if (sheet.sourceMenuOpen)
                        sheet.sourceMenuOpen = false;
                    else
                        sheet.openSourceMenu();
                }
            }

            // macOS-style scrollable pop-up menu with keyboard navigation
            Rectangle {
                id: sourceMenu
                objectName: "sourceMenu"
                visible: sheet.sourceMenuOpen && sheet.hasSelectableOptions
                z: 40
                anchors.left: parent.left
                y: parent.height + 3
                width: parent.width
                height: Math.min(180, Math.max(30, sourceMenuList.contentHeight + 8))
                radius: 8
                clip: true
                color: sheet.dark ? "#2e2c2c" : "#f8f8f8"
                border.width: 1
                border.color: sheet.dark ? "#4c4a4a" : "#d8d8d8"

                ListView {
                    id: sourceMenuList
                    objectName: "sourceMenuList"
                    anchors.fill: parent
                    anchors.margins: 4
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    interactive: contentHeight > height
                    model: sheet.sourceOptions
                    ScrollKeeper { scopeKey: "sources" }
                    Controls.ScrollBar.vertical: Controls.ScrollBar {
                        policy: sourceMenuList.contentHeight > sourceMenuList.height ? Controls.ScrollBar.AlwaysOn : Controls.ScrollBar.AsNeeded
                    }
                    delegate: Rectangle {
                        id: optRow
                        required property int index
                        required property var modelData
                        readonly property bool validOpt: sheet.isValidOption(modelData)
                        readonly property bool chosen: validOpt && sheet.sourceKey(modelData) === sheet.sourceKey(sheet.selectedSource)
                        readonly property bool highlighted: validOpt && (optMa.containsMouse || sheet.menuIndex === index)
                        width: sourceMenuList.width
                        height: 22
                        radius: 5
                        color: highlighted ? sheet.accentBlue : "transparent"

                        Text {
                            visible: optRow.chosen
                            anchors.left: parent.left
                            anchors.leftMargin: 7
                            anchors.verticalCenter: parent.verticalCenter
                            text: "✓"
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            color: optRow.highlighted ? "#ffffff" : sheet.btnInk
                            renderType: Text.NativeRendering
                        }

                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 24
                            anchors.right: parent.right
                            anchors.rightMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignLeft
                            text: sheet.sourceLabel(optRow.modelData)
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            font.family: Theme.uiFont
                            font.pixelSize: 13
                            font.letterSpacing: Theme.trackingFor(13, text)
                            font.variableAxes: Theme.axesFor(13, sheet.dark)
                            color: !optRow.validOpt ? sheet.disabledInk : (optRow.highlighted ? "#ffffff" : sheet.btnInk)
                            renderType: Text.NativeRendering
                        }

                        MouseArea {
                            id: optMa
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: optRow.validOpt
                            onEntered: sheet.menuIndex = optRow.index
                            onClicked: {
                                sheet.selectedSource = optRow.modelData;
                                sheet.sourceMenuOpen = false;
                            }
                        }
                    }
                }
            }
        }

        // "Image…" button (x=388.5, y=95, w=71.5, h=24)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 388.5
            y: 95
            width: 71.5
            height: 24
            radius: 6
            color: imgArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.a11yRim

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Image...")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, sheet.dark)
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: imgArea
                anchors.fill: parent
                onClicked: {
                    if (sheet.onPickImage)
                        sheet.onPickImage();
                }
            }
        }

        // "Restore to new volume" checkbox (shown when restoring container / optional)
        Item {
            visible: sheet.showNewVolumeOption
            anchors.left: parent.left
            anchors.leftMargin: 110
            y: 135
            width: 175
            height: 16

            Rectangle {
                anchors.left: parent.left
                width: 16
                height: 16
                radius: 4.5
                color: sheet.restoreToNewVolume ? sheet.accentBlue : sheet.chkOffFill

                Canvas {
                    anchors.fill: parent
                    visible: sheet.restoreToNewVolume
                    onVisibleChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d");
                        if (!c) return;
                        c.clearRect(0, 0, width, height);
                        c.strokeStyle = "#ffffff";
                        c.lineWidth = 1.7;
                        c.lineCap = "round";
                        c.lineJoin = "round";
                        c.beginPath();
                        c.moveTo(4.0, 8.3);
                        c.lineTo(6.8, 11.2);
                        c.lineTo(12.0, 4.8);
                        c.stroke();
                    }
                }
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 22
                anchors.right: parent.right
                y: 0
                height: 16
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Restore to new volume")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
            }

            MouseArea {
                anchors.fill: parent
                onClicked: sheet.restoreToNewVolume = !sheet.restoreToNewVolume
            }
        }

        // "Cancel" button (x=305, y=131, w=71.5, h=24)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 305
            y: 131
            width: 71.5
            height: 24
            radius: 6
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.a11yRim

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, sheet.dark)
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // "Restore" button (x=388.5, y=131, w=71.5, h=24)
        Rectangle {
            objectName: "restoreBtn"
            enabled: sheet.hasValidSource
            anchors.left: parent.left
            anchors.leftMargin: 388.5
            y: 131
            width: 71.5
            height: 24
            radius: 6
            color: (sheet.hasValidSource && restoreArea.pressed) ? sheet.ctrlPressed : sheet.ctrlFill
            opacity: sheet.hasValidSource ? 1.0 : 0.55
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.a11yRim

            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -0.5
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Restore")
                color: sheet.hasValidSource ? sheet.btnInk : sheet.disabledInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, sheet.dark)
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: restoreArea
                anchors.fill: parent
                enabled: sheet.hasValidSource
                onClicked: sheet.submit()
            }
        }
    }

    focus: visible
    Keys.onUpPressed: (event) => {
        if (sourceMenuOpen) {
            moveMenu(-1);
            event.accepted = true;
        }
    }
    Keys.onDownPressed: (event) => {
        if (sourceMenuOpen) {
            moveMenu(1);
            event.accepted = true;
        }
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
        if (sourceMenuOpen) sourceMenuOpen = false;
        else dismiss();
        event.accepted = true;
    }
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
        if (sourceMenuOpen) acceptMenuSelection();
        else if (hasValidSource) submit();
        event.accepted = true;
    }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
        if (sourceMenuOpen) acceptMenuSelection();
        else if (hasValidSource) submit();
        event.accepted = true;
    }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: {
            if (sheet.sourceMenuOpen) sheet.sourceMenuOpen = false;
            else sheet.dismiss();
        }
    }


    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet.sourceMenuOpen
        target: card
    }
}
