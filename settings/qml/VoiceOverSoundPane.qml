import QtQuick
import Ambrosia

// VoiceOver Sound Accessibility settings pane, pixel-matched to macOS 26
// VoiceOver Utility SoundView.nib (592×440 pt).
Rectangle {
    id: root

    implicitWidth: 592
    implicitHeight: 440
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool muteSoundEffects: false
    property bool enableAudioDucking: false
    property bool enablePositionalAudio: false
    property string outputDevice: "Item 1"
    property real duckingAmount: 0.42

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlBg: Theme.dark ? "#343434" : "#dedede"
    readonly property color popFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color trackEmpty: Theme.dark ? "#343434" : "#dedede"
    readonly property color trackFill: Theme.dark ? "#434343" : "#cecece"
    readonly property color tickColor: Theme.dark ? "#5a5a5a" : "#c0c0c0"

    Rectangle { x: 215; y: 40; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.muteSoundEffects = !root.muteSoundEffects } }
    Text { x: 237; y: 40; height: 16; text: "Mute sound effects"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Rectangle { x: 215; y: 62; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.enableAudioDucking = !root.enableAudioDucking } }
    Text { x: 237; y: 62; height: 16; text: "Enable audio ducking"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Rectangle { x: 215; y: 84; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.enablePositionalAudio = !root.enablePositionalAudio } }
    Text { x: 237; y: 84; height: 16; text: "Enable positional audio"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Text { x: 99.5; y: 124; width: 106.5; height: 16; text: "Output Device:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 214; y: 120; width: 86; height: 24; radius: 6; color: root.popFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.outputDevice; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Canvas {
            x: parent.width - 18; y: 6; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = Theme.dark ? "#d8d8d8" : "#222222"; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    Text { x: 99.5; y: 156; width: 106.5; height: 16; text: "Ducking Amount:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }

    // Slider (214,156 200×16; 6pt track at y=5, 19×14 pill thumb)
    Item {
        id: sld
        x: 214; y: 156; width: 200; height: 16
        readonly property real thumbX: Math.round((200 - 19) * Math.max(0, Math.min(1, root.duckingAmount)) * 2) / 2
        Rectangle {
            x: 0; y: 5; width: 200; height: 6; radius: 3; color: root.trackEmpty
            Rectangle { x: 0; y: 0; width: Math.min(200, sld.thumbX + 9.5); height: 6; radius: 3; color: root.trackFill }
        }
        Repeater {
            model: 10
            Rectangle { x: 9.5 + index * 20; y: 14.5; width: 1.5; height: 1.5; radius: 0.75; color: root.tickColor }
        }
        Rectangle { x: sld.thumbX; y: 1; width: 19; height: 14; radius: 7; color: "#ffffff" }
        MouseArea {
            anchors.fill: parent
            onPressed: (m) => { root.duckingAmount = Math.max(0, Math.min(1, (m.x - 9.5) / 181)) }
            onPositionChanged: (m) => { if (pressed) root.duckingAmount = Math.max(0, Math.min(1, (m.x - 9.5) / 181)) }
        }
    }

    Text { x: 214; y: 174; height: 14; text: "Less"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 387; y: 174; height: 14; text: "More"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
}
