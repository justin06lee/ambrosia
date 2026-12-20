import QtQuick
import QtQuick.Effects
import Ambrosia

// APFS Volume Size Options sub-sheet, pixel-matched to macOS 27.3 Golden Gate
// Disk Utility (342×240 pt).
Item {
    id: sheet

    property bool activeControls: true
    property bool showFocusRing: false
    property alias cardItem: card

    property string reserveSize: ""
    property string reserveUnit: "MB"
    property string quotaSize: ""
    property string quotaUnit: "MB"
    property var unitOptions: ["KB", "MB", "GB", "TB"]
    property var onDone: null

    readonly property color ground: Theme.dark ? "#2c2a28" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#3f3d3b" : "#efefef")
        : (Theme.dark ? "#343231" : "#ebebeb")
    readonly property color ctrlPressed: Theme.dark ? "#4c4948" : "#dcdcdc"
    readonly property color fieldFill: Theme.dark ? "#191919" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#3c3a39" : "#eeeeee"
    readonly property color focusRing: Theme.dark ? "#296e9c" : "#97b7fb"
    readonly property color focusInnerRim: Theme.dark ? "#3073a1" : "#8daef2"
    readonly property color placeholderInk: Theme.dark ? "#a1a1a1" : "#8b8b8b"
    readonly property color primaryFill: activeControls ? "#007aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: Theme.dark ? "#e2e2e2" : "#2c2c2c"
    readonly property color labelInk: Theme.dark ? "#e2e2e2" : "#2c2c2c"
    readonly property color btnInk: Theme.dark ? "#e4e4e4" : "#282828"

    function open(r, ru, q, qu, cb) {
        reserveSize = r || "";
        reserveUnit = ru || "MB";
        quotaSize = q || "";
        quotaUnit = qu || "MB";
        onDone = cb || null;
        visible = true;
        reserveInput.forceActiveFocus();
    }

    function accept() {
        const cb = onDone;
        visible = false;
        onDone = null;
        if (cb) cb(reserveSize.trim(), reserveUnit, quotaSize.trim(), quotaUnit);
    }

    anchors.fill: parent
    visible: false
    z: 50

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.accept()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 342
        height: 240
        radius: 16
        color: sheet.ground
        border.width: Theme.dark ? 1 : 0
        border.color: "#464342"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Title ("Size Options", 20, 20, 302×16 pt, 13pt Bold).
        Text {
            x: 20
            y: 20
            width: 302
            height: 16
            text: "Size Options"
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            color: sheet.headingInk
            verticalAlignment: Text.AlignVCenter
        }

        // Description (20, 44, 302×56 pt, 11pt Regular).
        Text {
            x: 20
            y: 44
            width: 312
            text: "APFS volumes share storage space within their container. The optional reserve size ensures that amount of storage will remain available for this volume. The optional quota size limits how much storage this volume can allocate."
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.labelInk
        }

        // Reserve Size: row (y = 120).
        Text {
            x: 52.5
            y: 124
            width: 85.5
            height: 16
            text: "Reserve Size:"
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: sheet.labelInk
        }

        Item {
            x: 146
            y: 120
            width: 64
            height: 24

            Rectangle {
                visible: reserveInput.activeFocus || sheet.showFocusRing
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
                border.color: (reserveInput.activeFocus || sheet.showFocusRing) ? sheet.focusInnerRim : sheet.fieldRim

                Text {
                    x: 7
                    y: 0
                    width: parent.width - 14
                    height: parent.height
                    visible: reserveInput.text === ""
                    text: "None"
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: sheet.placeholderInk
                    verticalAlignment: Text.AlignVCenter
                }

                TextInput {
                    id: reserveInput
                    anchors.fill: parent
                    anchors.leftMargin: 7
                    anchors.rightMargin: 7
                    verticalAlignment: TextInput.AlignVCenter
                    text: sheet.reserveSize
                    onTextEdited: sheet.reserveSize = text
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: sheet.labelInk
                    selectionColor: Theme.dark ? "#3f638b" : "#b3d7ff"
                    selectedTextColor: Theme.dark ? "#ffffff" : "#000000"
                    cursorVisible: activeFocus && !sheet.showFocusRing && selectedText.length === 0
                    clip: true
                    Keys.onReturnPressed: sheet.accept()
                }
            }
        }

        Rectangle {
            x: 218
            y: 120
            width: 67.5
            height: 24
            radius: 6
            color: resUnitArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                x: 12
                y: 0
                width: parent.width - 28
                height: parent.height
                text: sheet.reserveUnit
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.btnInk
                verticalAlignment: Text.AlignVCenter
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
                id: resUnitArea
                anchors.fill: parent
                onClicked: {
                    const i = sheet.unitOptions.indexOf(sheet.reserveUnit);
                    sheet.reserveUnit = sheet.unitOptions[(i + 1) % sheet.unitOptions.length];
                }
            }
        }

        // Quota Size: row (y = 152).
        Text {
            x: 52.5
            y: 156
            width: 85.5
            height: 16
            text: "Quota Size:"
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: sheet.labelInk
        }

        Item {
            x: 146
            y: 152
            width: 64
            height: 24

            Rectangle {
                visible: quotaInput.activeFocus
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
                border.color: quotaInput.activeFocus ? sheet.focusInnerRim : sheet.fieldRim

                Text {
                    x: 7
                    y: 0
                    width: parent.width - 14
                    height: parent.height
                    visible: quotaInput.text === ""
                    text: "None"
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: sheet.placeholderInk
                    verticalAlignment: Text.AlignVCenter
                }

                TextInput {
                    id: quotaInput
                    anchors.fill: parent
                    anchors.leftMargin: 7
                    anchors.rightMargin: 7
                    verticalAlignment: TextInput.AlignVCenter
                    text: sheet.quotaSize
                    onTextEdited: sheet.quotaSize = text
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: sheet.labelInk
                    selectionColor: Theme.dark ? "#3f638b" : "#b3d7ff"
                    selectedTextColor: Theme.dark ? "#ffffff" : "#000000"
                    cursorVisible: activeFocus && selectedText.length === 0
                    clip: true
                    Keys.onReturnPressed: sheet.accept()
                }
            }
        }

        Rectangle {
            x: 218
            y: 152
            width: 67.5
            height: 24
            radius: 6
            color: quoUnitArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                x: 12
                y: 0
                width: parent.width - 28
                height: parent.height
                text: sheet.quotaUnit
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.btnInk
                verticalAlignment: Text.AlignVCenter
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
                id: quoUnitArea
                anchors.fill: parent
                onClicked: {
                    const i = sheet.unitOptions.indexOf(sheet.quotaUnit);
                    sheet.quotaUnit = sheet.unitOptions[(i + 1) % sheet.unitOptions.length];
                }
            }
        }

        // OK primary button (252, 196, 70×24 pt, radius 6).
        Rectangle {
            x: 252
            y: 196
            width: 70
            height: 24
            radius: 6
            color: okArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                text: "OK"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.primaryInk
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.accept()
            }
        }
    }

    Keys.onEscapePressed: sheet.accept()
}
