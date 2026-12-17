import QtQuick
import QtQuick.Effects
import Ambrosia

// Create Blank Disk Image sheet, pixel-matched to macOS 26 Disk Utility's
// CreateDiskImageAccessory.nib (448×202 pt accessory + modal action footer).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    property alias accessoryItem: accessory

    property string imageName: "Untitled"
    property string sizeText: "100 MB"
    property string selectedFormat: "APFS"
    property var formatOptions: ["APFS", "ext4", "exFAT", "MS-DOS (FAT32)"]
    property string selectedEncryption: "none"
    property var encryptionOptions: ["none", "128-bit AES encryption (recommended)", "256-bit AES encryption (more secure, but slower)"]
    property string selectedPartitions: "Single partition - GUID Partition Map"
    property var partitionOptions: ["Single partition - GUID Partition Map", "Single partition - Apple Partition Map", "Hard disk"]
    property string selectedImageFormat: "read/write disk image"
    property var imageFormatOptions: ["read/write disk image", "sparse disk image", "sparse bundle disk image"]
    property var onSave: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#333333" : "#c8c8c8"
    readonly property color sepColor: Theme.dark ? "#393939" : "#d4d4d4"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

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
        width: 448
        height: sheet.matchNib ? 202 : 244
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Exact CreateDiskImageAccessory.nib view (448×202 pt)
        Rectangle {
            id: accessory
            width: 448
            height: 202
            color: sheet.ground

            // Name:
            Text {
                x: 18
                y: 24
                width: 95
                height: 14
                text: "Name:"
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            // Small NSTextField outer-rim law: (119-1, 20-1, 309+2, 22+2)
            Rectangle {
                x: 118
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
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6
                    text: sheet.imageName
                    onTextChanged: sheet.imageName = text
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                }
            }

            // Size:
            Text {
                x: 18
                y: 50
                width: 95
                height: 14
                text: "Size:"
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            Rectangle {
                visible: !sheet.matchNib
                x: 118
                y: 46
                width: 311
                height: 24
                radius: 6
                color: sheet.fieldFill
                border.width: 1
                border.color: sheet.fieldRim

                TextInput {
                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6
                    text: sheet.sizeText
                    onTextChanged: sheet.sizeText = text
                    color: sheet.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                }
            }

            // Format: (y=77 label, y=74 popup)
            Text {
                x: 18
                y: 77
                width: 95
                height: 14
                text: "Format:"
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            SmallPopup {
                x: 119
                y: 74
                width: 309
                value: sheet.selectedFormat
                onCycle: {
                    const i = sheet.formatOptions.indexOf(sheet.selectedFormat);
                    sheet.selectedFormat = sheet.formatOptions[(i + 1) % sheet.formatOptions.length];
                }
            }

            // 1pt horizontal separator (x=20, y=100.5, w=408, h=1)
            Rectangle {
                x: 20
                y: 100.5
                width: 408
                height: 1
                color: sheet.sepColor
            }

            // Encryption: (y=112 label, y=109 popup)
            Text {
                x: 18
                y: 112
                width: 95
                height: 14
                text: "Encryption:"
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            SmallPopup {
                x: 119
                y: 109
                width: 309
                value: sheet.selectedEncryption
                onCycle: {
                    const i = sheet.encryptionOptions.indexOf(sheet.selectedEncryption);
                    sheet.selectedEncryption = sheet.encryptionOptions[(i + 1) % sheet.encryptionOptions.length];
                }
            }

            // Partitions: (y=139 label, y=136 popup)
            Text {
                x: 18
                y: 139
                width: 95
                height: 14
                text: "Partitions:"
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            SmallPopup {
                x: 119
                y: 136
                width: 309
                value: sheet.selectedPartitions
                onCycle: {
                    const i = sheet.partitionOptions.indexOf(sheet.selectedPartitions);
                    sheet.selectedPartitions = sheet.partitionOptions[(i + 1) % sheet.partitionOptions.length];
                }
            }

            // Image Format: (y=166 label, y=163 popup)
            Text {
                x: 18
                y: 166
                width: 95
                height: 14
                text: "Image Format:"
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            SmallPopup {
                x: 119
                y: 163
                width: 309
                value: sheet.selectedImageFormat
                onCycle: {
                    const i = sheet.imageFormatOptions.indexOf(sheet.selectedImageFormat);
                    sheet.selectedImageFormat = sheet.imageFormatOptions[(i + 1) % sheet.imageFormatOptions.length];
                }
            }
        }

        // Live action buttons (Cancel / Save) below accessory
        Row {
            visible: !sheet.matchNib
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 16
            spacing: 12

            Rectangle {
                width: 72
                height: 24
                radius: 6
                color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
                Text {
                    anchors.centerIn: parent
                    text: "Cancel"
                    color: sheet.btnInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                }
                MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
            }

            Rectangle {
                width: 72
                height: 24
                radius: 6
                color: saveA.pressed ? "#0064d2" : (Theme.dark ? "#067eff" : "#0078f9")
                Text {
                    anchors.centerIn: parent
                    text: "Save"
                    color: "#ffffff"
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: Font.Medium
                }
                MouseArea { id: saveA; anchors.fill: parent; onClicked: sheet.submit() }
            }
        }
    }

    component SmallPopup: Rectangle {
        id: pop
        property string value: ""
        signal cycle()
        height: 20
        radius: 5
        color: area.pressed ? sheet.ctrlPressed : sheet.ctrlFill

        Text {
            x: 10
            width: parent.width - 26
            height: parent.height
            text: pop.value
            color: sheet.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 14.5
            y: 5.5
            width: 6
            height: 9
            property color ink: sheet.btnInk
            onInkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                c.clearRect(0, 0, width, height);
                c.strokeStyle = ink;
                c.lineWidth = 1.15;
                c.lineCap = "round";
                c.lineJoin = "round";
                c.beginPath();
                c.moveTo(0.8, 3.2);
                c.lineTo(3.0, 0.9);
                c.lineTo(5.2, 3.2);
                c.moveTo(0.8, 5.8);
                c.lineTo(3.0, 8.1);
                c.lineTo(5.2, 5.8);
                c.stroke();
            }
        }

        MouseArea {
            id: area
            anchors.fill: parent
            onClicked: pop.cycle()
        }
    }

    Keys.onEscapePressed: dismiss()
}
