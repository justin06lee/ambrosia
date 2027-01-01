import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Images ▸ Resize…, pixel-matched to macOS 27.3 Golden Gate Disk Utility's
// ResizeImageController (388×108 pt sheet: "New Size:" label, 205.5×26 numeric
// text field with 3 pt focus ring, 67.5×24 unit pop-up, Cancel / Resize buttons).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool forceFocus: false
    property bool sizeSelected: false
    property alias cardItem: card
    property string sizeText: ""
    onSizeTextChanged: if (sizeInput.text !== sizeText) sizeInput.text = sizeText
    property string unit: "GB"
    property var units: ["KB", "MB", "GB", "TB"]
    property bool unitMenuOpen: false
    property real minBytes: 0
    property var onAccepted: null

    readonly property real requestedBytes: {
        const v = parseFloat(sizeInput.text.trim());
        if (isNaN(v) || v <= 0) return 0;
        const mult = unit === "TB" ? 1e12 : unit === "GB" ? 1e9 : unit === "MB" ? 1e6 : 1e3;
        return v * mult;
    }
    readonly property bool tooSmall: minBytes > 0 && requestedBytes > 0 && requestedBytes <= minBytes
    readonly property bool canSubmit: requestedBytes > 0 && !tooSmall
    readonly property color ground: dark ? "#272626" : "#ffffff"
    readonly property color fieldFill: dark ? "#191919" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#3c3b3b" : "#d9d9d9")
    readonly property color focusOuter: Theme.accentName === "blue" ? (dark ? "#276c9b" : "#97b7fb") : Qt.alpha(Theme.accent.bg, dark ? 0.55 : 0.42)
    readonly property color focusInner: Theme.accentName === "blue" ? (dark ? "#2e71a0" : "#8daef2") : Qt.alpha(Theme.accent.bg, dark ? 0.72 : 0.60)
    readonly property color selFill: Theme.accentName === "blue" ? (dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
    readonly property color btnFace: dark ? "#3a3939" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color btnDisabled: dark ? "#302f2f" : "#f6f6f6"
    readonly property color ink: dark ? "#ecebeb" : "#262626"
    readonly property color bodyInk: dark ? "#ecebeb" : "#262626"
    readonly property color disabledInk: dark ? "#6e6d6d" : "#bcbcbc"

    function open(initialSize, initialUnit, cb, currentBytes) {
        sizeText = initialSize || "";
        sizeInput.text = sizeText;
        unit = initialUnit || "GB";
        minBytes = (currentBytes && currentBytes > 0) ? currentBytes : 0;
        unitMenuOpen = false;
        onAccepted = cb || null;
        visible = true;
        sizeInput.forceActiveFocus();
        sizeInput.selectAll();
    }

    function dismiss() {
        unitMenuOpen = false;
        onAccepted = null;
        visible = false;
        if (window && window.takeKeys)
            window.takeKeys();
    }

    function submit() {
        if (!canSubmit) return;
        const cb = onAccepted;
        const sz = parseFloat(sizeInput.text.trim());
        const u = unit;
        unitMenuOpen = false;
        onAccepted = null;
        visible = false;
        if (window && window.takeKeys)
            window.takeKeys();
        if (cb) cb(sz, u);
    }

    anchors.fill: parent
    visible: false
    z: 35

    Rectangle {
        visible: !sheet.matchNib
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        visible: !sheet.matchNib
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 388
        height: 108
        radius: sheet.matchNib ? 0 : 17
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#393838" : "#e8e8e8"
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
            onPressed: sheet.unitMenuOpen = false
        }

        // "New Size:" label (x=20, y=25, 13 pt Regular)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 25
            horizontalAlignment: Text.AlignLeft
            text: qsTr("New Size:")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ "opsz": 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        Text {
            visible: !sheet.matchNib && sheet.tooSmall
            anchors.left: parent.left
            anchors.leftMargin: 88
            y: 49
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Must be larger than current size.")
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: Theme.axesFor(11, sheet.dark)
            color: sheet.dark ? "#ff6961" : "#d70015"
            renderType: Text.NativeRendering
        }

        // Numeric text field (x=87.5, y=20, w=205.5, h=25, r=7) with 3 pt macOS 27.3 focus ring
        Rectangle {
            id: fieldBox
            readonly property bool focused: sizeInput.activeFocus || sheet.forceFocus
            anchors.left: parent.left
            anchors.leftMargin: 87.5
            y: 20; width: 205.5; height: 25; radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: focused ? sheet.focusInner : sheet.fieldRim

            Rectangle {
                visible: fieldBox.focused
                anchors.fill: parent
                anchors.margins: -2.5
                radius: 9.5
                color: "transparent"
                border.width: 3.5
                border.color: sheet.focusOuter
            }

            Rectangle {
                visible: sheet.sizeSelected && sizeInput.text.length > 0
                anchors.left: parent.left
                anchors.leftMargin: 6.5
                y: 4.5
                width: Math.min(parent.width - 13, sizeMetrics.advanceWidth)
                height: parent.height - 9
                color: sheet.selFill
            }
            TextMetrics {
                id: sizeMetrics
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ "opsz": 13 })
                text: sizeInput.text
            }

            TextInput {
                id: sizeInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                text: sheet.sizeText
                onTextChanged: sheet.sizeText = text
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ "opsz": 13 })
                color: sheet.ink
                selectionColor: sheet.selFill
                selectedTextColor: sheet.ink
                selectByMouse: true
                renderType: Text.NativeRendering
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                Keys.onUpPressed: {
                    const v = parseFloat(text);
                    if (!isNaN(v)) text = String(Math.round((v + 1) * 100) / 100);
                }
                Keys.onDownPressed: {
                    const v = parseFloat(text);
                    if (!isNaN(v) && v > 1) text = String(Math.max(1, Math.round((v - 1) * 100) / 100));
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            sizeInput.forceActiveFocus();
                            resSizeCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: resSizeCtxMenu
                    onAboutToShow: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen++
                    onAboutToHide: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen = Math.max(0, sheet.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: sizeInput.canUndo; onTriggered: sizeInput.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: sizeInput.canRedo; onTriggered: sizeInput.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: sizeInput.selectedText.length > 0; onTriggered: sizeInput.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: sizeInput.selectedText.length > 0; onTriggered: sizeInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: sizeInput.canPaste; onTriggered: sizeInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: sizeInput.text.length > 0; onTriggered: sizeInput.selectAll() }
                }
            }
        }

        // Unit pop-up button (x=300.5, y=20.5, w=67.5, h=24, r=6)
        Rectangle {
            id: unitBtn
            anchors.left: parent.left
            anchors.leftMargin: 300.5
            y: 20.5; width: 67.5; height: 24; radius: 6
            color: unitMa.pressed ? sheet.btnPressed : sheet.btnFace

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: sheet.unit
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ "opsz": 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }

            Canvas {
                width: 10; height: 14
                anchors.right: parent.right
                anchors.rightMargin: 8.5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                property color inkColor: sheet.bodyInk
                onInkColorChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = inkColor;
                    ctx.lineWidth = 1.55;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.4, 5.4);
                    ctx.lineTo(5.0, 2.8);
                    ctx.lineTo(7.6, 5.4);
                    ctx.moveTo(2.4, 8.6);
                    ctx.lineTo(5.0, 11.2);
                    ctx.lineTo(7.6, 8.6);
                    ctx.stroke();
                }
            }

            MouseArea {
                id: unitMa
                anchors.fill: parent
                onClicked: sheet.unitMenuOpen = !sheet.unitMenuOpen
            }
        }

        // Unit dropdown menu
        Rectangle {
            visible: sheet.unitMenuOpen
            z: 30
            anchors.left: parent.left
            anchors.leftMargin: 300.5
            y: 46.5; width: 67.5
            height: unitCol.implicitHeight + 8
            radius: 7
            color: sheet.dark ? "#2b2b2b" : "#f8f8f8"
            border.width: 1
            border.color: sheet.dark ? "#464646" : "#d8d8d8"

            Column {
                id: unitCol
                anchors.left: parent.left
                anchors.leftMargin: 4
                anchors.right: parent.right
                anchors.rightMargin: 4
                y: 4
                Repeater {
                    model: sheet.units
                    delegate: Rectangle {
                        required property string modelData
                        width: parent.width; height: 22; radius: 4
                        color: uMa.containsMouse ? Theme.accent.bg : "transparent"
                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 16
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData
                            font.family: Theme.uiFont; font.pixelSize: 12
                            color: uMa.containsMouse ? "#ffffff" : sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        Text {
                            visible: modelData === sheet.unit
                            anchors.left: parent.left
                            anchors.leftMargin: 4
                            anchors.verticalCenter: parent.verticalCenter
                            text: "✓"
                            font.family: Theme.uiFont; font.pixelSize: 11
                            color: uMa.containsMouse ? "#ffffff" : sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            id: uMa
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                sheet.unit = modelData;
                                sheet.unitMenuOpen = false;
                            }
                        }
                    }
                }
            }
        }

        // Cancel button (x=224, y=64.5, w=66.5, h=24, r=6.5)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 224
            y: 64.5; width: 66.5; height: 24; radius: 6.5
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: ({ "opsz": 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: cancelMa
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Resize button (x=302, y=64.5, w=66, h=24, r=6.5)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 302
            y: 64.5; width: 66; height: 24; radius: 6.5
            color: !sheet.activeControls ? sheet.btnFace
                : !sheet.canSubmit ? sheet.btnDisabled
                : okMa.pressed ? Theme.accent.pressed : Theme.accent.bg
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Resize")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: (sheet.activeControls && sheet.canSubmit) ? 500 : 400
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: ({ "opsz": 13 })
                color: !sheet.activeControls ? sheet.bodyInk
                    : sheet.canSubmit ? "#ffffff" : sheet.disabledInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa
                anchors.fill: parent
                enabled: sheet.canSubmit
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
        if (sheet.unitMenuOpen) sheet.unitMenuOpen = false;
        else sheet.dismiss();
    }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: { if (sheet.unitMenuOpen) sheet.unitMenuOpen = false; else sheet.dismiss(); }
    }


    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet.unitMenuOpen
        target: card
    }
}
