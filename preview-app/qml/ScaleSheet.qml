import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Exact Scale / Zoom percentage sheet, pixel-matched to macOS 27.3 Preview's
// PVScalePanel.nib (184×100 pt, true sRGB).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property real cardRadius: 18
    property alias cardItem: card

    implicitWidth: 184
    implicitHeight: 100
    width: implicitWidth
    height: implicitHeight

    property string scaleText: ""
    property var onApply: null

    readonly property color ground: dark ? "#312d2b" : "#ffffff"
    readonly property color ctrlFill: dark ? "#464240" : "#efefef"
    readonly property color ctrlPressed: dark ? "#534f4d" : "#dfdfdf"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#8c8a8a" : "#8c8c8c") : (dark ? "#4b4846" : "#d9d9d9")
    readonly property color focusRing: Theme.accentName === "blue" ? (dark ? "#2c6f9d" : "#97b7fb") : Qt.alpha(Theme.accent.bg, dark ? 0.55 : 0.42)
    readonly property color primaryFill: activeControls ? (Theme.accentName === "blue" ? "#0078fb" : Theme.accent.bg) : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color labelInk: dark ? "#ecebeb" : "#262626"
    readonly property color btnInk: dark ? "#ecebeb" : "#262626"

    function open(currentPercent, cb) {
        scaleText = currentPercent ? String(Math.round(currentPercent)) : "100";
        onApply = cb || null;
        visible = true;
        scaleInput.forceActiveFocus();
        scaleInput.selectAll();
    }

    function dismiss() {
        visible = false;
        onApply = null;
    }

    function submit() {
        const val = parseFloat(scaleText.replace("%", "").trim());
        const cb = onApply;
        visible = false;
        onApply = null;
        if (cb && isFinite(val) && val > 0) cb(val);
    }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
        visible: !sheet.matchNib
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
        width: 184
        height: 100
        radius: sheet.matchNib ? 0 : sheet.cardRadius
        color: sheet.ground
        border.width: (!sheet.matchNib && sheet.cardRadius > 0) ? 1 : 0
        border.color: sheet.dark ? "#3f3d3d" : "#e5e5e5"
        layer.enabled: !sheet.matchNib && sheet.cardRadius > 0
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Scale: label (28, 24, 34×14 pt, 11pt Regular).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 28
            y: 24
            width: 34
            height: 14
            text: qsTr("Scale:")
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ "opsz": 11 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        // Scale field (67, 19, 98×24, r=7, continuous 3 pt focus ring).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 67
            y: 19
            width: 98
            height: 24
            radius: 7
            color: sheet.fieldFill
            border.width: scaleInput.activeFocus ? 0 : 1
            border.color: sheet.fieldRim

            Rectangle {
                visible: scaleInput.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: 10
                color: "transparent"
                border.width: 3
                border.color: sheet.focusRing
            }

            TextInput {
                id: scaleInput
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: sheet.scaleText
                onTextEdited: sheet.scaleText = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: sheet.dark ? 500 : 400
                font.variableAxes: ({ "opsz": 11 })
                color: sheet.labelInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.labelInk
                selectByMouse: true
                renderType: Text.NativeRendering
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                Keys.onUpPressed: {
                    const cur = Math.max(10, Math.min(1600, Math.round((parseFloat(text) || 100) + 10)));
                    sheet.scaleText = String(cur);
                    selectAll();
                }
                Keys.onDownPressed: {
                    const cur = Math.max(10, Math.min(1600, Math.round((parseFloat(text) || 100) - 10)));
                    sheet.scaleText = String(cur);
                    selectAll();
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; scaleInputMenu.open(); }
                }
                Platform.Menu {
                    id: scaleInputMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: scaleInput.canUndo; onTriggered: { scaleInput.undo(); sheet.scaleText = scaleInput.text; } }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: scaleInput.canRedo; onTriggered: { scaleInput.redo(); sheet.scaleText = scaleInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: scaleInput.selectedText.length > 0; onTriggered: { scaleInput.cut(); sheet.scaleText = scaleInput.text; } }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: scaleInput.selectedText.length > 0; onTriggered: scaleInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: scaleInput.canPaste; onTriggered: { scaleInput.paste(); sheet.scaleText = scaleInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: scaleInput.text.length > 0; onTriggered: scaleInput.selectAll() }
                }
            }
        }

        // Cancel button (20, 56, 66×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 56
            width: 66
            height: 24
            radius: 7
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: qsTr("Cancel")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ "opsz": 13 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // OK primary button (98, 56, 66×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 98
            y: 56
            width: 66
            height: 24
            radius: 7
            color: okArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ "opsz": 13 })
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }


    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
