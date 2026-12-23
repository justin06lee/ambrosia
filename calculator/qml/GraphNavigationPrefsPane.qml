import QtQuick
import Ambrosia

// Grapher 3D Navigation preferences pane, pixel-matched to macOS 27.3
// Grapher.app Preferences.nib (650×116 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 650
    implicitHeight: 116
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property int modeIndex: 0
    readonly property var modes: ["Pan & Tilt", "Trackball", "Virtual Sphere"]
    property bool inertialRotation: false

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color boxBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color popFill: dark ? "#3b3939" : "#e4e4e4"
    readonly property color popPressed: dark ? "#484646" : "#d5d5d5"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOff: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color chkOn: dark ? "#484646" : "#d5d5d5"
    readonly property color chkMark: dark ? "#e3e3e3" : "#212121"

    Text {
        x: 31.5; y: 10; height: 16
        text: "Rotation with Mouse Cursor"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 24; width: 610; height: 72; radius: 10
        color: root.boxBg

        Text {
            x: 14; y: 14; width: 40; height: 16
            text: "Mode:"
            color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 58; y: 10; width: 246; height: 24; radius: 7
            color: popMa.pressed ? root.popPressed : root.popFill
            Text {
                x: 12; anchors.verticalCenter: parent.verticalCenter
                text: root.modes[root.modeIndex]
                color: root.ctrlInk
                font.family: Theme.uiFont; font.pixelSize: 13
            }
            Canvas {
                x: parent.width - 20; y: 5; width: 14; height: 14
                property color ink: root.ctrlInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2)
                    ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8)
                    ctx.stroke()
                }
            }
            MouseArea {
                id: popMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                onClicked: root.modeIndex = (root.modeIndex + 1) % root.modes.length
            }
        }

        Rectangle {
            x: 58; y: 42; width: 16; height: 16; radius: 4
            color: root.inertialRotation ? root.chkOn : root.chkOff
            Canvas {
                anchors.fill: parent; visible: root.inertialRotation
                property color ink: root.chkMark
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.9; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.inertialRotation = !root.inertialRotation }
        }
        Text {
            x: 80; y: 42; height: 16
            text: "Inertial Rotation"
            color: root.ctrlInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
    }
}
