import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// RAID Assistant wizard sheet, pixel-matched to macOS 27.3 Disk Utility's
// SURAIDAssistantWindowController.nib (606×429 pt),
// SUChooseRAIDTypeController.nib (485×321 pt),
// SURAIDPropertiesController.nib (485×325 pt),
// SUCreateRAIDProgressController.nib (485×321 pt), and
// SUFinishedRAIDController.nib (485×321 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    property alias chooseCard: choosePane
    property alias propsCard: propsPane
    property alias progressCard: progressPane
    property alias finishedCard: finishedPane

    // 0 = Select RAID type, 1 = Configure RAID properties, 2 = Creating RAID set, 3 = Finished
    property int step: 0
    // 0 = Striped (RAID 0), 1 = Mirrored (RAID 1), 2 = Concatenated (JBOD)
    property int raidType: 0
    property string volumeName: ""
    onVolumeNameChanged: if (nameInput.text !== volumeName) nameInput.text = volumeName
    property string selectedFormat: "APFS"
    property var formatOptions: ["APFS", "APFS (Encrypted)", "ext4", "exFAT", "MS-DOS (FAT32)"]
    property string typeValue: raidType === 0 ? "Striped (RAID 0)" : raidType === 1 ? "Mirrored (RAID 1)" : "Concatenated (JBOD)"
    property string capacityValue: "0 bytes"
    property string selectedChunkSize: "32 KB"
    property var chunkOptions: ["16 KB", "32 KB", "64 KB", "128 KB", "256 KB"]
    property bool autoRebuild: true
    property real createProgress: 0.0
    property string progressStatus: ""
    property string finishedHeading: matchNib ? "Success / Failure Message <DNL>" : "RAID Set Created"
    property string failureReason: ""
    property var onFinish: null

    readonly property color ground: dark ? "#242323" : "#ffffff"
    readonly property color boxFill: dark ? Qt.rgba(0.314, 0.314, 0.314, 0.92) : Qt.rgba(1, 1, 1, 0.88)
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlDisabled: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color radioOffFill: dark ? "#666666" : "#ebebeb"
    readonly property color accentBlue: dark ? "#127eff" : "#0078fa"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color boxBorder: dark ? "#1a1a1a" : "#e6e6e6"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color disabledInk: dark ? "#6d6d6d" : "#c3c3c3"

    function open(capacity, cb) {
        step = 0;
        raidType = 0;
        volumeName = "";
        selectedFormat = formatOptions[0];
        capacityValue = capacity || "0 bytes";
        selectedChunkSize = "32 KB";
        autoRebuild = true;
        onFinish = cb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onFinish = null;
    }

    function submit() {
        const cb = onFinish;
        const cfg = {
            type: raidType,
            typeName: typeValue,
            name: volumeName || "Untitled RAID",
            format: selectedFormat,
            chunkSize: selectedChunkSize,
            autoRebuild: autoRebuild,
        };
        dismiss();
        if (cb)
            cb(cfg);
    }

    implicitWidth: 606
    implicitHeight: 429
    visible: false
    z: 96

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib && !formatPop.menuOpen && !chunkPop.menuOpen
        onActivated: sheet.dismiss()
    }

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        visible: !sheet.matchNib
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
        width: 606
        height: 429
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(0, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#383636" : "#e8e8e8")
        clip: true

        // Hand-drawn stylized stacked aluminum RAID enclosures on the left (behind translucent content box)
        Canvas {
            anchors.left: parent.left
            y: 38; width: 215; height: 342
            transform: Scale { origin.x: 107.5; xScale: Theme.isRtl ? -1 : 1 }
            property bool dark: sheet.dark
            onDarkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                // Bottom enclosure edge
                ctx.fillStyle = dark ? "#5c5c60" : "#cbccd0";
                ctx.beginPath();
                ctx.roundedRect(-14, 290, 222, 46, 10, 10);
                ctx.fill();
                // Bottom enclosure grille vents
                ctx.fillStyle = dark ? "#2a2a2d" : "#8c8d92";
                for (let vx = 60; vx < 104; vx += 6) {
                    ctx.fillRect(vx, 298, 3, 30);
                }
                // Upper enclosure bevel + top aluminum slab
                ctx.fillStyle = dark ? "#4a4a4e" : "#bfc0c5";
                ctx.beginPath();
                ctx.roundedRect(-14, 232, 222, 52, 10, 10);
                ctx.fill();
                ctx.fillStyle = dark ? "#2a2a2d" : "#8c8d92";
                for (let vx = 60; vx < 104; vx += 6) {
                    ctx.fillRect(vx, 240, 3, 30);
                }
                const g = ctx.createLinearGradient(0, 0, 210, 240);
                g.addColorStop(0, dark ? "#8e8f8f" : "#ececed");
                g.addColorStop(1, dark ? "#848585" : "#f5f5f5");
                ctx.fillStyle = g;
                ctx.beginPath();
                ctx.roundedRect(-14, 2, 208, 238, 12, 12);
                ctx.fill();
            }
        }

        // Bold step heading (NSTextField x=99 + 2pt inset = 101)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 101
            y: 20.5
            height: 16
            horizontalAlignment: Text.AlignLeft
            text: sheet.step === 0 ? qsTr("Select RAID type")
                : sheet.step === 1 ? qsTr("Configure RAID properties")
                : sheet.step === 2 ? qsTr("Creating RAID set")
                : qsTr("RAID Assistant")
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
        }

        // Content box (NSBox x=101, y=44, w=485, h=321)
        Rectangle {
            id: boxFrame
            anchors.left: parent.left
            anchors.leftMargin: 101
            y: 44
            width: 485
            height: 321
            color: sheet.matchNib ? "#ffffff" : sheet.boxFill
            border.width: 1
            border.color: sheet.boxBorder
            clip: true

            // Step 0: SUChooseRAIDTypeController (485×321 pt)
            Rectangle {
                id: choosePane
                anchors.left: parent.left
                anchors.leftMargin: 1
                y: 1
                width: 483
                height: 319
                color: "transparent"
                visible: !sheet.matchNib && sheet.step === 0

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    y: 20.5
                    width: 418
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Select the type of RAID you would like to create using Disk Utility. Different RAID types can provide different levels of data protection or performance.")
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.letterSpacing: Theme.trackingFor(13, text)
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                    lineHeight: 16
                    lineHeightMode: Text.FixedHeight
                    wrapMode: Text.WordWrap
                }

                Repeater {
                    model: [
                        {
                            idx: 0,
                            y: 88,
                            title: qsTr("Striped (RAID 0)"),
                            desc: qsTr("Splits data evenly across two or more disks, without parity of information, with speed as the intended goal."),
                        },
                        {
                            idx: 1,
                            y: 156,
                            title: qsTr("Mirrored (RAID 1)"),
                            desc: qsTr("An exact copy of a set of data on two or more disks. This type is useful when read performance or reliability is more important."),
                        },
                        {
                            idx: 2,
                            y: 224,
                            title: qsTr("Concatenated (JBOD)"),
                            desc: qsTr("Concatenated disks is not a RAID, it is a group of disks connected together for the purpose of creating a larger disk."),
                        },
                    ]
                    Item {
                        required property var modelData
                        anchors.left: parent.left
                        anchors.leftMargin: 60
                        y: modelData.y
                        width: 400
                        height: 60

                        // 16×16 radio circle
                        Rectangle {
                            anchors.left: parent.left
                            y: 0
                            width: 16
                            height: 16
                            radius: 8
                            color: sheet.raidType === modelData.idx ? sheet.accentBlue : sheet.radioOffFill

                            Rectangle {
                                visible: sheet.raidType === modelData.idx
                                anchors.centerIn: parent
                                width: 5
                                height: 5
                                radius: 2.5
                                color: "#ffffff"
                            }
                        }

                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 22
                            y: 0.5
                            height: 16
                            horizontalAlignment: Text.AlignLeft
                            text: modelData.title
                            color: sheet.btnInk
                            font.family: Theme.uiFont
                            font.pixelSize: 13
                            font.letterSpacing: Theme.trackingFor(13, text)
                            font.variableAxes: ({ "opsz": 13 })
                            renderType: Text.NativeRendering
                            font.weight: Font.Bold
                            verticalAlignment: Text.AlignVCenter
                        }

                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 20
                            y: 20.5
                            width: 365
                            horizontalAlignment: Text.AlignLeft
                            text: modelData.desc
                            color: sheet.labelInk
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            font.letterSpacing: Theme.trackingFor(11, text)
                            font.variableAxes: ({ "opsz": 11 })
                            renderType: Text.NativeRendering
                            lineHeight: 14
                            lineHeightMode: Text.FixedHeight
                            wrapMode: Text.WordWrap
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: sheet.raidType = modelData.idx
                        }
                    }
                }
            }

            // Step 1: SURAIDPropertiesController (485×325 pt)
            Rectangle {
                id: propsPane
                width: 485
                height: 325
                color: "transparent"
                visible: !sheet.matchNib && sheet.step === 1

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    y: 20
                    width: 445
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Choose a name, filesystem format, and chunk (block) size, for the RAID volume.")
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                    lineHeight: 16
                    lineHeightMode: Text.FixedHeight
                    wrapMode: Text.WordWrap
                }

                // Name:
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 73.5
                    y: 82
                    width: 72.5
                    height: 16
                    text: qsTr("Name:")
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                }
                // Tahoe NSTextField outer-rim law: (154-1, 78-1, 256+2, 24+2)
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 153
                    y: 77
                    width: 258
                    height: 26
                    radius: 7
                    color: sheet.fieldFill
                    border.width: 1
                    border.color: sheet.fieldRim

                    TextInput {
                        id: nameInput
                        anchors.fill: parent
                        anchors.leftMargin: 6
                        anchors.rightMargin: 6
                        text: sheet.volumeName
                        onTextChanged: sheet.volumeName = text
                        color: sheet.labelInk
                        selectionColor: Theme.textHighlight
                        selectedTextColor: sheet.labelInk
                        selectByMouse: true
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.variableAxes: ({ "opsz": 13 })
                        renderType: Text.NativeRendering
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onPressed: (mouse) => { mouse.accepted = true; raidNameMenu.open(); }
                        }
                        Platform.Menu {
                            id: raidNameMenu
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

                // Format:
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 73.5
                    y: 114
                    width: 72.5
                    height: 16
                    text: qsTr("Format:")
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                }
                PopupButton {
                    id: formatPop
                    objectName: "duRaidFormatPopup"
                    anchors.left: parent.left
                    anchors.leftMargin: 154
                    y: 110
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

                // Type:
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 73.5
                    y: 142
                    width: 72.5
                    height: 16
                    text: qsTr("Type:")
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 154
                    y: 142
                    width: 256
                    height: 16
                    horizontalAlignment: Text.AlignLeft
                    text: sheet.typeValue
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                    verticalAlignment: Text.AlignVCenter
                }

                // Capacity:
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 72.5
                    y: 166
                    width: 72.5
                    height: 16
                    text: qsTr("Capacity:")
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 154
                    y: 166
                    width: 256
                    height: 16
                    horizontalAlignment: Text.AlignLeft
                    text: sheet.capacityValue
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                    verticalAlignment: Text.AlignVCenter
                }

                // Chunk size:
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 73.5
                    y: 194
                    width: 72.5
                    height: 16
                    text: qsTr("Chunk size:")
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                }
                PopupButton {
                    id: chunkPop
                    objectName: "duRaidChunkPopup"
                    anchors.left: parent.left
                    anchors.leftMargin: 154
                    y: 190
                    width: 74
                    height: 24
                    radius: 6
                    dark: sheet.dark
                    fillColor: sheet.ctrlFill
                    pressedColor: sheet.ctrlPressed
                    inkColor: sheet.btnInk
                    accessibleLabel: qsTr("Chunk size")
                    items: sheet.chunkOptions
                    current: sheet.selectedChunkSize
                    onChosen: (v) => sheet.selectedChunkSize = String(v || sheet.selectedChunkSize)
                }

                // Automatically rebuild checkbox (154, 222, 16×16)
                Item {
                    anchors.left: parent.left
                    anchors.leftMargin: 154
                    y: 222
                    width: 170
                    height: 16

                    Rectangle {
                        anchors.left: parent.left
                        width: 16
                        height: 16
                        radius: 4.5
                        color: sheet.autoRebuild ? sheet.accentBlue : sheet.radioOffFill

                        Canvas {
                            anchors.fill: parent
                            visible: sheet.autoRebuild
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
                        text: qsTr("Automatically rebuild")
                        color: sheet.btnInk
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.variableAxes: ({ "opsz": 13 })
                        renderType: Text.NativeRendering
                        verticalAlignment: Text.AlignVCenter
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: sheet.autoRebuild = !sheet.autoRebuild
                    }
                }

                // Footer note (20, 263, 445)
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    y: 263
                    width: 445
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("For best performance, choose a chunk size that matches the size of the data you're accessing. For example, video processing may access large chunks of data, but a database may access smaller chunks.")
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.variableAxes: ({ "opsz": 11 })
                    renderType: Text.NativeRendering
                    lineHeight: 14
                    lineHeightMode: Text.FixedHeight
                    wrapMode: Text.WordWrap
                }
            }

            // Step 2: SUCreateRAIDProgressController.nib (485×321 pt)
            Rectangle {
                id: progressPane
                width: 485
                height: 321
                color: "transparent"
                visible: sheet.step === 2

                // Progress bar track (20, 156.5, 445×8, r=4, 0.5pt rim)
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    y: 156.5
                    width: 445
                    height: 8
                    radius: 4
                    color: sheet.dark ? "#303030" : "#dedede"
                    border.width: 0.5
                    border.color: sheet.dark ? "#383838" : "#cecece"

                    Rectangle {
                        anchors.left: parent.left
                        y: 0
                        width: Math.max(4, Math.round(445 * Math.max(0, Math.min(1, sheet.createProgress))))
                        height: 8
                        radius: 4
                        color: sheet.activeControls ? sheet.accentBlue : "#aaaaaa"
                    }
                }

                // Status text below progress bar (20, 178.5, 445×16)
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    y: 178.5
                    width: 445
                    height: 16
                    horizontalAlignment: Text.AlignLeft
                    text: sheet.progressStatus
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
            }

            // Step 3: SUFinishedRAIDController.nib (485×321 pt)
            Rectangle {
                id: finishedPane
                width: 485
                height: 321
                color: "transparent"
                visible: sheet.step === 3

                // Status icon (194.5, 67, 96×96 — hidden in nib match mode)
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 67
                    width: 96
                    height: 96
                    radius: 48
                    color: sheet.failureReason === "" ? "#28cd41" : "#ff3b30"
                    visible: !sheet.matchNib

                    Text {
                        anchors.centerIn: parent
                        text: sheet.failureReason === "" ? "✓" : "!"
                        color: "#ffffff"
                        font.family: Theme.uiFont
                        font.pixelSize: 48
                        font.variableAxes: ({ "opsz": 48 })
                        renderType: Text.NativeRendering
                        font.weight: Font.Bold
                    }
                }

                // Centered 18pt bold message (NSTextField x=18, w=449, y_top=321-150=171, h=21)
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 18
                    y: 171
                    width: 449
                    height: 21
                    text: sheet.finishedHeading
                    color: sheet.headingInk
                    font.family: Theme.uiFont
                    font.pixelSize: 18
                    font.variableAxes: ({ "opsz": 18 })
                    renderType: Text.NativeRendering
                    font.weight: Font.Bold
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                // Optional centered 13pt failure reason (18, 200, 449×16)
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 18
                    y: 200
                    width: 449
                    height: 16
                    visible: sheet.failureReason !== ""
                    text: sheet.failureReason
                    textFormat: Text.PlainText
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
            }
        }

        // Bottom Help (?) button (x=20, y=385, w=24, h=24)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 385
            width: 24
            height: 24
            radius: 12
            color: helpArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "?"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 15
                font.variableAxes: ({ "opsz": 15 })
                renderType: Text.NativeRendering
                font.weight: Font.Medium
            }
            MouseArea {
                id: helpArea
                anchors.fill: parent
                onClicked: {}
            }
        }

        // Cancel button (x=101, y=385, w=76.5, h=24)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 101
            y: 385
            width: 76.5
            height: 24
            radius: 6.5
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: 0.5
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Previous button (x=421, y=385, w=76.5, h=24)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 421
            y: 385
            width: 76.5
            height: 24
            radius: 6.5
            color: (!sheet.matchNib && sheet.step === 0) ? sheet.ctrlDisabled : (prevArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill)

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Previous")
                color: (!sheet.matchNib && sheet.step === 0) ? sheet.disabledInk : sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: prevArea
                anchors.fill: parent
                enabled: sheet.step > 0
                onClicked: sheet.step = 0
            }
        }

        // Next / Create button (x=509.5, y=385, w=76.5, h=24)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 509.5
            y: 385
            width: 76.5
            height: 24
            radius: 6.5
            color: sheet.step === 2 ? sheet.ctrlDisabled
                : (sheet.activeControls && !sheet.matchNib) ? (nextArea.pressed ? Theme.accent.pressed : Theme.accent.bg)
                : (nextArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill)

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: sheet.step === 0 ? qsTr("Next") : sheet.step === 1 ? qsTr("Create") : qsTr("Done")
                color: sheet.step === 2 ? sheet.disabledInk
                    : (sheet.activeControls && !sheet.matchNib) ? "#ffffff"
                    : sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                font.weight: (sheet.activeControls && !sheet.matchNib && sheet.step !== 2) ? Font.Medium : Font.Normal
            }
            MouseArea {
                id: nextArea
                anchors.fill: parent
                enabled: sheet.step !== 2
                onClicked: {
                    if (sheet.step === 0)
                        sheet.step = 1;
                    else if (sheet.step === 1)
                        sheet.submit();
                    else
                        sheet.dismiss();
                }
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: formatPop.menuOpen || chunkPop.menuOpen
        target: card
    }
}
