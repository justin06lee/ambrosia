import QtQuick
import QtQuick.Effects
import Ambrosia

// New Image from Folder accessory sheet, pixel-matched to macOS 27.3 Disk Utility's
// ImageDiskImageAccessory.nib (448×88 pt accessory + modal action footer, true sRGB).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    property alias accessoryItem: accessory

    property string folderPath: ""
    property string selectedEncryption: "none"
    property var encryptionOptions: [
        "none",
        "128-bit AES encryption (recommended)",
        "256-bit AES encryption (more secure, but slower)"
    ]
    property string selectedImageFormat: "read-only"
    property var imageFormatOptions: [
        "read-only",
        "compressed",
        "read/write",
        "DVD/CD master"
    ]
    property var onSave: null

    readonly property color ground: dark ? "#272727" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3e3e3e" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4c4c4c" : "#dcdcdc"
    readonly property color accentBlue: Theme.accent.bg
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(path, cb) {
        folderPath = path || "";
        selectedEncryption = encryptionOptions[0];
        selectedImageFormat = imageFormatOptions[0];
        onSave = cb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onSave = null;
    }

    function submit() {
        const cb = onSave;
        const cfg = {
            folder: folderPath,
            encryption: selectedEncryption,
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

    component SmallPopUp: Rectangle {
        id: pop
        property string value: ""
        property var options: []
        signal picked(string v)

        width: 309
        height: 20
        radius: 6
        color: popArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

        Text {
            x: 10
            y: 0
            width: parent.width - 28
            height: parent.height
            text: pop.value
            color: sheet.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 17
            y: 4
            width: 12
            height: 12
            property bool dark: sheet.dark
            onDarkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.strokeStyle = sheet.btnInk;
                c.lineWidth = 1.25;
                c.lineCap = "round";
                c.lineJoin = "round";
                c.beginPath();
                c.moveTo(3.6, 4.9);
                c.lineTo(6.0, 2.5);
                c.lineTo(8.4, 4.9);
                c.moveTo(3.6, 7.1);
                c.lineTo(6.0, 9.5);
                c.lineTo(8.4, 7.1);
                c.stroke();
            }
        }

        MouseArea {
            id: popArea
            anchors.fill: parent
            onClicked: {
                if (!pop.options || pop.options.length === 0)
                    return;
                const idx = pop.options.indexOf(pop.value);
                pop.picked(pop.options[(idx + 1) % pop.options.length]);
            }
        }
    }

    Rectangle {
        id: card
        width: 448
        height: sheet.matchNib ? 88 : 132
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3e3e3e" : "#e0e0e0"
        clip: true

        // Exact macOS 27.3 ImageDiskImageAccessory.nib view (448×88 pt)
        Rectangle {
            id: accessory
            width: 448
            height: 88
            color: sheet.ground

            // Row 1: Encryption (label x=18, w=95, y=23; popup x=119, y=20, 309×20)
            Text {
                x: 18
                y: 23
                width: 95
                height: 14
                text: "Encryption:"
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }

            SmallPopUp {
                x: 119
                y: 20
                value: sheet.matchNib ? "Do not localize--set at runtime" : sheet.selectedEncryption
                options: sheet.encryptionOptions
                onPicked: v => sheet.selectedEncryption = v
            }

            // Row 2: Image Format (label x=18, w=95, y=51; popup x=119, y=48, 309×20)
            Text {
                x: 18
                y: 51
                width: 95
                height: 14
                text: "Image Format:"
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }

            SmallPopUp {
                x: 119
                y: 48
                value: sheet.matchNib ? "Do not localize--set at runtime" : sheet.selectedImageFormat
                options: sheet.imageFormatOptions
                onPicked: v => sheet.selectedImageFormat = v
            }
        }

        // Modal action buttons when presented as a standalone sheet
        Item {
            y: 88
            width: 448
            height: 44
            visible: !sheet.matchNib

            Rectangle {
                x: 294
                y: 6
                width: 66
                height: 24
                radius: 6
                color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

                Text {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 0.5
                    text: "Cancel"
                    color: sheet.btnInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: Font.Normal
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: cancelArea
                    anchors.fill: parent
                    onClicked: sheet.dismiss()
                }
            }

            Rectangle {
                x: 370
                y: 6
                width: 58
                height: 24
                radius: 6
                color: saveArea.pressed ? Qt.darker(sheet.accentBlue, 1.12) : sheet.accentBlue

                Text {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 0.5
                    text: "Save"
                    color: "#ffffff"
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: saveArea
                    anchors.fill: parent
                    onClicked: sheet.submit()
                }
            }
        }
    }

    Keys.onEscapePressed: dismiss()
    Keys.onReturnPressed: submit()
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
