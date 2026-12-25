import QtQuick
import QtQuick.Effects
import Ambrosia

// MP3 Encoder Settings sheet, pixel-matched to macOS 27.3 Music's
// MP3EncoderConfig.nib (484×321 pt).
Item {
    id: sheet

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 484
    implicitHeight: 321

    property string bitRate: "320 kbps"
    property var bitRateOptions: ["128 kbps", "160 kbps", "192 kbps", "256 kbps", "320 kbps"]
    property bool useVbr: true
    property string quality: ""
    property var qualityOptions: ["Highest", "High", "Normal", "Low"]
    property string sampleRate: "Auto"
    property var sampleRateOptions: ["Auto", "44.100 kHz", "48.000 kHz"]
    property string channels: "Auto"
    property var channelOptions: ["Auto", "Mono", "Stereo"]
    property string stereoMode: "Normal"
    property var stereoModeOptions: ["Normal", "Joint Stereo"]
    property bool smartEncoding: true
    property bool filterLow: true
    property var onSave: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color chkOnFill: activeControls
        ? "#017aff"
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color chkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkMark: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function resetDefaults() {
        bitRate = "192 kbps";
        useVbr = false;
        quality = "Normal";
        sampleRate = "Auto";
        channels = "Auto";
        stereoMode = "Normal";
        smartEncoding = true;
        filterLow = true;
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
        width: 484
        height: 321
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Stereo Bit Rate:
        Text { x: 13; y: 20.5; width: 158; height: 16; text: "Stereo Bit Rate:"; color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { x: 175; y: 16; width: 105; value: sheet.bitRate; onCycle: sheet.bitRate = sheet.bitRateOptions[(sheet.bitRateOptions.indexOf(sheet.bitRate) + 1) % sheet.bitRateOptions.length] }

        // VBR checkbox (x=173, y=54)
        ChkRow { x: 173; y: 54; width: 256; checked: sheet.useVbr; label: "Use Variable Bit Rate Encoding (VBR)"; onToggled: sheet.useVbr = !sheet.useVbr }

        // Quality:
        Text { x: 13; y: 85.5; width: 240; height: 16; text: "Quality:"; color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { x: 257; y: 81; width: 92; value: sheet.quality; onCycle: sheet.quality = sheet.qualityOptions[(sheet.qualityOptions.indexOf(sheet.quality) + 1) % sheet.qualityOptions.length] }

        // Centered 11pt VBR note (x=17, y=106, w=449)
        Text {
            x: 17; y: 106; width: 449; height: 14
            text: "(With VBR enabled, bit rate settings are used for a guaranteed minimum bit rate.)"
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        // Sample Rate:
        Text { x: 13; y: 133.5; width: 158; height: 16; text: "Sample Rate:"; color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { x: 175; y: 129; width: 118.5; value: sheet.sampleRate; onCycle: sheet.sampleRate = sheet.sampleRateOptions[(sheet.sampleRateOptions.indexOf(sheet.sampleRate) + 1) % sheet.sampleRateOptions.length] }

        // Channels:
        Text { x: 13; y: 168.5; width: 158; height: 16; text: "Channels:"; color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { x: 175; y: 164; width: 118.5; value: sheet.channels; onCycle: sheet.channels = sheet.channelOptions[(sheet.channelOptions.indexOf(sheet.channels) + 1) % sheet.channelOptions.length] }

        // Stereo Mode:
        Text { x: 13; y: 203.5; width: 158; height: 16; text: "Stereo Mode:"; color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { x: 175; y: 199; width: 121; value: sheet.stereoMode; onCycle: sheet.stereoMode = sheet.stereoModeOptions[(sheet.stereoModeOptions.indexOf(sheet.stereoMode) + 1) % sheet.stereoModeOptions.length] }

        // Checkboxes (x=173, y=233 / 259)
        ChkRow { x: 173; y: 233; width: 220; checked: sheet.smartEncoding; label: "Smart Encoding Adjustments"; onToggled: sheet.smartEncoding = !sheet.smartEncoding }
        ChkRow { x: 173; y: 259; width: 230; checked: sheet.filterLow; label: "Filter Frequencies Below 10 Hz"; onToggled: sheet.filterLow = !sheet.filterLow }

        // Bottom buttons
        Rectangle {
            x: 20; y: 277; width: 148.5; height: 24; radius: 7
            color: defA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Use Default Settings"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: defA; anchors.fill: parent; onClicked: sheet.resetDefaults() }
        }
        Rectangle {
            x: 324; y: 277; width: 66; height: 24; radius: 7
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }
        Rectangle {
            x: 398; y: 277; width: 66; height: 24; radius: 7
            color: okA.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "OK"; color: sheet.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea {
                id: okA; anchors.fill: parent
                onClicked: {
                    const cb = sheet.onSave;
                    const cfg = { bitRate: sheet.bitRate, useVbr: sheet.useVbr, quality: sheet.quality, sampleRate: sheet.sampleRate, channels: sheet.channels, stereoMode: sheet.stereoMode, smartEncoding: sheet.smartEncoding, filterLow: sheet.filterLow };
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
        Text { x: 12; y: 0.5; width: parent.width - 32; height: parent.height; text: pop.value; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; renderType: Text.NativeRendering }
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

    component ChkRow: Item {
        id: cr
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16
        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: cr.checked ? sheet.chkOnFill : sheet.chkOffFill
            Canvas {
                anchors.fill: parent; visible: cr.checked
                property color ink: sheet.chkMark
                onInkChanged: requestPaint(); onVisibleChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink; c.lineWidth = 1.7; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath(); c.moveTo(4.0, 8.3); c.lineTo(6.8, 11.2); c.lineTo(12.0, 4.8); c.stroke();
                }
            }
        }
        Text { x: 22; y: 0.5; height: 16; text: cr.label; color: sheet.checkInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; onClicked: cr.toggled() }
    }

    Keys.onEscapePressed: dismiss()
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
