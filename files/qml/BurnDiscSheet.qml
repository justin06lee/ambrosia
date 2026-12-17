import QtQuick
import QtQuick.Effects
import Ambrosia

// Burn Folder to Disc sheet, pixel-matched to macOS 26 Finder's
// Burn.nib (488×261 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string folderName: "Burn Folder"
    property string headingText: "Are you sure you want to burn the contents of “" + folderName + "” to a disc?"
    property string discName: ""
    property string burnSpeed: "Maximum Possible (8×)"
    property var speedOptions: ["Maximum Possible (8×)", "4×", "2×", "1×"]
    property bool saveBurnFolder: true
    property string burnFolderPath: ""
    property var onBurn: null
    property var onEject: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#333333" : "#c8c8c8"
    readonly property color chkOnFill: activeControls
        ? (Theme.dark ? "#067eff" : "#0078f9")
        : (Theme.dark ? "#3e3e3e" : "#cbcbcb")
    readonly property color chkOffFill: Theme.dark ? "#343434" : "#d5d5d5"
    readonly property color chkMark: activeControls ? "#ffffff" : (Theme.dark ? "#dfdfdf" : "#212121")
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

    function open(name, cb, onEj) {
        folderName = name || "Burn Folder";
        headingText = "Are you sure you want to burn the contents of “" + folderName + "” to a disc?";
        discName = folderName;
        burnSpeed = speedOptions[0];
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

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#66000000" : "#33000000"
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
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Bold 13pt heading (x=98, y=20, w=370)
        Text {
            x: 98; y: 20; width: 370
            text: sheet.headingText
            color: sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
            lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap
        }

        // 11pt body (x=98, y=60, w=370)
        Text {
            x: 98; y: 60; width: 370
            text: "You can use this disc on any Mac or Windows computer. To eject the disc without burning it, click Eject."
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11
            lineHeight: 14; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap
        }

        // Disc Name:
        Text {
            x: 106.5; y: 109; width: 71.5; height: 16
            text: "Disc Name:"; color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        }
        Rectangle {
            x: 185; y: 104; width: 219; height: 26; radius: 7
            color: sheet.fieldFill; border.width: 1; border.color: sheet.fieldRim
            TextInput {
                id: discInput
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                text: sheet.discName; onTextChanged: sheet.discName = text
                color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
                verticalAlignment: TextInput.AlignVCenter; clip: true
            }
        }

        // Burn Speed:
        Text {
            x: 101; y: 143; width: 77; height: 16
            text: "Burn Speed:"; color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        }
        Rectangle {
            x: 186; y: 139; width: 217; height: 24; radius: 6
            color: spdA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                x: 10; width: parent.width - 28; height: parent.height
                text: sheet.burnSpeed; color: sheet.btnInk
                font.family: Theme.uiFont; font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
            }
            Canvas {
                x: parent.width - 17.5; y: 7; width: 8; height: 10
                property color ink: sheet.btnInk
                onInkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d"); c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink; c.lineWidth = 1.3; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(1.2, 3.6); c.lineTo(4.0, 1.0); c.lineTo(6.8, 3.6);
                    c.moveTo(1.2, 6.4); c.lineTo(4.0, 9.0); c.lineTo(6.8, 6.4);
                    c.stroke();
                }
            }
            MouseArea {
                id: spdA; anchors.fill: parent
                onClicked: {
                    const i = sheet.speedOptions.indexOf(sheet.burnSpeed);
                    sheet.burnSpeed = sheet.speedOptions[(i + 1) % sheet.speedOptions.length];
                }
            }
        }

        // Save Burn Folder To: checkbox (x=31, y=177) + field (185, 172, 219, 26)
        Item {
            x: 31; y: 177; width: 150; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4.5
                color: sheet.saveBurnFolder ? sheet.chkOnFill : sheet.chkOffFill
                Canvas {
                    anchors.fill: parent; visible: sheet.saveBurnFolder
                    property color ink: sheet.chkMark
                    onInkChanged: requestPaint(); onVisibleChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d"); c.clearRect(0, 0, width, height);
                        c.strokeStyle = ink; c.lineWidth = 1.7; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.3); c.lineTo(6.8, 11.2); c.lineTo(12.0, 4.8); c.stroke();
                    }
                }
            }
            Text {
                x: 22; y: 0; height: 16; text: "Save Burn Folder To:"
                color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter
            }
            MouseArea { anchors.fill: parent; onClicked: sheet.saveBurnFolder = !sheet.saveBurnFolder }
        }
        Rectangle {
            x: 185; y: 172; width: 219; height: 26; radius: 7
            color: sheet.fieldFill; border.width: 1; border.color: sheet.fieldRim
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                text: sheet.burnFolderPath; onTextChanged: sheet.burnFolderPath = text
                color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
                verticalAlignment: TextInput.AlignVCenter; clip: true
            }
        }

        // Eject (20, 217, 54.5×24)
        Rectangle {
            x: 20; y: 217; width: 54.5; height: 24; radius: 6
            color: ejA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; text: "Eject"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
            MouseArea {
                id: ejA; anchors.fill: parent
                onClicked: { const cb = sheet.onEject; sheet.dismiss(); if (cb) cb(); }
            }
        }

        // Cancel (337.5, 217, 66×24)
        Rectangle {
            x: 337.5; y: 217; width: 66; height: 24; radius: 6
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; text: "Cancel"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // Burn (415.5, 217, 52.5×24)
        Rectangle {
            x: 415.5; y: 217; width: 52.5; height: 24; radius: 6
            color: burnA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; text: "Burn"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
            MouseArea { id: burnA; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    Keys.onEscapePressed: dismiss()
}
