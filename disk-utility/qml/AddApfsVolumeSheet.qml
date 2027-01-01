import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Add APFS Volume modal sheet, pixel-matched to macOS 27.3 Golden Gate Disk Utility
// (421×224 pt).
Item {
    id: sheet

    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool showIcon: true
    property string diskKind: "external"
    property bool showFocusRing: false
    property bool nameSelected: false
    property alias cardItem: card

    property string headingText: qsTr("Add APFS volume to container?")
    property string bodyText: qsTr("APFS volumes share storage space within their container.")
    property string volumeName: qsTr("Untitled")
    property string selectedFormat: ""
    property var formatOptions: [
        { text: "APFS", value: "APFS" },
        { text: qsTr("APFS (Encrypted)"), value: "APFS (Encrypted)" },
        { text: qsTr("APFS (Case-sensitive)"), value: "APFS (Case-sensitive)" },
        { text: qsTr("APFS (Case-sensitive, Encrypted)"), value: "APFS (Case-sensitive, Encrypted)" }
    ]
    property string reserveSize: ""
    property string reserveUnit: "MB"
    property string quotaSize: ""
    property string quotaUnit: "MB"
    property var onConfirm: null

    readonly property color ground: dark ? "#2b2827" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3e3b3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4e4b4a" : "#dfdfdf"
    readonly property color fieldFill: dark ? "#191919" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#42403f" : "#d9d9d9")
    readonly property color focusRing: Theme.accentName === "blue" ? (dark ? "#286d9c" : "#97b7fb") : Qt.alpha(Theme.accent.bg, dark ? 0.55 : 0.42)
    readonly property color focusInnerRim: Theme.accentName === "blue" ? (dark ? "#2f72a1" : "#8daef2") : Qt.alpha(Theme.accent.bg, dark ? 0.72 : 0.60)
    readonly property color selectionFill: Theme.accentName === "blue" ? (dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
    readonly property color selectionInk: dark ? "#ffffff" : "#000000"
    readonly property color primaryFill: (activeControls && !matchNib) ? Theme.accent.bg : ctrlFill
    readonly property color primaryInk: (activeControls && !matchNib) ? "#ffffff" : btnInk
    readonly property color headingInk: dark ? "#f0efee" : "#262626"
    readonly property color labelInk: dark ? "#ecebeb" : "#262626"
    readonly property color btnInk: dark ? "#ecebeb" : "#262626"

    function open(containerName, cb) {
        headingText = containerName ? qsTr("Add APFS volume to %1?").arg(containerName) : qsTr("Add APFS volume to container?");
        volumeName = qsTr("Untitled");
        selectedFormat = "APFS";
        reserveSize = "";
        reserveUnit = "MB";
        quotaSize = "";
        quotaUnit = "MB";
        onConfirm = cb || null;
        visible = true;
        nameInput.forceActiveFocus();
        nameInput.selectAll();
    }

    function dismiss() {
        visible = false;
        onConfirm = null;
    }

    function submit() {
        const cb = onConfirm;
        const name = volumeName.trim() || qsTr("Untitled");
        const fmt = selectedFormat || "APFS";
        const res = reserveSize.trim();
        const resU = reserveUnit;
        const quo = quotaSize.trim();
        const quoU = quotaUnit;
        visible = false;
        onConfirm = null;
        if (cb) cb(name, fmt, res, resU, quo, quoU);
    }

    anchors.fill: parent
    visible: false
    z: 45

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
        width: 421
        height: 224
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: (!sheet.matchNib && sheet.dark) ? 1 : 0
        border.color: "#454241"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        DiskIcon {
            visible: sheet.showIcon
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20
            kind: sheet.diskKind
        }

        // Heading ("Add APFS volume to container?", 92, 20.5, 309×16 pt, 13pt Bold).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 92
            y: 20.5
            width: 309
            height: 16
            text: sheet.headingText
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            font.weight: Font.Bold
            color: sheet.headingInk
            verticalAlignment: Text.AlignVCenter
        }

        // Explanatory text (92, 44.5, 309 pt, 11pt Regular).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 92
            y: 44.5
            width: 309
            text: sheet.bodyText
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            font.weight: Font.Normal
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.labelInk
        }

        // Name: label (42, 108.5, 59×16 pt, right-aligned).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 42
            y: 108.5
            width: 59
            height: 16
            text: qsTr("Name:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            font.weight: Font.Normal
            color: sheet.labelInk
        }

        // Name text field (110, 104, 256×24 pt, 3pt outer focus ring).
        Item {
            anchors.left: parent.left
            anchors.leftMargin: 110
            y: 104
            width: 256
            height: 24

            Rectangle {
                visible: nameInput.activeFocus || sheet.showFocusRing
                anchors.fill: parent
                anchors.margins: -3
                radius: 9
                color: "transparent"
                border.width: 3.5
                border.color: sheet.focusRing
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: -1
                radius: 7
                color: sheet.fieldFill
                border.width: 1
                border.color: (nameInput.activeFocus || sheet.showFocusRing) ? sheet.focusInnerRim : sheet.fieldRim

                Rectangle {
                    visible: sheet.nameSelected && nameInput.text.length > 0
                    anchors.left: parent.left; anchors.leftMargin: 6; y: 4
                    width: Math.min(parent.width - 12, nameMetrics.advanceWidth + 0.5)
                    height: parent.height - 8
                    color: sheet.selectionFill
                }
                TextMetrics {
                    id: nameMetrics
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 400
                    font.variableAxes: ({ "opsz": 13 })
                    text: nameInput.text
                }

                TextInput {
                    id: nameInput
                    anchors.fill: parent
                    anchors.leftMargin: 7
                    anchors.rightMargin: 7
                    verticalAlignment: TextInput.AlignVCenter
                    text: sheet.volumeName
                    onTextEdited: sheet.volumeName = text
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                    color: sheet.labelInk
                    selectionColor: sheet.selectionFill
                    selectedTextColor: sheet.selectionInk
                    selectByMouse: true
                    cursorVisible: activeFocus && selectedText.length === 0
                    clip: true
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                    Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                nameInput.forceActiveFocus();
                                apfsNameCtxMenu.open();
                            }
                        }
                    }
                    Platform.Menu {
                        id: apfsNameCtxMenu
                        onAboutToShow: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen++
                        onAboutToHide: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen = Math.max(0, sheet.window.menusOpen - 1)
                        Platform.MenuItem { text: qsTr("Undo"); enabled: nameInput.canUndo; onTriggered: { nameInput.undo(); sheet.volumeName = nameInput.text; } }
                        Platform.MenuItem { text: qsTr("Redo"); enabled: nameInput.canRedo; onTriggered: { nameInput.redo(); sheet.volumeName = nameInput.text; } }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Cut"); enabled: nameInput.selectedText.length > 0; onTriggered: { nameInput.cut(); sheet.volumeName = nameInput.text; } }
                        Platform.MenuItem { text: qsTr("Copy"); enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.copy() }
                        Platform.MenuItem { text: qsTr("Paste"); enabled: nameInput.canPaste; onTriggered: { nameInput.paste(); sheet.volumeName = nameInput.text; } }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Select All"); enabled: nameInput.text.length > 0; onTriggered: nameInput.selectAll() }
                    }
                }
            }
        }

        // Format: label (42, 140.5, 59×16 pt, right-aligned).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 42
            y: 140.5
            width: 59
            height: 16
            text: qsTr("Format:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            font.weight: Font.Normal
            color: sheet.labelInk
        }

        // Format popup button (110, 136, 256×24 pt, radius 6).
        PopupButton {
            id: formatPopup
            objectName: "duApfsFormatPopup"
            anchors.left: parent.left
            anchors.leftMargin: 110
            y: 136
            width: 256
            height: 24
            radius: 6
            dark: sheet.dark
            fillColor: sheet.ctrlFill
            pressedColor: sheet.ctrlPressed
            inkColor: sheet.btnInk
            accessibleLabel: qsTr("Format")
            items: sheet.formatOptions
            current: sheet.selectedFormat
            onChosen: (v) => sheet.selectedFormat = String(v || sheet.selectedFormat)
        }

        // Size Options... button (20, 180, 111×24 pt, radius 6).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 180
            width: 111
            height: 24
            radius: 6
            color: sizeArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Size Options…")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                font.weight: Font.Normal
                color: sheet.btnInk
            }

            MouseArea {
                id: sizeArea
                anchors.fill: parent
                onClicked: sizeOptionsSheet.open(sheet.reserveSize, sheet.reserveUnit, sheet.quotaSize, sheet.quotaUnit, (r, ru, q, qu) => {
                    sheet.reserveSize = r;
                    sheet.reserveUnit = ru;
                    sheet.quotaSize = q;
                    sheet.quotaUnit = qu;
                })
            }
        }

        // Cancel button (249, 180, 70×24 pt, radius 6).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 249
            y: 180
            width: 70
            height: 24
            radius: 6
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                font.weight: Font.Normal
                color: sheet.btnInk
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Add primary button (331, 180, 70×24 pt, radius 6).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 331
            y: 180
            width: 70
            height: 24
            radius: 6
            color: addArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim

            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -0.5
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Add")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                font.weight: (sheet.activeControls && !sheet.matchNib) ? 500 : 400
                color: sheet.primaryInk
            }

            MouseArea {
                id: addArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    ApfsSizeOptionsSheet {
        id: sizeOptionsSheet
        anchors.fill: parent
        dark: sheet.dark
        activeControls: sheet.activeControls
    }

    FocusTrap {
        target: card
        active: sheet.visible && !sheet.matchNib
        paused: formatPopup.menuOpen || sizeOptionsSheet.visible
        initialFocus: nameInput
        selectInitialText: true
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (!formatPopup.menuOpen && !sizeOptionsSheet.visible) sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib && !formatPopup.menuOpen && !sizeOptionsSheet.visible
        onActivated: sheet.dismiss()
    }

}
