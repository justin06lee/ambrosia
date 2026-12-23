import QtQuick
import Ambrosia

// VoiceOver Recognition pane, pixel-matched to macOS 27.3
// VoiceOver Utility RecognitionView.nib (553×440 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 553
    implicitHeight: 440
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool imageDescriptions: false

    signal downloadLanguagesClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color chkLabelInk: dark ? "#dedddd" : "#272727"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 40; y: 26; width: 473; height: 56
        text: "Using on-device intelligence, your Mac will automatically improve the accessibility of images. VoiceOver Recognition should not be relied upon in circumstances where you could be harmed or injured, in high-risk situations, for navigation, or for the diagnosis or treatment of any medical condition."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        wrapMode: Text.WordWrap; lineHeight: 1.24
    }

    Item {
        x: 40; y: 103; width: 160; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.imageDescriptions ? root.chkOn : root.chkOff
            Canvas {
                id: imgChk
                visible: root.imageDescriptions
                anchors.fill: parent
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = root.chkGlyph; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: "Image Descriptions"
            color: root.chkLabelInk; font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.imageDescriptions = !root.imageDescriptions }
    }

    Text {
        x: 40; y: 126; width: 358; height: 14
        text: "Your Mac will speak descriptions of images in apps and on the web."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 40; y: 160; width: 228.5; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Download Additional Languages…"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.downloadLanguagesClicked() }
    }
}
