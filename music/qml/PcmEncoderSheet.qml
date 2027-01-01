import QtQuick
import QtQuick.Effects
import Ambrosia

// AIFF/WAV (PCM) Encoder Settings sheet, pixel-matched to macOS 27.3 Music's
// PCMEncoderConfig.nib (384×186 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 384
    implicitHeight: 186

    property string sampleRate: "Auto"
    property var sampleRateOptions: [
        { text: qsTr("Auto"), value: "Auto" },
        { text: "44.100 kHz", value: "44.100 kHz" },
        { text: "48.000 kHz", value: "48.000 kHz" }
    ]
    property string sampleSize: "Auto"
    property var sampleSizeOptions: [
        { text: qsTr("Auto"), value: "Auto" },
        { text: "8-bit", value: "8-bit" },
        { text: "16-bit", value: "16-bit" }
    ]
    property string channels: "Auto"
    property var channelOptions: [
        { text: qsTr("Auto"), value: "Auto" },
        { text: qsTr("Mono"), value: "Mono" },
        { text: qsTr("Stereo"), value: "Stereo" }
    ]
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

    property int _openPopups: 0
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
        Text { anchors.left: parent.left; anchors.leftMargin: 32; y: 24.5; width: 139; height: 16; text: qsTr("Sample Rate:"); color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { objectName: "musicPcmSampleRatePopup"; anchors.left: parent.left; anchors.leftMargin: 176; y: 20; width: 118.5; value: sheet.sampleRate; options: sheet.sampleRateOptions; onPicked: (v) => sheet.sampleRate = v }

        // Sample Size:
        Text { anchors.left: parent.left; anchors.leftMargin: 31; y: 64.5; width: 140; height: 16; text: qsTr("Sample Size:"); color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { objectName: "musicPcmSampleSizePopup"; anchors.left: parent.left; anchors.leftMargin: 176; y: 60; width: 118.5; value: sheet.sampleSize; options: sheet.sampleSizeOptions; onPicked: (v) => sheet.sampleSize = v }

        // Channels:
        Text { anchors.left: parent.left; anchors.leftMargin: 35; y: 105.5; width: 136; height: 16; text: qsTr("Channels:"); color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { objectName: "musicPcmChannelsPopup"; anchors.left: parent.left; anchors.leftMargin: 176; y: 101; width: 118.5; value: sheet.channels; options: sheet.channelOptions; onPicked: (v) => sheet.channels = v }

        // Bottom buttons
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 144; width: 121.5; height: 24; radius: 7
            color: defA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.horizontalCenterOffset: -0.5; anchors.verticalCenterOffset: 0.5; text: qsTr("Default Settings"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: defA; anchors.fill: parent; onClicked: sheet.resetDefaults() }
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 224; y: 144; width: 66; height: 24; radius: 7
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Cancel"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 298; y: 144; width: 66; height: 24; radius: 7
            color: okA.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("OK"); color: sheet.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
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
