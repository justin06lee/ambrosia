import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool applyWatermark: false
    signal applyWatermarkToggled(bool enabled)

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color swOff: dark ? "#393838" : "#e6e6e6"
    readonly property color swOn: dark ? "#434141" : "#dbdbdb"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 12; y: 7
        text: "Apply Watermark"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.QtRendering
    }

    // macOS 26 Small NSSwitch (430, 7, 36x16, r=8; knob 21x13 r=6.5)
    Rectangle {
        x: 430; y: 7; width: 36; height: 16; radius: 8
        color: root.applyWatermark ? root.swOn : root.swOff
        Rectangle {
            x: root.applyWatermark ? 13.5 : 1.5
            y: 1.5; width: 21; height: 13; radius: 6.5
            color: "#ffffff"
            Behavior on x { NumberAnimation { duration: Theme.reduceMotion ? 0 : 120; easing.type: Easing.OutCubic } }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.applyWatermark = !root.applyWatermark; root.applyWatermarkToggled(root.applyWatermark) }
        }
    }
}
