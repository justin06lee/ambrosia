import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Create Blank Disk Image sheet, pixel-matched to macOS 27.3 Golden Gate Disk Utility's
// CreateDiskImageAccessory.nib (448×202 pt accessory / 448×267 pt sheet, true sRGB Dark & Light).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    property alias accessoryItem: accessory

    property string imageName: "Untitled"
    onImageNameChanged: if (nameInput.text !== imageName) nameInput.text = imageName
    property string sizeText: "100 MB"
    onSizeTextChanged: if (sizeInput.text !== sizeText) sizeInput.text = sizeText
    property string selectedFormat: "APFS"
    property var formatOptions: ["APFS", "ext4", "exFAT", "MS-DOS (FAT32)"]
    property string selectedEncryption: "None"
    property var encryptionOptions: ["None", "128-bit AES encryption (recommended)", "256-bit AES encryption (more secure, but slower)"]
    property string selectedPartitions: "GUID Partition Map"
    property var partitionOptions: ["GUID Partition Map", "Apple Partition Map", "No partition map"]
    property string selectedImageFormat: "RAW Image"
    property var imageFormatOptions: ["RAW Image", "sparse disk image", "sparse bundle disk image"]
    readonly property var encryptionChoices: [
        { text: qsTr("None"), value: "None" },
        { text: qsTr("128-bit AES encryption (recommended)"), value: "128-bit AES encryption (recommended)" },
        { text: qsTr("256-bit AES encryption (more secure, but slower)"), value: "256-bit AES encryption (more secure, but slower)" },
    ]
    readonly property var partitionChoices: [
        { text: qsTr("GUID Partition Map"), value: "GUID Partition Map" },
        { text: qsTr("Apple Partition Map"), value: "Apple Partition Map" },
        { text: qsTr("No partition map"), value: "No partition map" },
    ]
    readonly property var imageFormatChoices: [
        { text: qsTr("RAW Image"), value: "RAW Image" },
        { text: qsTr("sparse disk image"), value: "sparse disk image" },
        { text: qsTr("sparse bundle disk image"), value: "sparse bundle disk image" },
    ]
    property var onSave: null

    readonly property color ground: dark ? "#2a2726" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3d3a39" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4d4a49" : "#dfdfdf"
    readonly property color fieldFill: dark ? "#191919" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#3f3d3c" : "#d9d9d9")
    readonly property color sepColor: Theme.increaseContrast
        ? (dark ? "#7a7878" : "#8c8c8c")
        : (dark ? "#464342" : "#e8e8e8")
    readonly property color labelInk: dark ? "#ecebeb" : "#262626"
    readonly property color btnInk: dark ? "#ecebeb" : "#262626"

    function open(formats, cb) {
        imageName = "Untitled";
        sizeText = "100 MB";
        if (formats && formats.length > 0)
            formatOptions = formats.map(f => typeof f === "string" ? f : f.name);
        selectedFormat = formatOptions[0] || "APFS";
        selectedEncryption = encryptionOptions[0];
        selectedPartitions = partitionOptions[0];
        selectedImageFormat = imageFormatOptions[0];
        onSave = cb || null;
        visible = true;
        nameInput.forceActiveFocus();
        nameInput.selectAll();
    }

    function dismiss() {
        visible = false;
        onSave = null;
    }

    function submit() {
        const cb = onSave;
        const m = /^\s*(\d+(?:\.\d+)?)\s*(mb|gb|kb|m|g|k)?\s*$/i.exec(sizeText);
        let bytes = 100 * 1024 * 1024;
        if (m) {
            const n = parseFloat(m[1]);
            const u = (m[2] || "mb").toLowerCase();
            const mult = u.startsWith("g") ? 1024 * 1024 * 1024 : u.startsWith("k") ? 1024 : 1024 * 1024;
            bytes = Math.max(1024 * 1024, Math.round(n * mult));
        }
        const cfg = {
            name: imageName || "Untitled",
            bytes: bytes,
            format: selectedFormat,
            encryption: selectedEncryption,
            partitions: selectedPartitions,
            imageFormat: selectedImageFormat,
        };
        dismiss();
        if (cb)
            cb(cfg);
    }

    visible: false
    z: 96

    Rectangle {
        visible: !sheet.matchNib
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
        width: sheet.matchNib ? 448 : 431
        height: sheet.matchNib ? 202 : 252
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(0, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#434140" : "#e8e8e8"
        clip: true

        // Exact macOS 27.3 CreateDiskImageAccessory.nib (448×202 pt nib; 431×252 live sheet)
        Rectangle {
            id: accessory
            anchors.left: parent.left
            anchors.leftMargin: sheet.matchNib ? 0 : -17
            y: sheet.matchNib ? 0 : -15
            width: 448
            height: 202
            color: sheet.ground

            // Name:
            Text {
                anchors.left: parent.left
                anchors.leftMargin: sheet.matchNib ? 0 : 25
                y: 24
                width: sheet.matchNib ? 112.5 : 87.5
                height: 14
                text: qsTr("Name:")
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 118
                y: 19
                width: 311
                height: 24
                radius: 6
                color: sheet.fieldFill
                border.width: 1
                border.color: sheet.fieldRim

                TextInput {
                    id: nameInput
                    anchors.fill: parent
                    anchors.leftMargin: 6.5
                    anchors.rightMargin: 6.5
                    text: sheet.imageName
                    onTextChanged: sheet.imageName = text
                    color: sheet.labelInk
                    selectionColor: Theme.textHighlight
                    selectedTextColor: sheet.labelInk
                    selectByMouse: true
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.variableAxes: ({ "opsz": 11 })
                    renderType: Text.NativeRendering
                    verticalAlignment: TextInput.AlignVCenter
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
                                imgNameCtxMenu.open();
                            }
                        }
                    }
                    Platform.Menu {
                        id: imgNameCtxMenu
                        onAboutToShow: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen++
                        onAboutToHide: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen = Math.max(0, sheet.window.menusOpen - 1)
                        Platform.MenuItem { text: qsTr("Undo"); enabled: nameInput.canUndo; onTriggered: nameInput.undo() }
                        Platform.MenuItem { text: qsTr("Redo"); enabled: nameInput.canRedo; onTriggered: nameInput.redo() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Cut"); enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.cut() }
                        Platform.MenuItem { text: qsTr("Copy"); enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.copy() }
                        Platform.MenuItem { text: qsTr("Paste"); enabled: nameInput.canPaste; onTriggered: nameInput.paste() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Select All"); enabled: nameInput.text.length > 0; onTriggered: nameInput.selectAll() }
                    }
                }
            }

            // Size:
            Text {
                anchors.left: parent.left
                anchors.leftMargin: sheet.matchNib ? 0 : 25
                y: 50
                width: sheet.matchNib ? 112.5 : 87.5
                height: 14
                text: qsTr("Size:")
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            Rectangle {
                visible: !sheet.matchNib
                anchors.left: parent.left
                anchors.leftMargin: 118
                y: 46
                width: 311
                height: 24
                radius: 6
                color: sheet.fieldFill
                border.width: 1
                border.color: sheet.fieldRim

                TextInput {
                    id: sizeInput
                    anchors.fill: parent
                    anchors.leftMargin: 7
                    anchors.rightMargin: 7
                    text: sheet.sizeText
                    onTextChanged: sheet.sizeText = text
                    color: sheet.labelInk
                    selectionColor: Theme.textHighlight
                    selectedTextColor: sheet.labelInk
                    selectByMouse: true
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.variableAxes: ({ "opsz": 11 })
                    renderType: Text.NativeRendering
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                    Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                sizeInput.forceActiveFocus();
                                imgSizeCtxMenu.open();
                            }
                        }
                    }
                    Platform.Menu {
                        id: imgSizeCtxMenu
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

            // Format: (y=77 label, y=74 popup)
            Text {
                anchors.left: parent.left
                anchors.leftMargin: sheet.matchNib ? 0 : 25
                y: 77
                width: sheet.matchNib ? 112.5 : 87.5
                height: 14
                text: qsTr("Format:")
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            PopupButton {
                id: imgFmtPop
                objectName: "duCreateImgFormatPopup"
                anchors.left: parent.left
                anchors.leftMargin: 119
                y: 74
                width: 309
                height: 20
                small: true
                fontSize: 11
                radius: 5
                dark: sheet.dark
                fillColor: sheet.ctrlFill
                pressedColor: sheet.ctrlPressed
                inkColor: sheet.btnInk
                accessibleLabel: qsTr("Format")
                items: sheet.formatOptions
                current: sheet.selectedFormat
                onChosen: (v) => sheet.selectedFormat = String(v || sheet.selectedFormat)
            }

            // 1pt horizontal separator (x=12, y=100.5, w=416, h=1)
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 12
                y: 100.5
                width: 416
                height: 1
                color: sheet.sepColor
            }

            // Encryption: (y=112 label, y=109 popup)
            Text {
                anchors.left: parent.left
                anchors.leftMargin: sheet.matchNib ? 0 : 25
                y: 112
                width: sheet.matchNib ? 112.5 : 87.5
                height: 14
                text: qsTr("Encryption:")
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            PopupButton {
                id: imgEncPop
                objectName: "duCreateImgEncPopup"
                anchors.left: parent.left
                anchors.leftMargin: 119
                y: 109
                width: 309
                height: 20
                small: true
                fontSize: 11
                radius: 5
                dark: sheet.dark
                fillColor: sheet.ctrlFill
                pressedColor: sheet.ctrlPressed
                inkColor: sheet.btnInk
                accessibleLabel: qsTr("Encryption")
                items: sheet.encryptionChoices
                current: sheet.selectedEncryption
                onChosen: (v) => sheet.selectedEncryption = String(v || sheet.selectedEncryption)
            }

            // Partitions: (y=139 label, y=136 popup)
            Text {
                anchors.left: parent.left
                anchors.leftMargin: sheet.matchNib ? 0 : 25
                y: 139
                width: sheet.matchNib ? 112.5 : 87.5
                height: 14
                text: qsTr("Partitions:")
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            PopupButton {
                id: imgPartPop
                objectName: "duCreateImgPartPopup"
                anchors.left: parent.left
                anchors.leftMargin: 119
                y: 136
                width: 309
                height: 20
                small: true
                fontSize: 11
                radius: 5
                dark: sheet.dark
                fillColor: sheet.ctrlFill
                pressedColor: sheet.ctrlPressed
                inkColor: sheet.btnInk
                accessibleLabel: qsTr("Partitions")
                items: sheet.partitionChoices
                current: sheet.selectedPartitions
                onChosen: (v) => sheet.selectedPartitions = String(v || sheet.selectedPartitions)
            }

            // Image Format: (y=166 label, y=163 popup)
            Text {
                anchors.left: parent.left
                anchors.leftMargin: sheet.matchNib ? 0 : 25
                y: 166
                width: sheet.matchNib ? 112.5 : 87.5
                height: 14
                text: qsTr("Image Format:")
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            PopupButton {
                id: imgKindPop
                objectName: "duCreateImgKindPopup"
                anchors.left: parent.left
                anchors.leftMargin: 119
                y: 163
                width: 309
                height: 20
                small: true
                fontSize: 11
                radius: 5
                dark: sheet.dark
                fillColor: sheet.ctrlFill
                pressedColor: sheet.ctrlPressed
                inkColor: sheet.btnInk
                accessibleLabel: qsTr("Image Format")
                items: sheet.imageFormatChoices
                current: sheet.selectedImageFormat
                onChosen: (v) => sheet.selectedImageFormat = String(v || sheet.selectedImageFormat)
            }
        }

        // Full-width footer divider at y=186.5
        Rectangle {
            visible: !sheet.matchNib
            anchors.left: parent.left
            anchors.right: parent.right
            y: 186.5
            height: 1
            color: sheet.sepColor
        }

        // Live action buttons (Cancel / Save) below accessory (x=244.5 & 331.5, y=208, w=79, h=24)
        Rectangle {
            visible: !sheet.matchNib
            anchors.right: parent.right
            anchors.rightMargin: 107.5
            y: 208
            width: 79
            height: 24
            radius: 6
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        Rectangle {
            visible: !sheet.matchNib
            anchors.right: parent.right
            anchors.rightMargin: 20.5
            y: 208
            width: 79
            height: 24
            radius: 6
            color: saveA.pressed ? Theme.accent.pressed : Theme.accent.bg
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Save")
                color: "#ffffff"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                font.weight: Font.Medium
            }
            MouseArea { id: saveA; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    FocusTrap {
        target: card
        active: sheet.visible && !sheet.matchNib
        paused: imgFmtPop.menuOpen || imgEncPop.menuOpen || imgPartPop.menuOpen || imgKindPop.menuOpen
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (!imgFmtPop.menuOpen && !imgEncPop.menuOpen && !imgPartPop.menuOpen && !imgKindPop.menuOpen) dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib && !imgFmtPop.menuOpen && !imgEncPop.menuOpen && !imgPartPop.menuOpen && !imgKindPop.menuOpen
        onActivated: sheet.dismiss()
    }

}
