import QtQuick
import QtQuick.Effects
import Ambrosia

// Create Blank Disk Image sheet, pixel-matched to macOS 27.3 Golden Gate Disk Utility's
// Blank Image accessory & footer (431×252 pt, true sRGB Dark & Light).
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
    property string selectedEncryption: "None"
    property var encryptionOptions: ["None", "128-bit AES encryption (recommended)", "256-bit AES encryption (more secure, but slower)"]
    property string selectedPartitions: "GUID Partition Map"
    property var partitionOptions: ["GUID Partition Map", "Apple Partition Map", "No partition map"]
    property string selectedImageFormat: "RAW Image"
    property var imageFormatOptions: ["RAW Image", "sparse disk image", "sparse bundle disk image"]
    property var onSave: null

    readonly property color ground: Theme.dark ? "#2a2726" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#3d3a39" : "#efefef")
        : (Theme.dark ? "#33312f" : "#f6f6f6")
    readonly property color ctrlPressed: Theme.dark ? "#4b4847" : "#dcdcdc"
    readonly property color fieldFill: Theme.dark ? "#191919" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#363332" : "#eeeeee"
    readonly property color sepColor: Theme.dark ? "#484646" : "#e8e8e8"
    readonly property color labelInk: Theme.dark ? "#f0efef" : "#1c1c1c"
    readonly property color btnInk: Theme.dark ? "#ecebeb" : "#1c1c1c"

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
        width: 431
        height: sheet.matchNib ? 187 : 252
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(0, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#434140" : "#e8e8e8"
        clip: true

        // Exact macOS 27.3 Blank Image accessory view (431×187 pt)
        Rectangle {
            id: accessory
            width: 431
            height: 187
            color: sheet.ground

            // Name:
            Text {
                x: 0
                y: 9
                width: 95
                height: 14
                text: "Name:"
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            Rectangle {
                x: 101
                y: 4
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
                x: 0
                y: 36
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
                x: 101
                y: 31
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

            // Format: (y=62 label, y=59 popup)
            Text {
                x: 0
                y: 62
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
                x: 102
                y: 59
                width: 309
                value: sheet.selectedFormat
                onCycle: {
                    const i = sheet.formatOptions.indexOf(sheet.selectedFormat);
                    sheet.selectedFormat = sheet.formatOptions[(i + 1) % sheet.formatOptions.length];
                }
            }

            // 1pt horizontal separator (x=12, y=85.5, w=399, h=1)
            Rectangle {
                x: 12
                y: 85.5
                width: 399
                height: 1
                color: sheet.sepColor
            }

            // Encryption: (y=97 label, y=94 popup)
            Text {
                x: 0
                y: 97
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
                x: 102
                y: 94
                width: 309
                value: sheet.selectedEncryption
                onCycle: {
                    const i = sheet.encryptionOptions.indexOf(sheet.selectedEncryption);
                    sheet.selectedEncryption = sheet.encryptionOptions[(i + 1) % sheet.encryptionOptions.length];
                }
            }

            // Partitions: (y=124 label, y=121 popup)
            Text {
                x: 0
                y: 124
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
                x: 102
                y: 121
                width: 309
                value: sheet.selectedPartitions
                onCycle: {
                    const i = sheet.partitionOptions.indexOf(sheet.selectedPartitions);
                    sheet.selectedPartitions = sheet.partitionOptions[(i + 1) % sheet.partitionOptions.length];
                }
            }

            // Image Format: (y=151 label, y=148 popup)
            Text {
                x: 0
                y: 151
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
                x: 102
                y: 148
                width: 309
                value: sheet.selectedImageFormat
                onCycle: {
                    const i = sheet.imageFormatOptions.indexOf(sheet.selectedImageFormat);
                    sheet.selectedImageFormat = sheet.imageFormatOptions[(i + 1) % sheet.imageFormatOptions.length];
                }
            }
        }

        // Full-width footer divider at y=186.5
        Rectangle {
            visible: !sheet.matchNib
            x: 0
            y: 186.5
            width: parent.width
            height: 1
            color: sheet.sepColor
        }

        // Live action buttons (Cancel / Save) below accessory (x=244.5 & 331.5, y=208, w=79, h=24)
        Rectangle {
            visible: !sheet.matchNib
            x: 244.5
            y: 208
            width: 79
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
            visible: !sheet.matchNib
            x: 331.5
            y: 208
            width: 79
            height: 24
            radius: 6
            color: saveA.pressed ? "#0064d2" : "#007aff"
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
