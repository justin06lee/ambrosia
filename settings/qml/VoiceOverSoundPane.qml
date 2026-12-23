import QtQuick
import Ambrosia

// VoiceOver Sound Accessibility settings pane, pixel-matched to macOS 27.3
// VoiceOver Utility SoundView.nib (592×440 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 592
    implicitHeight: 440
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool muteSoundEffects: false
    property bool enableAudioDucking: false
    property bool enablePositionalAudio: false
    property string outputDevice: "Item 1"
    property real duckingAmount: 0.42

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color chkLabelInk: dark ? "#dedddd" : "#272727"
    readonly property color ctrlBg: dark ? "#393838" : "#e6e6e6"
    readonly property color ctrlOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popInk: dark ? "#e0e0e0" : "#242424"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color tickColor: dark ? "#5a5959" : "#bdbdbd"

    component SndCheck: Rectangle {
        property bool checked: false
        signal toggled()
        width: 16; height: 16; radius: 4.5
        color: checked ? root.ctrlOnBg : root.ctrlBg
        Canvas {
            id: sndChk
            visible: parent.checked
            anchors.fill: parent
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = root.chkGlyph; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.toggled() }
    }

    SndCheck { x: 215; y: 40; checked: root.muteSoundEffects; onToggled: root.muteSoundEffects = !root.muteSoundEffects }
    Text { x: 237; y: 40; height: 16; text: "Mute sound effects"; color: root.chkLabelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    SndCheck { x: 215; y: 62; checked: root.enableAudioDucking; onToggled: root.enableAudioDucking = !root.enableAudioDucking }
    Text { x: 237; y: 62; height: 16; text: "Enable audio ducking"; color: root.chkLabelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    SndCheck { x: 215; y: 84; checked: root.enablePositionalAudio; onToggled: root.enablePositionalAudio = !root.enablePositionalAudio }
    Text { x: 237; y: 84; height: 16; text: "Enable positional audio"; color: root.chkLabelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Text { x: 99.5; y: 124; width: 106.5; height: 16; text: "Output Device:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 214; y: 120; width: 86; height: 24; radius: 6; color: root.popFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.outputDevice; color: root.popInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Canvas {
            id: devChev
            x: parent.width - 18; y: 6; width: 12; height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = root.popInk; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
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
        Rectangle { x: sld.thumbX; y: 1; width: 19; height: 14; radius: 7; color: "#ffffff"; border.width: root.dark ? 0 : 0.5; border.color: "#e6e6e6" }
        MouseArea {
            anchors.fill: parent
            onPressed: (m) => { root.duckingAmount = Math.max(0, Math.min(1, (m.x - 9.5) / 181)) }
            onPositionChanged: (m) => { if (pressed) root.duckingAmount = Math.max(0, Math.min(1, (m.x - 9.5) / 181)) }
        }
    }

    Text { x: 214; y: 174; height: 14; text: "Less"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 387; y: 174; height: 14; text: "More"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
}
