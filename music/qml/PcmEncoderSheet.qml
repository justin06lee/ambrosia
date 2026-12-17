import QtQuick
import QtQuick.Effects
import Ambrosia

// AIFF/WAV (PCM) Encoder Settings sheet, pixel-matched to macOS 26 Music's
// PCMEncoderConfig.nib (384×186 pt).
Item {
    id: sheet

    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string sampleRate: "Auto"
    property var sampleRateOptions: ["Auto", "44.100 kHz", "48.000 kHz"]
    property string sampleSize: "Auto"
    property var sampleSizeOptions: ["Auto", "8-bit", "16-bit"]
    property string channels: "Auto"
    property var channelOptions: ["Auto", "Mono", "Stereo"]
    property var onSave: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

    function resetDefaults() {
        sampleRate = "Auto";
        sampleSize = "Auto";
        channels = "Auto";
    }

    function open(cb) {
        onSave = cb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onSave = null;
    }

    visible: false
    anchors.fill: parent
    z: 98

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
        width: 384
        height: 186
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Sample Rate:
        Text { x: 32; y: 24; width: 139; height: 16; text: "Sample Rate:"; color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
        PopBtn { x: 176; y: 20; width: 118.5; value: sheet.sampleRate; onCycle: sheet.sampleRate = sheet.sampleRateOptions[(sheet.sampleRateOptions.indexOf(sheet.sampleRate) + 1) % sheet.sampleRateOptions.length] }

        // Sample Size:
        Text { x: 31; y: 64; width: 140; height: 16; text: "Sample Size:"; color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
        PopBtn { x: 176; y: 60; width: 118.5; value: sheet.sampleSize; onCycle: sheet.sampleSize = sheet.sampleSizeOptions[(sheet.sampleSizeOptions.indexOf(sheet.sampleSize) + 1) % sheet.sampleSizeOptions.length] }

        // Channels:
        Text { x: 35; y: 105; width: 136; height: 16; text: "Channels:"; color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
        PopBtn { x: 176; y: 101; width: 118.5; value: sheet.channels; onCycle: sheet.channels = sheet.channelOptions[(sheet.channelOptions.indexOf(sheet.channels) + 1) % sheet.channelOptions.length] }

        // Bottom buttons
        Rectangle {
            x: 20; y: 144; width: 121.5; height: 24; radius: 6
            color: defA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; text: "Default Settings"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
            MouseArea { id: defA; anchors.fill: parent; onClicked: sheet.resetDefaults() }
        }
        Rectangle {
            x: 224; y: 144; width: 66; height: 24; radius: 6
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; text: "Cancel"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }
        Rectangle {
            x: 298; y: 144; width: 66; height: 24; radius: 6
            color: okA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; text: "OK"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
            MouseArea {
                id: okA; anchors.fill: parent
                onClicked: {
                    const cb = sheet.onSave;
                    const cfg = { sampleRate: sheet.sampleRate, sampleSize: sheet.sampleSize, channels: sheet.channels };
                    sheet.dismiss();
                    if (cb) cb(cfg);
                }
            }
        }
    }

    component PopBtn: Rectangle {
        id: pop
        property string value: ""
        signal cycle()
        height: 24; radius: 6
        color: pa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
        Text { x: 10; width: parent.width - 28; height: parent.height; text: pop.value; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }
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
        MouseArea { id: pa; anchors.fill: parent; onClicked: pop.cycle() }
    }

    Keys.onEscapePressed: dismiss()
}
