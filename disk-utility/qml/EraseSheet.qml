import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Erase Disk / Volume sheet, pixel-matched to macOS 27.3 Golden Gate Disk Utility
// (485×226 pt volume mode, 485×256 pt whole-disk mode with Scheme + Security Options).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool showIcon: true
    property string diskKind: "image"
    property alias cardItem: card

    property string diskName: qsTr("Disk")
    property string headingText: qsTr("Erase “%1”?").arg(diskName)
    property string bodyText: qsTr("Data on “%1” will be deleted, but may still be accessible with recovery tools. Keep the device connected until the erase completes. You can’t undo this action.").arg(diskName)
    property string volumeName: ""
    property string selectedFormat: ""
    property var formatOptions: ["APFS", "APFS (Encrypted)", "ext4", "exFAT", "MS-DOS (FAT32)"]
    property string selectedScheme: ""
    property var schemeOptions: ["GUID Partition Map", "Master Boot Record"]
    property bool showScheme: true
    property bool showFocusRing: false
    property bool nameSelected: false
    property int securityLevel: 0
    property var onErase: null

    readonly property color ground: dark ? Theme.tintGround("#262525", 0.03, true) : "#ffffff"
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
    readonly property color headingInk: dark ? "#e2e2e2" : "#262626"
    readonly property color labelInk: dark ? "#ecebeb" : "#262626"
    readonly property color btnInk: dark ? "#ecebeb" : "#262626"

    function open(name, wholeDisk, formats, initialFmt, cb) {
        diskName = name || qsTr("Disk");
        headingText = qsTr("Erase “%1”?").arg(diskName);
        bodyText = qsTr("Data on “%1” will be deleted, but may still be accessible with recovery tools. Keep the device connected until the erase completes. You can’t undo this action.").arg(diskName);
        volumeName = name || "Untitled";
        showScheme = !!wholeDisk;
        if (formats && formats.length > 0)
            formatOptions = formats.map(f => typeof f === "string" ? f : f.name);
        selectedFormat = initialFmt || formatOptions[0] || "APFS";
        selectedScheme = schemeOptions[0];
        securityLevel = 0;
        onErase = cb || null;
        visible = true;
        nameInput.forceActiveFocus();
        nameInput.selectAll();
    }

    function dismiss() {
        visible = false;
        onErase = null;
    }

    function submit() {
        const cb = onErase;
        const name = volumeName.trim() || "Untitled";
        const fmt = selectedFormat || "APFS";
        const sch = showScheme ? selectedScheme : "";
        const sec = securityLevel;
        visible = false;
        onErase = null;
        if (cb) cb(name, fmt, sch, sec);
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
        width: 485
        height: sheet.showScheme ? 256 : 226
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

        // Heading ("Erase “Disk”?", 92, 20.5, 375×16 pt, 13pt Bold).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 92
            y: 20.5
            width: 375
            height: 16
            horizontalAlignment: Text.AlignLeft
            text: sheet.headingText
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, sheet.dark, 700)
            renderType: Text.NativeRendering
            font.weight: Font.Bold
            color: sheet.headingInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Warning paragraph (92, 44.5, 375 pt, 11pt Regular matching macOS 27.3).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 92
            y: 44.5
            width: 375
            horizontalAlignment: Text.AlignLeft
            text: sheet.bodyText
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11, text)
            font.variableAxes: Theme.axesFor(11, sheet.dark)
            renderType: Text.NativeRendering
            font.weight: Font.Normal
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.labelInk
        }

        // Name: row (y = 106).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 78.5
            y: 110.5
            width: 58
            height: 16
            text: qsTr("Name:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            renderType: Text.NativeRendering
            font.weight: Font.Normal
            color: sheet.labelInk
        }

        Item {
            anchors.left: parent.left
            anchors.leftMargin: 145
            y: 106
            width: 256
            height: 24

            // macOS 27.3 3 pt outer focus ring around 1 pt inner focus rim
            Rectangle {
                visible: nameInput.activeFocus || sheet.showFocusRing
                anchors.fill: parent
                anchors.margins: -3
                radius: 9
                color: "transparent"
                border.width: 3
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
                    visible: nameInput.activeFocus || sheet.showFocusRing
                    anchors.fill: parent
                    anchors.margins: 1
                    radius: 6
                    color: "transparent"
                    border.width: 0.5
                    border.color: sheet.dark ? "#1e6796" : sheet.focusRing
                }

                Rectangle {
                    visible: sheet.nameSelected && nameInput.text.length > 0
                    anchors.left: parent.left
                    anchors.leftMargin: 7
                    y: 5
                    width: Math.min(parent.width - 14, nameMetrics.advanceWidth + 1)
                    height: parent.height - 10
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
                    font.letterSpacing: Theme.trackingFor(13, text)
                    font.variableAxes: Theme.axesFor(13, sheet.dark)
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
                                nameCtxMenu.open();
                            }
                        }
                    }
                    Platform.Menu {
                        id: nameCtxMenu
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

        // Format: row (y = 138.5).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 78.5
            y: 142.5
            width: 58
            height: 16
            text: qsTr("Format:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            renderType: Text.NativeRendering
            font.weight: Font.Normal
            color: sheet.labelInk
        }

        PopupButton {
            id: fmtPop
            objectName: "duEraseFormatPopup"
            anchors.left: parent.left
            anchors.leftMargin: 145
            y: 138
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

        // Scheme: row (y = 168).
        Text {
            visible: sheet.showScheme
            anchors.left: parent.left
            anchors.leftMargin: 78.5
            y: 172
            width: 58
            height: 16
            text: qsTr("Scheme:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            renderType: Text.NativeRendering
            font.weight: Font.Normal
            color: sheet.labelInk
        }

        PopupButton {
            id: schPop
            objectName: "duEraseSchemePopup"
            visible: sheet.showScheme
            anchors.left: parent.left
            anchors.leftMargin: 145
            y: 168
            width: 256
            height: 24
            radius: 6
            dark: sheet.dark
            fillColor: sheet.ctrlFill
            pressedColor: sheet.ctrlPressed
            inkColor: sheet.btnInk
            accessibleLabel: qsTr("Scheme")
            items: sheet.schemeOptions
            current: sheet.selectedScheme
            onChosen: (v) => sheet.selectedScheme = String(v || sheet.selectedScheme)
        }

        // Security Options... button (whole-disk mode only: 20, 212, 136.5×24 pt, radius 6).
        Rectangle {
            visible: sheet.showScheme
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 212
            width: 136.5
            height: 24
            radius: 6
            color: secArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Security Options...")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, sheet.dark)
                renderType: Text.NativeRendering
                font.weight: Font.Normal
                color: sheet.btnInk
            }

            MouseArea {
                id: secArea
                anchors.fill: parent
                onClicked: securitySheet.open(sheet.securityLevel, (lvl) => { sheet.securityLevel = lvl; })
            }
        }

        // Cancel button (313, 182/212, 70×24 pt, radius 6).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 313
            y: sheet.showScheme ? 212 : 182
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
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, sheet.dark)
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

        // Erase button (395, 182/212, 70×24 pt, radius 6).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 395
            y: sheet.showScheme ? 212 : 182
            width: 70
            height: 24
            radius: 6
            color: eraseArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Erase")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, sheet.dark)
                renderType: Text.NativeRendering
                font.weight: Font.Normal
                color: sheet.btnInk
            }

            MouseArea {
                id: eraseArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    EraseSecurityOptionsSheet {
        id: securitySheet
        anchors.fill: parent
        dark: sheet.dark
        activeControls: sheet.activeControls
    }

    FocusTrap {
        target: card
        active: sheet.visible && !sheet.matchNib
        paused: fmtPop.menuOpen || schPop.menuOpen || securitySheet.visible
        initialFocus: nameInput
        selectInitialText: true
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (!fmtPop.menuOpen && !schPop.menuOpen && !securitySheet.visible) sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib && !fmtPop.menuOpen && !schPop.menuOpen && !securitySheet.visible
        onActivated: sheet.dismiss()
    }

}
