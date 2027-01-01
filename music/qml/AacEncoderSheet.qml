import QtQuick
import QtQuick.Effects
import Ambrosia

// AAC Encoder Settings sheet, pixel-matched to macOS 27.3 Music's
// AACEncoderConfig.nib (452×275 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 452
    implicitHeight: 275

    property string bitRate: "128 kbps"
    property var bitRateOptions: ["64 kbps", "96 kbps", "128 kbps", "160 kbps", "192 kbps", "256 kbps", "320 kbps"]
    property string sampleRate: "Auto"
    property var sampleRateOptions: ["Auto", "44.100 kHz", "48.000 kHz"]
    property string channels: "Mono"
    property var channelOptions: ["Auto", "Mono", "Stereo"]
    property bool useVbr: true
    property bool useHe: true
    property bool optimizeVoice: true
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
        bitRate = "256 kbps";
        sampleRate = "Auto";
        channels = "Auto";
        useVbr = false;
        useHe = false;
        optimizeVoice = false;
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
        width: 452
        height: 275
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3f3d3d" : "#e5e5e5"
        clip: true

        // Stereo Bit Rate:
        Text { anchors.left: parent.left; anchors.leftMargin: 13; y: 23.5; width: 158; height: 16; text: qsTr("Stereo Bit Rate:"); color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { objectName: "musicAacBitRatePopup"; anchors.left: parent.left; anchors.leftMargin: 175; y: 19; width: 121; value: sheet.bitRate; options: sheet.bitRateOptions; onPicked: (v) => sheet.bitRate = v }

        // Sample Rate:
        Text { anchors.left: parent.left; anchors.leftMargin: 13; y: 62.5; width: 158; height: 16; text: qsTr("Sample Rate:"); color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { objectName: "musicAacSampleRatePopup"; anchors.left: parent.left; anchors.leftMargin: 175; y: 58; width: 121; value: sheet.sampleRate; options: sheet.sampleRateOptions; onPicked: (v) => sheet.sampleRate = v }

        // Channels:
        Text { anchors.left: parent.left; anchors.leftMargin: 13; y: 103.5; width: 158; height: 16; text: qsTr("Channels:"); color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        PopBtn { objectName: "musicAacChannelsPopup"; anchors.left: parent.left; anchors.leftMargin: 175; y: 99; width: 121; value: sheet.channels; options: sheet.channelOptions; onPicked: (v) => sheet.channels = v }

        // Checkboxes (x=172, y=137 / 167 / 195)
        ChkRow { anchors.left: parent.left; anchors.leftMargin: 172; y: 137; width: 264; checked: sheet.useVbr; label: qsTr("Use Variable Bit Rate Encoding (VBR)"); onToggled: sheet.useVbr = !sheet.useVbr }
        ChkRow { anchors.left: parent.left; anchors.leftMargin: 172; y: 167; width: 264; checked: sheet.useHe; label: qsTr("Use High Efficiency Encoding (HE)"); onToggled: sheet.useHe = !sheet.useHe }
        ChkRow { anchors.left: parent.left; anchors.leftMargin: 172; y: 195; width: 264; checked: sheet.optimizeVoice; label: qsTr("Optimize for voice"); onToggled: sheet.optimizeVoice = !sheet.optimizeVoice }

        // Bottom buttons
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 238; width: 121.5; height: 24; radius: 7
            color: defA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.horizontalCenterOffset: -0.5; anchors.verticalCenterOffset: 0.5; text: qsTr("Default Settings"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: defA; anchors.fill: parent; onClicked: sheet.resetDefaults() }
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 292; y: 238; width: 66; height: 24; radius: 7
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Cancel"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 366; y: 238; width: 66; height: 24; radius: 7
            color: okA.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("OK"); color: sheet.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea {
                id: okA; anchors.fill: parent
                onClicked: {
                    const cb = sheet.onSave;
                    const cfg = { bitRate: sheet.bitRate, sampleRate: sheet.sampleRate, channels: sheet.channels, useVbr: sheet.useVbr, useHe: sheet.useHe, optimizeVoice: sheet.optimizeVoice };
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
