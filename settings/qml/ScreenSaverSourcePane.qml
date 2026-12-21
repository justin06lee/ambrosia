import QtQuick
import Ambrosia

// Screen Saver Photo Slideshow source controls, pixel-matched to macOS 27.3
// ScreenSaver.framework CustomControlsView.nib (293×94 pt).
Rectangle {
    id: root

    implicitWidth: 293
    implicitHeight: 94
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string sourceName: "Loading..."
    property bool shuffleOrder: true

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color cbFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color cbOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color cbMark: dark ? "#e7e7e7" : "#2c2c2c"

    onDarkChanged: { srcChev.requestPaint(); srcTick.requestPaint() }

    Text {
        x: 18; y: 24; width: 50.5; height: 16
        text: "Source:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 74.5; y: 20; width: 198; height: 24; radius: 6
        color: root.ctrlFill
        Text {
            x: 12; anchors.verticalCenter: parent.verticalCenter
            text: root.sourceName; color: root.ctrlInk
            font.family: Theme.uiFont; font.pixelSize: 13
        }
        Canvas {
            id: srcChev
            x: parent.width - 18; y: 6; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = root.ctrlInk; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    Item {
        x: 74.5; y: 58; width: 133.5; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.shuffleOrder ? root.cbFill : root.cbOffFill
            Canvas {
                id: srcTick
                anchors.fill: parent; visible: root.shuffleOrder
                onPaint: {
                    var ctx = getContext("2d"); ctx.reset()
                    ctx.strokeStyle = root.cbMark; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.2, 8.2); ctx.lineTo(6.8, 11.0); ctx.lineTo(11.8, 4.8); ctx.stroke()
                }
            }
        }
        Text {
            x: 22; anchors.verticalCenter: parent.verticalCenter
            text: "Shuffle slide order"; color: root.bodyInk
            font.family: Theme.uiFont; font.pixelSize: 13
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.shuffleOrder = !root.shuffleOrder }
    }
}
