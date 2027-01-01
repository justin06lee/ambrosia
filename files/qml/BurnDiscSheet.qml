import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Burn Folder to Disc sheet, pixel-matched to macOS 27.3 Finder's
// Burn.nib (488×261 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 488
    implicitHeight: 261

    property string folderName: qsTr("Burn Folder")
    property string headingText: qsTr("Are you sure you want to burn the contents of “%1” to a disc?").arg(folderName)
    property string discName: ""
    onDiscNameChanged: if (discInput.text !== discName) discInput.text = discName
    property string burnSpeed: "Maximum Possible (8×)"
    property var speedOptions: [
        { text: qsTr("Maximum Possible (8×)"), value: "Maximum Possible (8×)" },
        { text: "4×", value: "4×" },
        { text: "2×", value: "2×" },
        { text: "1×", value: "1×" }
    ]
    property bool saveBurnFolder: true
    property string burnFolderPath: ""
    onBurnFolderPathChanged: if (burnPathInput.text !== burnFolderPath) burnPathInput.text = burnFolderPath
    property var onBurn: null
    property var onEject: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#484747" : "#dcdcdc"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color chkOnFill: activeControls
        ? "#007aff"
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color chkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkMark: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(name, cb, onEj) {
        folderName = name || qsTr("Burn Folder");
        headingText = qsTr("Are you sure you want to burn the contents of “%1” to a disc?").arg(folderName);
        discName = folderName;
        burnSpeed = "Maximum Possible (8×)";
        saveBurnFolder = true;
        burnFolderPath = "";
        onBurn = cb || null;
        onEject = onEj || null;
        visible = true;
        discInput.forceActiveFocus();
        discInput.selectAll();
    }

    function dismiss() {
        visible = false;
        onBurn = null;
        onEject = null;
    }

    function submit() {
        const cb = onBurn;
        const cfg = { discName: discName || folderName, speed: burnSpeed, saveFolder: saveBurnFolder, folderPath: burnFolderPath };
        dismiss();
        if (cb) cb(cfg);
    }

    visible: false
    z: 96

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib && !spdPop.menuOpen
        onActivated: sheet.dismiss()
    }
    Platform.Menu {
        id: burnMenu
        property var targetField: null
        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Undo"); enabled: Boolean(burnMenu.targetField && burnMenu.targetField.canUndo); onTriggered: burnMenu.targetField.undo() }
        Platform.MenuItem { text: qsTr("Redo"); enabled: Boolean(burnMenu.targetField && burnMenu.targetField.canRedo); onTriggered: burnMenu.targetField.redo() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Cut"); enabled: Boolean(burnMenu.targetField && burnMenu.targetField.selectedText.length > 0); onTriggered: burnMenu.targetField.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: Boolean(burnMenu.targetField && burnMenu.targetField.selectedText.length > 0); onTriggered: burnMenu.targetField.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: Boolean(burnMenu.targetField && burnMenu.targetField.canPaste); onTriggered: burnMenu.targetField.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: Boolean(burnMenu.targetField && burnMenu.targetField.text.length > 0); onTriggered: burnMenu.targetField.selectAll() }
    }

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        visible: !sheet.matchNib
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: Theme.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 488
        height: 261
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#3f3d3d" : "#e5e5e5")
        clip: true

        // Bold 13pt heading (x=98, y=20.5, w=345)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 98; y: 20.5; width: 345
            horizontalAlignment: Text.AlignLeft
            text: sheet.headingText
            textFormat: Text.PlainText
            color: sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
            lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap
        }

        // 11pt body (x=98, y=60.5, w=370)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 98; y: 60.5; width: 370
            horizontalAlignment: Text.AlignLeft
            text: qsTr("You can use this disc on any Ambrosia, Linux, or Windows computer. To eject the disc without burning it, click Eject.")
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering
            lineHeight: 14; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap
        }

        // Disc Name:
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 109.5; width: 157.5; height: 16
            text: qsTr("Disc Name:"); color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 185; y: 104; width: 219; height: 26; radius: 7
            color: sheet.fieldFill; border.width: 1; border.color: sheet.fieldRim
            TextInput {
                id: discInput
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                horizontalAlignment: TextInput.AlignLeft
                text: sheet.discName; onTextChanged: sheet.discName = text
                color: sheet.labelInk; selectionColor: Theme.textHighlight; selectedTextColor: sheet.labelInk
                selectByMouse: true; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
                verticalAlignment: TextInput.AlignVCenter; clip: true
                KeyNavigation.tab: burnPathInput
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; burnMenu.targetField = discInput; burnMenu.open(); }
                }
            }
        }

        // Burn Speed:
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 143.5; width: 158; height: 16
            text: qsTr("Burn Speed:"); color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        }
        PopupButton {
            id: spdPop
            objectName: "filesBurnSpeedPopup"
            anchors.left: parent.left; anchors.leftMargin: 186; y: 139; width: 217; height: 24; radius: 7
            dark: sheet.dark
            fillColor: sheet.ctrlFill
            pressedColor: sheet.ctrlPressed
            inkColor: sheet.btnInk
            accessibleLabel: qsTr("Burn Speed")
            items: sheet.speedOptions
            current: sheet.burnSpeed
            onChosen: (v) => sheet.burnSpeed = String(v || sheet.burnSpeed)
        }

        // Save Burn Folder To: checkbox (x=31, y=177) + field (185, 172, 219, 26)
        Item {
            anchors.left: parent.left; anchors.leftMargin: 31; y: 177; width: 150; height: 16
            Rectangle {
                anchors.left: parent.left
                width: 16; height: 16; radius: 4.5
                color: sheet.saveBurnFolder ? sheet.chkOnFill : sheet.chkOffFill
                Canvas {
                    anchors.fill: parent; visible: sheet.saveBurnFolder
                    property color ink: sheet.chkMark
                    onInkChanged: requestPaint(); onVisibleChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                        c.strokeStyle = ink; c.lineWidth = 1.7; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.3); c.lineTo(6.8, 11.2); c.lineTo(12.0, 4.8); c.stroke();
                    }
                }
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 22; y: 0.5; height: 16
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Save Burn Folder To:")
                color: sheet.checkInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
            }
            MouseArea { anchors.fill: parent; onClicked: sheet.saveBurnFolder = !sheet.saveBurnFolder }
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 185; y: 172; width: 219; height: 26; radius: 7
            color: sheet.fieldFill; border.width: 1; border.color: sheet.fieldRim
            TextInput {
                id: burnPathInput
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                horizontalAlignment: TextInput.AlignLeft
                text: sheet.burnFolderPath; onTextChanged: sheet.burnFolderPath = text
                color: sheet.labelInk; selectionColor: Theme.textHighlight; selectedTextColor: sheet.labelInk
                selectByMouse: true; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
                verticalAlignment: TextInput.AlignVCenter; clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; burnMenu.targetField = burnPathInput; burnMenu.open(); }
                }
            }
        }

        // Eject (20, 217, 54.5×24)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 217; width: 54.5; height: 24; radius: 7
            color: ejA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Eject"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            MouseArea {
                id: ejA; anchors.fill: parent
                onClicked: { const cb = sheet.onEject; sheet.dismiss(); if (cb) cb(); }
            }
        }

        // Cancel (337.5, 217, 66×24)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 337.5; y: 217; width: 66; height: 24; radius: 7
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Cancel"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // Burn (415.5, 217, 52.5×24)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 415.5; y: 217; width: 52.5; height: 24; radius: 7
            color: burnA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Burn"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            MouseArea { id: burnA; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (!spdPop.menuOpen) dismiss(); }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: spdPop.menuOpen
        target: card
    }
}
