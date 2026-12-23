import QtQuick
import Ambrosia

// Grapher Color List / Predefined Gradients sheet, pixel-matched to macOS 27.3
// Grapher.app ColorList.nib (420×324 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string blendingMode: "Linear"
    readonly property var blendingModes: ["Linear", "Chromatic", "Inverse Chromatic"]
    signal reverseRequested()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color tblBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color tblFill: (dark && !matchNib) ? "#1e1e1e" : "#ffffff"

    implicitWidth: 420
    implicitHeight: 324

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    // Predefined Gradients table (10,10 400×117)
    Rectangle {
        x: 10; y: 10; width: 400; height: 117
        color: root.tblBorder
        Rectangle {
            x: 1; y: 1; width: 398; height: 115
            color: root.tblFill

            Item {
                anchors.left: parent.left; anchors.right: parent.right; y: 0; height: 28
                visible: !root.dark || !root.matchNib
                Text {
                    x: 10; y: 0; width: 340; height: 27
                    text: "Predefined Gradients"
                    color: root.dark ? "#fbfbfb" : "#242424"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    verticalAlignment: Text.AlignVCenter
                }
                Rectangle { x: 357; y: 6; width: 1; height: 16; color: root.dark ? "#424242" : "#e5e5e5" }
                Rectangle { x: 0; y: 27; width: parent.width; height: 1; color: root.dark ? "#383838" : "#e5e5e5" }
                Rectangle { x: 0; y: 28; width: parent.width; height: 0.5; color: root.dark ? "#2e2e2e" : "#e8e8e8" }
            }
        }
    }

    // Blending row
    Text { x: 6; y: 228; width: 61; height: 16; text: "Blending:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 71; y: 224; width: 170; height: 24; radius: 6
        color: popMa.pressed ? root.btnPressed : root.btnFill
        Text {
            x: 12; y: 0; width: parent.width - 30; height: parent.height
            text: root.blendingMode
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            x: parent.width - 19; y: 5; width: 11; height: 14
            property color inkCol: root.ctlInk
            onInkColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = inkCol
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 5.0); ctx.lineTo(5.5, 2.0); ctx.lineTo(8.5, 5.0)
                ctx.moveTo(2.5, 9.0); ctx.lineTo(5.5, 12.0); ctx.lineTo(8.5, 9.0)
                ctx.stroke()
            }
        }
        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                var idx = root.blendingModes.indexOf(root.blendingMode)
                root.blendingMode = root.blendingModes[(idx + 1) % root.blendingModes.length]
            }
        }
    }

    Rectangle {
        x: 332; y: 224; width: 78; height: 24; radius: 6
        color: revMa.pressed ? root.btnPressed : root.btnFill
        Text { anchors.centerIn: parent; text: "Reverse"; color: root.ctlInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: revMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.reverseRequested() }
    }
}
