import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKTurnParticipantCell.nib (328x50).
Item {
    id: root
    implicitWidth: 328
    implicitHeight: 50
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string nameText: "Name Label"
    property string bottomText: "Bottom Label"
    signal infoClicked()
    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color inkSecondary: dark ? "#d2d2d2" : "#404040"
    readonly property color iconMuted: dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color sepColor: dark ? "#393838" : "#e6e6e6"

    onDarkChanged: infoCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 60; y: 8; width: 220; height: 16
        text: root.nameText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 68; y: 27; width: 212; height: 14
        text: root.bottomText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Circular (i) info button (x=292, y=17, 16x16)
    Canvas {
        id: infoCanvas
        x: 292; y: 17; width: 16; height: 16
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            var c = root.iconMuted.toString()
            ctx.strokeStyle = c; ctx.fillStyle = c
            ctx.lineWidth = 1.2
            ctx.beginPath(); ctx.arc(8.0, 8.0, 6.8, 0, Math.PI * 2); ctx.stroke()
            ctx.beginPath(); ctx.arc(8.0, 4.7, 0.9, 0, Math.PI * 2); ctx.fill()
            ctx.fillRect(7.2, 6.8, 1.6, 4.8)
            ctx.fillRect(6.2, 11.2, 3.6, 0.9)
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.infoClicked() }
    }

    Rectangle {
        x: 20; y: 48; width: 288; height: 1
        color: root.sepColor
    }
}
