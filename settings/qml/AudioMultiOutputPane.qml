import QtQuick
import Ambrosia

// Audio MIDI Setup Multi-Output Device editor, pixel-matched to macOS 27
// Audio MIDI Setup.app StackEditor.nib (754×220 pt).
Rectangle {
    id: root

    implicitWidth: 754
    implicitHeight: 220
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    property bool isDark: dark
    color: root.isDark ? "#242222" : "#ffffff"

    property string primaryDevice: "None"
    property string sampleRate: "None"

    signal configureSpeakersClicked()

    readonly property color labelInk: root.isDark ? "#fafafa" : "#060606"
    readonly property color bodyInk: root.isDark ? "#e0e0e0" : "#242424"
    readonly property color dimInk: root.isDark ? "#616060" : "#aeaeae"
    readonly property color ctrlFill: root.isDark ? "#353333" : "#ebebeb"
    readonly property color hdrBg: root.isDark ? "#232121" : "#ffffff"
    readonly property color tblBg: root.isDark ? "#1e1e1e" : "#ffffff"
    readonly property color hdrInk: root.isDark ? "#ffffff" : "#272727"
    readonly property color hdrLine: root.isDark ? "#3d3b3b" : "#e5e5e5"
    readonly property color tickCol: root.isDark ? "#474646" : "#e5e5e5"

    Text {
        x: 18; y: 20; width: 99.5; height: 16
        text: "Primary Device:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 123.5; y: 16; width: 80; height: 24; radius: 6; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.primaryDevice; color: root.dimInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Canvas {
            x: parent.width - 18; y: 6; width: 12; height: 12
            property bool dk: root.isDark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = dk ? "#d8d8d8" : "#222222"; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    Text {
        x: 18; y: 50; width: 99.5; height: 16
        text: "Sample Rate:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 123.5; y: 46; width: 80; height: 24; radius: 6; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.sampleRate; color: root.dimInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Canvas {
            x: parent.width - 18; y: 6; width: 12; height: 12
            property bool dk: root.isDark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = dk ? "#d8d8d8" : "#222222"; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    Text {
        x: 18; y: 89; width: 718; height: 14
        text: "Devices in this multi-output group will output audio simultaneously. Check the Use button next to a device to add it to this device group."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    // Device table (0,111 754×44)
    Rectangle {
        x: 0; y: 111; width: 754; height: 44; color: root.tblBg
        Rectangle { x: 0; y: 0; width: parent.width; height: 27; color: root.hdrBg }
        Repeater {
            model: [
                { x: 26, label: "Use" },
                { x: 63, label: "Audio Device" },
                { x: 272, label: "Volume" },
                { x: 334, label: "Sync" }
            ]
            Text {
                x: modelData.x; y: 6; height: 16
                text: modelData.label; color: root.hdrInk
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                verticalAlignment: Text.AlignVCenter
            }
        }
        Repeater {
            model: [57, 266, 328, 375]
            Rectangle { x: modelData; y: 6; width: 1; height: 16; color: root.tickCol }
        }
        Rectangle { x: 0; y: 27; width: parent.width; height: 1; color: root.hdrLine }
    }

    // Configure Speakers... large pill button (578.5,175 158.5×28)
    Rectangle {
        x: 578.5; y: 175; width: 158.5; height: 28; radius: 14; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Configure Speakers..."; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 14 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.configureSpeakersClicked() }
    }
}
