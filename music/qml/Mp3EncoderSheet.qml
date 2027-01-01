import QtQuick
import QtQuick.Effects
import Ambrosia

// MP3 Encoder Settings sheet, pixel-matched to macOS 27.3 Music's
// MP3EncoderConfig.nib (484×321 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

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

    property int _openPopups: 0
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
        Text { anchors.left: parent.left; anchors.leftMargin: 13; y: 20.5; width: 158; height: 16; text: qsTr("Stereo Bit Rate:"); color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { objectName: "musicMp3BitRatePopup"; anchors.left: parent.left; anchors.leftMargin: 175; y: 16; width: 105; value: sheet.bitRate; options: sheet.bitRateOptions; onPicked: (v) => sheet.bitRate = v }

        // VBR checkbox (x=173, y=54)
        ChkRow { anchors.left: parent.left; anchors.leftMargin: 173; y: 54; width: 290; checked: sheet.useVbr; label: qsTr("Use Variable Bit Rate Encoding (VBR)"); onToggled: sheet.useVbr = !sheet.useVbr }

        // Quality:
        Text { anchors.left: parent.left; anchors.leftMargin: 13; y: 85.5; width: 240; height: 16; text: qsTr("Quality:"); color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { objectName: "musicMp3QualityPopup"; anchors.left: parent.left; anchors.leftMargin: 257; y: 81; width: 92; value: sheet.quality; options: sheet.qualityOptions; onPicked: (v) => sheet.quality = v }

        // Centered 11pt VBR note (x=17, y=106, w=449)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 17; y: 106; width: 449; height: 14
            text: qsTr("(With VBR enabled, bit rate settings are used for a guaranteed minimum bit rate.)")
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        // Sample Rate:
        Text { anchors.left: parent.left; anchors.leftMargin: 13; y: 133.5; width: 158; height: 16; text: qsTr("Sample Rate:"); color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { objectName: "musicMp3SampleRatePopup"; anchors.left: parent.left; anchors.leftMargin: 175; y: 129; width: 118.5; value: sheet.sampleRate; options: sheet.sampleRateOptions; onPicked: (v) => sheet.sampleRate = v }

        // Channels:
        Text { anchors.left: parent.left; anchors.leftMargin: 13; y: 168.5; width: 158; height: 16; text: qsTr("Channels:"); color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { objectName: "musicMp3ChannelsPopup"; anchors.left: parent.left; anchors.leftMargin: 175; y: 164; width: 118.5; value: sheet.channels; options: sheet.channelOptions; onPicked: (v) => sheet.channels = v }

        // Stereo Mode:
        Text { anchors.left: parent.left; anchors.leftMargin: 13; y: 203.5; width: 158; height: 16; text: qsTr("Stereo Mode:"); color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { objectName: "musicMp3StereoPopup"; anchors.left: parent.left; anchors.leftMargin: 175; y: 199; width: 121; value: sheet.stereoMode; options: sheet.stereoModeOptions; onPicked: (v) => sheet.stereoMode = v }

        // Checkboxes (x=173, y=233 / 259)
        ChkRow { anchors.left: parent.left; anchors.leftMargin: 173; y: 233; width: 290; checked: sheet.smartEncoding; label: qsTr("Smart Encoding Adjustments"); onToggled: sheet.smartEncoding = !sheet.smartEncoding }
        ChkRow { anchors.left: parent.left; anchors.leftMargin: 173; y: 259; width: 290; checked: sheet.filterLow; label: qsTr("Filter Frequencies Below 10 Hz"); onToggled: sheet.filterLow = !sheet.filterLow }

        // Bottom buttons
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 277; width: 148.5; height: 24; radius: 7
            color: defA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Use Default Settings"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: defA; anchors.fill: parent; onClicked: sheet.resetDefaults() }
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 324; y: 277; width: 66; height: 24; radius: 7
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Cancel"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 398; y: 277; width: 66; height: 24; radius: 7
            color: okA.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("OK"); color: sheet.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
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

    component PopBtn: PopupButton {
        id: pop
        property string value: ""
        property var options: []
        signal picked(string v)
        height: 24; radius: 7
        dark: sheet.dark
        fillColor: sheet.ctrlFill
        pressedColor: sheet.ctrlPressed
        inkColor: sheet.btnInk
        items: pop.options
        current: pop.value
        onChosen: (v) => pop.picked(String(v || pop.value))
        onMenuOpenChanged: sheet._openPopups += menuOpen ? 1 : -1
    }

    component ChkRow: Item {
        id: cr
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16
        Rectangle {
            anchors.left: parent.left; width: 16; height: 16; radius: 4.5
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
        Text { anchors.left: parent.left; anchors.leftMargin: 22; anchors.right: parent.right; elide: Text.ElideRight; y: 0.5; height: 16; text: cr.label; color: sheet.checkInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; onClicked: cr.toggled() }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet._openPopups > 0
        target: card
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (sheet._openPopups === 0) dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib && sheet._openPopups === 0
        onActivated: sheet.dismiss()
    }

}
