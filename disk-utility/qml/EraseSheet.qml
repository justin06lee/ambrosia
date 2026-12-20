import QtQuick
import QtQuick.Effects
import Ambrosia

// Erase Disk / Volume sheet, pixel-matched to macOS 27.3 Golden Gate Disk Utility
// (485×226 pt volume mode, 485×256 pt whole-disk mode with Scheme + Security Options).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool showIcon: true
    property string diskKind: "image"
    property alias cardItem: card

    property string diskName: "Disk"
    property string headingText: "Erase “" + diskName + "”?"
    property string bodyText: "Data on “" + diskName + "” will be deleted, but may still be accessible with recovery tools. Keep the device connected until the erase completes. You can’t undo this action."
    property string volumeName: ""
    property string selectedFormat: ""
    property var formatOptions: ["APFS", "APFS (Encrypted)", "ext4", "exFAT", "MS-DOS (FAT32)"]
    property string selectedScheme: ""
    property var schemeOptions: ["GUID Partition Map", "Master Boot Record"]
    property bool showScheme: true
    property bool showFocusRing: false
    property int securityLevel: 0
    property var onErase: null

    readonly property color ground: Theme.dark ? "#2b2827" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#3e3b3a" : "#efefef")
        : (Theme.dark ? "#343231" : "#ebebeb")
    readonly property color ctrlPressed: Theme.dark ? "#4c4948" : "#dcdcdc"
    readonly property color fieldFill: Theme.dark ? "#191919" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#363332" : "#eeeeee"
    readonly property color focusRing: Theme.dark ? "#286d9c" : "#97b7fb"
    readonly property color focusInnerRim: Theme.dark ? "#2f72a1" : "#8daef2"
    readonly property color selectionFill: Theme.dark ? "#3f638b" : "#b3d7ff"
    readonly property color selectionInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color headingInk: Theme.dark ? "#e2e2e1" : "#2c2c2c"
    readonly property color labelInk: Theme.dark ? "#e2e2e1" : "#2c2c2c"
    readonly property color btnInk: Theme.dark ? "#e4e4e4" : "#282828"

    function open(name, wholeDisk, formats, initialFmt, cb) {
        diskName = name || "Disk";
        headingText = "Erase “" + diskName + "”?";
        bodyText = "Data on “" + diskName + "” will be deleted, but may still be accessible with recovery tools. Keep the device connected until the erase completes. You can’t undo this action.";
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
        height: sheet.showScheme ? 256 : 226
        radius: 16
        color: sheet.ground
        border.width: Theme.dark ? 1 : 0
        border.color: "#454241"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        DiskIcon {
            visible: sheet.showIcon
            x: 20
            y: 20
            kind: sheet.diskKind
        }

        // Heading ("Erase “Disk”?", 92, 20, 375×16 pt, 13pt Bold).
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

        // Warning paragraph (92, 44, 375 pt, 11pt Regular).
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
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.labelInk
        }

        // Name: row (y = 106).
        Text {
            x: 78
            y: 110
            width: 58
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

        Item {
            x: 145
            y: 106
            width: 256
            height: 24

            // macOS 27.3 2 pt outer focus ring around 1 pt inner focus rim
            Rectangle {
                visible: nameInput.activeFocus || sheet.showFocusRing
                anchors.fill: parent
                anchors.margins: -3
                radius: 9
                color: "transparent"
                border.width: 2
                border.color: sheet.focusRing
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: -1
                radius: 7
                color: sheet.fieldFill
                border.width: 1
                border.color: (nameInput.activeFocus || sheet.showFocusRing) ? sheet.focusInnerRim : sheet.fieldRim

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
                    selectionColor: sheet.selectionFill
                    selectedTextColor: sheet.selectionInk
                    cursorVisible: activeFocus && selectedText.length === 0
                    clip: true
                    Keys.onReturnPressed: sheet.submit()
                    Keys.onEscapePressed: sheet.dismiss()
                }
            }
        }

        // Format: row (y = 138).
        Text {
            x: 78
            y: 142
            width: 58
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
            y: 138
            width: 256
            height: 24
            radius: 6
            color: fmtArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                x: 13
                y: 0
                width: parent.width - 33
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

        // Scheme: row (y = 170).
        Text {
            visible: sheet.showScheme
            x: 78
            y: 174
            width: 58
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
            y: 170
            width: 256
            height: 24
            radius: 6
            color: schArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                x: 13
                y: 0
                width: parent.width - 33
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

        // Security Options... button (whole-disk mode only: 20, 212, 136.5×24 pt, radius 6).
        Rectangle {
            visible: sheet.showScheme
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

        // Cancel button (313, 182/212, 70×24 pt, radius 6).
        Rectangle {
            x: 313
            y: sheet.showScheme ? 212 : 182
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

        // Erase button (395, 182/212, 70×24 pt, radius 6).
        Rectangle {
            x: 395
            y: sheet.showScheme ? 212 : 182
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
