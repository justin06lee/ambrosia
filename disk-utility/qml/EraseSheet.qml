import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Erase Disk / Volume sheet, pixel-matched to macOS 27.3 Golden Gate Disk Utility
// (485×226 pt volume mode, 485×256 pt whole-disk mode with Scheme + Security Options).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool showIcon: true
    property string diskKind: "image"
    property alias cardItem: card

    property string diskName: "Disk"
    property string headingText: "Erase “" + diskName + "”?"
    property string bodyText: "Data on “" + diskName + "” will be deleted, but may still be accessible with recovery tools. Keep the device connected until the erase completes. You can’t undo this action."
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
    readonly property color headingInk: dark ? "#f0efee" : "#262626"
    readonly property color labelInk: dark ? "#ecebeb" : "#262626"
    readonly property color btnInk: dark ? "#ecebeb" : "#262626"

    function open(name, wholeDisk, formats, initialFmt, cb) {
        diskName = name || "Disk";
        headingText = "Erase “" + diskName + "”?";
        bodyText = "Data on “" + diskName + "” will be deleted, but may still be accessible with recovery tools. Keep the device connected until the erase completes. You can’t undo this action.";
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
            x: 20
            y: 20
            kind: sheet.diskKind
        }

        // Heading ("Erase “Disk”?", 92, 20.5, 375×16 pt, 13pt Bold).
        Text {
            x: 92
            y: 20.5
            width: 375
            height: 16
            text: sheet.headingText
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13)
            font.variableAxes: Theme.axesFor(13, sheet.dark, 700)
            renderType: Text.NativeRendering
            font.weight: Font.Bold
            color: sheet.headingInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Warning paragraph (92, 44.5, 375 pt, 11pt Regular matching macOS 27.3).
        Text {
            x: 92
            y: 44.5
            width: 375
            text: sheet.bodyText
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
            font.variableAxes: Theme.axesFor(11, sheet.dark)
            renderType: Text.NativeRendering
            font.weight: Font.Normal
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.labelInk
        }

        // Name: row (y = 106).
        Text {
            x: 78.5
            y: 110.5
            width: 58
            height: 16
            text: "Name:"
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            renderType: Text.NativeRendering
            font.weight: Font.Normal
            color: sheet.labelInk
        }

        Item {
            x: 145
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
                    x: 7; y: 5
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
                    font.letterSpacing: Theme.trackingFor(13)
                    font.variableAxes: Theme.axesFor(13, sheet.dark)
                    renderType: Text.NativeRendering
                    color: sheet.labelInk
                    selectionColor: sheet.selectionFill
                    selectedTextColor: sheet.selectionInk
                    selectByMouse: true
                    cursorVisible: activeFocus && selectedText.length === 0
                    clip: true
                    Keys.onReturnPressed: sheet.submit()
                    Keys.onEnterPressed: sheet.submit()
                    Keys.onEscapePressed: sheet.dismiss()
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
                        Platform.MenuItem { text: "Undo"; enabled: nameInput.canUndo; onTriggered: { nameInput.undo(); sheet.volumeName = nameInput.text; } }
                        Platform.MenuItem { text: "Redo"; enabled: nameInput.canRedo; onTriggered: { nameInput.redo(); sheet.volumeName = nameInput.text; } }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: "Cut"; enabled: nameInput.selectedText.length > 0; onTriggered: { nameInput.cut(); sheet.volumeName = nameInput.text; } }
                        Platform.MenuItem { text: "Copy"; enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.copy() }
                        Platform.MenuItem { text: "Paste"; enabled: nameInput.canPaste; onTriggered: { nameInput.paste(); sheet.volumeName = nameInput.text; } }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: "Select All"; enabled: nameInput.text.length > 0; onTriggered: nameInput.selectAll() }
                    }
                }
            }
        }

        // Format: row (y = 138.5).
        Text {
            x: 78.5
            y: 142.5
            width: 58
            height: 16
            text: "Format:"
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            renderType: Text.NativeRendering
            font.weight: Font.Normal
            color: sheet.labelInk
        }

        Rectangle {
            x: 145
            y: 138
            width: 256
            height: 24
            radius: 6
            color: fmtArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                x: 11.5
                y: 0.5
                width: parent.width - 33
                height: parent.height
                text: sheet.selectedFormat
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13)
                font.variableAxes: Theme.axesFor(13, sheet.dark)
                renderType: Text.NativeRendering
                color: sheet.btnInk
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }

            Canvas {
                x: parent.width - 18.75
                y: 5.25
                width: 10
                height: 14
                property color ink: sheet.btnInk
                onInkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.38;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.1, 5.4); ctx.lineTo(5.0, 2.5); ctx.lineTo(7.9, 5.4);
                    ctx.moveTo(2.1, 8.6); ctx.lineTo(5.0, 11.5); ctx.lineTo(7.9, 8.6);
                    ctx.stroke();
                }
            }

            MouseArea {
                id: fmtArea
                anchors.fill: parent
                onClicked: {
                    const i = sheet.formatOptions.indexOf(sheet.selectedFormat);
                    sheet.selectedFormat = sheet.formatOptions[(i + 1) % sheet.formatOptions.length];
                }
            }
        }

        // Scheme: row (y = 168).
        Text {
            visible: sheet.showScheme
            x: 78.5
            y: 172
            width: 58
            height: 16
            text: "Scheme:"
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13)
            font.variableAxes: Theme.axesFor(13, sheet.dark)
            renderType: Text.NativeRendering
            font.weight: Font.Normal
            color: sheet.labelInk
        }

        Rectangle {
            visible: sheet.showScheme
            x: 145
            y: 168
            width: 256
            height: 24
            radius: 6
            color: schArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                x: 11.5
                y: 0.5
                width: parent.width - 33
                height: parent.height
                text: sheet.selectedScheme
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13)
                font.variableAxes: Theme.axesFor(13, sheet.dark)
                renderType: Text.NativeRendering
                color: sheet.btnInk
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }

            Canvas {
                x: parent.width - 18.75
                y: 5.25
                width: 10
                height: 14
                property color ink: sheet.btnInk
                onInkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.38;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.1, 5.4); ctx.lineTo(5.0, 2.5); ctx.lineTo(7.9, 5.4);
                    ctx.moveTo(2.1, 8.6); ctx.lineTo(5.0, 11.5); ctx.lineTo(7.9, 8.6);
                    ctx.stroke();
                }
            }

            MouseArea {
                id: schArea
                anchors.fill: parent
                onClicked: {
                    const i = sheet.schemeOptions.indexOf(sheet.selectedScheme);
                    sheet.selectedScheme = sheet.schemeOptions[(i + 1) % sheet.schemeOptions.length];
                }
            }
        }

        // Security Options... button (whole-disk mode only: 20, 212, 136.5×24 pt, radius 6).
        Rectangle {
            visible: sheet.showScheme
            x: 20
            y: 212
            width: 136.5
            height: 24
            radius: 6
            color: secArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "Security Options..."
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13)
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
            x: 313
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
                text: "Cancel"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13)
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
            x: 395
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
                text: "Erase"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13)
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

    Keys.onEscapePressed: sheet.dismiss()
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
