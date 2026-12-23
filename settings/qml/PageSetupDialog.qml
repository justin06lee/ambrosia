import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate PrintingUI.bundle/PMPageSetup.nib (663x225).
Item {
    id: root
    implicitWidth: 663
    implicitHeight: 225
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property bool landscape: false
    property string cancelText: "Cancel"
    property string okText: "OK"
    signal helpClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color leftBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rightBg: dark ? "#242222" : "#ffffff"
    readonly property color splitColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color cardBorder: dark ? "#1e1e1e" : "#bdbdbd"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: mascotCanvas.requestPaint()
    onLandscapeChanged: mascotCanvas.requestPaint()

    // Left paper-preview sidebar (0..224)
    Rectangle {
        x: 0; y: 0; width: 224; height: parent.height
        color: root.leftBg
    }

    // Split divider (x=224, 1pt)
    Rectangle {
        x: 224; y: 0; width: 1; height: parent.height
        color: root.splitColor
    }

    // Right settings pane (225..663)
    Rectangle {
        x: 225; y: 0; width: parent.width - 225; height: parent.height
        color: root.rightBg
    }

    // Paper sheet preview card (x=9.5, y=10, 205x205)
    Rectangle {
        x: 9.5; y: 10; width: 205; height: 205
        color: "#ffffff"
        border.width: root.dark ? 0 : 1
        border.color: root.cardBorder

        // Original Ambrosia page-orientation companion mascot (not tracing Apple's Clarus)
        Canvas {
            id: mascotCanvas
            x: 34.5; y: 34.5; width: 136; height: 136
            rotation: root.landscape ? -90 : 0
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = "#000000"
                ctx.fillStyle = "#000000"
                ctx.lineWidth = 6.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"

                // Original geometric origami fox standing in profile (indicates paper orientation)
                ctx.beginPath()
                ctx.moveTo(22, 58)
                ctx.lineTo(38, 30)
                ctx.lineTo(48, 44)
                ctx.lineTo(58, 30)
                ctx.lineTo(66, 52)
                ctx.lineTo(100, 52)
                ctx.quadraticCurveTo(118, 46, 122, 30)
                ctx.quadraticCurveTo(126, 56, 110, 72)
                ctx.lineTo(110, 108)
                ctx.lineTo(94, 108)
                ctx.lineTo(94, 86)
                ctx.lineTo(56, 86)
                ctx.lineTo(56, 108)
                ctx.lineTo(40, 108)
                ctx.lineTo(40, 68)
                ctx.lineTo(24, 68)
                ctx.closePath()
                ctx.stroke()

                // Eye dot & playful saddle spot
                ctx.beginPath(); ctx.arc(41, 52, 3.6, 0, Math.PI * 2); ctx.fill()
                ctx.beginPath()
                ctx.arc(82, 62, 11, 0, Math.PI, false)
                ctx.closePath(); ctx.fill()
            }
        }
    }

    // Right pane footer actions
    Rectangle {
        x: 245; y: 181; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "?"; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 15
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 505; y: 181; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.cancelText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 583; y: 181; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.okText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
