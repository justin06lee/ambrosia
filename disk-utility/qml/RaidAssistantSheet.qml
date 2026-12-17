import QtQuick
import QtQuick.Effects
import Ambrosia

// RAID Assistant wizard sheet, pixel-matched to macOS 26 Disk Utility's
// SURAIDAssistantWindowController.nib (606×429 pt),
// SUChooseRAIDTypeController.nib (485×321 pt),
// SURAIDPropertiesController.nib (485×325 pt),
// SUCreateRAIDProgressController.nib (485×321 pt), and
// SUFinishedRAIDController.nib (485×321 pt).
Item {
    id: sheet

    property var window: null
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
    property string selectedFormat: "APFS"
    property var formatOptions: ["APFS", "APFS (Encrypted)", "ext4", "exFAT", "MS-DOS (FAT32)"]
    property string typeValue: raidType === 0 ? "Striped (RAID 0)" : raidType === 1 ? "Mirrored (RAID 1)" : "Concatenated (JBOD)"
    property string capacityValue: "0 bytes"
    property string selectedChunkSize: "32 KB"
    property var chunkOptions: ["16 KB", "32 KB", "64 KB", "128 KB", "256 KB"]
    property bool autoRebuild: true
    property real createProgress: 0.0
    property string progressStatus: ""
    property string finishedHeading: "Success / Failure Message <DNL>"
    property string failureReason: ""
    property var onFinish: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color radioOffFill: Theme.dark ? "#343434" : "#d5d5d5"
    readonly property color accentBlue: Theme.dark ? "#067eff" : "#0078f9"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#333333" : "#c8c8c8"
    readonly property color boxBorder: Theme.dark ? "#1a1a1a" : "#e6e6e6"
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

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

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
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
        width: 606
        height: 429
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Bold step heading (NSTextField x=99 + 2pt inset = 101)
        Text {
            x: 101
            y: 20
            height: 16
            text: sheet.step === 0 ? "Select RAID type"
                : sheet.step === 1 ? "Configure RAID properties"
                : sheet.step === 2 ? "Creating RAID set"
                : "RAID Assistant"
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
        }

        // Content box (NSBox x=101, y=44, w=485, h=321)
        Rectangle {
            id: boxFrame
            x: 101
            y: 44
            width: 485
            height: 321
            color: sheet.matchNib ? "#ffffff" : sheet.ground
            border.width: 1
            border.color: sheet.boxBorder
            clip: true

            // Step 0: SUChooseRAIDTypeController (485×321 pt)
            Rectangle {
                id: choosePane
                width: 485
                height: 321
                color: sheet.ground
                visible: !sheet.matchNib && sheet.step === 0

                Text {
                    x: 20
                    y: 20
                    width: 445
                    text: "Select the type of RAID you would like to create using Disk Utility. Different RAID types can provide different levels of data protection or performance."
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    lineHeight: 16
                    lineHeightMode: Text.FixedHeight
                    wrapMode: Text.WordWrap
                }

                Repeater {
                    model: [
                        {
                            idx: 0,
                            y: 88,
                            title: "Striped (RAID 0)",
                            desc: "Splits data evenly across two or more disks, without parity of information, with speed as the intended goal.",
                        },
                        {
                            idx: 1,
                            y: 156,
                            title: "Mirrored (RAID 1)",
                            desc: "An exact copy of a set of data on two or more disks. This type is useful when read performance or reliability is more important.",
                        },
                        {
                            idx: 2,
                            y: 224,
                            title: "Concatenated (JBOD)",
                            desc: "Concatenated disks is not a RAID, it is a group of disks connected together for the purpose of creating a larger disk.",
                        },
                    ]
                    Item {
                        required property var modelData
                        x: 60
                        y: modelData.y
                        width: 400
                        height: 60

                        // 16×16 radio circle
                        Rectangle {
                            x: 0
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
                            x: 22
                            y: 0
                            height: 16
                            text: modelData.title
                            color: sheet.btnInk
                            font.family: Theme.uiFont
                            font.pixelSize: 13
                            font.weight: Font.Bold
                            verticalAlignment: Text.AlignVCenter
                        }

                        Text {
                            x: 20
                            y: 20
                            width: 365
                            text: modelData.desc
                            color: sheet.labelInk
                            font.family: Theme.uiFont
                            font.pixelSize: 11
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
                color: sheet.ground
                visible: !sheet.matchNib && sheet.step === 1

                Text {
                    x: 20
                    y: 20
                    width: 445
                    text: "Choose a name, filesystem format, and chunk (block) size, for the RAID volume."
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    lineHeight: 16
                    lineHeightMode: Text.FixedHeight
                    wrapMode: Text.WordWrap
                }

                // Name:
                Text {
                    x: 73.5
                    y: 82
                    width: 72.5
                    height: 16
                    text: "Name:"
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                }
                // Tahoe NSTextField outer-rim law: (154-1, 78-1, 256+2, 24+2)
                Rectangle {
                    x: 153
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
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                    }
                }

                // Format:
                Text {
                    x: 73.5
                    y: 114
                    width: 72.5
                    height: 16
                    text: "Format:"
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                }
                Rectangle {
                    id: formatPop
                    x: 154
                    y: 110
                    width: 256
                    height: 24
                    radius: 6
                    color: fmtArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

                    Text {
                        x: 10
                        width: parent.width - 28
                        height: parent.height
                        text: sheet.selectedFormat
                        color: sheet.btnInk
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }
                    Canvas {
                        x: parent.width - 17.5
                        y: 7
                        width: 8
                        height: 10
                        property color ink: sheet.btnInk
                        onInkChanged: requestPaint()
                        onPaint: {
                            const c = getContext("2d");
                            c.clearRect(0, 0, width, height);
                            c.strokeStyle = ink;
                            c.lineWidth = 1.3;
                            c.lineCap = "round";
                            c.lineJoin = "round";
                            c.beginPath();
                            c.moveTo(1.2, 3.6);
                            c.lineTo(4.0, 1.0);
                            c.lineTo(6.8, 3.6);
                            c.moveTo(1.2, 6.4);
                            c.lineTo(4.0, 9.0);
                            c.lineTo(6.8, 6.4);
                            c.stroke();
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

                // Type:
                Text {
                    x: 73.5
                    y: 142
                    width: 72.5
                    height: 16
                    text: "Type:"
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    x: 154
                    y: 142
                    width: 256
                    height: 16
                    text: sheet.typeValue
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    verticalAlignment: Text.AlignVCenter
                }

                // Capacity:
                Text {
                    x: 72.5
                    y: 166
                    width: 72.5
                    height: 16
                    text: "Capacity:"
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    x: 154
                    y: 166
                    width: 256
                    height: 16
                    text: sheet.capacityValue
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    verticalAlignment: Text.AlignVCenter
                }

                // Chunk size:
                Text {
                    x: 73.5
                    y: 194
                    width: 72.5
                    height: 16
                    text: "Chunk size:"
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                }
                Rectangle {
                    id: chunkPop
                    x: 154
                    y: 190
                    width: 74
                    height: 24
                    radius: 6
                    color: chunkArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

                    Text {
                        x: 10
                        width: parent.width - 26
                        height: parent.height
                        text: sheet.selectedChunkSize
                        color: sheet.btnInk
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }
                    Canvas {
                        x: parent.width - 17.5
                        y: 7
                        width: 8
                        height: 10
                        property color ink: sheet.btnInk
                        onInkChanged: requestPaint()
                        onPaint: {
                            const c = getContext("2d");
                            c.clearRect(0, 0, width, height);
                            c.strokeStyle = ink;
                            c.lineWidth = 1.3;
                            c.lineCap = "round";
                            c.lineJoin = "round";
                            c.beginPath();
                            c.moveTo(1.2, 3.6);
                            c.lineTo(4.0, 1.0);
                            c.lineTo(6.8, 3.6);
                            c.moveTo(1.2, 6.4);
                            c.lineTo(4.0, 9.0);
                            c.lineTo(6.8, 6.4);
                            c.stroke();
                        }
                    }
                    MouseArea {
                        id: chunkArea
                        anchors.fill: parent
                        onClicked: {
                            const i = sheet.chunkOptions.indexOf(sheet.selectedChunkSize);
                            sheet.selectedChunkSize = sheet.chunkOptions[(i + 1) % sheet.chunkOptions.length];
                        }
                    }
                }

                // Automatically rebuild checkbox (154, 222, 16×16)
                Item {
                    x: 154
                    y: 222
                    width: 170
                    height: 16

                    Rectangle {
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
                        x: 22
                        y: 0
                        height: 16
                        text: "Automatically rebuild"
                        color: sheet.btnInk
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        verticalAlignment: Text.AlignVCenter
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: sheet.autoRebuild = !sheet.autoRebuild
                    }
                }

                // Footer note (20, 263, 445)
                Text {
                    x: 20
                    y: 263
                    width: 445
                    text: "For best performance, choose a chunk size that matches the size of the data you're accessing. For example, video processing may access large chunks of data, but a database may access smaller chunks."
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 11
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
                color: sheet.ground
                visible: sheet.step === 2

                // Progress bar track (20, 156.5, 445×8, r=4, 0.5pt rim)
                Rectangle {
                    x: 20
                    y: 156.5
                    width: 445
                    height: 8
                    radius: 4
                    color: Theme.dark ? "#303030" : "#dedede"
                    border.width: 0.5
                    border.color: Theme.dark ? "#383838" : "#cecece"

                    Rectangle {
                        x: 0
                        y: 0
                        width: Math.max(4, Math.round(445 * Math.max(0, Math.min(1, sheet.createProgress))))
                        height: 8
                        radius: 4
                        color: sheet.activeControls ? sheet.accentBlue : "#aaaaaa"
                    }
                }

                // Status text below progress bar (20, 178.5, 445×16)
                Text {
                    x: 20
                    y: 178.5
                    width: 445
                    height: 16
                    text: sheet.progressStatus
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
            }

            // Step 3: SUFinishedRAIDController.nib (485×321 pt)
            Rectangle {
                id: finishedPane
                width: 485
                height: 321
                color: sheet.ground
                visible: sheet.step === 3

                // Status icon (194.5, 67, 96×96 — hidden in nib match mode)
                Rectangle {
                    x: 194.5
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
                        font.weight: Font.Bold
                    }
                }

                // Centered 18pt bold message (NSTextField x=18, w=449, y_top=321-150=171, h=21)
                Text {
                    x: 18
                    y: 171
                    width: 449
                    height: 21
                    text: sheet.finishedHeading
                    color: sheet.headingInk
                    font.family: Theme.uiFont
                    font.pixelSize: 18
                    font.weight: Font.Bold
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                // Optional centered 13pt failure reason (18, 200, 449×16)
                Text {
                    x: 18
                    y: 200
                    width: 449
                    height: 16
                    visible: sheet.failureReason !== ""
                    text: sheet.failureReason
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
            }
        }

        // Bottom Help (?) button (x=20, y=385, w=24, h=24)
        Rectangle {
            x: 20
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
                font.pixelSize: 14
                font.weight: Font.Normal
            }
            MouseArea {
                id: helpArea
                anchors.fill: parent
                onClicked: {}
            }
        }

        // Cancel button (x=101, y=385, w=76.5, h=24)
        Rectangle {
            x: 101
            y: 385
            width: 76.5
            height: 24
            radius: 6
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }
            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Previous button (x=421, y=385, w=76.5, h=24)
        Rectangle {
            x: 421
            y: 385
            width: 76.5
            height: 24
            radius: 6
            color: prevArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            opacity: (!sheet.matchNib && sheet.step === 0) ? 0.5 : 1.0

            Text {
                anchors.centerIn: parent
                text: "Previous"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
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
            x: 509.5
            y: 385
            width: 76.5
            height: 24
            radius: 6
            color: nextArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: sheet.step === 0 ? "Next" : sheet.step === 1 ? "Create" : "Done"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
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

    Keys.onEscapePressed: dismiss()
}
