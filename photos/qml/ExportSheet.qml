import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Photos

// File ▸ Export… (⇧⌘E), pixel-matched to macOS 27.3 Photos'
// IPXExportViewController.nib (542×739 pt modal sheet).
Item {
    id: sheet

    implicitWidth: 542
    implicitHeight: 739
    property var window: null
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool activeControls: true
    property alias cardItem: card

    property string photoKind: "JPEG"
    property string jpegQuality: "Low (smallest size)"
    property bool sixteenBit: true
    property string colorProfile: "Most Compatible"
    property string sizeChoice: "Small"
    property string customDimension: "Width"
    property string customPixels: ""
    property string movieQuality: "4K"
    property bool exportXmp: true
    property bool includeMetadata: true
    property bool includeLocation: true
    property string fileNameFormat: "Use File Name"
    property string sequentialPrefix: ""
    property string subfolderFormat: "Moment Name"
    property bool expandedPhotos: !matchNib
    property string openMenu: ""

    signal confirmed(var options)

    readonly property var menuLists: ({
        photoKind: ["JPEG", "HEIC", "TIFF", "PNG"],
        jpegQuality: ["Low (smallest size)", "Medium", "High", "Maximum"],
        colorProfile: ["Most Compatible", "sRGB", "AdobeRGB", "Display P3", "Original"],
        sizeChoice: ["Small", "Medium", "Large", "Full Size", "---", "Custom"],
        customDimension: ["Width", "Height", "Dimension"],
        movieQuality: ["480p", "720p", "1080p", "4K"],
        fileNameFormat: ["Use Title", "Use File Name", "Sequential", "Album Name With Number"],
        subfolderFormat: ["None", "Moment Name"]
    })

    function displayOption(val) {
        if (sheet.matchNib)
            return val;
        switch (val) {
        case "Low (smallest size)": return qsTr("Low (smallest size)");
        case "Medium": return qsTr("Medium");
        case "High": return qsTr("High");
        case "Maximum": return qsTr("Maximum");
        case "Most Compatible": return qsTr("Most Compatible");
        case "Original": return qsTr("Original");
        case "Small": return qsTr("Small");
        case "Large": return qsTr("Large");
        case "Full Size": return qsTr("Full Size");
        case "Custom": return qsTr("Custom");
        case "Width": return qsTr("Width");
        case "Height": return qsTr("Height");
        case "Dimension": return qsTr("Dimension");
        case "Use Title": return qsTr("Use Title");
        case "Use File Name": return qsTr("Use File Name");
        case "Sequential": return qsTr("Sequential");
        case "Album Name With Number": return qsTr("Album Name With Number");
        case "None": return qsTr("None");
        case "Moment Name": return qsTr("Moment Name");
        default: return val;
        }
    }

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color boxFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color innerBoxFill: dark ? "#363535" : "#f2f2f2"
    readonly property color outerPopFill: dark ? "#424141" : "#e9e9e9"
    readonly property color innerPopFill: dark ? "#484747" : "#e2e2e2"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color innerFieldFill: dark ? "#171717" : "#fefefe"
    readonly property color outerFieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#3f3e3e" : "#e0e0e0")
    readonly property color innerFieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#92908e" : "#6c6c6c")
        : (dark ? "#454343" : "#cbcbcb")
    readonly property color checkUnchecked: dark ? "#403e3e" : "#dfdfdf"
    readonly property color checkChecked: activeControls
        ? (dark ? "#0d7eff" : "#0078fb")
        : (dark ? "#4c4b4b" : "#d5d5d5")
    readonly property color checkTick: activeControls
        ? "#ffffff"
        : (dark ? "#e5e5e5" : "#262626")
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open() {
        photoKind = "JPEG";
        jpegQuality = "High";
        colorProfile = "Most Compatible";
        sizeChoice = "Full Size";
        movieQuality = "1080p";
        includeLocation = Prefs.shareLocation;
        fileNameFormat = "Use File Name";
        subfolderFormat = "None";
        openMenu = "";
        visible = true;
    }

    function submit() {
        const opts = {
            photoKind: sheet.photoKind,
            jpegQuality: sheet.jpegQuality,
            sixteenBit: sheet.sixteenBit,
            colorProfile: sheet.colorProfile,
            sizeChoice: sheet.sizeChoice,
            customDimension: sheet.customDimension,
            customPixels: sheet.customPixels,
            movieQuality: sheet.movieQuality,
            exportXmp: sheet.exportXmp,
            includeMetadata: sheet.includeMetadata,
            includeLocation: sheet.includeLocation,
            fileNameFormat: sheet.fileNameFormat,
            sequentialPrefix: sheet.sequentialPrefix,
            subfolderFormat: sheet.subfolderFormat
        };
        sheet.dismiss();
        sheet.confirmed(opts);
    }

    function dismiss() {
        openMenu = "";
        visible = false;
    }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        visible: !sheet.matchNib
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    component PopUpControl: Rectangle {
        id: pop
        property string value: ""
        property color fillCol: sheet.outerPopFill
        signal triggered()
        height: 24
        radius: 7
        color: popMa.pressed ? sheet.ctrlPressed : fillCol

        Text {
            anchors.left: parent.left; anchors.leftMargin: 12
            anchors.right: parent.right; anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            text: sheet.displayOption(pop.value)
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }
        Canvas {
            anchors.right: parent.right; anchors.rightMargin: 8; y: 4.5; width: 12; height: 15
            property color chevInk: sheet.labelInk
            onChevInkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = chevInk;
                ctx.lineWidth = 1.45;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.8, 6.0); ctx.lineTo(6.0, 2.8); ctx.lineTo(9.2, 6.0);
                ctx.moveTo(2.8, 9.4); ctx.lineTo(6.0, 12.6); ctx.lineTo(9.2, 9.4);
                ctx.stroke();
            }
        }
        MouseArea { id: popMa; anchors.fill: parent; onClicked: pop.triggered() }
    }

    component CheckRow: Item {
        id: cb
        property bool checked: true
        property string label: ""
        signal toggled()
        height: 16
        Rectangle {
            anchors.left: parent.left; y: 0; width: 16; height: 16; radius: 4.5
            color: cb.checked ? sheet.checkChecked : sheet.checkUnchecked
            Canvas {
                visible: cb.checked
                anchors.fill: parent
                property color tickColor: sheet.checkTick
                onTickColorChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = tickColor;
                    ctx.lineWidth = 1.8;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.2, 8.2);
                    ctx.lineTo(6.9, 11.0);
                    ctx.lineTo(11.9, 5.2);
                    ctx.stroke();
                }
            }
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 22; y: 1.0; height: 16
            verticalAlignment: Text.AlignVCenter
            text: cb.label
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: cb.toggled() }
    }

    Rectangle {
        id: card
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        anchors.centerIn: parent
        width: 542
        height: 739
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: sheet.openMenu = ""
        }

        // === Section 1: Photos ===
        Text {
            z: 2
            anchors.left: parent.left; anchors.leftMargin: 31; y: Theme.hasArabicScript(text) ? 14 : 20.5; text: qsTr("Photos")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            color: sheet.headingInk; renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 32; width: 502; height: 321; radius: 14
            color: sheet.boxFill

            // Photo Kind + disclosure chevron
            Text {
                anchors.left: parent.left; y: 9.5; width: 142; height: 24
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                text: qsTr("Photo Kind:")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.headingInk; renderType: Text.NativeRendering
            }
            PopUpControl {
                id: kindPop
                anchors.left: parent.left; anchors.leftMargin: 150; y: 9; width: 300
                value: sheet.photoKind
                onTriggered: sheet.openMenu = (sheet.openMenu === "photoKind" ? "" : "photoKind")
            }
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 459.5; y: 7.5; width: 24; height: 24; radius: 6.5
                color: discMa.pressed ? sheet.ctrlPressed : sheet.outerPopFill
                Canvas {
                    anchors.fill: parent
                    property bool up: sheet.expandedPhotos
                    property color ink: sheet.labelInk
                    onUpChanged: requestPaint()
                    onInkChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = ink;
                        ctx.lineWidth = 1.45;
                        ctx.lineCap = "round"; ctx.lineJoin = "round";
                        ctx.beginPath();
                        if (up) {
                            ctx.moveTo(7.5, 14.0); ctx.lineTo(12.0, 9.5); ctx.lineTo(16.5, 14.0);
                        } else {
                            ctx.moveTo(7.5, 10.0); ctx.lineTo(12.0, 14.5); ctx.lineTo(16.5, 10.0);
                        }
                        ctx.stroke();
                    }
                }
                MouseArea { id: discMa; anchors.fill: parent; onClicked: sheet.expandedPhotos = !sheet.expandedPhotos }
            }

            // JPEG Quality
            Text {
                anchors.left: parent.left; y: 46.5; width: 142; height: 24
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                text: qsTr("JPEG Quality:")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.headingInk; renderType: Text.NativeRendering
            }
            PopUpControl {
                id: qualPop
                anchors.left: parent.left; anchors.leftMargin: 150; y: 46; width: 300
                value: sheet.jpegQuality
                onTriggered: sheet.openMenu = (sheet.openMenu === "jpegQuality" ? "" : "jpegQuality")
            }

            // 16 Bit checkbox
            CheckRow {
                anchors.left: parent.left; anchors.leftMargin: 150; y: 85; width: 90
                label: qsTr("16 Bit")
                checked: sheet.sixteenBit
                onToggled: sheet.sixteenBit = !sheet.sixteenBit
            }

            // Color Profile
            Text {
                anchors.left: parent.left; y: 119; width: 142; height: 24
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                text: qsTr("Color Profile:")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.headingInk; renderType: Text.NativeRendering
            }
            PopUpControl {
                id: profPop
                anchors.left: parent.left; anchors.leftMargin: 150; y: 118.5; width: 300
                value: sheet.colorProfile
                onTriggered: sheet.openMenu = (sheet.openMenu === "colorProfile" ? "" : "colorProfile")
            }

            // Size
            Text {
                anchors.left: parent.left; y: 156; width: 142; height: 24
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                text: qsTr("Size:")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.headingInk; renderType: Text.NativeRendering
            }
            PopUpControl {
                id: sizePop
                anchors.left: parent.left; anchors.leftMargin: 150; y: 155.5; width: 300
                value: sheet.sizeChoice
                onTriggered: sheet.openMenu = (sheet.openMenu === "sizeChoice" ? "" : "sizeChoice")
            }

            // Inner Custom dimension box (x=150, y=186, 300×128, r=10)
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 150; y: 186; width: 300; height: 128; radius: 10
                color: sheet.innerBoxFill

                Text {
                    anchors.left: parent.left; anchors.leftMargin: 3; y: 10.5; width: 44; height: 24
                    horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                    text: qsTr("Max")
                    font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                    font.variableAxes: ({ opsz: 13 })
                    color: sheet.headingInk; renderType: Text.NativeRendering
                }
                PopUpControl {
                    id: dimPop
                    anchors.left: parent.left; anchors.leftMargin: 50; y: 11.5; width: 206
                    fillCol: sheet.innerPopFill
                    value: sheet.customDimension
                    onTriggered: sheet.openMenu = (sheet.openMenu === "customDimension" ? "" : "customDimension")
                }

                Text {
                    anchors.left: parent.left; anchors.leftMargin: 13; y: 40; width: 28; height: 26
                    horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                    text: qsTr("of:")
                    font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                    font.variableAxes: ({ opsz: 13 })
                    color: sheet.headingInk; renderType: Text.NativeRendering
                }
                Rectangle {
                    anchors.left: parent.left; anchors.leftMargin: 49; y: 40; width: 208; height: 26; radius: 7.5
                    color: sheet.innerFieldFill
                    border.width: 1
                    border.color: pxInput.activeFocus ? "#017aff" : sheet.innerFieldRim
                    TextInput {
                        id: pxInput
                        anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                        verticalAlignment: Text.AlignVCenter
                        enabled: sheet.matchNib || sheet.sizeChoice === "Custom"
                        text: sheet.customPixels
                        onTextEdited: sheet.customPixels = text
                        Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } if (sheet.openMenu === "") sheet.submit(); }
                        Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } if (sheet.openMenu === "") sheet.submit(); }
                        font.family: Theme.uiFont; font.pixelSize: 13
                        font.variableAxes: ({ opsz: 13 })
                        renderType: Text.NativeRendering
                        color: sheet.headingInk
                        selectionColor: Theme.textHighlight; selectedTextColor: sheet.headingInk
                        selectByMouse: true
                        clip: true
                        Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onPressed: (mouse) => {
                                if (mouse.button === Qt.RightButton) {
                                    pxInput.forceActiveFocus();
                                    pxCtxMenu.open();
                                }
                            }
                        }
                        Platform.Menu {
                            id: pxCtxMenu
                            onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                            onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                            Platform.MenuItem { text: qsTr("Undo"); enabled: pxInput.canUndo; onTriggered: { pxInput.undo(); sheet.customPixels = pxInput.text; } }
                            Platform.MenuItem { text: qsTr("Redo"); enabled: pxInput.canRedo; onTriggered: { pxInput.redo(); sheet.customPixels = pxInput.text; } }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: qsTr("Cut"); enabled: pxInput.selectedText.length > 0; onTriggered: { pxInput.cut(); sheet.customPixels = pxInput.text; } }
                            Platform.MenuItem { text: qsTr("Copy"); enabled: pxInput.selectedText.length > 0; onTriggered: pxInput.copy() }
                            Platform.MenuItem { text: qsTr("Paste"); enabled: pxInput.canPaste; onTriggered: { pxInput.paste(); sheet.customPixels = pxInput.text; } }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: qsTr("Select All"); enabled: pxInput.text.length > 0; onTriggered: pxInput.selectAll() }
                        }
                    }
                }
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 264; y: 40; height: 26
                    verticalAlignment: Text.AlignVCenter
                    text: "px"
                    font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                    font.variableAxes: ({ opsz: 13 })
                    color: sheet.headingInk; renderType: Text.NativeRendering
                }
            }
        }

        // === Section 2: Videos ===
        Text {
            z: 2
            anchors.left: parent.left; anchors.leftMargin: 31; y: Theme.hasArabicScript(text) ? 355 : 361.5; text: qsTr("Videos")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            color: sheet.headingInk; renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 373; width: 502; height: 38; radius: 10
            color: sheet.boxFill
            Text {
                anchors.left: parent.left; y: 9.5; width: 142; height: 24
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                text: qsTr("Movie Quality:")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.headingInk; renderType: Text.NativeRendering
            }
            PopUpControl {
                id: movPop
                anchors.left: parent.left; anchors.leftMargin: 150; y: 9; width: 300
                value: sheet.movieQuality
                onTriggered: sheet.openMenu = (sheet.openMenu === "movieQuality" ? "" : "movieQuality")
            }
        }

        // === Section 3: Export Original ===
        Text {
            z: 2
            anchors.left: parent.left; anchors.leftMargin: 31; y: Theme.hasArabicScript(text) ? 413 : 419.5; text: qsTr("Export Original")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            color: sheet.headingInk; renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 431; width: 502; height: 39; radius: 10
            color: sheet.boxFill
            CheckRow {
                anchors.left: parent.left; anchors.leftMargin: 150; y: 9; width: 165
                label: qsTr("Export IPTC as XMP")
                checked: sheet.exportXmp
                onToggled: sheet.exportXmp = !sheet.exportXmp
            }
        }

        // === Section 4: Info ===
        Text {
            z: 2
            anchors.left: parent.left; anchors.leftMargin: 31; y: Theme.hasArabicScript(text) ? 472 : 478.5; text: qsTr("Info")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            color: sheet.headingInk; renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 490; width: 502; height: 53; radius: 10
            color: sheet.boxFill
            Text {
                anchors.left: parent.left; y: 8.5; width: 142; height: 16
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                text: qsTr("Include:")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.headingInk; renderType: Text.NativeRendering
            }
            CheckRow {
                anchors.left: parent.left; anchors.leftMargin: 150; y: 8; width: 300
                label: qsTr("Title, Keywords, and Caption")
                checked: sheet.includeMetadata
                onToggled: sheet.includeMetadata = !sheet.includeMetadata
            }
            CheckRow {
                anchors.left: parent.left; anchors.leftMargin: 150; y: 30; width: 300
                label: qsTr("Location Information")
                checked: sheet.includeLocation
                onToggled: sheet.includeLocation = !sheet.includeLocation
            }
        }

        // === Section 5: File Naming ===
        Text {
            z: 2
            anchors.left: parent.left; anchors.leftMargin: 31; y: Theme.hasArabicScript(text) ? 545 : 551.5; text: qsTr("File Naming")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            color: sheet.headingInk; renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 563; width: 502; height: 112; radius: 12
            color: sheet.boxFill

            Text {
                anchors.left: parent.left; y: 8; width: 142; height: 24
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                text: qsTr("File Name:")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.headingInk; renderType: Text.NativeRendering
            }
            PopUpControl {
                id: fnPop
                anchors.left: parent.left; anchors.leftMargin: 150; y: 7.5; width: 300
                value: sheet.fileNameFormat
                onTriggered: sheet.openMenu = (sheet.openMenu === "fileNameFormat" ? "" : "fileNameFormat")
            }

            Text {
                anchors.left: parent.left; y: 44; width: 142; height: 26
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                text: qsTr("Sequential Prefix:")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.headingInk; renderType: Text.NativeRendering
            }
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 149; y: 43.5; width: 302; height: 26; radius: 7.5
                color: sheet.fieldFill
                border.width: 1
                border.color: seqInput.activeFocus ? "#017aff" : sheet.outerFieldRim
                TextInput {
                    id: seqInput
                    anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                    verticalAlignment: Text.AlignVCenter
                    enabled: sheet.matchNib || sheet.fileNameFormat === "Sequential"
                    text: sheet.sequentialPrefix
                    onTextEdited: sheet.sequentialPrefix = text
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } if (sheet.openMenu === "") sheet.submit(); }
                    Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } if (sheet.openMenu === "") sheet.submit(); }
                    font.family: Theme.uiFont; font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    renderType: Text.NativeRendering
                    color: sheet.headingInk
                    selectionColor: Theme.textHighlight; selectedTextColor: sheet.headingInk
                    selectByMouse: true
                    clip: true
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                seqInput.forceActiveFocus();
                                seqCtxMenu.open();
                            }
                        }
                    }
                    Platform.Menu {
                        id: seqCtxMenu
                        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                        Platform.MenuItem { text: qsTr("Undo"); enabled: seqInput.canUndo; onTriggered: { seqInput.undo(); sheet.sequentialPrefix = seqInput.text; } }
                        Platform.MenuItem { text: qsTr("Redo"); enabled: seqInput.canRedo; onTriggered: { seqInput.redo(); sheet.sequentialPrefix = seqInput.text; } }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Cut"); enabled: seqInput.selectedText.length > 0; onTriggered: { seqInput.cut(); sheet.sequentialPrefix = seqInput.text; } }
                        Platform.MenuItem { text: qsTr("Copy"); enabled: seqInput.selectedText.length > 0; onTriggered: seqInput.copy() }
                        Platform.MenuItem { text: qsTr("Paste"); enabled: seqInput.canPaste; onTriggered: { seqInput.paste(); sheet.sequentialPrefix = seqInput.text; } }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Select All"); enabled: seqInput.text.length > 0; onTriggered: seqInput.selectAll() }
                    }
                }
            }

            Text {
                anchors.left: parent.left; y: 83.5; width: 142; height: 24
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                text: qsTr("Subfolder Format:")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.headingInk; renderType: Text.NativeRendering
            }
            PopUpControl {
                id: subPop
                anchors.left: parent.left; anchors.leftMargin: 150; y: 83; width: 300
                value: sheet.subfolderFormat
                onTriggered: sheet.openMenu = (sheet.openMenu === "subfolderFormat" ? "" : "subfolderFormat")
            }
        }

        // Bottom buttons: Cancel & Export
        Rectangle {
            objectName: "cancelBtn"
            anchors.right: parent.right; anchors.rightMargin: 126; y: 695; width: 94; height: 24; radius: 7
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Cancel")
            color: cancelMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
            border.color: activeFocus ? "#017aff" : sheet.outerFieldRim
            Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.dismiss(); }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.dismiss(); }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.dismiss(); }
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.btnInk; renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        Rectangle {
            objectName: "exportBtn"
            anchors.right: parent.right; anchors.rightMargin: 20; y: 695; width: 94; height: 24; radius: 7
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Export")
            color: expMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed)
                : sheet.primaryFill
            border.width: activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
            border.color: activeFocus ? "#93b3f7" : sheet.outerFieldRim
            Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.submit(); }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.submit(); }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.submit(); }
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Export")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.primaryInk; renderType: Text.NativeRendering
            }
            MouseArea {
                id: expMa; anchors.fill: parent
                onClicked: sheet.submit()
            }
        }

        // Shared dropdown menu overlay
        Rectangle {
            visible: sheet.openMenu !== ""
            anchors.left: parent.left
            anchors.leftMargin: sheet.openMenu === "customDimension" ? 220 : 170
            y: {
                if (sheet.openMenu === "photoKind") return 67;
                if (sheet.openMenu === "jpegQuality") return 104;
                if (sheet.openMenu === "colorProfile") return 176;
                if (sheet.openMenu === "sizeChoice") return 213;
                if (sheet.openMenu === "customDimension") return 256;
                if (sheet.openMenu === "movieQuality") return 408;
                if (sheet.openMenu === "fileNameFormat") return 596;
                return 595;
            }
            width: sheet.openMenu === "customDimension" ? 206 : 300
            height: dropCol.implicitHeight + 8
            radius: 8; z: 30
            color: Theme.dark ? "#2a2a2a" : "#ffffff"
            border.width: 1; border.color: Theme.dark ? "#444444" : "#d8d8d8"

            Column {
                id: dropCol
                anchors.left: parent.left; anchors.right: parent.right
                anchors.top: parent.top; anchors.margins: 4
                Repeater {
                    model: sheet.openMenu !== "" ? (sheet.menuLists[sheet.openMenu] || []) : []
                    delegate: Item {
                        required property string modelData
                        width: dropCol.width
                        height: modelData === "---" ? 9 : 22
                        Rectangle {
                            visible: modelData === "---"
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left; anchors.right: parent.right
                            anchors.leftMargin: 8; anchors.rightMargin: 8
                            height: 1; color: Theme.dark ? "#3e3e3e" : "#e5e5e5"
                        }
                        Rectangle {
                            visible: modelData !== "---"
                            anchors.fill: parent; radius: 4
                            color: dMa.containsMouse ? "#017aff" : "transparent"
                            Text {
                                anchors.left: parent.left; anchors.leftMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData === sheet[sheet.openMenu] ? "✓" : ""
                                font.family: Theme.uiFont; font.pixelSize: 11
                                color: dMa.containsMouse ? "#ffffff" : sheet.labelInk
                            }
                            Text {
                                anchors.left: parent.left; anchors.leftMargin: 24
                                anchors.verticalCenter: parent.verticalCenter
                                text: sheet.displayOption(modelData)
                                font.family: Theme.uiFont; font.pixelSize: 12
                                color: dMa.containsMouse ? "#ffffff" : sheet.labelInk
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                id: dMa; anchors.fill: parent; hoverEnabled: true
                                onClicked: {
                                    sheet[sheet.openMenu] = modelData;
                                    sheet.openMenu = "";
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet.openMenu !== ""
        target: card
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
        if (sheet.openMenu !== "") sheet.openMenu = "";
        else sheet.dismiss();
    }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: { if (sheet.openMenu !== "") sheet.openMenu = ""; else sheet.dismiss(); }
    }

}
