import QtQuick
import QtQuick.Effects
import Ambrosia

// New Image from Folder accessory sheet, pixel-matched to macOS 26 Disk Utility's
// ImageDiskImageAccessory.nib (448×80 pt accessory + modal action footer).
Item {
    id: sheet

    property var window: null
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

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color accentBlue: Theme.dark ? "#067eff" : "#0078f9"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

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

    component SmallPopUp: Rectangle {
        id: pop
        property string value: ""
        property var options: []
        signal picked(string v)

        width: 309
        height: 20
        radius: 5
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
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 17
            y: 4
            width: 12
            height: 12
            property bool dark: Theme.dark
            onDarkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                c.clearRect(0, 0, width, height);
                c.strokeStyle = sheet.btnInk;
                c.lineWidth = 1.25;
                c.lineCap = "round";
                c.lineJoin = "round";
                c.beginPath();
                c.moveTo(3.5, 4.7);
                c.lineTo(6.0, 2.2);
                c.lineTo(8.5, 4.7);
                c.moveTo(3.5, 7.3);
                c.lineTo(6.0, 9.8);
                c.lineTo(8.5, 7.3);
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
        height: sheet.matchNib ? 80 : 124
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Exact ImageDiskImageAccessory.nib view (448×80 pt)
        Rectangle {
            id: accessory
            width: 448
            height: 80
            color: sheet.ground

            // Row 1: Encryption (label x=18, w=97, y=23; popup x=119, y=20, 309×20)
            Text {
                x: 18
                y: 23
                width: 95
                height: 14
                text: "Encryption:"
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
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

            // Row 2: Image Format (label x=18, w=95, y=43; popup x=119, y=44, 309×20)
            Text {
                x: 18
                y: 43
                width: 95
                height: 14
                text: "Image Format:"
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }

            SmallPopUp {
                x: 119
                y: 44
                value: sheet.matchNib ? "Do not localize--set at runtime" : sheet.selectedImageFormat
                options: sheet.imageFormatOptions
                onPicked: v => sheet.selectedImageFormat = v
            }
        }

        // Modal action buttons when presented as a standalone sheet
        Item {
            y: 80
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

            Rectangle {
                x: 370
                y: 6
                width: 58
                height: 24
                radius: 6
                color: saveArea.pressed ? Qt.darker(sheet.accentBlue, 1.12) : sheet.accentBlue

                Text {
                    anchors.centerIn: parent
                    text: "Save"
                    color: "#ffffff"
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: Font.Medium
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
}
