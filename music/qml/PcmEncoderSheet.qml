import QtQuick
import QtQuick.Effects
import Ambrosia

// AIFF/WAV (PCM) Encoder Settings sheet, pixel-matched to macOS 27.3 Music's
// PCMEncoderConfig.nib (384×186 pt).
Item {
    id: sheet

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 384
    implicitHeight: 186

    property string sampleRate: "Auto"
    property var sampleRateOptions: ["Auto", "44.100 kHz", "48.000 kHz"]
    property string sampleSize: "Auto"
    property var sampleSizeOptions: ["Auto", "8-bit", "16-bit"]
    property string channels: "Auto"
    property var channelOptions: ["Auto", "Mono", "Stereo"]
    property var onSave: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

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
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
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

    Rectangle {
        id: card
        width: 384
        height: 186
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Sample Rate:
        Text { x: 32; y: 24.5; width: 139; height: 16; text: "Sample Rate:"; color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { x: 176; y: 20; width: 118.5; value: sheet.sampleRate; onCycle: sheet.sampleRate = sheet.sampleRateOptions[(sheet.sampleRateOptions.indexOf(sheet.sampleRate) + 1) % sheet.sampleRateOptions.length] }

        // Sample Size:
        Text { x: 31; y: 64.5; width: 140; height: 16; text: "Sample Size:"; color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { x: 176; y: 60; width: 118.5; value: sheet.sampleSize; onCycle: sheet.sampleSize = sheet.sampleSizeOptions[(sheet.sampleSizeOptions.indexOf(sheet.sampleSize) + 1) % sheet.sampleSizeOptions.length] }

        // Channels:
        Text { x: 35; y: 105.5; width: 136; height: 16; text: "Channels:"; color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { x: 176; y: 101; width: 118.5; value: sheet.channels; onCycle: sheet.channels = sheet.channelOptions[(sheet.channelOptions.indexOf(sheet.channels) + 1) % sheet.channelOptions.length] }

        // Bottom buttons
        Rectangle {
            x: 20; y: 144; width: 121.5; height: 24; radius: 7
            color: defA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.horizontalCenterOffset: -0.5; anchors.verticalCenterOffset: 0.5; text: "Default Settings"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: defA; anchors.fill: parent; onClicked: sheet.resetDefaults() }
        }
        Rectangle {
            x: 224; y: 144; width: 66; height: 24; radius: 7
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }
        Rectangle {
            x: 298; y: 144; width: 66; height: 24; radius: 7
            color: okA.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "OK"; color: sheet.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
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
        height: 24; radius: 7
        color: pa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
        Text { x: 12; y: 0.5; width: parent.width - 30; height: parent.height; text: pop.value; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; renderType: Text.NativeRendering }
        Canvas {
            x: parent.width - 20; y: 4.5; width: 12; height: 15
            property color ink: sheet.btnInk
            onInkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                c.strokeStyle = ink; c.lineWidth = 1.45; c.lineCap = "round"; c.lineJoin = "round";
                c.beginPath();
                c.moveTo(2.8, 6.0); c.lineTo(6.0, 2.8); c.lineTo(9.2, 6.0);
                c.moveTo(2.8, 9.4); c.lineTo(6.0, 12.6); c.lineTo(9.2, 9.4);
                c.stroke();
            }
        }
        MouseArea { id: pa; anchors.fill: parent; onClicked: pop.cycle() }
    }

    Keys.onEscapePressed: dismiss()
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
