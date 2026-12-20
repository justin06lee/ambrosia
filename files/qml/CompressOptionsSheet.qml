import QtQuick
import QtQuick.Effects
import Ambrosia

// Compress with Options sheet, pixel-matched to macOS 27.3 Finder's
// CompressWithOptions.nib (454×100 pt).
Item {
    id: sheet

    property var finder: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool encryptEnabled: true
    property alias cardItem: card

    property string selectedFormat: "Zip archive"
    property var formatOptions: ["Zip archive", "Apple Archive", "CPIO archive", "CPGZ archive"]
    property bool encryptArchive: false
    property string checkLabel: "Encrypt with password"
    property var urls: []
    property var onCompress: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4c4b4b" : "#dcdcdc"
    readonly property color checkUnchecked: encryptEnabled ? (dark ? "#403f3f" : "#ebebeb") : (dark ? "#343232" : "#f5f5f5")
    readonly property color checkChecked: activeControls
        ? "#007aff"
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkTick: activeControls
        ? "#ffffff"
        : (dark ? "#e5e5e5" : "#262626")
    readonly property color primaryFill: activeControls ? "#007aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color disInk: dark ? "#6f6e6e" : "#b8b8b8"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(targetUrls, cb) {
        urls = targetUrls || [];
        selectedFormat = "Zip archive";
        encryptArchive = false;
        onCompress = cb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onCompress = null;
    }

    function proceed() {
        if (encryptArchive) {
            passwordSheet.open((pw) => {
                const cb = onCompress;
                const u = urls;
                const f = selectedFormat;
                visible = false;
                onCompress = null;
                if (cb) cb(u, f, pw);
            });
            return;
        }
        const cb = onCompress;
        const u = urls;
        const f = selectedFormat;
        visible = false;
        onCompress = null;
        if (cb) cb(u, f, "");
    }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
        visible: !sheet.matchNib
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
        width: 454
        height: 100
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Compression format: label (20, 24, 129×16 pt, 13pt Regular).
        Text {
            x: 20
            y: 24
            width: 129
            height: 16
            text: "Compression format:"
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: sheet.labelInk
            verticalAlignment: Text.AlignVCenter
        }

        // Format popup ("Zip archive", 155, 20, 279×24 pt, radius 7).
        Rectangle {
            x: 155
            y: 20
            width: 279
            height: 24
            radius: 7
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
                font.weight: Font.Normal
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

        // Encrypt checkbox (20, 62, 16×16 box + label).
        Item {
            x: 20
            y: 62
            width: 220
            height: 16

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 4.5
                color: sheet.encryptArchive ? sheet.checkChecked : sheet.checkUnchecked

                Canvas {
                    anchors.fill: parent
                    visible: sheet.encryptArchive
                    property color ink: sheet.checkTick
                    onInkChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = ink;
                        ctx.lineWidth = 1.8;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(3.8, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8);
                        ctx.stroke();
                    }
                }
            }

            Text {
                x: 22
                y: 0
                height: 16
                text: sheet.checkLabel
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.encryptEnabled ? sheet.labelInk : sheet.disInk
                verticalAlignment: Text.AlignVCenter
            }

            MouseArea {
                anchors.fill: parent
                enabled: sheet.encryptEnabled
                onClicked: sheet.encryptArchive = !sheet.encryptArchive
            }
        }

        // Cancel button (270.5, 56, 66×24 pt, radius 7).
        Rectangle {
            x: 270.5
            y: 56
            width: 66
            height: 24
            radius: 7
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

        // Compress primary button (348.5, 56, 85.5×24 pt, radius 7).
        Rectangle {
            x: 348.5
            y: 56
            width: 85.5
            height: 24
            radius: 7
            color: compArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                text: "Compress"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.primaryInk
            }

            MouseArea {
                id: compArea
                anchors.fill: parent
                onClicked: sheet.proceed()
            }
        }
    }

    CompressPasswordSheet {
        id: passwordSheet
        anchors.fill: parent
        activeControls: sheet.activeControls
    }

    Keys.onEscapePressed: sheet.dismiss()
}
