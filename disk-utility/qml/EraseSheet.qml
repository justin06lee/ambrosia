import QtQuick
import QtQuick.Effects
import Ambrosia

// Erase Disk / Volume sheet, pixel-matched to macOS 26 Disk Utility's
// SUEraseSheetController.nib (485×256 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property alias cardItem: card

    property string diskName: "Disk"
    property string headingText: "Erase \"" + diskName + "\"?"
    property string bodyText: "Erasing “%@” will delete all data stored on it, and cannot be undone. Provide a name and format, and click Erase to proceed."
    property string volumeName: ""
    property string selectedFormat: ""
    property var formatOptions: ["APFS", "APFS (Encrypted)", "ext4", "exFAT", "MS-DOS (FAT32)"]
    property string selectedScheme: ""
    property var schemeOptions: ["GUID Partition Map", "Master Boot Record"]
    property bool showScheme: true
    property int securityLevel: 0
    property var onErase: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#333333" : "#d9d9d9"
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color labelInk: Theme.dark ? "#dddddd" : "#272727"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#242424"

    function open(name, wholeDisk, formats, initialFmt, cb) {
        diskName = name || "Disk";
        headingText = "Erase “" + diskName + "”?";
        bodyText = "Erasing “" + diskName + "” will delete all data stored on it, and cannot be undone. Provide a name and format, and click Erase to proceed.";
        volumeName = name || "Untitled";
        showScheme = !!wholeDisk;
        if (formats && formats.length > 0)
            formatOptions = formats.map(f => typeof f === "string" ? f : f.name);
        selectedFormat = initialFmt || formatOptions[0] || "APFS";
        selectedScheme = schemeOptions[0];
        securityLevel = 0;
        onErase = cb || null;
        visible = true;
        nameInput.forceActiveFocus();
        nameInput.selectAll();
    }

    function dismiss() {
        visible = false;
        onErase = null;
    }

    function submit() {
        const cb = onErase;
        const name = volumeName.trim() || "Untitled";
        const fmt = selectedFormat || "APFS";
        const sch = showScheme ? selectedScheme : "";
        const sec = securityLevel;
        visible = false;
        onErase = null;
        if (cb) cb(name, fmt, sch, sec);
    }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 485
        height: 256
        radius: 16
        color: sheet.ground
        border.width: 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Heading ("Erase \"Disk\"?", 92, 20, 375×16 pt, 13pt Bold).
        Text {
            x: 92
            y: 20
            width: 375
            height: 16
            text: sheet.headingText
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            color: sheet.headingInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Warning paragraph (92, 44, 375×28 pt, 11pt Regular).
        Text {
            x: 92
            y: 44
            width: 375
            text: sheet.bodyText
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.letterSpacing: -0.15
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.labelInk
        }

        // Name: row (y = 104).
        Text {
            x: 78
            y: 108
            width: 59
            height: 16
            text: "Name:"
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: sheet.labelInk
        }

        Rectangle {
            x: 144
            y: 103
            width: 258
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: nameInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: nameInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: sheet.volumeName
                onTextEdited: sheet.volumeName = text
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.labelInk
                selectionColor: "#017aff"
                selectedTextColor: "#ffffff"
                clip: true
                Keys.onReturnPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Format: row (y = 136).
        Text {
            x: 78
            y: 140
            width: 59
            height: 16
            text: "Format:"
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: sheet.labelInk
        }

        Rectangle {
            x: 145
            y: 136
            width: 256
            height: 24
            radius: 6
            color: fmtArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                x: 12
                y: 0
                width: parent.width - 32
                height: parent.height
                text: sheet.selectedFormat
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.btnInk
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }

            Canvas {
                x: parent.width - 18
                y: 6
                width: 10
                height: 12
                property color ink: sheet.btnInk
                onInkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.4;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.0, 4.5); ctx.lineTo(5.0, 1.5); ctx.lineTo(8.0, 4.5);
                    ctx.moveTo(2.0, 7.5); ctx.lineTo(5.0, 10.5); ctx.lineTo(8.0, 7.5);
                    ctx.stroke();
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

        // Scheme: row (y = 168).
        Text {
            visible: sheet.showScheme
            x: 78
            y: 172
            width: 59
            height: 16
            text: "Scheme:"
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: sheet.labelInk
        }

        Rectangle {
            visible: sheet.showScheme
            x: 145
            y: 168
            width: 256
            height: 24
            radius: 6
            color: schArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                x: 12
                y: 0
                width: parent.width - 32
                height: parent.height
                text: sheet.selectedScheme
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.btnInk
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }

            Canvas {
                x: parent.width - 18
                y: 6
                width: 10
                height: 12
                property color ink: sheet.btnInk
                onInkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.4;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.0, 4.5); ctx.lineTo(5.0, 1.5); ctx.lineTo(8.0, 4.5);
                    ctx.moveTo(2.0, 7.5); ctx.lineTo(5.0, 10.5); ctx.lineTo(8.0, 7.5);
                    ctx.stroke();
                }
            }

            MouseArea {
                id: schArea
                anchors.fill: parent
                onClicked: {
                    const i = sheet.schemeOptions.indexOf(sheet.selectedScheme);
                    sheet.selectedScheme = sheet.schemeOptions[(i + 1) % sheet.schemeOptions.length];
                }
            }
        }

        // Security Options... button (20, 212, 136.5×24 pt, radius 6).
        Rectangle {
            x: 20
            y: 212
            width: 136.5
            height: 24
            radius: 6
            color: secArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Security Options..."
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.btnInk
            }

            MouseArea {
                id: secArea
                anchors.fill: parent
                onClicked: securitySheet.open(sheet.securityLevel, (lvl) => { sheet.securityLevel = lvl; })
            }
        }

        // Cancel button (313, 212, 70×24 pt, radius 6).
        Rectangle {
            x: 313
            y: 212
            width: 70
            height: 24
            radius: 6
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.btnInk
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Erase button (395, 212, 70×24 pt, radius 6).
        Rectangle {
            x: 395
            y: 212
            width: 70
            height: 24
            radius: 6
            color: eraseArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Erase"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.btnInk
            }

            MouseArea {
                id: eraseArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    EraseSecurityOptionsSheet {
        id: securitySheet
        anchors.fill: parent
        activeControls: sheet.activeControls
    }

    Keys.onEscapePressed: sheet.dismiss()
}
